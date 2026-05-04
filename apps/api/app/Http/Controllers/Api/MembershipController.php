<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\Membership\AssignRoleRequest;
use App\Http\Resources\MembershipResource;
use App\Models\User;
use App\Services\MembershipService;
use App\Tenancy\TenantManager;
use Illuminate\Http\JsonResponse;
use Symfony\Component\HttpFoundation\Response;

/**
 * Manage members of the *currently-resolved* organisation. The org is
 * never read from the URL or request body — it always comes from the
 * `tenant` middleware (CLAUDE.md: "Never trust frontend authorization").
 *
 * Routes here are guarded by `permission:manage_users`.
 */
class MembershipController extends Controller
{
    public function __construct(
        private readonly MembershipService $memberships,
        private readonly TenantManager $tenant,
    ) {
    }

    public function store(AssignRoleRequest $request): JsonResponse
    {
        $user = User::query()->findOrFail($request->integer('user_id'));

        $this->memberships->attach(
            organization: $this->tenant->require(),
            user: $user,
            roleSlug: $request->string('role')->toString(),
        );

        return MembershipResource::make($user)
            ->additional(['role' => $request->string('role')->toString()])
            ->response()
            ->setStatusCode(Response::HTTP_CREATED);
    }
}
