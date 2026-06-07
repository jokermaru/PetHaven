<?php

declare(strict_types=1);

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use RuntimeException;

class PetBreedsSeeder extends Seeder
{
    /** @var array<string, list<string>> */
    private const BREEDS_BY_TYPE = [
        'Dog' => [
            'Golden Retriever',
            'Labrador Retriever',
            'German Shepherd',
            'French Bulldog',
            'Bulldog',
            'Poodle',
            'Beagle',
            'Rottweiler',
            'Dachshund',
            'Siberian Husky',
            'Shih Tzu',
            'Pomeranian',
            'Chihuahua',
            'Yorkshire Terrier',
            'Maltese',
            'Corgi',
            'Border Collie',
            'Boxer',
            'Doberman Pinscher',
            'Great Dane',
            'Jack Russell Terrier',
            'Pug',
            'Samoyed',
            'Akita',
            'American Bully',
            'Pit Bull Terrier',
            'Cocker Spaniel',
            'Bichon Frise',
            'Australian Shepherd',
            'Mixed Breed',
            'Other',
        ],
        'Cat' => [
            'Persian',
            'Siamese',
            'Maine Coon',
            'Ragdoll',
            'British Shorthair',
            'Scottish Fold',
            'Bengal',
            'Sphynx',
            'Russian Blue',
            'American Shorthair',
            'Norwegian Forest Cat',
            'Birman',
            'Abyssinian',
            'Oriental Shorthair',
            'Devon Rex',
            'Exotic Shorthair',
            'Turkish Angora',
            'Himalayan',
            'Munchkin',
            'Mixed Breed',
            'Other',
        ],
        'Bird' => [
            'Budgerigar (Budgie)',
            'Cockatiel',
            'Lovebird',
            'African Grey Parrot',
            'Macaw',
            'Cockatoo',
            'Conure',
            'Canary',
            'Finch',
            'Parakeet',
            'Eclectus Parrot',
            'Amazon Parrot',
            'Quaker Parrot',
            'Lorikeet',
            'Dove',
            'Pigeon',
            'Indian Ringneck',
            'Senegal Parrot',
            'Caique',
            'Other',
        ],
        'Rabbit' => [
            'Holland Lop',
            'Mini Lop',
            'Netherland Dwarf',
            'Lionhead',
            'Flemish Giant',
            'English Angora',
            'French Lop',
            'Mini Rex',
            'Rex',
            'Dutch Rabbit',
            'Harlequin Rabbit',
            'Californian Rabbit',
            'New Zealand Rabbit',
            'Polish Rabbit',
            'English Spot',
            'Mixed Breed',
            'Other',
        ],
        'Fish' => [
            'Goldfish',
            'Betta Fish',
            'Koi',
            'Guppy',
            'Molly',
            'Platy',
            'Swordtail',
            'Angelfish',
            'Discus',
            'Oscar',
            'Tetra',
            'Neon Tetra',
            'Corydoras',
            'Arowana',
            'Flowerhorn',
            'Zebrafish',
            'Pleco',
            'Clownfish',
            'Gourami',
            'Other',
        ],
        'Hamster' => [
            'Syrian Hamster',
            'Roborovski Hamster',
            "Campbell's Dwarf Hamster",
            'Winter White Dwarf Hamster',
            'Chinese Hamster',
            'Black Bear Hamster',
            'Teddy Bear Hamster',
            'Other',
        ],
        'Turtle' => [
            'Red-Eared Slider',
            'Painted Turtle',
            'Box Turtle',
            'Musk Turtle',
            'Map Turtle',
            'Snapping Turtle',
            'African Sideneck Turtle',
            'Russian Tortoise',
            'Sulcata Tortoise',
            'Leopard Tortoise',
            'Greek Tortoise',
            'Indian Star Tortoise',
            "Hermann's Tortoise",
            'Other',
        ],
    ];

    public function run(): void
    {
        DB::transaction(function (): void {
            $petTypeIds = DB::table('pet_types')
                ->whereIn('name', array_keys(self::BREEDS_BY_TYPE))
                ->pluck('id', 'name');

            foreach (self::BREEDS_BY_TYPE as $typeName => $breeds) {
                $petTypeId = $petTypeIds[$typeName] ?? null;

                if ($petTypeId === null) {
                    throw new RuntimeException("Pet type [{$typeName}] must be seeded before pet breeds.");
                }

                $now = now();
                $rows = array_map(
                    fn (string $breed): array => [
                        'pet_type_id' => $petTypeId,
                        'name' => $breed,
                        'created_at' => $now,
                        'updated_at' => $now,
                    ],
                    $breeds,
                );

                DB::table('pet_breeds')->upsert(
                    $rows,
                    ['pet_type_id', 'name'],
                    ['updated_at'],
                );
            }
        });
    }
}
