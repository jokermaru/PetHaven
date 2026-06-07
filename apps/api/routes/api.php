<?php

declare(strict_types=1);

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\ChatController;
use App\Http\Controllers\Api\CommentController;
use App\Http\Controllers\Api\MembershipController;
use App\Http\Controllers\Api\OrganizationController;
use App\Http\Controllers\Api\PetController;
use App\Http\Controllers\Api\PetTypeController;
use App\Http\Controllers\Api\PostController;
use App\Http\Controllers\Api\UserController;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| API Routes
|--------------------------------------------------------------------------
|
| Routes registered here are loaded with the `api` middleware group and
| the `/api` URL prefix (configured in bootstrap/app.php > withRouting).
|
| Auth model: token-based via Laravel Sanctum. Public endpoints are
| rate-limited; protected endpoints require a valid Bearer token.
|
*/

Route::prefix('v1')->group(function (): void {
    /*
    |----------------------------------------------------------------------
    | Public — auth lifecycle (rate-limited to deter brute-force / spam)
    |----------------------------------------------------------------------
    */
    Route::middleware('throttle:auth')->group(function (): void {
        Route::post('auth/register', [AuthController::class, 'register'])
            ->name('auth.register');

        Route::post('auth/login', [AuthController::class, 'login'])
            ->name('auth.login');
    });

    Route::get('pet-types', [PetTypeController::class, 'index'])
        ->middleware('throttle:60,1')
        ->name('pet-types.index');

    /*
    |----------------------------------------------------------------------
    | Protected — require a valid Sanctum token (auth, no tenant context)
    |
    | These work for *any* authenticated user regardless of which
    | organisation they're currently in (e.g. logout, identity).
    |----------------------------------------------------------------------
    */
    Route::middleware('auth:sanctum')->group(function (): void {
        Route::post('auth/logout', [AuthController::class, 'logout'])
            ->name('auth.logout');

        Route::get('auth/me', [AuthController::class, 'me'])
            ->name('auth.me');

        Route::get('users/{user}', [UserController::class, 'show'])
            ->whereNumber('user')
            ->name('users.show');

        Route::patch('users/{user}', [UserController::class, 'update'])
            ->whereNumber('user')
            ->name('users.update');

        Route::post('auth/change-password', [AuthController::class, 'changePassword'])
            ->name('auth.change-password');

        Route::post('users/avatar', [UserController::class, 'uploadAvatar'])
            ->name('users.avatar.store');

        Route::delete('users/avatar', [UserController::class, 'deleteAvatar'])
            ->name('users.avatar.destroy');

        Route::get('organizations/current', [OrganizationController::class, 'current'])
            ->name('organizations.current');

        Route::post('organizations', [OrganizationController::class, 'store'])
            ->name('organizations.store');
    });

    /*
    |----------------------------------------------------------------------
    | Tenant-scoped — auth + a resolved current organisation
    |
    | Order matters: `auth:sanctum` first so `$request->user()` exists
    | by the time `tenant` runs. Anything in here can rely on the
    | TenantManager being populated, and tenant-aware models will
    | auto-scope their queries via the BelongsToTenant trait.
    |----------------------------------------------------------------------
    */
    Route::middleware(['auth:sanctum', 'tenant'])->group(function (): void {
        Route::get('auth/me/organization', [AuthController::class, 'currentOrganization'])
            ->name('auth.me.organization');

        // Membership management — gated by manage_users permission.
        Route::post('organization/members', [MembershipController::class, 'store'])
            ->middleware('permission:manage_users')
            ->name('organization.members.store');

        /*
        |------------------------------------------------------------------
        | Pets — first real tenant-owned aggregate
        |
        | Reads are open to any tenant member (CLAUDE.md does not define
        | a `view_pet` permission). Writes are gated per verb against the
        | RBAC permissions defined in CLAUDE.md > RBAC.
        |------------------------------------------------------------------
        */
        Route::prefix('pets')->name('pets.')->group(function (): void {
            Route::get('/', [PetController::class, 'index'])->name('index');

            Route::get('{pet}', [PetController::class, 'show'])
                ->whereNumber('pet')
                ->name('show');

            Route::post('/', [PetController::class, 'store'])
                ->middleware('permission:create_pet')
                ->name('store');

            Route::patch('{pet}', [PetController::class, 'update'])
                ->whereNumber('pet')
                ->middleware('permission:update_pet')
                ->name('update');

            Route::delete('{pet}', [PetController::class, 'destroy'])
                ->whereNumber('pet')
                ->middleware('permission:delete_pet')
                ->name('destroy');

            Route::post('{pet}/photo', [PetController::class, 'uploadPhoto'])
                ->whereNumber('pet')
                ->middleware('permission:update_pet')
                ->name('photo.store');

            Route::delete('{pet}/photo', [PetController::class, 'deletePhoto'])
                ->whereNumber('pet')
                ->middleware('permission:update_pet')
                ->name('photo.destroy');
        });

        /*
        |------------------------------------------------------------------
        | Posts + Comments — community feed
        |
        | Reads (index/show) are open to any tenant member. Writes are
        | gated by the CLAUDE.md > RBAC permissions. CLAUDE.md does not
        | define `update_post`, so posts and comments are intentionally
        | write-once + delete (edits are a future ticket).
        |
        | Comments are nested under their post; the controller/service
        | layer enforces "comment.post_id == :post" so URL tampering on
        | `/posts/{post}/comments/{comment}` returns 404.
        |------------------------------------------------------------------
        */
        Route::prefix('posts')->name('posts.')->group(function (): void {
            Route::get('/', [PostController::class, 'index'])->name('index');

            Route::get('{post}', [PostController::class, 'show'])
                ->whereNumber('post')
                ->name('show');

            Route::post('/', [PostController::class, 'store'])
                ->middleware('permission:create_post')
                ->name('store');

            Route::delete('{post}', [PostController::class, 'destroy'])
                ->whereNumber('post')
                ->middleware('permission:delete_post')
                ->name('destroy');

            Route::prefix('{post}/comments')
                ->whereNumber('post')
                ->name('comments.')
                ->group(function (): void {
                    Route::get('/', [CommentController::class, 'index'])
                        ->name('index');

                    Route::post('/', [CommentController::class, 'store'])
                        ->middleware('permission:create_post')
                        ->name('store');

                    Route::delete('{comment}', [CommentController::class, 'destroy'])
                        ->whereNumber('comment')
                        ->middleware('permission:delete_post')
                        ->name('destroy');
                });
        });

        /*
        |------------------------------------------------------------------
        | Chat — tenant-scoped conversations and real-time messages
        |
        | Any tenant member can create/list their own conversations and send
        | messages to conversations they participate in. Message delivery is
        | broadcast via the MessageSent event.
        |------------------------------------------------------------------
        */
        Route::prefix('conversations')->name('conversations.')->group(function (): void {
            Route::get('/', [ChatController::class, 'conversations'])
                ->name('index');

            Route::get('contacts', [ChatController::class, 'contacts'])
                ->name('contacts.index');

            Route::get('contacts/suggestions', [ChatController::class, 'contactSuggestions'])
                ->name('contacts.suggestions');

            Route::post('contacts', [ChatController::class, 'storeContact'])
                ->name('contacts.store');

            Route::post('/', [ChatController::class, 'storeConversation'])
                ->name('store');

            Route::get('{conversation}', [ChatController::class, 'show'])
                ->whereNumber('conversation')
                ->name('show');

            Route::post('{conversation}/read', [ChatController::class, 'markRead'])
                ->whereNumber('conversation')
                ->name('read');

            Route::get('{conversation}/messages', [ChatController::class, 'messages'])
                ->whereNumber('conversation')
                ->name('messages.index');

            Route::post('{conversation}/messages', [ChatController::class, 'storeMessage'])
                ->whereNumber('conversation')
                ->name('messages.store');

            Route::post('{conversation}/typing', [ChatController::class, 'storeTyping'])
                ->whereNumber('conversation')
                ->name('typing.store');

            Route::get('{conversation}/typing', [ChatController::class, 'typing'])
                ->whereNumber('conversation')
                ->name('typing.index');
        });
    });
});
