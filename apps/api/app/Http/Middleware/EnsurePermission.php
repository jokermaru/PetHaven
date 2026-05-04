<?php

declare(strict_types=1);

namespace App\Http\Middleware;

use App\Tenancy\TenantManager;
use Closure;
use Illuminate\Auth\AuthenticationException;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\HttpKernel\Exception\AccessDeniedHttpException;

/**
 * Permission gate middleware.
 *
 * Usage:
 *
 *     Route::middleware(['auth:sanctum', 'tenant', 'permission:delete_pet'])
 *         ->delete('pets/{pet}', [PetController::class, 'destroy']);
 *
 * Each invocation checks ONE permission. Stack the middleware to
 * require multiple permissions (AND semantics):
 *
 *     ->middleware(['auth:sanctum', 'tenant', 'permission:create_pet', 'permission:update_pet'])
 *
 * Per CLAUDE.md > RBAC:
 *  - "Use permissions, not hardcoded roles"     — we never check role slugs
 *  - "Enforce via middleware/policies"          — this is the middleware path
 *  - "Never trust frontend authorization"       — always reads from DB
 */
class EnsurePermission
{
    public function __construct(
        private readonly TenantManager $tenant,
    ) {
    }

    public function handle(Request $request, Closure $next, string $permission): Response
    {
        $user = $request->user();

        if ($user === null) {
            throw new AuthenticationException();
        }

        if (! $this->tenant->check()) {
            // Permission checks always run inside a tenant context;
            // misconfigured route (forgot the `tenant` middleware).
            throw new AccessDeniedHttpException(
                'Permission checks require a resolved tenant. Add the `tenant` middleware.'
            );
        }

        if (! $user->hasPermission($permission)) {
            throw new AccessDeniedHttpException(
                sprintf('Missing permission: %s.', $permission)
            );
        }

        return $next($request);
    }
}
