<?php

declare(strict_types=1);

namespace App\Services;

use App\Models\Pet;
use App\Models\User;
use App\Repositories\Contracts\PetRepositoryInterface;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Support\Facades\DB;

/**
 * Business logic for the Pet aggregate.
 *
 * Tenant scoping is enforced at the model layer
 * (see {@see \App\Tenancy\BelongsToTenant}):
 *  - reads are auto-filtered by `organization_id`;
 *  - `organization_id` is auto-populated on create from the request tenant.
 *
 * The service still owns:
 *  - defaulting the owner to the acting user when one isn't supplied;
 *  - wrapping multi-step writes in transactions;
 *  - the future home of the `PetCreated` event (CLAUDE.md > EVENTS).
 */
class PetService extends BaseService
{
    public function __construct(
        private readonly PetRepositoryInterface $pets,
    ) {
    }

    public function paginate(int $perPage = 15): LengthAwarePaginator
    {
        return $this->pets->paginate($perPage);
    }

    public function getById(int $id): Pet
    {
        /** @var Pet $pet */
        $pet = $this->pets->findOrFail($id);

        return $pet;
    }

    /**
     * Create a pet inside the current tenant.
     *
     * `organization_id` is auto-populated by the BelongsToTenant trait
     * from the resolved tenant on the request — callers should never
     * pass it (and clients can never spoof it). `owner_user_id`
     * defaults to the acting user when omitted, so the common
     * "I'm registering my own pet" flow needs no extra fields.
     *
     * @param  array<string, mixed>  $attributes
     */
    public function create(array $attributes, User $actingUser): Pet
    {
        return DB::transaction(function () use ($attributes, $actingUser): Pet {
            $attributes['owner_user_id'] ??= $actingUser->id;

            /** @var Pet $pet */
            $pet = $this->pets->create($attributes);

            // Future: event(new PetCreated($pet)) per CLAUDE.md > EVENTS.

            return $pet;
        });
    }

    /**
     * @param  array<string, mixed>  $attributes
     */
    public function update(int $id, array $attributes): Pet
    {
        /** @var Pet $pet */
        $pet = $this->pets->update($id, $attributes);

        return $pet;
    }

    public function delete(int $id): bool
    {
        return $this->pets->delete($id);
    }
}
