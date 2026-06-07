<?php

declare(strict_types=1);

namespace App\Services;

use App\Models\User;
use App\Models\UserProfile;
use App\Repositories\Contracts\UserRepositoryInterface;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

/**
 * Business logic for the User aggregate.
 *
 * Controllers delegate here; this layer talks to the repository
 * (never to Eloquent directly), wraps multi-step operations in
 * transactions, and is the right place to dispatch domain events
 * (`UserRegistered`, …) once the event bus is wired up.
 */
class UserService extends BaseService
{
    public function __construct(
        private readonly UserRepositoryInterface $users,
        private readonly AvatarUploadService $avatars,
        private readonly OrganizationService $organizations,
    ) {}

    public function getById(int $id): User
    {
        /** @var User $user */
        $user = $this->users->findOrFail($id);

        return $user->load('profiles');
    }

    public function getByEmail(string $email): ?User
    {
        return $this->users->findByEmail($email);
    }

    /**
     * @param  array{name: string, username: string, email: string, password: string, personas?: list<string>}  $attributes
     */
    public function register(array $attributes): User
    {
        return DB::transaction(function () use ($attributes): User {
            $personas = $attributes['personas'] ?? [];
            unset($attributes['personas']);

            /** @var User $user */
            $user = $this->users->create($attributes);
            $this->syncPersonas($user, $personas);
            $this->organizations->createForOwner($user, "{$user->name}'s Organization");

            // Future: dispatch UserRegistered event so downstream
            // services (billing, community, …) can react asynchronously.

            return $user->load('profiles');
        });
    }

    /**
     * @param  array<string, mixed>  $attributes
     */
    public function updateProfile(int $id, array $attributes): User
    {
        return DB::transaction(function () use ($id, $attributes): User {
            $personas = $attributes['personas'] ?? null;
            unset($attributes['personas']);

            /** @var User $user */
            $user = $this->users->update($id, $attributes);

            if ($personas !== null) {
                $this->syncPersonas($user, $personas);
            }

            return $user->load('profiles');
        });
    }

    public function uploadAvatar(User $user, UploadedFile $file): User
    {
        $avatarUrl = $this->avatars->upload($user, $file);

        /** @var User $updated */
        $updated = $this->users->update($user->id, ['avatar_url' => $avatarUrl]);

        return $updated->load('profiles');
    }

    public function deleteAvatar(User $user): User
    {
        $this->avatars->delete($user);

        /** @var User $updated */
        $updated = $this->users->update($user->id, ['avatar_url' => null]);

        return $updated->load('profiles');
    }

    public function changePassword(User $user, string $currentPassword, string $newPassword): void
    {
        if (! Hash::check($currentPassword, $user->password)) {
            throw ValidationException::withMessages([
                'current_password' => [__('The provided password is incorrect.')],
            ]);
        }

        $user->password = $newPassword;
        $user->save();
    }

    /**
     * @param  list<string>  $personas
     */
    private function syncPersonas(User $user, array $personas): void
    {
        $normalized = collect($personas)
            ->map(fn (string $persona): string => strtolower($persona))
            ->unique()
            ->values()
            ->all();

        $user->profiles()
            ->whereNotIn('profile_type', $normalized)
            ->delete();

        foreach ($normalized as $persona) {
            $user->profiles()->firstOrCreate(['profile_type' => $persona]);
        }
    }

}
