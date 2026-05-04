<?php

declare(strict_types=1);

namespace Tests\Feature\Comment;

use App\Models\Comment;
use App\Models\Organization;
use App\Models\Post;
use App\Models\Role;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Symfony\Component\HttpFoundation\Response;
use Tests\TestCase;

/**
 * Permission gating on the comment endpoints. Mirrors posts:
 *  - `create_post` is required to comment (CLAUDE.md does not define
 *    a separate `create_comment` permission — comments are treated as
 *    a sub-resource of posts in the ACL).
 *  - `delete_post` is required to remove a comment.
 */
class CommentPermissionsTest extends TestCase
{
    use RefreshDatabase;

    private Organization $org;
    private Post $post;

    protected function setUp(): void
    {
        parent::setUp();
        $this->org = Organization::factory()->create();
        $this->post = Post::factory()->create([
            'organization_id' => $this->org->id,
            'author_user_id' => $this->memberWithRole('owner')->id,
        ]);
    }

    public function test_unauthenticated_request_is_rejected(): void
    {
        $this->postJson("/api/v1/posts/{$this->post->id}/comments", ['body' => 'x'])
            ->assertStatus(Response::HTTP_UNAUTHORIZED);
    }

    public function test_vet_can_create_a_comment_but_cannot_delete_one(): void
    {
        $vet = $this->memberWithRole('vet');
        $token = $vet->createToken('perm')->plainTextToken;
        $headers = $this->headersFor($token);

        $commentId = $this->postJson(
            "/api/v1/posts/{$this->post->id}/comments",
            ['body' => 'Have you tried this brand?'],
            $headers,
        )
            ->assertStatus(Response::HTTP_CREATED)
            ->json('data.id');

        $this->deleteJson(
            "/api/v1/posts/{$this->post->id}/comments/{$commentId}",
            [],
            $headers,
        )->assertStatus(Response::HTTP_FORBIDDEN);

        $this->assertDatabaseHas('comments', ['id' => $commentId, 'deleted_at' => null]);
    }

    public function test_admin_can_remove_any_comment(): void
    {
        $someoneElse = $this->memberWithRole('vet');
        $comment = Comment::factory()->create([
            'organization_id' => $this->org->id,
            'post_id' => $this->post->id,
            'author_user_id' => $someoneElse->id,
        ]);

        $admin = $this->memberWithRole('admin');
        $token = $admin->createToken('perm')->plainTextToken;
        $headers = $this->headersFor($token);

        $this->deleteJson(
            "/api/v1/posts/{$this->post->id}/comments/{$comment->id}",
            [],
            $headers,
        )->assertStatus(Response::HTTP_NO_CONTENT);

        $this->assertSoftDeleted('comments', ['id' => $comment->id]);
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
