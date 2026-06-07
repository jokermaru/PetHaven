<?php

declare(strict_types=1);

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ConversationResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->resource->id,
            'organization_id' => $this->resource->organization_id,
            'created_by_user_id' => $this->resource->created_by_user_id,
            'participants' => UserResource::collection(
                $this->whenLoaded('participants')
            ),
            'latest_message' => $this->when(
                $this->resource->relationLoaded('messages') && $this->resource->messages->isNotEmpty(),
                fn () => MessageResource::make($this->resource->messages->first()),
            ),
            'has_unread' => (bool) $this->resource->getAttribute('has_unread_for_viewer'),
            'unread_count' => (int) ($this->resource->getAttribute('unread_count_for_viewer') ?? 0),
            'created_at' => $this->resource->created_at?->toIso8601String(),
            'updated_at' => $this->resource->updated_at?->toIso8601String(),
        ];
    }
}
