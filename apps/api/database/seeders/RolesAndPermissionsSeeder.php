<?php

declare(strict_types=1);

namespace Database\Seeders;

use App\Models\Permission;
use App\Models\Role;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

/**
 * Seeds the four roles and six permissions defined by CLAUDE.md, plus
 * the role→permission mapping below.
 *
 * Idempotent: uses firstOrCreate so re-running (or invoking from
 * `migrate:fresh --seed`) is safe.
 *
 * Mapping rationale (opinionated; tweak in this file as policy evolves):
 *
 *   |              | create_pet | update_pet | delete_pet | create_post | delete_post | manage_users |
 *   |--------------|:----------:|:----------:|:----------:|:-----------:|:-----------:|:------------:|
 *   | owner        |     ✓      |     ✓      |     ✓      |      ✓      |      ✓      |      ✓       |
 *   | admin        |     ✓      |     ✓      |     ✓      |      ✓      |      ✓      |      ✓       |
 *   | vet          |     ✓      |     ✓      |            |      ✓      |             |              |
 *   | breeder      |     ✓      |     ✓      |     ✓      |      ✓      |             |              |
 */
class RolesAndPermissionsSeeder extends Seeder
{
    /** @var list<array{slug: string, name: string, description: string}> */
    private const PERMISSIONS = [
        ['slug' => 'create_pet',   'name' => 'Create pet',   'description' => 'Create a new pet record'],
        ['slug' => 'update_pet',   'name' => 'Update pet',   'description' => 'Edit an existing pet record'],
        ['slug' => 'delete_pet',   'name' => 'Delete pet',   'description' => 'Remove a pet record'],
        ['slug' => 'create_post',  'name' => 'Create post',  'description' => 'Author a community post'],
        ['slug' => 'delete_post',  'name' => 'Delete post',  'description' => 'Remove any community post'],
        ['slug' => 'manage_users', 'name' => 'Manage users', 'description' => 'Add/remove members and change their roles'],
    ];

    /** @var list<array{slug: string, name: string, description: string}> */
    private const ROLES = [
        ['slug' => 'owner',   'name' => 'Owner',   'description' => 'Full control of the organization'],
        ['slug' => 'admin',   'name' => 'Admin',   'description' => 'Manage members and content'],
        ['slug' => 'vet',     'name' => 'Vet',     'description' => 'Clinical access to pet records'],
        ['slug' => 'breeder', 'name' => 'Breeder', 'description' => 'Manage pets and posts'],
    ];

    /** @var array<string, list<string>> role-slug → permission-slugs */
    private const ROLE_PERMISSIONS = [
        'owner'   => ['create_pet', 'update_pet', 'delete_pet', 'create_post', 'delete_post', 'manage_users'],
        'admin'   => ['create_pet', 'update_pet', 'delete_pet', 'create_post', 'delete_post', 'manage_users'],
        'vet'     => ['create_pet', 'update_pet',                'create_post'],
        'breeder' => ['create_pet', 'update_pet', 'delete_pet', 'create_post'],
    ];

    public function run(): void
    {
        DB::transaction(function (): void {
            foreach (self::PERMISSIONS as $perm) {
                Permission::firstOrCreate(['slug' => $perm['slug']], $perm);
            }

            foreach (self::ROLES as $roleData) {
                $role = Role::firstOrCreate(['slug' => $roleData['slug']], $roleData);

                $permissionIds = Permission::query()
                    ->whereIn('slug', self::ROLE_PERMISSIONS[$roleData['slug']])
                    ->pluck('id');

                $role->permissions()->sync($permissionIds);
            }
        });
    }
}
