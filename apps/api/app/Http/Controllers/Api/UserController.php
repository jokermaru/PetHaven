<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\UpdateUserRequest;
use App\Http\Requests\UploadAvatarRequest;
use App\Http\Resources\UserResource;
use App\Services\UserService;
use Illuminate\Http\Request;

/**
 * Reference example of a thin controller (Controller → Service → Repository).
 *
 * The controller's job is strictly:
 *   1. Translate HTTP input  → service call
 *   2. Translate service output → HTTP response (via a Resource)
 *
 * No business logic, no Eloquent, no validation logic, no authorization
 * decisions inline (those live in FormRequests + Policies). Per
 * CLAUDE.md, controllers must stay this small.
 */
class UserController extends Controller
{
    public function __construct(
        private readonly UserService $users,
    ) {
    }

    public function show(int $user): UserResource
    {
        return new UserResource($this->users->getById($user));
    }

    public function update(UpdateUserRequest $request, int $user): UserResource
    {
        return new UserResource(
            $this->users->updateProfile($user, $request->validated()),
        );
    }

    public function uploadAvatar(UploadAvatarRequest $request): UserResource
    {
        return new UserResource(
            $this->users->uploadAvatar(
                $request->user(),
                $request->file('avatar'),
            ),
        );
    }

    public function deleteAvatar(Request $request): UserResource
    {
        return new UserResource(
            $this->users->deleteAvatar($request->user()),
        );
    }
}
