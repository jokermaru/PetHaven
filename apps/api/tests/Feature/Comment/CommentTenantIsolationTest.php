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
 * Comments must be tenant-isolated. Even when a user is a member of
 * both orgs, requesting `/posts/{post}/comments` for a post in org B
 * while scoped to org A must return 404 — never disclose the existence
 * of cross-tenant data.
 */
class CommentTenantIsolationTest extends TestCase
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

        $this->token = $this->userInBoth->createToken('comment-iso')->plainTextToken;
    }

    public function test_index_returns_404_when_post_lives_in_a_different_tenant(): void
    {
        $postInB = Post::factory()->create([
            'organization_id' => $this->orgB->id,
            'author_user_id' => $this->userInBoth->id,
        ]);

        $this->getJson(
            "/api/v1/posts/{$postInB->id}/comments",
            $this->headersFor($this->orgA),
        )->assertStatus(Response::HTTP_NOT_FOUND);
    }

    public function test_destroy_returns_404_when_comment_lives_in_a_different_tenant_and_does_not_delete_it(): void
    {
        $postInB = Post::factory()->create([
            'organization_id' => $this->orgB->id,
            'author_user_id' => $this->userInBoth->id,
        ]);
        $commentInB = Comment::factory()->create([
            'organization_id' => $this->orgB->id,
            'post_id' => $postInB->id,
            'author_user_id' => $this->userInBoth->id,
        ]);

        $this->deleteJson(
            "/api/v1/posts/{$postInB->id}/comments/{$commentInB->id}",
            [],
            $this->headersFor($this->orgA),
        )->assertStatus(Response::HTTP_NOT_FOUND);

        $this->assertDatabaseHas('comments', [
            'id' => $commentInB->id,
            'deleted_at' => null,
        ]);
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
