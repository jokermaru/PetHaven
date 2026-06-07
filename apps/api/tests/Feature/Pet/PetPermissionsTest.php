<?php

declare(strict_types=1);

namespace Tests\Feature\Pet;

use App\Models\Organization;
use App\Models\Pet;
use App\Models\PetType;
use App\Models\Role;
use App\Models\User;
use Database\Seeders\RolesAndPermissionsSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Symfony\Component\HttpFoundation\Response;
use Tests\TestCase;

/**
 * Verifies the per-verb `permission:<slug>_pet` middleware on
 * `/api/v1/pets`. Maps directly to the role→permission matrix in
 * {@see RolesAndPermissionsSeeder}:
 *
 *   |              | create_pet | update_pet | delete_pet |
 *   |--------------|:----------:|:----------:|:----------:|
 *   | owner        |     ✓      |     ✓      |     ✓      |
 *   | admin        |     ✓      |     ✓      |     ✓      |
 *   | vet          |     ✓      |     ✓      |            |
 *   | breeder      |     ✓      |     ✓      |     ✓      |
 *
 * Reads (index/show) are not gated by a permission — any tenant member
 * can see the pets in their organisation. CLAUDE.md does not define a
 * `view_pet` permission.
 */
class PetPermissionsTest extends TestCase
{
    use RefreshDatabase;

    private Organization $org;

    protected function setUp(): void
    {
        parent::setUp();

        $this->org = Organization::factory()->create();
    }

    public function test_unauthenticated_request_is_rejected_with_401(): void
    {
        $this->getJson('/api/v1/pets')->assertStatus(Response::HTTP_UNAUTHORIZED);
        $this->postJson('/api/v1/pets', ['name' => 'X', 'pet_type_id' => $this->petTypeId('Cat')])
            ->assertStatus(Response::HTTP_UNAUTHORIZED);
    }

    public function test_vet_can_create_and_update_but_cannot_delete_pets(): void
    {
        $vet = $this->memberWithRole('vet');
        $token = $vet->createToken('perm-test')->plainTextToken;
        $headers = $this->headersFor($token);

        // create_pet — allowed
        $created = $this->postJson(
            '/api/v1/pets',
            ['name' => 'Whiskers', 'pet_type_id' => $this->petTypeId('Cat')],
            $headers,
        )->assertStatus(Response::HTTP_CREATED);

        $petId = $created->json('data.id');

        // update_pet — allowed
        $this->patchJson(
            "/api/v1/pets/{$petId}",
            ['notes' => 'Annual checkup ok'],
            $headers,
        )->assertOk();

        // delete_pet — denied
        $this->deleteJson("/api/v1/pets/{$petId}", [], $headers)
            ->assertStatus(Response::HTTP_FORBIDDEN);

        $this->assertDatabaseHas('pets', ['id' => $petId, 'deleted_at' => null]);
    }

    public function test_breeder_can_perform_full_pet_lifecycle(): void
    {
        $breeder = $this->memberWithRole('breeder');
        $token = $breeder->createToken('perm-test')->plainTextToken;
        $headers = $this->headersFor($token);

        $petId = $this->postJson(
            '/api/v1/pets',
            ['name' => 'Storm', 'pet_type_id' => $this->petTypeId('Dog')],
            $headers,
        )
            ->assertStatus(Response::HTTP_CREATED)
            ->json('data.id');

        $this->deleteJson("/api/v1/pets/{$petId}", [], $headers)
            ->assertStatus(Response::HTTP_NO_CONTENT);
    }

    public function test_any_member_can_list_and_view_pets_regardless_of_permissions(): void
    {
        // Vet doesn't have any "view_pet" permission (it doesn't exist),
        // but reads must still work for tenant members.
        $vet = $this->memberWithRole('vet');
        $token = $vet->createToken('perm-test')->plainTextToken;
        $headers = $this->headersFor($token);

        $pet = Pet::factory()->create([
            'organization_id' => $this->org->id,
            'owner_user_id' => $vet->id,
        ]);

        $this->getJson('/api/v1/pets', $headers)->assertOk();
        $this->getJson("/api/v1/pets/{$pet->id}", $headers)
            ->assertOk()
            ->assertJsonPath('data.id', $pet->id);
    }

    /**
     * @return array<string, string>
     */
    private function headersFor(string $token): array
    {
        return [
            'Authorization' => "Bearer {$token}",
            'X-Organization-ID' => (string) $this->org->id,
        ];
    }

    private function memberWithRole(string $roleSlug): User
    {
        $user = User::factory()->create();
        $roleId = Role::query()->where('slug', $roleSlug)->firstOrFail()->id;

        $user->organizations()->attach($this->org->id, ['role_id' => $roleId]);

        return $user;
    }

    private function petTypeId(string $name): int
    {
        return PetType::query()->where('name', $name)->firstOrFail()->id;
    }
}
