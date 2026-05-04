<?php

declare(strict_types=1);

namespace App\Repositories\Eloquent;

use App\Models\User;
use App\Repositories\BaseRepository;
use App\Repositories\Contracts\UserRepositoryInterface;

/**
 * Eloquent-backed implementation of {@see UserRepositoryInterface}.
 *
 * NOTE on multi-tenancy (CLAUDE.md): users can belong to multiple
 * organizations, so users themselves are NOT tenant-scoped. Pivot
 * tables like `organization_users` are the right place to enforce
 * tenant access. For tenant-owned aggregates (Pet, Post, …) the
 * concrete repository should override `newQuery()` to filter by
 * `organization_id`.
 */
class EloquentUserRepository extends BaseRepository implements UserRepositoryInterface
{
    protected function model(): string
    {
        return User::class;
    }

    public function findByEmail(string $email): ?User
    {
        /** @var User|null $user */
        $user = $this->newQuery()->where('email', $email)->first();

        return $user;
    }
}
