<?php

declare(strict_types=1);

namespace App\Repositories\Contracts;

use App\Models\User;

/**
 * User-specific repository contract.
 *
 * Inherits the generic CRUD surface from {@see RepositoryInterface}
 * and adds query methods that are specific to {@see User}.
 *
 * Services depend on this interface (not the concrete implementation),
 * which keeps them decoupled from Eloquent and trivially mockable in tests.
 */
interface UserRepositoryInterface extends RepositoryInterface
{
    public function findByEmail(string $email): ?User;
}
