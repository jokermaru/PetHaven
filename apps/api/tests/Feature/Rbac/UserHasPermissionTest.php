<?php

declare(strict_types=1);

namespace Tests\Feature\Rbac;

use App\Models\Organization;
use App\Models\Role;
use App\Models\User;
use App\Tenancy\TenantManager;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/**
 * Unit-ish tests for {@see User::hasPermission()} — the heart of RBAC.
 * Stays at the model layer (no HTTP) so failures pinpoint the
 * permission resolution logic rather than middleware/routing.
 */
class UserHasPermissionTest extends TestCase
{
    use RefreshDatabase;

    public function test_returns_false_when_no_tenant_context_is_resolved(): void
    {
        $user = User::factory()->create();
        $org = Organization::factory()->create();
        $this->attachAs($user, $org, 'owner');

        // No TenantManager set, no explicit org argument.
        $this->assertFalse($user->hasPermission('create_pet'));
    }

    public function test_returns_true_when_role_grants_the_permission(): void
    {
        $user = User::factory()->create();
        $org = Organization::factory()->create();
        $this->attachAs($user, $org, 'vet');

        $this->actAsTenant($org);

        // Vets get create_pet per the seeder mapping.
        $this->assertTrue($user->hasPermission('create_pet'));
    }

    public function test_returns_false_when_role_does_not_grant_the_permission(): void
    {
        $user = User::factory()->create();
        $org = Organization::factory()->create();
        $this->attachAs($user, $org, 'vet');

        $this->actAsTenant($org);

        // Vets do NOT get delete_post per the matrix.
        $this->assertFalse($user->hasPermission('delete_post'));
    }

    public function test_returns_false_when_user_is_not_a_member_of_the_resolved_tenant(): void
    {
        $user = User::factory()->create();
        $userOrg = Organization::factory()->create();
        $otherOrg = Organization::factory()->create();
        $this->attachAs($user, $userOrg, 'owner');

        // Acting as another tenant the user has no membership in.
        $this->actAsTenant($otherOrg);

        $this->assertFalse($user->hasPermission('manage_users'));
    }

    public function test_explicit_organization_argument_overrides_tenant_context(): void
    {
        $user = User::factory()->create();
        $orgWhereOwner = Organization::factory()->create();
        $orgWhereVet = Organization::factory()->create();

        $this->attachAs($user, $orgWhereOwner, 'owner');
        $this->attachAs($user, $orgWhereVet, 'vet');

        $this->actAsTenant($orgWhereVet);

        // Pass the other org explicitly — the resolver should respect it.
        $this->assertTrue($user->hasPermission('manage_users', $orgWhereOwner));

        // Vets cannot manage_users in the resolved tenant.
        $this->assertFalse($user->hasPermission('manage_users'));
    }

    public function test_owner_role_grants_every_permission_in_claude_md(): void
    {
        $user = User::factory()->create();
        $org = Organization::factory()->create();
        $this->attachAs($user, $org, 'owner');
        $this->actAsTenant($org);

        foreach (['create_pet', 'update_pet', 'delete_pet', 'create_post', 'delete_post', 'manage_users'] as $perm) {
            $this->assertTrue($user->hasPermission($perm), "Owner should have {$perm}.");
        }
    }

    private function attachAs(User $user, Organization $org, string $roleSlug): void
    {
        $roleId = Role::query()->where('slug', $roleSlug)->firstOrFail()->id;
        $user->organizations()->attach($org->id, ['role_id' => $roleId]);
    }

    private function actAsTenant(Organization $org): void
    {
        $this->app->make(TenantManager::class)->set($org);
    }
}
