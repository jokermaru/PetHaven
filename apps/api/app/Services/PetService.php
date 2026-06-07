<?php

declare(strict_types=1);

namespace App\Services;

use App\Models\Pet;
use App\Models\PetBreed;
use App\Models\PetType;
use App\Models\User;
use App\Repositories\Contracts\PetRepositoryInterface;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\DB;

class PetService extends BaseService
{
    public function __construct(
        private readonly PetRepositoryInterface $pets,
        private readonly PetPhotoUploadService $photos,
    ) {}

    public function paginate(int $perPage = 15): LengthAwarePaginator
    {
        return $this->pets->paginate($perPage);
    }

    public function getById(int $id): Pet
    {
        /** @var Pet $pet */
        $pet = $this->pets->findOrFail($id);

        return $pet;
    }

    /**
     * @param  array<string, mixed>  $attributes
     */
    public function create(array $attributes, User $actingUser): Pet
    {
        return DB::transaction(function () use ($attributes, $actingUser): Pet {
            $attributes['owner_user_id'] ??= $actingUser->id;
            $attributes = $this->withReferenceNames($attributes);

            /** @var Pet $pet */
            $pet = $this->pets->create($attributes);

            return $pet;
        });
    }

    /**
     * @param  array<string, mixed>  $attributes
     */
    public function update(int $id, array $attributes): Pet
    {
        $attributes = $this->withReferenceNames($attributes);

        /** @var Pet $pet */
        $pet = $this->pets->update($id, $attributes);

        return $pet;
    }

    public function delete(int $id): bool
    {
        return $this->pets->delete($id);
    }

    public function uploadPhoto(int $id, UploadedFile $file): Pet
    {
        $pet = $this->getById($id);
        $photoUrl = $this->photos->upload($pet, $file);

        /** @var Pet $updated */
        $updated = $this->pets->update($id, ['photo_url' => $photoUrl]);

        return $updated;
    }

    public function deletePhoto(int $id): Pet
    {
        $pet = $this->getById($id);
        $this->photos->delete($pet);

        /** @var Pet $updated */
        $updated = $this->pets->update($id, ['photo_url' => null]);

        return $updated;
    }

    /**
     * @param  array<string, mixed>  $attributes
     * @return array<string, mixed>
     */
    private function withReferenceNames(array $attributes): array
    {
        if (array_key_exists('pet_type_id', $attributes)) {
            /** @var PetType $petType */
            $petType = PetType::query()->findOrFail($attributes['pet_type_id']);
            $attributes['species'] = strtolower($petType->name);
        }

        if (array_key_exists('pet_breed_id', $attributes)) {
            if ($attributes['pet_breed_id'] === null) {
                $attributes['breed'] = null;

                return $attributes;
            }

            /** @var PetBreed $petBreed */
            $petBreed = PetBreed::query()->findOrFail($attributes['pet_breed_id']);
            $attributes['breed'] = $petBreed->name;
        }

        return $attributes;
    }
}
