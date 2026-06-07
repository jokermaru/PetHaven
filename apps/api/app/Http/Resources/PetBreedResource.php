<?php

declare(strict_types=1);

namespace App\Http\Resources;

use App\Models\PetBreed;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @property PetBreed $resource
 */
class PetBreedResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->resource->id,
            'pet_type_id' => $this->resource->pet_type_id,
            'name' => $this->resource->name,
        ];
    }
}
