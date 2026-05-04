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
 * Verifies posts are tenant-isolated: a request scoped to org A must
 * never read, modify, or delete posts that live in org B. This is
 * enforced at the model layer by {@see \App\Tenancy\BelongsToTenant};
 * we exercise it through the HTTP layer that clients actually hit.
 */
class PostTenantIsolationTest extends TestCase
{
    use RefreshDatabase;

    private Organization $orgA;
    private Organization $orgB;
    private User $userInBoth;
    private string $token;

    protected function setUp(): void
    {
        parent::setUp();

        $this->orgA = Organization::factory()->create();
        $this->orgB = Organization::factory()->create();

        $ownerRoleId = Role::query()->where('slug', 'owner')->firstOrFail()->id;

        $this->userInBoth = User::factory()->create();
        $this->userInBoth->organizations()->attach([
            $this->orgA->id => ['role_id' => $ownerRoleId],
            $this->orgB->id => ['role_id' => $ownerRoleId],
        ]);

        $this->token = $this->userInBoth->createToken('isolation')->plainTextToken;
    }

    public function test_index_only_returns_posts_for_the_acting_tenant(): void
    {
        Post::factory()->count(2)->create([
            'organization_id' => $this->orgA->id,
            'author_user_id' => $this->userInBoth->id,
        ]);
        Post::factory()->count(3)->create([
            'organization_id' => $this->orgB->id,
            'author_user_id' => $this->userInBoth->id,
        ]);

        $this->getJson('/api/v1/posts', $this->headersFor($this->orgA))
            ->assertOk()
            ->assertJsonPath('meta.total', 2);

        $this->getJson('/api/v1/posts', $this->headersFor($this->orgB))
            ->assertOk()
            ->assertJsonPath('meta.total', 3);
    }

    public function test_show_returns_404_for_a_post_in_another_tenant(): void
    {
        $postInB = Post::factory()->create([
            'organization_id' => $this->orgB->id,
            'author_user_id' => $this->userInBoth->id,
        ]);

        $this->getJson("/api/v1/posts/{$postInB->id}", $this->headersFor($this->orgA))
            ->assertStatus(Response::HTTP_NOT_FOUND);
    }

    public function test_destroy_returns_404_for_a_post_in_another_tenant_and_does_not_delete_it(): void
    {
        $postInB = Post::factory()->create([
            'organization_id' => $this->orgB->id,
            'author_user_id' => $this->userInBoth->id,
        ]);

        $this->deleteJson("/api/v1/posts/{$postInB->id}", [], $this->headersFor($this->orgA))
            ->assertStatus(Response::HTTP_NOT_FOUND);

        $this->assertDatabaseHas('posts', ['id' => $postInB->id, 'deleted_at' => null]);
    }

    /**
     * @return array<string, string>
     */
    private function headersFor(Organization $org): array
    {
        return [
            'Authorization' => "Bearer {$this->token}",
            'X-Organization-ID' => (string) $org->id,
        ];
    }
}
