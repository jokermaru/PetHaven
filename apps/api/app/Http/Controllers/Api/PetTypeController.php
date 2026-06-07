<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\PetTypeResource;
use App\Models\PetType;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

class PetTypeController extends Controller
{
    public function index(): AnonymousResourceCollection
    {
        return PetTypeResource::collection(
            PetType::query()
                ->with(['breeds' => fn ($query) => $query->orderBy('name')])
                ->orderBy('id')
                ->get(),
        );
    }
}
