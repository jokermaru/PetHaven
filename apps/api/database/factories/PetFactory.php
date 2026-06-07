<?php

declare(strict_types=1);

namespace Database\Factories;

use App\Enums\PetSex;
use App\Models\Organization;
use App\Models\Pet;
use App\Models\PetBreed;
use App\Models\PetType;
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
        $petType = PetType::query()->where('name', 'Dog')->first();
        $petBreed = $petType === null
            ? null
            : PetBreed::query()
                ->where('pet_type_id', $petType->id)
                ->where('name', 'Golden Retriever')
                ->first();

        return [
            'organization_id' => Organization::factory(),
            'owner_user_id' => User::factory(),
            'name' => fake()->firstName(),
            'pet_type_id' => $petType?->id,
            'pet_breed_id' => $petBreed?->id,
            'species' => strtolower($petType?->name ?? 'dog'),
            'breed' => $petBreed?->name,
            'date_of_birth' => fake()->optional()->dateTimeBetween('-15 years', 'now'),
            'sex' => fake()->randomElement(PetSex::values()),
            'photo_url' => null,
            'notes' => fake()->optional()->sentence(),
        ];
    }
}
