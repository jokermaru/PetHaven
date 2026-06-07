<?php

declare(strict_types=1);

namespace App\Services;

use App\Models\User;
use Illuminate\Auth\AuthenticationException;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

/**
 * Authentication & token issuance for the API.
 *
 * Per CLAUDE.md security rules:
 *  - All input is validated upstream (FormRequest).
 *  - Passwords are hashed by the User model's `password => 'hashed'` cast.
 *  - On login failure we throw `ValidationException` so the response is
 *    indistinguishable between "unknown email" and "wrong password" —
 *    this avoids account enumeration.
 *  - Tokens are issued via Sanctum and stored hashed at rest.
 *  - On password change we revoke all prior tokens (forced re-auth).
 *
 * AuthService delegates user creation/lookup to {@see UserService} so
 * the user-creation path (transactions, future events) stays in one
 * place.
 */
class AuthService extends BaseService
{
    /**
     * Default abilities (Sanctum scopes) for a freshly-issued token.
     * Tighten per-token once the abilities model is in place.
     *
     * @var list<string>
     */
    private const DEFAULT_ABILITIES = ['*'];

    public function __construct(
        private readonly UserService $users,
    ) {
    }

    /**
     * Register a new user and issue an initial API token.
     *
     * @param  array{name: string, username: string, email: string, password: string}  $attributes
     * @param  string  $deviceName  Human-readable label for the issued token.
     * @return array{user: User, token: string}
     */
    public function register(array $attributes, string $deviceName = 'api'): array
    {
        $user = $this->users->register($attributes);

        return [
            'user' => $user,
            'token' => $this->issueToken($user, $deviceName),
        ];
    }

    /**
     * Verify credentials and issue a token.
     *
     * @return array{user: User, token: string}
     *
     * @throws ValidationException on bad credentials.
     */
    public function login(string $email, string $password, string $deviceName = 'api'): array
    {
        $user = $this->users->getByEmail($email);

        if ($user === null || ! Hash::check($password, $user->password)) {
            // Generic message to avoid disclosing whether the email exists.
            throw ValidationException::withMessages([
                'email' => [__('auth.failed')],
            ]);
        }

        return [
            'user' => $user,
            'token' => $this->issueToken($user, $deviceName),
        ];
    }

    /**
     * Revoke the token used to authenticate the current request.
     *
     * @throws AuthenticationException when no token is on the request.
     */
    public function logout(User $user): void
    {
        $token = $user->currentAccessToken();

        if ($token === null) {
            throw new AuthenticationException();
        }

        $token->delete();
    }

    /**
     * Revoke every token belonging to the user (e.g. after password change).
     */
    public function logoutAllDevices(User $user): void
    {
        $user->tokens()->delete();
    }

    public function changePassword(User $user, string $currentPassword, string $newPassword): void
    {
        $this->users->changePassword($user, $currentPassword, $newPassword);
        $this->logoutAllDevices($user);
    }

    private function issueToken(User $user, string $deviceName): string
    {
        return $user->createToken($deviceName, self::DEFAULT_ABILITIES)->plainTextToken;
    }
}
