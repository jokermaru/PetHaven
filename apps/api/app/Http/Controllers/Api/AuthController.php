<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\Auth\LoginRequest;
use App\Http\Requests\Auth\RegisterRequest;
use App\Http\Resources\AuthResource;
use App\Http\Resources\OrganizationResource;
use App\Http\Resources\UserResource;
use App\Services\AuthService;
use App\Tenancy\TenantManager;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/**
 * Auth endpoints — controller stays thin per CLAUDE.md.
 *
 * Each action: parse HTTP, hand off to {@see AuthService}, shape the
 * response. No business logic, no Eloquent, no validation logic here.
 */
class AuthController extends Controller
{
    public function __construct(
        private readonly AuthService $auth,
    ) {
    }

    public function register(RegisterRequest $request): JsonResponse
    {
        $result = $this->auth->register(
            attributes: $request->only(['name', 'email', 'password']),
            deviceName: $request->string('device_name', 'api')->toString(),
        );

        return AuthResource::make($result)
            ->response()
            ->setStatusCode(Response::HTTP_CREATED);
    }

    public function login(LoginRequest $request): AuthResource
    {
        $result = $this->auth->login(
            email: $request->string('email')->toString(),
            password: $request->string('password')->toString(),
            deviceName: $request->string('device_name', 'api')->toString(),
        );

        return AuthResource::make($result);
    }

    public function logout(Request $request): Response
    {
        /** @var \App\Models\User $user */
        $user = $request->user();
        $this->auth->logout($user);

        return response()->noContent();
    }

    public function me(Request $request): UserResource
    {
        /** @var \App\Models\User $user */
        $user = $request->user();

        return UserResource::make($user);
    }

    /**
     * Returns the organisation resolved by the `tenant` middleware
     * for this request. Useful for clients to confirm "which tenant
     * am I currently acting on?" — especially when an explicit
     * `X-Organization-ID` header was sent.
     */
    public function currentOrganization(TenantManager $tenant): OrganizationResource
    {
        return OrganizationResource::make($tenant->require());
    }
}
