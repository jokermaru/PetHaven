<?php

declare(strict_types=1);

namespace App\Repositories\Contracts;

use Illuminate\Database\Eloquent\Collection;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;

/**
 * Generic CRUD contract for all repositories.
 *
 * Repositories sit between Eloquent models and services so that:
 *  - Services never depend on Eloquent directly (testability & decoupling).
 *  - Query logic lives in one place per aggregate root.
 *  - Multi-tenant scoping (organization_id) can be enforced consistently
 *    in concrete repositories (see CLAUDE.md > MULTI-TENANCY).
 */
interface RepositoryInterface
{
    public function all(array $columns = ['*']): Collection;

    public function paginate(int $perPage = 15, array $columns = ['*']): LengthAwarePaginator;

    public function find(int|string $id, array $columns = ['*']): ?Model;

    public function findOrFail(int|string $id, array $columns = ['*']): Model;

    public function findBy(string $field, mixed $value, array $columns = ['*']): ?Model;

    public function create(array $attributes): Model;

    public function update(int|string $id, array $attributes): Model;

    public function delete(int|string $id): bool;
}
