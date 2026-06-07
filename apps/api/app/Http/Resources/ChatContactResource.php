<?php

declare(strict_types=1);

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @property array{
 *     conversation_id: int,
 *     user: \App\Models\User,
 *     added_at: \Illuminate\Support\Carbon|null,
 *     last_active_at: \Illuminate\Support\Carbon|null,
 * } $resource
 */
class ChatContactResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'conversation_id' => $this->resource['conversation_id'],
            'user' => UserResource::make($this->resource['user']),
            'added_at' => $this->resource['added_at']?->toIso8601String(),
            'last_active_at' => $this->resource['last_active_at']?->toIso8601String(),
        ];
    }
}
