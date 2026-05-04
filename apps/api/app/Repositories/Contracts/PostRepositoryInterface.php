<?php

declare(strict_types=1);

namespace App\Repositories\Contracts;

/**
 * Post-specific repository contract.
 *
 * Tenant scoping is enforced at the model layer via
 * {@see \App\Tenancy\BelongsToTenant}, so this interface only adds
 * Post-specific finders as concrete needs arise.
 */
interface PostRepositoryInterface extends RepositoryInterface
{
}
