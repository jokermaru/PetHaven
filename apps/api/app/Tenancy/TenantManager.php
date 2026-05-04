<?php

declare(strict_types=1);

namespace App\Tenancy;

use App\Models\Organization;
use RuntimeException;

/**
 * Per-request holder for the resolved current tenant.
 *
 * Bound as a singleton in the container; the {@see ResolveTenant}
 * middleware writes to it; everything downstream (repositories,
 * services, the {@see BelongsToTenant} global scope) reads from it.
 *
 * The container resolves a fresh instance per request because
 * Laravel's container is rebuilt per HTTP request lifecycle, so
 * holding state on this object is safe.
 */
class TenantManager
{
    private ?Organization $current = null;

    public function set(Organization $organization): void
    {
        $this->current = $organization;
    }

    public function clear(): void
    {
        $this->current = null;
    }

    public function check(): bool
    {
        return $this->current !== null;
    }

    public function get(): ?Organization
    {
        return $this->current;
    }

    public function id(): ?int
    {
        return $this->current?->id;
    }

    /**
     * Return the current tenant or fail loudly.
     *
     * Use this from code paths that *must* run inside a tenant context
     * (e.g. inside a tenant-scoped controller). The exception surfaces
     * a programmer error rather than a silent data leak.
     */
    public function require(): Organization
    {
        if ($this->current === null) {
            throw new RuntimeException(
                'No tenant resolved on this request. Did you forget the `tenant` middleware?'
            );
        }

        return $this->current;
    }
}
