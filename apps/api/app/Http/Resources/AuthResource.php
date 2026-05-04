<?php

declare(strict_types=1);

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * Response shape for register/login.
 *
 * Wraps the {@see UserResource} (which strips `password` etc.) and
 * exposes the freshly-issued plain-text token. The token is only
 * shown once — clients must store it client-side.
 *
 * Construct with: `new AuthResource(['user' => $user, 'token' => $token])`.
 */
class AuthResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'user' => UserResource::make($this->resource['user']),
            'token' => $this->resource['token'],
            'token_type' => 'Bearer',
        ];
    }
}
