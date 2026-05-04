<?php

declare(strict_types=1);

namespace App\Services;

use App\Repositories\Contracts\RepositoryInterface;

/**
 * Base class for application services.
 *
 * Services own business logic (CLAUDE.md prohibits business logic in
 * controllers). They orchestrate one or more repositories, dispatch
 * domain events, and enforce invariants — but never talk to Eloquent
 * directly.
 *
 * Concrete services should type-hint specific repository contracts in
 * their constructors; container bindings are declared in
 * {@see \App\Providers\RepositoryServiceProvider}.
 */
abstract class BaseService
{
    public function __construct(protected readonly RepositoryInterface $repository)
    {
    }
}
