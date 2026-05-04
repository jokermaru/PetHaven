<?php

declare(strict_types=1);

namespace App\Repositories\Contracts;

use Illuminate\Contracts\Pagination\LengthAwarePaginator;

/**
 * Comment-specific repository contract.
 *
 * Adds `forPost` for the common "list comments under post X" query.
 * Tenant scoping is enforced at the model layer
 * (see {@see \App\Tenancy\BelongsToTenant}).
 */
interface CommentRepositoryInterface extends RepositoryInterface
{
    public function paginateForPost(int $postId, int $perPage = 15): LengthAwarePaginator;
}
