<?php

declare(strict_types=1);

namespace App\Services;

use App\Models\User;
use App\Repositories\Contracts\UserRepositoryInterface;
use Illuminate\Support\Facades\DB;

/**
 * Business logic for the User aggregate.
 *
 * Controllers delegate here; this layer talks to the repository
 * (never to Eloquent directly), wraps multi-step operations in
 * transactions, and is the right place to dispatch domain events
 * (`UserRegistered`, …) once the event bus is wired up.
 */
class UserService extends BaseService
{
    public function __construct(
        private readonly UserRepositoryInterface $users,
    ) {
    }

    public function getById(int $id): User
    {
        /** @var User $user */
        $user = $this->users->findOrFail($id);

        return $user;
    }

    public function getByEmail(string $email): ?User
    {
        return $this->users->findByEmail($email);
    }

    /**
     * @param  array{name: string, email: string, password: string}  $attributes
     */
    public function register(array $attributes): User
    {
        return DB::transaction(function () use ($attributes): User {
            /** @var User $user */
            $user = $this->users->create($attributes);

            // Future: dispatch UserRegistered event so downstream
            // services (billing, community, …) can react asynchronously.

            return $user;
        });
    }

    /**
     * @param  array<string, mixed>  $attributes
     */
    public function updateProfile(int $id, array $attributes): User
    {
        /** @var User $user */
        $user = $this->users->update($id, $attributes);

        return $user;
    }
}
