<?php

declare(strict_types=1);

namespace App\Repositories\Eloquent;

use App\Models\Post;
use App\Repositories\BaseRepository;
use App\Repositories\Contracts\PostRepositoryInterface;

/**
 * Eloquent implementation. Tenant scoping is inherited from
 * {@see \App\Tenancy\BelongsToTenant} on the {@see Post} model.
 */
class EloquentPostRepository extends BaseRepository implements PostRepositoryInterface
{
    protected function model(): string
    {
        return Post::class;
    }
}
