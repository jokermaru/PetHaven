<?php

declare(strict_types=1);

namespace Tests\Feature\Organization;

use App\Models\Organization;
use App\Models\Role;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Symfony\Component\HttpFoundation\Response;
use Tests\TestCase;

class OrganizationCreateTest extends TestCase
{
    use RefreshDatabase;

    public function test_authenticated_user_can_create_organization(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('test')->plainTextToken;

        $this->withHeader('Authorization', "Bearer {$token}")
            ->postJson('/api/v1/organizations', [
                'name' => 'Happy Paws Clinic',
            ])
            ->assertStatus(Response::HTTP_CREATED)
            ->assertJsonPath('data.name', 'Happy Paws Clinic')
            ->assertJsonPath('data.slug', 'happy-paws-clinic');

        $user->refresh();
        $this->assertNotNull($user->current_organization_id);
        $this->assertDatabaseHas('organization_users', [
            'organization_id' => $user->current_organization_id,
            'user_id' => $user->id,
            'role_id' => Role::query()->where('slug', 'owner')->firstOrFail()->id,
        ]);
    }

    public function test_current_organization_is_null_before_one_is_created(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('test')->plainTextToken;

        $this->withHeader('Authorization', "Bearer {$token}")
            ->getJson('/api/v1/organizations/current')
            ->assertOk()
            ->assertJsonPath('data', null);
    }

    public function test_register_auto_creates_organization(): void
    {
        $this->postJson('/api/v1/auth/register', [
            'name' => 'Solo Owner',
            'username' => 'solo_owner',
            'email' => 'solo@example.com',
            'password' => 'super-secret-pw',
            'password_confirmation' => 'super-secret-pw',
            'personas' => ['owner'],
        ])->assertCreated();

        $user = User::firstWhere('email', 'solo@example.com');
        $this->assertNotNull($user->current_organization_id);
        $this->assertDatabaseHas('organizations', [
            'id' => $user->current_organization_id,
            'name' => "Solo Owner's Organization",
        ]);
        $this->assertDatabaseHas('organization_users', [
            'organization_id' => $user->current_organization_id,
            'user_id' => $user->id,
            'role_id' => Role::query()->where('slug', 'owner')->firstOrFail()->id,
        ]);
    }
}
