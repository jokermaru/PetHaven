<?php

declare(strict_types=1);

namespace App\Repositories\Eloquent;

use App\Models\Organization;
use App\Models\User;
use App\Repositories\BaseRepository;
use App\Repositories\Contracts\OrganizationRepositoryInterface;

class EloquentOrganizationRepository extends BaseRepository implements OrganizationRepositoryInterface
{
    protected function model(): string
    {
        return Organization::class;
    }

    public function findForUser(User $user, int $organizationId): ?Organization
    {
        /** @var Organization|null $org */
        $org = $user->organizations()
            ->whereKey($organizationId)
            ->first();

        return $org;
    }
}
