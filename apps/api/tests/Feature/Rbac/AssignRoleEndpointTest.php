<?php

declare(strict_types=1);

namespace Tests\Feature\Rbac;

use App\Models\Organization;
use App\Models\Role;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Symfony\Component\HttpFoundation\Response;
use Tests\TestCase;

/**
 * Drives {@see \App\Http\Middleware\EnsurePermission} through a real
 * HTTP route: `POST /api/v1/organization/members`, which is gated by
 * `permission:manage_users`. Demonstrates 200/403 behaviour
 * end-to-end and the actual role-assignment workflow.
 */
class AssignRoleEndpointTest extends TestCase
{
    use RefreshDatabase;

    private Organization $org;

    protected function setUp(): void
    {
        parent::setUp();
        $this->org = Organization::factory()->create();
    }

    public function test_owner_can_assign_a_role_to_a_new_member(): void
    {
        $owner = $this->memberWithRole('owner');
        $newcomer = User::factory()->create();
        $token = $owner->createToken('test')->plainTextToken;

        $response = $this->postJson(
            '/api/v1/organization/members',
            ['user_id' => $newcomer->id, 'role' => 'vet'],
            [
                'Authorization' => "Bearer {$token}",
                'X-Organization-ID' => (string) $this->org->id,
            ],
        );

        $response
            ->assertStatus(Response::HTTP_CREATED)
            ->assertJsonPath('data.user.id', $newcomer->id)
            ->assertJsonPath('data.role', 'vet');

        $this->assertDatabaseHas('organization_users', [
            'organization_id' => $this->org->id,
            'user_id' => $newcomer->id,
            'role_id' => Role::query()->where('slug', 'vet')->firstOrFail()->id,
        ]);
    }

    public function test_vet_cannot_assign_roles_lacks_manage_users_permission(): void
    {
        $vet = $this->memberWithRole('vet');
        $newcomer = User::factory()->create();
        $token = $vet->createToken('test')->plainTextToken;

        $this->postJson(
            '/api/v1/organization/members',
            ['user_id' => $newcomer->id, 'role' => 'breeder'],
            [
                'Authorization' => "Bearer {$token}",
                'X-Organization-ID' => (string) $this->org->id,
            ],
        )->assertStatus(Response::HTTP_FORBIDDEN);

        $this->assertDatabaseMissing('organization_users', [
            'user_id' => $newcomer->id,
        ]);
    }

    public function test_unauthenticated_request_is_rejected_with_401(): void
    {
        $newcomer = User::factory()->create();

        $this->postJson(
            '/api/v1/organization/members',
            ['user_id' => $newcomer->id, 'role' => 'vet'],
        )->assertStatus(Response::HTTP_UNAUTHORIZED);
    }

    public function test_validation_rejects_unknown_role_slug(): void
    {
        $owner = $this->memberWithRole('owner');
        $newcomer = User::factory()->create();
        $token = $owner->createToken('test')->plainTextToken;

        $this->postJson(
            '/api/v1/organization/members',
            ['user_id' => $newcomer->id, 'role' => 'definitely-not-a-role'],
            [
                'Authorization' => "Bearer {$token}",
                'X-Organization-ID' => (string) $this->org->id,
            ],
        )
            ->assertStatus(Response::HTTP_UNPROCESSABLE_ENTITY)
            ->assertJsonValidationErrors(['role']);
    }

    public function test_validation_rejects_missing_user(): void
    {
        $owner = $this->memberWithRole('owner');
        $token = $owner->createToken('test')->plainTextToken;

        $this->postJson(
            '/api/v1/organization/members',
            ['user_id' => 999_999, 'role' => 'vet'],
            [
                'Authorization' => "Bearer {$token}",
                'X-Organization-ID' => (string) $this->org->id,
            ],
        )
            ->assertStatus(Response::HTTP_UNPROCESSABLE_ENTITY)
            ->assertJsonValidationErrors(['user_id']);
    }

    public function test_re_attaching_existing_member_changes_their_role_idempotently(): void
    {
        $owner = $this->memberWithRole('owner');
        $existing = $this->memberWithRole('vet');
        $token = $owner->createToken('test')->plainTextToken;

        // Promote vet → admin.
        $this->postJson(
            '/api/v1/organization/members',
            ['user_id' => $existing->id, 'role' => 'admin'],
            [
                'Authorization' => "Bearer {$token}",
                'X-Organization-ID' => (string) $this->org->id,
            ],
        )->assertStatus(Response::HTTP_CREATED);

        $adminRoleId = Role::query()->where('slug', 'admin')->firstOrFail()->id;
        $this->assertDatabaseHas('organization_users', [
            'organization_id' => $this->org->id,
            'user_id' => $existing->id,
            'role_id' => $adminRoleId,
        ]);
        // Still only one membership row for this (org, user).
        $this->assertSame(1, $this->org->users()->whereKey($existing->id)->count());
    }

    private function memberWithRole(string $roleSlug): User
    {
        $user = User::factory()->create();
        $roleId = Role::query()->where('slug', $roleSlug)->firstOrFail()->id;

        $user->organizations()->attach($this->org->id, ['role_id' => $roleId]);

        return $user;
    }
}
