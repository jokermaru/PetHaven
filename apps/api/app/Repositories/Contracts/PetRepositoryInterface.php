<?php

declare(strict_types=1);

namespace App\Repositories\Contracts;

/**
 * Pet-specific repository contract.
 *
 * Inherits the generic CRUD surface from {@see RepositoryInterface}.
 * Tenant scoping does NOT live here — it's enforced at the model layer
 * by {@see \App\Tenancy\BelongsToTenant} — so this interface is
 * intentionally empty for now. Add aggregate-specific finders here as
 * concrete needs arise (e.g. `forOwner(int $userId)` once the mobile
 * app needs a "my pets" feed).
 */
interface PetRepositoryInterface extends RepositoryInterface
{
}
