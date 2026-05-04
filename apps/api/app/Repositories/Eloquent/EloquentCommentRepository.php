<?php

declare(strict_types=1);

namespace App\Repositories\Eloquent;

use App\Models\Comment;
use App\Repositories\BaseRepository;
use App\Repositories\Contracts\CommentRepositoryInterface;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;

class EloquentCommentRepository extends BaseRepository implements CommentRepositoryInterface
{
    protected function model(): string
    {
        return Comment::class;
    }

    public function paginateForPost(int $postId, int $perPage = 15): LengthAwarePaginator
    {
        return $this->newQuery()
            ->where('post_id', $postId)
            ->orderBy('id')
            ->paginate($perPage);
    }
}
