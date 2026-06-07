<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\Pet\StorePetRequest;
use App\Http\Requests\Pet\UpdatePetRequest;
use App\Http\Requests\Pet\UploadPetPhotoRequest;
use App\Http\Resources\PetResource;
use App\Services\PetService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Symfony\Component\HttpFoundation\Response;

class PetController extends Controller
{
    public function __construct(
        private readonly PetService $pets,
    ) {}

    public function index(Request $request): AnonymousResourceCollection
    {
        $perPage = max(1, min(100, (int) $request->integer('per_page', 15)));

        return PetResource::collection($this->pets->paginate($perPage));
    }

    public function store(StorePetRequest $request): JsonResponse
    {
        /** @var \App\Models\User $user */
        $user = $request->user();

        $pet = $this->pets->create($request->validated(), $user);

        return PetResource::make($pet)
            ->response()
            ->setStatusCode(Response::HTTP_CREATED);
    }

    public function show(int $pet): PetResource
    {
        return new PetResource($this->pets->getById($pet));
    }

    public function update(UpdatePetRequest $request, int $pet): PetResource
    {
        return new PetResource(
            $this->pets->update($pet, $request->validated()),
        );
    }

    public function destroy(int $pet): JsonResponse
    {
        $this->pets->delete($pet);

        return response()->json(null, Response::HTTP_NO_CONTENT);
    }

    public function uploadPhoto(UploadPetPhotoRequest $request, int $pet): PetResource
    {
        return new PetResource(
            $this->pets->uploadPhoto($pet, $request->file('photo')),
        );
    }

    public function deletePhoto(int $pet): PetResource
    {
        return new PetResource($this->pets->deletePhoto($pet));
    }
}
