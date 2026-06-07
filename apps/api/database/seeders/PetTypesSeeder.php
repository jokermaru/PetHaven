<?php

declare(strict_types=1);

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class PetTypesSeeder extends Seeder
{
    /** @var list<string> */
    private const PET_TYPES = [
        'Dog',
        'Cat',
        'Bird',
        'Rabbit',
        'Fish',
        'Hamster',
        'Turtle',
        'Other',
    ];

    public function run(): void
    {
        DB::transaction(function (): void {
            foreach (self::PET_TYPES as $name) {
                DB::table('pet_types')->updateOrInsert(
                    ['name' => $name],
                    [
                        'name' => $name,
                        'updated_at' => now(),
                        'created_at' => now(),
                    ],
                );
            }
        });
    }
}
