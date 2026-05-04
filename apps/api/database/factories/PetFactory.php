<?php

declare(strict_types=1);

namespace Database\Factories;

use App\Enums\PetSex;
use App\Enums\PetSpecies;
use App\Models\Organization;
use App\Models\Pet;
use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<Pet>
 */
class PetFactory extends Factory
{
    protected $model = Pet::class;

    /**
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        return [
            'organization_id' => Organization::factory(),
            'owner_user_id' => User::factory(),
            'name' => fake()->firstName(),
            'species' => fake()->randomElement(PetSpecies::values()),
            'breed' => fake()->optional()->word(),
            'date_of_birth' => fake()->optional()->dateTimeBetween('-15 years', 'now'),
            'sex' => fake()->randomElement(PetSex::values()),
            'photo_url' => null,
            'notes' => fake()->optional()->sentence(),
        ];
    }
}
