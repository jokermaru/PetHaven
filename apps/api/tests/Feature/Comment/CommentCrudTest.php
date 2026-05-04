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
 * Happy-path CRUD for comments nested under
 * `/api/v1/posts/{post}/comments`. Comments are write-once + delete
 * (no `update_*` permission in CLAUDE.md > RBAC).
 *
 * Includes the URL-tampering invariant: a comment that exists but
 * belongs to a *different* post must return 404 when accessed under
 * the wrong parent — not 403, not "wrong but successful".
 */
class CommentCrudTest extends TestCase
{
    use RefreshDatabase;

    private Organization $org;
    private User $author;
    private Post $post;
    private string $token;

    protected function setUp(): void
    {
        parent::setUp();

        $this->org = Organization::factory()->create();
        $this->author = $this->memberWithRole('owner');
        $this->post = Post::factory()->create([
            'organization_id' => $this->org->id,
            'author_user_id' => $this->author->id,
        ]);
        $this->token = $this->author->createToken('comment-crud')->plainTextToken;
    }

    public function test_store_creates_a_comment_under_the_url_post_with_the_acting_user_as_author(): void
    {
        $response = $this->postJson(
            "/api/v1/posts/{$this->post->id}/comments",
            ['body' => 'Great post!'],
            $this->headers(),
        );

        $response
            ->assertStatus(Response::HTTP_CREATED)
            ->assertJsonPath('data.body', 'Great post!')
            ->assertJsonPath('data.post_id', $this->post->id)
            ->assertJsonPath('data.author_user_id', $this->author->id)
            ->assertJsonPath('data.organization_id', $this->org->id);

        $this->assertDatabaseHas('comments', [
            'post_id' => $this->post->id,
            'body' => 'Great post!',
            'author_user_id' => $this->author->id,
        ]);
    }

    public function test_index_returns_only_comments_for_the_url_post(): void
    {
        $otherPost = Post::factory()->create([
            'organization_id' => $this->org->id,
            'author_user_id' => $this->author->id,
        ]);

        Comment::factory()->count(2)->create([
            'organization_id' => $this->org->id,
            'post_id' => $this->post->id,
            'author_user_id' => $this->author->id,
        ]);
        Comment::factory()->count(3)->create([
            'organization_id' => $this->org->id,
            'post_id' => $otherPost->id,
            'author_user_id' => $this->author->id,
        ]);

        $this->getJson("/api/v1/posts/{$this->post->id}/comments", $this->headers())
            ->assertOk()
            ->assertJsonPath('meta.total', 2);

        $this->getJson("/api/v1/posts/{$otherPost->id}/comments", $this->headers())
            ->assertOk()
            ->assertJsonPath('meta.total', 3);
    }

    public function test_destroy_soft_deletes_the_comment_and_returns_204(): void
    {
        $comment = Comment::factory()->create([
            'organization_id' => $this->org->id,
            'post_id' => $this->post->id,
            'author_user_id' => $this->author->id,
        ]);

        $this->deleteJson(
            "/api/v1/posts/{$this->post->id}/comments/{$comment->id}",
            [],
            $this->headers(),
        )->assertStatus(Response::HTTP_NO_CONTENT);

        $this->assertSoftDeleted('comments', ['id' => $comment->id]);
    }

    public function test_destroy_returns_404_when_comment_belongs_to_a_different_post(): void
    {
        // Comment belongs to a different post in the same tenant.
        $otherPost = Post::factory()->create([
            'organization_id' => $this->org->id,
            'author_user_id' => $this->author->id,
        ]);
        $comment = Comment::factory()->create([
            'organization_id' => $this->org->id,
            'post_id' => $otherPost->id,
            'author_user_id' => $this->author->id,
        ]);

        // Access via the wrong parent post id → 404.
        $this->deleteJson(
            "/api/v1/posts/{$this->post->id}/comments/{$comment->id}",
            [],
            $this->headers(),
        )->assertStatus(Response::HTTP_NOT_FOUND);

        // Comment is untouched.
        $this->assertDatabaseHas('comments', [
            'id' => $comment->id,
            'deleted_at' => null,
        ]);
    }

    public function test_index_returns_404_when_url_post_does_not_exist_in_tenant(): void
    {
        $this->getJson(
            '/api/v1/posts/999999/comments',
            $this->headers(),
        )->assertStatus(Response::HTTP_NOT_FOUND);
    }

    public function test_store_rejects_empty_body(): void
    {
        $this->postJson(
            "/api/v1/posts/{$this->post->id}/comments",
            ['body' => ''],
            $this->headers(),
        )
            ->assertStatus(Response::HTTP_UNPROCESSABLE_ENTITY)
            ->assertJsonValidationErrors(['body']);
    }

    /**
     * @return array<string, string>
     */
    private function headers(): array
    {
        return [
            'Authorization' => "Bearer {$this->token}",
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
