<?php

declare(strict_types=1);

namespace App\Services;

use App\Models\Organization;
use App\Models\Role;
use App\Models\User;
use App\Repositories\Contracts\UserRepositoryInterface;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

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
    ) {}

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

            $organization = Organization::query()->create([
                'name' => "{$user->name}'s Organization",
                'slug' => $this->uniqueOrganizationSlug($user->name),
            ]);

            $ownerRole = Role::query()->where('slug', 'owner')->firstOrFail();
            $user->organizations()->attach($organization->id, ['role_id' => $ownerRole->id]);
            $user->current_organization_id = $organization->id;
            $user->save();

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

    private function uniqueOrganizationSlug(string $name): string
    {
        $base = Str::slug($name) ?: 'organization';
        $slug = $base;
        $suffix = 2;

        while (Organization::query()->where('slug', $slug)->exists()) {
            $slug = "{$base}-{$suffix}";
            $suffix++;
        }

        return $slug;
    }
}
