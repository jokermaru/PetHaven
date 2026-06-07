<?php

declare(strict_types=1);

namespace App\Services;

use App\Models\Organization;
use App\Models\Role;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

final class OrganizationService extends BaseService
{
    /**
     * Create an organization owned by the user and set it as their active tenant.
     */
    public function createForOwner(User $user, string $name): Organization
    {
        return DB::transaction(function () use ($user, $name): Organization {
            $organization = Organization::query()->create([
                'name' => $name,
                'slug' => $this->uniqueSlug($name),
            ]);

            $ownerRole = Role::query()->where('slug', 'owner')->firstOrFail();
            $user->organizations()->attach($organization->id, ['role_id' => $ownerRole->id]);
            $user->forceFill(['current_organization_id' => $organization->id])->save();

            return $organization;
        });
    }

    private function uniqueSlug(string $name): string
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
