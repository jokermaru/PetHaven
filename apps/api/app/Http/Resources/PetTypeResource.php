<?php

declare(strict_types=1);

namespace App\Http\Resources;

use App\Models\PetType;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @property PetType $resource
 */
class PetTypeResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->resource->id,
            'name' => $this->resource->name,
            'breeds' => PetBreedResource::collection($this->whenLoaded('breeds')),
        ];
    }
}
