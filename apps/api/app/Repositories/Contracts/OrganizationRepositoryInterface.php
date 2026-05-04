<?php

declare(strict_types=1);

namespace App\Repositories\Contracts;

use App\Models\Organization;
use App\Models\User;

interface OrganizationRepositoryInterface extends RepositoryInterface
{
    /**
     * Find an organization by id only if the given user is a member.
     * Used by the tenant-resolution middleware to never trust client
     * input — a user supplying `X-Organization-ID: <not-mine>` gets
     * `null` back and a 403 from the middleware.
     */
    public function findForUser(User $user, int $organizationId): ?Organization;
}
