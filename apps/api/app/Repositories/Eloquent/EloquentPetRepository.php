<?php

declare(strict_types=1);

namespace App\Repositories\Eloquent;

use App\Models\Pet;
use App\Repositories\BaseRepository;
use App\Repositories\Contracts\PetRepositoryInterface;

/**
 * Eloquent-backed implementation of {@see PetRepositoryInterface}.
 *
 * Tenant scoping is provided by {@see \App\Tenancy\BelongsToTenant} on
 * the {@see Pet} model — every query made through this repository is
 * automatically filtered by the current tenant's `organization_id`.
 * No `newQuery()` override is needed.
 */
class EloquentPetRepository extends BaseRepository implements PetRepositoryInterface
{
    protected function model(): string
    {
        return Pet::class;
    }
}
