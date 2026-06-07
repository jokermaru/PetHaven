<?php

declare(strict_types=1);

namespace Database\Seeders;

use App\Enums\PetSex;
use App\Models\Organization;
use App\Models\Pet;
use App\Models\PetBreed;
use App\Models\PetType;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class LocalAdminPetSeeder extends Seeder
{
    public function run(): void
    {
        DB::transaction(function (): void {
            $admin = User::query()
                ->where('email', LocalAdminSeeder::ADMIN_EMAIL)
                ->firstOrFail();

            $organization = Organization::query()
                ->where('slug', 'pethaven-demo')
                ->firstOrFail();

            $petType = PetType::query()->where('name', 'Cat')->firstOrFail();
            $petBreed = PetBreed::query()
                ->where('pet_type_id', $petType->id)
                ->where('name', 'Ragdoll')
                ->firstOrFail();

            Pet::updateOrCreate(
                [
                    'organization_id' => $organization->id,
                    'owner_user_id' => $admin->id,
                    'name' => 'Mochi',
                ],
                [
                    'pet_type_id' => $petType->id,
                    'pet_breed_id' => $petBreed->id,
                    'species' => strtolower($petType->name),
                    'breed' => $petBreed->name,
                    'date_of_birth' => '2022-03-15',
                    'sex' => PetSex::Female,
                    'photo_url' => null,
                    'notes' => 'Seeded demo pet for the local admin account.',
                ],
            );
        });
    }
}
