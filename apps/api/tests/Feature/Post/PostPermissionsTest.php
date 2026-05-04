<?php

declare(strict_types=1);

namespace Tests\Feature\Post;

use App\Models\Organization;
use App\Models\Post;
use App\Models\Role;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Symfony\Component\HttpFoundation\Response;
use Tests\TestCase;

/**
 * Permission gating on `/api/v1/posts`, mapped to the role-permission
 * matrix in {@see \Database\Seeders\RolesAndPermissionsSeeder}:
 *
 *   |              | create_post | delete_post |
 *   |--------------|:-----------:|:-----------:|
 *   | owner        |      ✓      |      ✓      |
 *   | admin        |      ✓      |      ✓      |
 *   | vet          |      ✓      |             |
 *   | breeder      |      ✓      |             |
 *
 * Reads are open to any tenant member (CLAUDE.md does not define a
 * `view_post` permission). Author self-delete will be a future
 * Policies enhancement; for now `delete_post` is the only path.
 */
class PostPermissionsTest extends TestCase
{
    use RefreshDatabase;

    private Organization $org;

    protected function setUp(): void
    {
        parent::setUp();
        $this->org = Organization::factory()->create();
    }

    public function test_unauthenticated_request_is_rejected_with_401(): void
    {
        $this->getJson('/api/v1/posts')->assertStatus(Response::HTTP_UNAUTHORIZED);
        $this->postJson('/api/v1/posts', ['body' => 'x'])
            ->assertStatus(Response::HTTP_UNAUTHORIZED);
    }

    public function test_vet_can_create_a_post_but_cannot_delete_one(): void
    {
        $vet = $this->memberWithRole('vet');
        $token = $vet->createToken('perm')->plainTextToken;
        $headers = $this->headersFor($token);

        // create_post — allowed
        $postId = $this->postJson(
            '/api/v1/posts',
            ['body' => 'Vaccine schedule update'],
            $headers,
        )
            ->assertStatus(Response::HTTP_CREATED)
            ->json('data.id');

        // delete_post — denied (vet does not have it, even for own post)
        $this->deleteJson("/api/v1/posts/{$postId}", [], $headers)
            ->assertStatus(Response::HTTP_FORBIDDEN);

        $this->assertDatabaseHas('posts', ['id' => $postId, 'deleted_at' => null]);
    }

    public function test_breeder_can_create_but_cannot_delete(): void
    {
        $breeder = $this->memberWithRole('breeder');
        $token = $breeder->createToken('perm')->plainTextToken;
        $headers = $this->headersFor($token);

        $this->postJson('/api/v1/posts', ['body' => 'Litter announcement'], $headers)
            ->assertStatus(Response::HTTP_CREATED);

        $someonesPost = Post::factory()->create([
            'organization_id' => $this->org->id,
            'author_user_id' => $breeder->id,
        ]);

        $this->deleteJson("/api/v1/posts/{$someonesPost->id}", [], $headers)
            ->assertStatus(Response::HTTP_FORBIDDEN);
    }

    public function test_admin_can_perform_full_post_lifecycle(): void
    {
        $admin = $this->memberWithRole('admin');
        $token = $admin->createToken('perm')->plainTextToken;
        $headers = $this->headersFor($token);

        $postId = $this->postJson('/api/v1/posts', ['body' => 'Mod announcement'], $headers)
            ->assertStatus(Response::HTTP_CREATED)
            ->json('data.id');

        $this->deleteJson("/api/v1/posts/{$postId}", [], $headers)
            ->assertStatus(Response::HTTP_NO_CONTENT);
    }

    public function test_any_member_can_list_and_view_posts_regardless_of_role(): void
    {
        $vet = $this->memberWithRole('vet');
        $token = $vet->createToken('perm')->plainTextToken;
        $headers = $this->headersFor($token);

        $post = Post::factory()->create([
            'organization_id' => $this->org->id,
            'author_user_id' => $vet->id,
        ]);

        $this->getJson('/api/v1/posts', $headers)->assertOk();
        $this->getJson("/api/v1/posts/{$post->id}", $headers)
            ->assertOk()
            ->assertJsonPath('data.id', $post->id);
    }

    /**
     * @return array<string, string>
     */
    private function headersFor(string $token): array
    {
        return [
            'Authorization' => "Bearer {$token}",
            'X-Organization-ID' => (string) $this->org->id,
        ];
    }

    private function memberWithRole(string $roleSlug): User
    {
        $user = User::factory()->create();
        $roleId = Role::query()->where('slug', $roleSlug)->firstOrFail()->id;

        $user->organizations()->attach($this->org->id, ['role_id' => $roleId]);

        return $user;
    }
}
