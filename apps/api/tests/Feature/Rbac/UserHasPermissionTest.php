<?php

declare(strict_types=1);

namespace Tests\Feature\Rbac;

use App\Models\Organization;
use App\Models\Role;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class UserHasPermissionTest extends TestCase
{
    use RefreshDatabase;

    public function test_returns_false_when_no_organization_is_provided(): void
    {
        $user = User::factory()->create();
        $org = Organization::factory()->create();
        $this->attachAs($user, $org, 'owner');

        $this->assertFalse($user->hasPermission('create_pet'));
    }

    public function test_returns_true_when_role_grants_the_permission(): void
    {
        $user = User::factory()->create();
        $org = Organization::factory()->create();
        $this->attachAs($user, $org, 'vet');

        $this->assertTrue($user->hasPermission('create_pet', $org));
    }

    public function test_returns_false_when_role_does_not_grant_the_permission(): void
    {
        $user = User::factory()->create();
        $org = Organization::factory()->create();
        $this->attachAs($user, $org, 'vet');

        $this->assertFalse($user->hasPermission('delete_post', $org));
    }

    public function test_returns_false_when_user_is_not_a_member_of_the_organization(): void
    {
        $user = User::factory()->create();
        $userOrg = Organization::factory()->create();
        $otherOrg = Organization::factory()->create();
        $this->attachAs($user, $userOrg, 'owner');

        $this->assertFalse($user->hasPermission('manage_users', $otherOrg));
    }

    public function test_explicit_organization_argument_is_required_per_check(): void
    {
        $user = User::factory()->create();
        $orgWhereOwner = Organization::factory()->create();
        $orgWhereVet = Organization::factory()->create();

        $this->attachAs($user, $orgWhereOwner, 'owner');
        $this->attachAs($user, $orgWhereVet, 'vet');

        $this->assertTrue($user->hasPermission('manage_users', $orgWhereOwner));
        $this->assertFalse($user->hasPermission('manage_users', $orgWhereVet));
    }

    public function test_owner_role_grants_every_permission_in_claude_md(): void
    {
        $user = User::factory()->create();
        $org = Organization::factory()->create();
        $this->attachAs($user, $org, 'owner');

        foreach (['create_pet', 'update_pet', 'delete_pet', 'create_post', 'delete_post', 'manage_users'] as $perm) {
            $this->assertTrue($user->hasPermission($perm, $org), "Owner should have {$perm}.");
        }
    }

    private function attachAs(User $user, Organization $org, string $roleSlug): void
    {
        $roleId = Role::query()->where('slug', $roleSlug)->firstOrFail()->id;
        $user->organizations()->attach($org->id, ['role_id' => $roleId]);
    }
}
