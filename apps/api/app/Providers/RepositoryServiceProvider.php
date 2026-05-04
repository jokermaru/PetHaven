<?php

declare(strict_types=1);

namespace App\Providers;

use Illuminate\Support\ServiceProvider;

/**
 * Binds repository contracts to their concrete implementations.
 *
 * As repositories are added (e.g. PetRepositoryInterface →
 * EloquentPetRepository), register the binding here so services can
 * depend on the interface rather than the concrete class.
 *
 * Example:
 *
 *     protected array $bindings = [
 *         \App\Repositories\Contracts\PetRepositoryInterface::class
 *             => \App\Repositories\Eloquent\EloquentPetRepository::class,
 *     ];
 */
class RepositoryServiceProvider extends ServiceProvider
{
    /**
     * Interface → concrete implementation map.
     *
     * @var array<class-string, class-string>
     */
    public array $bindings = [
        // Add concrete repository bindings here as they are introduced.
    ];

    public function register(): void
    {
        // Bindings are resolved automatically from the $bindings property.
    }

    public function boot(): void
    {
        //
    }
}
