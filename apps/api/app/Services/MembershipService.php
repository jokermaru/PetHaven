<?php

declare(strict_types=1);

namespace App\Services;

use App\Models\Organization;
use App\Models\Role;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use RuntimeException;

/**
 * Manages organization membership: attaching/detaching users and
 * changing their role within an organisation.
 *
 * Authorisation lives at the route layer (`permission:manage_users`).
 * This service trusts that the caller is allowed; its responsibility
 * is data integrity (transactional pivot writes, role lookups, no
 * silent role downgrades).
 */
class MembershipService extends BaseService
{
    /**
     * Add a user to an organisation with the given role. Idempotent
     * by (org, user) — re-attaching with a different role is treated
     * as an explicit role change.
     */
    public function attach(Organization $organization, User $user, string $roleSlug): User
    {
        $role = $this->resolveRole($roleSlug);

        return DB::transaction(function () use ($organization, $user, $role): User {
            $organization->users()->syncWithoutDetaching([
                $user->id => ['role_id' => $role->id],
            ]);

            // Future: dispatch MemberAdded / MemberRoleChanged event so
            // downstream services (notifications, audit log, …) can react.

            return $user->fresh();
        });
    }

    public function detach(Organization $organization, User $user): void
    {
        DB::transaction(function () use ($organization, $user): void {
            $organization->users()->detach($user->id);

            // If the user just lost their *current* org, clear that pointer.
            if ($user->current_organization_id === $organization->id) {
                $user->forceFill(['current_organization_id' => null])->save();
            }
        });
    }

    public function changeRole(Organization $organization, User $user, string $roleSlug): User
    {
        $role = $this->resolveRole($roleSlug);

        return DB::transaction(function () use ($organization, $user, $role): User {
            $organization->users()->updateExistingPivot($user->id, [
                'role_id' => $role->id,
            ]);

            return $user->fresh();
        });
    }

    private function resolveRole(string $slug): Role
    {
        $role = Role::query()->where('slug', $slug)->first();

        if ($role === null) {
            throw new RuntimeException(sprintf('Unknown role slug: %s', $slug));
        }

        return $role;
    }
}
