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
 * Happy-path CRUD for `/api/v1/posts`. Posts are write-once + delete:
 * there is no PATCH endpoint, since CLAUDE.md > RBAC does not define
 * an `update_post` permission.
 */
class PostCrudTest extends TestCase
{
    use RefreshDatabase;

    private Organization $org;
    private User $author;
    private string $token;

    protected function setUp(): void
    {
        parent::setUp();

        $this->org = Organization::factory()->create();
        $this->author = $this->memberWithRole('owner');
        $this->token = $this->author->createToken('post-crud')->plainTextToken;
    }

    public function test_store_creates_post_and_assigns_acting_user_as_author(): void
    {
        $response = $this->postJson(
            '/api/v1/posts',
            ['title' => 'New vaccine guidance', 'body' => 'Read this carefully.'],
            $this->headers(),
        );

        $response
            ->assertStatus(Response::HTTP_CREATED)
            ->assertJsonPath('data.title', 'New vaccine guidance')
            ->assertJsonPath('data.body', 'Read this carefully.')
            ->assertJsonPath('data.author_user_id', $this->author->id)
            ->assertJsonPath('data.organization_id', $this->org->id);

        $this->assertDatabaseHas('posts', [
            'title' => 'New vaccine guidance',
            'author_user_id' => $this->author->id,
            'organization_id' => $this->org->id,
        ]);
    }

    public function test_store_accepts_post_without_a_title(): void
    {
        $this->postJson(
            '/api/v1/posts',
            ['body' => 'Quick thought.'],
            $this->headers(),
        )
            ->assertStatus(Response::HTTP_CREATED)
            ->assertJsonPath('data.title', null);
    }

    public function test_index_returns_paginated_posts_for_the_current_tenant(): void
    {
        Post::factory()->count(4)->create([
            'organization_id' => $this->org->id,
            'author_user_id' => $this->author->id,
        ]);

        $this->getJson('/api/v1/posts', $this->headers())
            ->assertOk()
            ->assertJsonStructure([
                'data' => [['id', 'title', 'body', 'author_user_id', 'organization_id']],
                'meta' => ['current_page', 'per_page', 'total'],
            ])
            ->assertJsonPath('meta.total', 4);
    }

    public function test_show_returns_a_single_post(): void
    {
        $post = Post::factory()->create([
            'organization_id' => $this->org->id,
            'author_user_id' => $this->author->id,
            'title' => 'Hello',
        ]);

        $this->getJson("/api/v1/posts/{$post->id}", $this->headers())
            ->assertOk()
            ->assertJsonPath('data.id', $post->id)
            ->assertJsonPath('data.title', 'Hello');
    }

    public function test_destroy_soft_deletes_the_post_and_returns_204(): void
    {
        $post = Post::factory()->create([
            'organization_id' => $this->org->id,
            'author_user_id' => $this->author->id,
        ]);

        $this->deleteJson("/api/v1/posts/{$post->id}", [], $this->headers())
            ->assertStatus(Response::HTTP_NO_CONTENT);

        $this->assertSoftDeleted('posts', ['id' => $post->id]);
    }

    public function test_store_rejects_missing_body(): void
    {
        $this->postJson(
            '/api/v1/posts',
            ['title' => 'No body here'],
            $this->headers(),
        )
            ->assertStatus(Response::HTTP_UNPROCESSABLE_ENTITY)
            ->assertJsonValidationErrors(['body']);
    }

    public function test_store_rejects_overly_long_title(): void
    {
        $this->postJson(
            '/api/v1/posts',
            ['title' => str_repeat('x', 201), 'body' => 'ok'],
            $this->headers(),
        )
            ->assertStatus(Response::HTTP_UNPROCESSABLE_ENTITY)
            ->assertJsonValidationErrors(['title']);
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
