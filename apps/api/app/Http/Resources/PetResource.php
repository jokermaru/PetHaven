<?php

declare(strict_types=1);

namespace App\Http\Resources;

use App\Models\Pet;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @property Pet $resource
 */
class PetResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->resource->id,
            'organization_id' => $this->resource->organization_id,
            'owner_user_id' => $this->resource->owner_user_id,
            'name' => $this->resource->name,
            'pet_type_id' => $this->resource->pet_type_id,
            'pet_breed_id' => $this->resource->pet_breed_id,
            'pet_type' => PetTypeResource::make($this->whenLoaded('petType')),
            'pet_breed' => PetBreedResource::make($this->whenLoaded('petBreed')),
            'species' => $this->resource->species?->value,
            'breed' => $this->resource->breed,
            'date_of_birth' => $this->resource->date_of_birth?->toDateString(),
            'sex' => $this->resource->sex?->value,
            'photo_url' => $this->resource->photo_url,
            'notes' => $this->resource->notes,
            'created_at' => $this->resource->created_at?->toIso8601String(),
            'updated_at' => $this->resource->updated_at?->toIso8601String(),
        ];
    }
}
