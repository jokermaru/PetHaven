<?php

declare(strict_types=1);

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\MembershipController;
use App\Http\Controllers\Api\PetController;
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
        });
    });
});
