<?php

declare(strict_types=1);

namespace Tests\Feature\Tenancy;

use App\Models\Organization;
use App\Models\Role;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Symfony\Component\HttpFoundation\Response;
use Tests\TestCase;

/**
 * Feature tests for {@see \App\Http\Middleware\ResolveTenant} via the
 * `GET /api/v1/auth/me/organization` endpoint, which is the simplest
 * route guarded by `auth:sanctum` + `tenant`.
 */
class ResolveTenantMiddlewareTest extends TestCase
{
    use RefreshDatabase;

    private User $user;
    private Organization $primaryOrg;
    private Organization $secondaryOrg;
    private Organization $unrelatedOrg;
    private string $token;

    protected function setUp(): void
    {
        parent::setUp();

        $this->user = User::factory()->create();
        $this->primaryOrg = Organization::factory()->create();
        $this->secondaryOrg = Organization::factory()->create();
        $this->unrelatedOrg = Organization::factory()->create();

        $ownerRoleId = Role::query()->where('slug', 'owner')->firstOrFail()->id;
        $vetRoleId = Role::query()->where('slug', 'vet')->firstOrFail()->id;

        $this->user->organizations()->attach([
            $this->primaryOrg->id => ['role_id' => $ownerRoleId],
            $this->secondaryOrg->id => ['role_id' => $vetRoleId],
        ]);

        $this->token = $this->user->createToken('tenant-test')->plainTextToken;
    }

    public function test_falls_back_to_users_current_organization_id_when_no_header(): void
    {
        $this->user->update(['current_organization_id' => $this->primaryOrg->id]);

        $this->getJson('/api/v1/auth/me/organization', [
            'Authorization' => "Bearer {$this->token}",
        ])
            ->assertOk()
            ->assertJsonPath('data.id', $this->primaryOrg->id);
    }

    public function test_x_organization_id_header_overrides_users_current_organization_id(): void
    {
        $this->user->update(['current_organization_id' => $this->primaryOrg->id]);

        $this->getJson('/api/v1/auth/me/organization', [
            'Authorization' => "Bearer {$this->token}",
            'X-Organization-ID' => (string) $this->secondaryOrg->id,
        ])
            ->assertOk()
            ->assertJsonPath('data.id', $this->secondaryOrg->id);
    }

    public function test_returns_403_when_no_header_and_no_current_organization(): void
    {
        // user.current_organization_id is null and no header sent
        $this->getJson('/api/v1/auth/me/organization', [
            'Authorization' => "Bearer {$this->token}",
        ])->assertStatus(Response::HTTP_FORBIDDEN);
    }

    public function test_returns_403_when_user_is_not_a_member_of_the_requested_organization(): void
    {
        $this->getJson('/api/v1/auth/me/organization', [
            'Authorization' => "Bearer {$this->token}",
            'X-Organization-ID' => (string) $this->unrelatedOrg->id,
        ])->assertStatus(Response::HTTP_FORBIDDEN);
    }

    public function test_returns_403_for_unknown_organization_id_indistinguishable_from_non_membership(): void
    {
        $nonExistentId = $this->unrelatedOrg->id + 999_999;

        $notMember = $this->getJson('/api/v1/auth/me/organization', [
            'Authorization' => "Bearer {$this->token}",
            'X-Organization-ID' => (string) $this->unrelatedOrg->id,
        ]);

        $notExist = $this->getJson('/api/v1/auth/me/organization', [
            'Authorization' => "Bearer {$this->token}",
            'X-Organization-ID' => (string) $nonExistentId,
        ]);

        // Same status + same body — clients can't enumerate orgs.
        $notMember->assertStatus(Response::HTTP_FORBIDDEN);
        $notExist->assertStatus(Response::HTTP_FORBIDDEN);
        $this->assertSame($notMember->json('message'), $notExist->json('message'));
    }

    public function test_returns_400_for_non_numeric_header(): void
    {
        $this->getJson('/api/v1/auth/me/organization', [
            'Authorization' => "Bearer {$this->token}",
            'X-Organization-ID' => 'definitely-not-a-number',
        ])->assertStatus(Response::HTTP_BAD_REQUEST);
    }

    public function test_returns_401_without_a_bearer_token(): void
    {
        $this->getJson('/api/v1/auth/me/organization', [
            'X-Organization-ID' => (string) $this->primaryOrg->id,
        ])->assertStatus(Response::HTTP_UNAUTHORIZED);
    }
}
