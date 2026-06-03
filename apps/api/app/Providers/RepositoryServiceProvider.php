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
        \App\Repositories\Contracts\UserRepositoryInterface::class
            => \App\Repositories\Eloquent\EloquentUserRepository::class,
        \App\Repositories\Contracts\OrganizationRepositoryInterface::class
            => \App\Repositories\Eloquent\EloquentOrganizationRepository::class,
        \App\Repositories\Contracts\PetRepositoryInterface::class
            => \App\Repositories\Eloquent\EloquentPetRepository::class,
        \App\Repositories\Contracts\PostRepositoryInterface::class
            => \App\Repositories\Eloquent\EloquentPostRepository::class,
        \App\Repositories\Contracts\CommentRepositoryInterface::class
            => \App\Repositories\Eloquent\EloquentCommentRepository::class,
        \App\Repositories\Contracts\ConversationRepositoryInterface::class
            => \App\Repositories\Eloquent\EloquentConversationRepository::class,
        \App\Repositories\Contracts\MessageRepositoryInterface::class
            => \App\Repositories\Eloquent\EloquentMessageRepository::class,
    ];

    /**
     * Singletons (request-scoped state holders).
     *
     * @var array<class-string, class-string>
     */
    public array $singletons = [
        \App\Tenancy\TenantManager::class => \App\Tenancy\TenantManager::class,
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
