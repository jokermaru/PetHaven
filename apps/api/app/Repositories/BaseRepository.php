<?php

declare(strict_types=1);

namespace App\Repositories;

use App\Repositories\Contracts\RepositoryInterface;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Database\Eloquent\Model;

/**
 * Default Eloquent-backed implementation of {@see RepositoryInterface}.
 *
 * Concrete repositories should:
 *  - Extend this class and implement {@see model()} returning the Eloquent class name.
 *  - Override {@see newQuery()} to apply tenant scoping
 *    (e.g. `->where('organization_id', $tenantId)`) per CLAUDE.md.
 */
abstract class BaseRepository implements RepositoryInterface
{
    /**
     * Fully-qualified Eloquent model class name handled by this repository.
     *
     * @return class-string<Model>
     */
    abstract protected function model(): string;

    /**
     * Entry point for all queries. Override in subclasses to apply
     * scopes such as the current tenant (organization_id).
     */
    protected function newQuery(): Builder
    {
        $class = $this->model();

        return $class::query();
    }

    public function all(array $columns = ['*']): Collection
    {
        return $this->newQuery()->get($columns);
    }

    public function paginate(int $perPage = 15, array $columns = ['*']): LengthAwarePaginator
    {
        return $this->newQuery()->paginate($perPage, $columns);
    }

    public function find(int|string $id, array $columns = ['*']): ?Model
    {
        return $this->newQuery()->find($id, $columns);
    }

    public function findOrFail(int|string $id, array $columns = ['*']): Model
    {
        return $this->newQuery()->findOrFail($id, $columns);
    }

    public function findBy(string $field, mixed $value, array $columns = ['*']): ?Model
    {
        return $this->newQuery()->where($field, $value)->first($columns);
    }

    public function create(array $attributes): Model
    {
        return $this->newQuery()->create($attributes);
    }

    public function update(int|string $id, array $attributes): Model
    {
        $model = $this->findOrFail($id);
        $model->fill($attributes)->save();

        return $model->refresh();
    }

    public function delete(int|string $id): bool
    {
        return (bool) $this->findOrFail($id)->delete();
    }
}
