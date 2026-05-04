<?php

declare(strict_types=1);

namespace App\Services;

use App\Models\Post;
use App\Models\User;
use App\Repositories\Contracts\PostRepositoryInterface;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Support\Facades\DB;

/**
 * Business logic for community posts.
 *
 * Tenant scoping is automatic via {@see \App\Tenancy\BelongsToTenant}.
 * The service:
 *  - sets `author_user_id` from the acting user — clients can never
 *    spoof authorship,
 *  - wraps writes in transactions, and
 *  - is the future home of the `PostCreated` domain event.
 */
class PostService extends BaseService
{
    public function __construct(
        private readonly PostRepositoryInterface $posts,
    ) {
    }

    public function paginate(int $perPage = 15): LengthAwarePaginator
    {
        return $this->posts->paginate($perPage);
    }

    public function getById(int $id): Post
    {
        /** @var Post $post */
        $post = $this->posts->findOrFail($id);

        return $post;
    }

    /**
     * @param  array<string, mixed>  $attributes
     */
    public function create(array $attributes, User $author): Post
    {
        return DB::transaction(function () use ($attributes, $author): Post {
            // Authorship is set server-side, never from the request body.
            $attributes['author_user_id'] = $author->id;
            unset($attributes['organization_id']); // BelongsToTenant fills this

            /** @var Post $post */
            $post = $this->posts->create($attributes);

            // Future: event(new PostCreated($post)) per CLAUDE.md > EVENTS.

            return $post;
        });
    }

    public function delete(int $id): bool
    {
        return $this->posts->delete($id);
    }
}
