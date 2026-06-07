<?php

declare(strict_types=1);

namespace Database\Seeders;

use App\Models\Organization;
use App\Models\Role;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class LocalAdminSeeder extends Seeder
{
    public const ADMIN_EMAIL = 'admin@pethaven.test';

    public const ADMIN_PASSWORD = 'password123';

    public function run(): void
    {
        DB::transaction(function (): void {
            $adminRole = Role::query()
                ->where('slug', 'admin')
                ->firstOrFail();

            $organization = Organization::firstOrCreate(
                ['slug' => 'pethaven-demo'],
                ['name' => 'PetHaven Demo']
            );

            $admin = User::updateOrCreate(
                ['email' => self::ADMIN_EMAIL],
                [
                    'name' => 'PetHaven Admin',
                    'username' => 'pethaven_admin',
                    'password' => self::ADMIN_PASSWORD,
                    'current_organization_id' => $organization->id,
                ],
            );

            $organization->users()->syncWithoutDetaching([
                $admin->id => ['role_id' => $adminRole->id],
            ]);
        });
    }
}
