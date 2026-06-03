<?php

declare(strict_types=1);

namespace Tests\Feature\Database;

use App\Models\Role;
use App\Models\User;
use Illuminate\Database\QueryException;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Tests\TestCase;

/**
 * Verifies the multi-tenancy schema enforces the constraints declared
 * in the migrations — at the DB level, not the application level.
 *
 * Uses raw `DB::table()` queries on purpose, so this test stays
 * decoupled from any Eloquent models (those land in a later ticket).
 */
class MultiTenancySchemaTest extends TestCase
{
    use RefreshDatabase;

    public function test_all_three_tables_exist(): void
    {
        $this->assertTrue(Schema::hasTable('organizations'));
        $this->assertTrue(Schema::hasTable('organization_users'));
        $this->assertTrue(Schema::hasColumn('users', 'current_organization_id'));
    }

    public function test_pivot_rows_are_cascade_deleted_when_an_organization_is_deleted(): void
    {
        [$orgId, $userId] = $this->createOrgAndMembership();

        $this->assertDatabaseHas('organization_users', [
            'organization_id' => $orgId,
            'user_id' => $userId,
        ]);

        DB::table('organizations')->where('id', $orgId)->delete();

        $this->assertDatabaseMissing('organization_users', [
            'organization_id' => $orgId,
            'user_id' => $userId,
        ]);
        // The user themselves must NOT be deleted — they may belong to other orgs.
        $this->assertDatabaseHas('users', ['id' => $userId]);
    }

    public function test_pivot_rows_are_cascade_deleted_when_a_user_is_deleted(): void
    {
        [$orgId, $userId] = $this->createOrgAndMembership();

        DB::table('users')->where('id', $userId)->delete();

        $this->assertDatabaseMissing('organization_users', [
            'organization_id' => $orgId,
            'user_id' => $userId,
        ]);
        // The organization itself survives — other members may still belong.
        $this->assertDatabaseHas('organizations', ['id' => $orgId]);
    }

    public function test_users_current_organization_id_is_nulled_on_org_delete_not_cascaded(): void
    {
        $orgId = DB::table('organizations')->insertGetId([
            'name' => 'Acme Vets',
            'slug' => 'acme-vets',
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        $user = User::factory()->create(['current_organization_id' => $orgId]);

        DB::table('organizations')->where('id', $orgId)->delete();

        // User survives, current_organization_id is nulled.
        $this->assertDatabaseHas('users', [
            'id' => $user->id,
            'current_organization_id' => null,
        ]);
    }

    public function test_pivot_enforces_one_role_per_user_per_organization(): void
    {
        [$orgId, $userId] = $this->createOrgAndMembership('owner');

        $this->expectException(QueryException::class);

        DB::table('organization_users')->insert([
            'organization_id' => $orgId,
            'user_id' => $userId,
            'role' => 'admin',
            'created_at' => now(),
            'updated_at' => now(),
        ]);
    }

    public function test_organization_slugs_must_be_unique(): void
    {
        DB::table('organizations')->insert([
            'name' => 'Acme Vets',
            'slug' => 'acme',
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        $this->expectException(QueryException::class);

        DB::table('organizations')->insert([
            'name' => 'Acme Breeders',
            'slug' => 'acme',
            'created_at' => now(),
            'updated_at' => now(),
        ]);
    }

    /**
     * @return array{0: int, 1: int} [orgId, userId]
     */
    private function createOrgAndMembership(string $roleSlug = 'owner'): array
    {
        $orgId = DB::table('organizations')->insertGetId([
            'name' => 'Acme Vets',
            'slug' => 'acme-vets-'.uniqid(),
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        $user = User::factory()->create();
        $roleId = Role::query()->where('slug', $roleSlug)->firstOrFail()->id;

        DB::table('organization_users')->insert([
            'organization_id' => $orgId,
            'user_id' => $user->id,
            'role_id' => $roleId,
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        return [$orgId, $user->id];
    }
}
