<?php

declare(strict_types=1);

namespace Database\Seeders;

use Illuminate\Database\Seeder;

/**
 * Always-run seeders. RBAC is required reference data — without it
 * memberships can't be created (FK to roles).
 *
 * Tests automatically run this seeder when `protected $seed = true;`
 * is set on the base TestCase. For manual local data, pass `--seeder`
 * or run individual seeders with `php artisan db:seed --class=...`.
 */
class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        $this->call([
            RolesAndPermissionsSeeder::class,
            PetTypesSeeder::class,
            PetBreedsSeeder::class,
            LocalAdminSeeder::class,
            LocalAdminPetSeeder::class,
        ]);
    }
}
