<?php

declare(strict_types=1);

namespace App\Tenancy;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use RuntimeException;

/**
 * Apply to any Eloquent model whose rows belong to a single
 * organisation (Pet, Post, Conversation, …).
 *
 * Behaviour:
 *
 *  1. **Auto-scope reads.** A global scope named `tenant` filters every
 *     query by the current tenant. If no tenant is resolved on the
 *     request, the scope is a no-op (artisan jobs, tests without
 *     tenant context, etc.). Bypass with `Model::withoutGlobalScope('tenant')`.
 *
 *  2. **Auto-fill on insert.** Newly-created rows have their
 *     `organization_id` populated from the current tenant if the caller
 *     didn't set it explicitly. This eliminates a large class of "I
 *     forgot to scope this" bugs.
 *
 *  3. **`organization()` relation.** Inverse `BelongsTo` exposed for
 *     convenience.
 *
 * Combined with the {@see \App\Http\Middleware\ResolveTenant} middleware,
 * tenant isolation becomes a property of the *schema* + *trait*, not
 * something every controller / service has to remember.
 */
trait BelongsToTenant
{
    public static function bootBelongsToTenant(): void
    {
        static::addGlobalScope('tenant', function (Builder $query): void {
            /** @var TenantManager $tenant */
            $tenant = app(TenantManager::class);
            $tenantId = $tenant->id();

            if ($tenantId === null) {
                return;
            }

            $query->where(
                $query->getModel()->qualifyColumn('organization_id'),
                $tenantId,
            );
        });

        static::creating(function (Model $model): void {
            /** @var TenantManager $tenant */
            $tenant = app(TenantManager::class);

            if ($model->getAttribute('organization_id') !== null) {
                return;
            }

            $tenantId = $tenant->id();

            if ($tenantId === null) {
                throw new RuntimeException(sprintf(
                    'Cannot create %s without an organization_id and no tenant is resolved on this request.',
                    static::class,
                ));
            }

            $model->setAttribute('organization_id', $tenantId);
        });
    }

    /**
     * @return BelongsTo<\App\Models\Organization, static>
     */
    public function organization(): BelongsTo
    {
        return $this->belongsTo(\App\Models\Organization::class);
    }
}
