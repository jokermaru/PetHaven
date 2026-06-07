<?php

declare(strict_types=1);

namespace Tests\Feature\Auth;

use App\Models\Organization;
use App\Models\Role;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Illuminate\Testing\Fluent\AssertableJson;
use Laravel\Sanctum\PersonalAccessToken;
use Symfony\Component\HttpFoundation\Response;
use Tests\TestCase;

class AuthTest extends TestCase
{
    use RefreshDatabase;

    public function test_a_user_can_register_and_receive_a_token(): void
    {
        $response = $this->postJson('/api/v1/auth/register', [
            'name' => 'Joseph Doe',
            'username' => 'joseph_doe',
            'email' => 'joseph@example.com',
            'password' => 'super-secret-pw',
            'password_confirmation' => 'super-secret-pw',
            'personas' => ['owner', 'vet'],
            'device_name' => 'flutter-app',
        ]);

        $response
            ->assertStatus(Response::HTTP_CREATED)
            ->assertJson(fn (AssertableJson $json) => $json
                ->has('data', fn (AssertableJson $data) => $data
                    ->has('token')
                    ->where('token_type', 'Bearer')
                    ->has('user', fn (AssertableJson $user) => $user
                        ->where('email', 'joseph@example.com')
                        ->where('name', 'Joseph Doe')
                        ->where('username', 'joseph_doe')
                        ->where('personas', ['owner', 'vet'])
                        ->etc()
                    )
                )
            );

        $this->assertDatabaseHas('users', [
            'email' => 'joseph@example.com',
            'username' => 'joseph_doe',
        ]);
        $user = User::firstWhere('email', 'joseph@example.com');
        $this->assertSame(1, $user->tokens()->count());
        $this->assertNotNull($user->current_organization_id);
        $this->assertDatabaseHas('organizations', [
            'id' => $user->current_organization_id,
            'name' => "Joseph Doe's Organization",
        ]);
        $this->assertDatabaseHas('organization_users', [
            'organization_id' => $user->current_organization_id,
            'user_id' => $user->id,
            'role_id' => Role::query()->where('slug', 'owner')->firstOrFail()->id,
        ]);
    }

    public function test_registered_user_can_access_tenant_routes(): void
    {
        $token = $this->postJson('/api/v1/auth/register', [
            'name' => 'Tenant Ready',
            'username' => 'tenant_ready',
            'email' => 'tenant-ready@example.com',
            'password' => 'super-secret-pw',
            'password_confirmation' => 'super-secret-pw',
            'personas' => ['owner'],
            'device_name' => 'flutter-app',
        ])->json('data.token');

        $user = User::firstWhere('email', 'tenant-ready@example.com');
        $organization = Organization::query()->findOrFail($user->current_organization_id);

        $this->withHeader('Authorization', "Bearer {$token}")
            ->getJson('/api/v1/auth/me/organization')
            ->assertOk()
            ->assertJsonPath('data.id', $organization->id)
            ->assertJsonPath('data.name', "Tenant Ready's Organization");
    }

    public function test_register_validates_email_uniqueness_and_password_strength(): void
    {
        User::factory()->create(['email' => 'taken@example.com']);

        $this->postJson('/api/v1/auth/register', [
            'name' => 'X',
            'username' => 'taken_user',
            'email' => 'taken@example.com',
            'password' => 'short',
            'password_confirmation' => 'short',
            'personas' => ['owner'],
        ])
            ->assertStatus(Response::HTTP_UNPROCESSABLE_ENTITY)
            ->assertJsonValidationErrors(['email', 'password']);
    }

    public function test_a_user_can_log_in_with_valid_credentials(): void
    {
        $user = User::factory()->create([
            'email' => 'joseph@example.com',
            'password' => 'super-secret-pw',
        ]);

        $this->postJson('/api/v1/auth/login', [
            'email' => 'joseph@example.com',
            'password' => 'super-secret-pw',
        ])
            ->assertOk()
            ->assertJsonPath('data.user.id', $user->id)
            ->assertJsonStructure(['data' => ['token', 'token_type', 'user']]);
    }

    public function test_login_returns_validation_error_for_wrong_password(): void
    {
        User::factory()->create([
            'email' => 'joseph@example.com',
            'password' => 'super-secret-pw',
        ]);

        $this->postJson('/api/v1/auth/login', [
            'email' => 'joseph@example.com',
            'password' => 'wrong-password',
        ])
            ->assertStatus(Response::HTTP_UNPROCESSABLE_ENTITY)
            ->assertJsonValidationErrors(['email']);
    }

    public function test_login_does_not_reveal_whether_email_is_registered(): void
    {
        $unknownResponse = $this->postJson('/api/v1/auth/login', [
            'email' => 'ghost@example.com',
            'password' => 'whatever-pw',
        ]);

        User::factory()->create([
            'email' => 'real@example.com',
            'password' => 'super-secret-pw',
        ]);

        $wrongPwResponse = $this->postJson('/api/v1/auth/login', [
            'email' => 'real@example.com',
            'password' => 'wrong-password',
        ]);

        // Same status + same error key — clients can't enumerate accounts.
        $unknownResponse->assertStatus(Response::HTTP_UNPROCESSABLE_ENTITY);
        $wrongPwResponse->assertStatus(Response::HTTP_UNPROCESSABLE_ENTITY);
        $this->assertSame(
            $unknownResponse->json('errors'),
            $wrongPwResponse->json('errors'),
        );
    }

    public function test_protected_routes_reject_unauthenticated_requests(): void
    {
        $this->getJson('/api/v1/auth/me')
            ->assertStatus(Response::HTTP_UNAUTHORIZED);
    }

    public function test_protected_routes_accept_a_valid_bearer_token(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('test-device')->plainTextToken;

        $this->withHeader('Authorization', "Bearer {$token}")
            ->getJson('/api/v1/auth/me')
            ->assertOk()
            ->assertJsonPath('data.id', $user->id)
            ->assertJsonPath('data.email', $user->email);
    }

    public function test_logout_revokes_the_current_token(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('test-device')->plainTextToken;

        // Sanity: the token is resolvable before logout.
        $this->assertNotNull(PersonalAccessToken::findToken($token));

        $this->withHeader('Authorization', "Bearer {$token}")
            ->postJson('/api/v1/auth/logout')
            ->assertNoContent();

        // Token row must be gone from the DB …
        $this->assertSame(0, $user->fresh()->tokens()->count());

        // … and Sanctum's lookup must no longer resolve it. This is the
        // exact code path `auth:sanctum` runs on every request, so a
        // null result here proves the bearer token is dead.
        $this->assertNull(PersonalAccessToken::findToken($token));
    }

    public function test_passwords_are_hashed_at_rest(): void
    {
        $this->postJson('/api/v1/auth/register', [
            'name' => 'Hash Check',
            'username' => 'hash_check',
            'email' => 'hash@example.com',
            'password' => 'super-secret-pw',
            'password_confirmation' => 'super-secret-pw',
            'personas' => ['breeder'],
        ])->assertCreated();

        $user = User::firstWhere('email', 'hash@example.com');
        $this->assertNotSame('super-secret-pw', $user->password);
        $this->assertTrue(Hash::check('super-secret-pw', $user->password));
    }

    public function test_user_can_update_own_profile(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('profile')->plainTextToken;

        $this->withHeader('Authorization', "Bearer {$token}")
            ->patchJson("/api/v1/users/{$user->id}", [
                'name' => 'Updated Name',
                'username' => 'updated_handle',
                'personas' => ['vet', 'breeder'],
                'date_of_birth' => '1990-05-15',
            ])
            ->assertOk()
            ->assertJsonPath('data.name', 'Updated Name')
            ->assertJsonPath('data.username', 'updated_handle')
            ->assertJsonPath('data.personas', ['breeder', 'vet'])
            ->assertJsonPath('data.date_of_birth', '1990-05-15');
    }

    public function test_register_normalizes_username_and_rejects_invalid_handles(): void
    {
        User::factory()->create(['username' => 'jokie']);

        $this->postJson('/api/v1/auth/register', [
            'name' => 'Jokie',
            'username' => '@Jokie',
            'email' => 'jokie@example.com',
            'password' => 'super-secret-pw',
            'password_confirmation' => 'super-secret-pw',
            'personas' => ['owner'],
        ])
            ->assertStatus(Response::HTTP_UNPROCESSABLE_ENTITY)
            ->assertJsonValidationErrors(['username']);

        $this->postJson('/api/v1/auth/register', [
            'name' => 'Jokie Two',
            'username' => '@Jokie2',
            'email' => 'jokie2@example.com',
            'password' => 'super-secret-pw',
            'password_confirmation' => 'super-secret-pw',
            'personas' => ['owner'],
        ])
            ->assertCreated()
            ->assertJsonPath('data.user.username', 'jokie2');

        $this->assertDatabaseHas('users', [
            'email' => 'jokie2@example.com',
            'username' => 'jokie2',
        ]);
    }

    public function test_user_can_change_password_and_existing_tokens_are_revoked(): void
    {
        $user = User::factory()->create(['password' => 'old-password-1']);
        $token = $user->createToken('device')->plainTextToken;

        $this->withHeader('Authorization', "Bearer {$token}")
            ->postJson('/api/v1/auth/change-password', [
                'current_password' => 'old-password-1',
                'password' => 'new-password-9',
                'password_confirmation' => 'new-password-9',
            ])
            ->assertNoContent();

        $this->assertTrue(Hash::check('new-password-9', $user->fresh()->password));
        $this->assertSame(0, $user->fresh()->tokens()->count());
    }

    public function test_user_cannot_update_another_profile(): void
    {
        $user = User::factory()->create();
        $other = User::factory()->create();
        $token = $user->createToken('profile')->plainTextToken;

        $this->withHeader('Authorization', "Bearer {$token}")
            ->patchJson("/api/v1/users/{$other->id}", ['name' => 'Blocked'])
            ->assertStatus(Response::HTTP_FORBIDDEN);
    }
}
