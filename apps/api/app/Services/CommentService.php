<?php

declare(strict_types=1);

namespace App\Services;

use App\Models\Comment;
use App\Models\User;
use App\Repositories\Contracts\CommentRepositoryInterface;
use App\Repositories\Contracts\PostRepositoryInterface;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Database\Eloquent\ModelNotFoundException;
use Illuminate\Support\Facades\DB;

/**
 * Business logic for comments under a post.
 *
 * Each public method takes a `$postId` (from the URL) and verifies
 * that the post exists in the current tenant. The post lookup goes
 * through {@see PostRepositoryInterface} which is tenant-scoped, so
 * cross-tenant attempts produce a 404 indistinguishable from
 * "post doesn't exist" — preventing tenant enumeration.
 *
 * For nested deletes we additionally verify that the comment actually
 * belongs to the post in the URL: `/posts/1/comments/{c}` where
 * `c.post_id !== 1` returns 404. This protects against URL-tampering
 * where a moderator might be tricked (or trick themselves) into
 * deleting the wrong thread's comments.
 */
class CommentService extends BaseService
{
    public function __construct(
        private readonly CommentRepositoryInterface $comments,
        private readonly PostRepositoryInterface $posts,
    ) {}

    public function paginateForPost(int $postId, int $perPage = 15): LengthAwarePaginator
    {
        $this->posts->findOrFail($postId);

        $comments = $this->comments->paginateForPost($postId, $perPage);
        $comments->getCollection()->load('author');

        return $comments;
    }

    /**
     * @param  array<string, mixed>  $attributes
     */
    public function createForPost(int $postId, array $attributes, User $author): Comment
    {
        $post = $this->posts->findOrFail($postId);

        return DB::transaction(function () use ($post, $attributes, $author): Comment {
            $attributes['post_id'] = $post->id;
            $attributes['author_user_id'] = $author->id;
            unset($attributes['organization_id']); // BelongsToTenant fills this

            /** @var Comment $comment */
            $comment = $this->comments->create($attributes);

            return $comment->load('author');
        });
    }

    public function deleteForPost(int $postId, int $commentId): bool
    {
        $this->posts->findOrFail($postId);

        /** @var Comment $comment */
        $comment = $this->comments->findOrFail($commentId);

        if ($comment->post_id !== $postId) {
            throw (new ModelNotFoundException)->setModel(Comment::class, [$commentId]);
        }

        return $this->comments->delete($commentId);
    }
}
