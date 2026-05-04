<?php

declare(strict_types=1);

namespace App\Services;

/**
 * Base class for application services.
 *
 * Services own business logic — CLAUDE.md prohibits business logic in
 * controllers. They orchestrate one or more repositories, dispatch
 * domain events, wrap multi-step operations in transactions, and
 * enforce invariants — but never talk to Eloquent directly.
 *
 * Concrete services declare their own constructor and type-hint the
 * specific repository contracts they need (one or many). Container
 * bindings live in {@see \App\Providers\RepositoryServiceProvider}.
 *
 * Example:
 *
 *     class PetService extends BaseService
 *     {
 *         public function __construct(
 *             private readonly PetRepositoryInterface $pets,
 *             private readonly OrganizationRepositoryInterface $orgs,
 *         ) {}
 *     }
 */
abstract class BaseService
{
    // Future: shared helpers (transactions, event dispatch, audit hooks).
}
