<?php

declare(strict_types=1);

namespace Tests\Feature\Pet;

use App\Models\Organization;
use App\Models\Pet;
use App\Models\PetBreed;
use App\Models\PetType;
use App\Models\Role;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Symfony\Component\HttpFoundation\Response;
use Tests\TestCase;

/**
 * Happy-path CRUD for `/api/v1/pets`.
 *
 * Covers the canonical "owner registers their own pet" flow plus the
 * full lifecycle: list, create, show, update, soft-delete. Permission
 * and tenant-isolation edges live in their own files.
 */
class PetCrudTest extends TestCase
{
    use RefreshDatabase;

    private Organization $org;

    private User $owner;

    private string $token;

    protected function setUp(): void
    {
        parent::setUp();

        $this->org = Organization::factory()->create();
        $this->owner = $this->memberWithRole('owner');
        $this->token = $this->owner->createToken('crud-test')->plainTextToken;
    }

    public function test_store_defaults_owner_to_acting_user_and_auto_fills_organization_id(): void
    {
        $response = $this->postJson(
            '/api/v1/pets',
            [
                'name' => 'Mochi',
                'pet_type_id' => $this->petTypeId('Cat'),
                'pet_breed_id' => $this->petBreedId('Cat', 'Ragdoll'),
                'date_of_birth' => '2022-03-15',
                'sex' => 'female',
            ],
            $this->headers(),
        );

        $response
            ->assertStatus(Response::HTTP_CREATED)
            ->assertJsonPath('data.name', 'Mochi')
            ->assertJsonPath('data.species', 'cat')
            ->assertJsonPath('data.breed', 'Ragdoll')
            ->assertJsonPath('data.sex', 'female')
            ->assertJsonPath('data.organization_id', $this->org->id)
            ->assertJsonPath('data.owner_user_id', $this->owner->id);

        $this->assertDatabaseHas('pets', [
            'name' => 'Mochi',
            'species' => 'cat',
            'breed' => 'Ragdoll',
            'pet_type_id' => $this->petTypeId('Cat'),
            'pet_breed_id' => $this->petBreedId('Cat', 'Ragdoll'),
            'organization_id' => $this->org->id,
            'owner_user_id' => $this->owner->id,
        ]);
    }

    public function test_store_accepts_explicit_owner_user_id_when_target_is_a_tenant_member(): void
    {
        $teammate = $this->memberWithRole('vet');

        $this->postJson(
            '/api/v1/pets',
            [
                'name' => 'Rex',
                'pet_type_id' => $this->petTypeId('Dog'),
                'owner_user_id' => $teammate->id,
            ],
            $this->headers(),
        )
            ->assertStatus(Response::HTTP_CREATED)
            ->assertJsonPath('data.owner_user_id', $teammate->id);
    }

    public function test_index_returns_pets_paginated_for_the_current_tenant(): void
    {
        Pet::factory()->count(3)->create([
            'organization_id' => $this->org->id,
            'owner_user_id' => $this->owner->id,
        ]);

        $response = $this->getJson('/api/v1/pets', $this->headers());

        $response
            ->assertOk()
            ->assertJsonStructure([
                'data' => [['id', 'name', 'species', 'organization_id', 'owner_user_id']],
                'meta' => ['current_page', 'per_page', 'total'],
            ])
            ->assertJsonPath('meta.total', 3);
    }

    public function test_show_returns_a_single_pet_in_the_current_tenant(): void
    {
        $pet = Pet::factory()->create([
            'organization_id' => $this->org->id,
            'owner_user_id' => $this->owner->id,
            'name' => 'Bingo',
        ]);

        $this->getJson("/api/v1/pets/{$pet->id}", $this->headers())
            ->assertOk()
            ->assertJsonPath('data.id', $pet->id)
            ->assertJsonPath('data.name', 'Bingo');
    }

    public function test_update_changes_name_and_persists(): void
    {
        $pet = Pet::factory()->create([
            'organization_id' => $this->org->id,
            'owner_user_id' => $this->owner->id,
            'name' => 'OldName',
        ]);

        $this->patchJson(
            "/api/v1/pets/{$pet->id}",
            ['name' => 'NewName', 'notes' => 'Loves carrots'],
            $this->headers(),
        )
            ->assertOk()
            ->assertJsonPath('data.name', 'NewName')
            ->assertJsonPath('data.notes', 'Loves carrots');

        $this->assertDatabaseHas('pets', [
            'id' => $pet->id,
            'name' => 'NewName',
            'notes' => 'Loves carrots',
        ]);
    }

    public function test_update_can_transfer_ownership_to_another_tenant_member(): void
    {
        $teammate = $this->memberWithRole('admin');
        $pet = Pet::factory()->create([
            'organization_id' => $this->org->id,
            'owner_user_id' => $this->owner->id,
        ]);

        $this->patchJson(
            "/api/v1/pets/{$pet->id}",
            ['owner_user_id' => $teammate->id],
            $this->headers(),
        )
            ->assertOk()
            ->assertJsonPath('data.owner_user_id', $teammate->id);
    }

    public function test_destroy_soft_deletes_the_pet_and_returns_204(): void
    {
        $pet = Pet::factory()->create([
            'organization_id' => $this->org->id,
            'owner_user_id' => $this->owner->id,
        ]);

        $this->deleteJson("/api/v1/pets/{$pet->id}", [], $this->headers())
            ->assertStatus(Response::HTTP_NO_CONTENT);

        // Soft-deleted: row still exists with deleted_at populated, but
        // is hidden from default queries.
        $this->assertSoftDeleted('pets', ['id' => $pet->id]);
    }

    public function test_store_rejects_invalid_pet_type(): void
    {
        $this->postJson(
            '/api/v1/pets',
            ['name' => 'Mystery', 'pet_type_id' => 999999],
            $this->headers(),
        )
            ->assertStatus(Response::HTTP_UNPROCESSABLE_ENTITY)
            ->assertJsonValidationErrors(['pet_type_id']);
    }

    public function test_store_rejects_owner_user_id_who_is_not_a_tenant_member(): void
    {
        $stranger = User::factory()->create();

        $this->postJson(
            '/api/v1/pets',
            [
                'name' => 'Spy',
                'pet_type_id' => $this->petTypeId('Cat'),
                'owner_user_id' => $stranger->id,
            ],
            $this->headers(),
        )
            ->assertStatus(Response::HTTP_UNPROCESSABLE_ENTITY)
            ->assertJsonValidationErrors(['owner_user_id']);
    }

    public function test_store_rejects_missing_name(): void
    {
        $this->postJson(
            '/api/v1/pets',
            ['pet_type_id' => $this->petTypeId('Cat')],
            $this->headers(),
        )
            ->assertStatus(Response::HTTP_UNPROCESSABLE_ENTITY)
            ->assertJsonValidationErrors(['name']);
    }

    /**
     * @return array<string, string>
     */
    private function headers(): array
    {
        return [
            'Authorization' => "Bearer {$this->token}",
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

    private function petBreedId(string $typeName, string $breedName): int
    {
        $typeId = $this->petTypeId($typeName);

        return PetBreed::query()
            ->where('pet_type_id', $typeId)
            ->where('name', $breedName)
            ->firstOrFail()
            ->id;
    }
}
