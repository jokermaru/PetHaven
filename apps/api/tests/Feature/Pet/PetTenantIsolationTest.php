<?php

declare(strict_types=1);

namespace Tests\Feature\Pet;

use App\Models\Organization;
use App\Models\Pet;
use App\Models\PetType;
use App\Models\Role;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Symfony\Component\HttpFoundation\Response;
use Tests\TestCase;

/**
 * The Pet resource is the first real tenant-owned aggregate, so this
 * file is a focused regression suite for the multi-tenancy guarantees:
 * a request scoped to org A must never see, fetch, mutate, or delete
 * pets that live in org B.
 *
 * The actual scoping mechanism is the `BelongsToTenant` global scope —
 * we test it through the HTTP layer because that's the seam clients
 * actually hit.
 */
class PetTenantIsolationTest extends TestCase
{
    use RefreshDatabase;

    private Organization $orgA;

    private Organization $orgB;

    private User $userInBothOrgs;

    private string $token;

    protected function setUp(): void
    {
        parent::setUp();

        $this->orgA = Organization::factory()->create();
        $this->orgB = Organization::factory()->create();

        $ownerRoleId = Role::query()->where('slug', 'owner')->firstOrFail()->id;

        $this->userInBothOrgs = User::factory()->create();
        $this->userInBothOrgs->organizations()->attach([
            $this->orgA->id => ['role_id' => $ownerRoleId],
            $this->orgB->id => ['role_id' => $ownerRoleId],
        ]);

        $this->token = $this->userInBothOrgs->createToken('isolation')->plainTextToken;
    }

    public function test_index_only_returns_pets_belonging_to_the_acting_tenant(): void
    {
        Pet::factory()->count(2)->create([
            'organization_id' => $this->orgA->id,
            'owner_user_id' => $this->userInBothOrgs->id,
        ]);
        Pet::factory()->count(3)->create([
            'organization_id' => $this->orgB->id,
            'owner_user_id' => $this->userInBothOrgs->id,
        ]);

        $this->getJson('/api/v1/pets', $this->headersFor($this->orgA))
            ->assertOk()
            ->assertJsonPath('meta.total', 2);

        $this->getJson('/api/v1/pets', $this->headersFor($this->orgB))
            ->assertOk()
            ->assertJsonPath('meta.total', 3);
    }

    public function test_show_returns_404_for_a_pet_that_belongs_to_another_tenant(): void
    {
        $petInB = Pet::factory()->create([
            'organization_id' => $this->orgB->id,
            'owner_user_id' => $this->userInBothOrgs->id,
        ]);

        // Acting as org A, but referencing a pet that lives in org B.
        // The global scope makes the query return nothing → findOrFail → 404.
        $this->getJson("/api/v1/pets/{$petInB->id}", $this->headersFor($this->orgA))
            ->assertStatus(Response::HTTP_NOT_FOUND);
    }

    public function test_update_returns_404_for_a_pet_in_another_tenant_and_does_not_mutate_it(): void
    {
        $petInB = Pet::factory()->create([
            'organization_id' => $this->orgB->id,
            'owner_user_id' => $this->userInBothOrgs->id,
            'name' => 'Untouched',
        ]);

        $this->patchJson(
            "/api/v1/pets/{$petInB->id}",
            ['name' => 'HACKED'],
            $this->headersFor($this->orgA),
        )->assertStatus(Response::HTTP_NOT_FOUND);

        $this->assertDatabaseHas('pets', ['id' => $petInB->id, 'name' => 'Untouched']);
    }

    public function test_destroy_returns_404_for_a_pet_in_another_tenant_and_does_not_delete_it(): void
    {
        $petInB = Pet::factory()->create([
            'organization_id' => $this->orgB->id,
            'owner_user_id' => $this->userInBothOrgs->id,
        ]);

        $this->deleteJson("/api/v1/pets/{$petInB->id}", [], $this->headersFor($this->orgA))
            ->assertStatus(Response::HTTP_NOT_FOUND);

        $this->assertDatabaseHas('pets', ['id' => $petInB->id, 'deleted_at' => null]);
    }

    public function test_organization_id_in_payload_is_ignored_and_pet_is_assigned_to_resolved_tenant(): void
    {
        // Even if a malicious client tries to spoof organization_id in
        // the body, the BelongsToTenant trait + middleware-resolved
        // tenant win — `fillable` includes the column for the trait's
        // own auto-fill, but the trait's `creating` listener only
        // runs when the attribute is null on the request payload.
        // Either way, the FormRequest's `validated()` strips the field
        // because it's not in the rules — so the spoof never reaches
        // the model. This test guards both behaviours together.
        $this->postJson(
            '/api/v1/pets',
            [
                'name' => 'NotInB',
                'pet_type_id' => $this->petTypeId('Dog'),
                'organization_id' => $this->orgB->id, // spoof attempt
            ],
            $this->headersFor($this->orgA),
        )
            ->assertStatus(Response::HTTP_CREATED)
            ->assertJsonPath('data.organization_id', $this->orgA->id);

        $this->assertDatabaseMissing('pets', [
            'name' => 'NotInB',
            'organization_id' => $this->orgB->id,
        ]);
    }

    /**
     * @return array<string, string>
     */
    private function headersFor(Organization $org): array
    {
        return [
            'Authorization' => "Bearer {$this->token}",
            'X-Organization-ID' => (string) $org->id,
        ];
    }

    private function petTypeId(string $name): int
    {
        return PetType::query()->where('name', $name)->firstOrFail()->id;
    }
}
