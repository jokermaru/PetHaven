<?php

declare(strict_types=1);

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @property \App\Models\User $resource
 */
class UserResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->resource->id,
            'name' => $this->resource->name,
            'username' => $this->resource->username,
            'avatar_url' => $this->resource->avatar_url,
            'date_of_birth' => $this->resource->date_of_birth?->toDateString(),
            'personas' => $this->when(
                $this->resource->relationLoaded('profiles'),
                fn () => $this->resource->profiles
                    ->pluck('profile_type')
                    ->sort()
                    ->values()
                    ->all(),
                [],
            ),
            'email' => $this->resource->email,
            'email_verified_at' => $this->resource->email_verified_at?->toIso8601String(),
            'created_at' => $this->resource->created_at?->toIso8601String(),
            'updated_at' => $this->resource->updated_at?->toIso8601String(),
        ];
    }
}
