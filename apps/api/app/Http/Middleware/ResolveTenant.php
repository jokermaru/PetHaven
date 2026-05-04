<?php

declare(strict_types=1);

namespace App\Http\Middleware;

use App\Repositories\Contracts\OrganizationRepositoryInterface;
use App\Tenancy\TenantManager;
use Closure;
use Illuminate\Auth\AuthenticationException;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\HttpKernel\Exception\AccessDeniedHttpException;
use Symfony\Component\HttpKernel\Exception\BadRequestHttpException;

/**
 * Resolves the current organisation (tenant) for the request and
 * publishes it via {@see TenantManager} so global scopes / repositories
 * downstream can scope every query by `organization_id`.
 *
 * Resolution order:
 *
 *   1. `X-Organization-ID: <id>` header     — explicit per-request choice
 *   2. `users.current_organization_id`      — user's "active" org
 *
 * Membership is **always** verified against the `organization_users`
 * pivot — we never trust the client to claim membership. A user
 * supplying an org id they don't belong to gets `403`. A user with
 * no resolvable org context gets `403` (call switch-org first).
 *
 * Pair with `auth:sanctum`. Order in the route group must be
 * `auth:sanctum` → `tenant` so `$request->user()` is populated.
 *
 * Per CLAUDE.md > SECURITY: "Never trust frontend authorization."
 */
class ResolveTenant
{
    private const HEADER = 'X-Organization-ID';

    public function __construct(
        private readonly TenantManager $tenant,
        private readonly OrganizationRepositoryInterface $organizations,
    ) {
    }

    public function handle(Request $request, Closure $next): Response
    {
        $user = $request->user();

        if ($user === null) {
            throw new AuthenticationException();
        }

        $headerId = $this->parseHeader($request);
        $organizationId = $headerId ?? $user->current_organization_id;

        if ($organizationId === null) {
            throw new AccessDeniedHttpException(
                'No organization context for this request. '
                .'Send an X-Organization-ID header or set a current organization.'
            );
        }

        $organization = $this->organizations->findForUser($user, $organizationId);

        if ($organization === null) {
            // Indistinguishable response for "doesn't exist" vs "you're
            // not a member" — prevents tenant enumeration.
            throw new AccessDeniedHttpException(
                'You are not a member of the requested organization.'
            );
        }

        $this->tenant->set($organization);

        return $next($request);
    }

    /**
     * Parse and validate the `X-Organization-ID` header.
     *
     * @throws BadRequestHttpException when the header is set to a non-numeric value.
     */
    private function parseHeader(Request $request): ?int
    {
        $raw = $request->header(self::HEADER);

        if ($raw === null || $raw === '') {
            return null;
        }

        if (! ctype_digit((string) $raw)) {
            throw new BadRequestHttpException(
                sprintf('%s header must be a positive integer.', self::HEADER)
            );
        }

        return (int) $raw;
    }
}
