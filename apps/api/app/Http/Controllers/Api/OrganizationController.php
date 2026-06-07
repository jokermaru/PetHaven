<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\Organization\StoreOrganizationRequest;
use App\Http\Resources\OrganizationResource;
use App\Services\OrganizationService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class OrganizationController extends Controller
{
    public function __construct(
        private readonly OrganizationService $organizations,
    ) {}

    public function current(Request $request): JsonResponse
    {
        $user = $request->user();
        $organizationId = $user->current_organization_id;

        if ($organizationId === null) {
            return response()->json(['data' => null]);
        }

        $organization = $user->organizations()
            ->whereKey($organizationId)
            ->first();

        if ($organization === null) {
            return response()->json(['data' => null]);
        }

        return OrganizationResource::make($organization)->response();
    }

    public function store(StoreOrganizationRequest $request): JsonResponse
    {
        $organization = $this->organizations->createForOwner(
            $request->user(),
            $request->string('name')->toString(),
        );

        return OrganizationResource::make($organization)
            ->response()
            ->setStatusCode(Response::HTTP_CREATED);
    }
}
