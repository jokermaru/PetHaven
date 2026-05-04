<?php

declare(strict_types=1);

namespace Tests\Feature\Rbac;

use App\Models\Permission;
use App\Models\Role;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/**
 * Verifies that the RolesAndPermissionsSeeder produces the exact role
 * and permission set described in CLAUDE.md, and the role→permission
 * mapping declared in the seeder.
 */
class RolesAndPermissionsSeederTest extends TestCase
{
    use RefreshDatabase;

    public function test_all_six_permissions_from_claude_md_are_seeded(): void
    {
        $expected = [
            'create_pet', 'update_pet', 'delete_pet',
            'create_post', 'delete_post', 'manage_users',
        ];

        $actual = Permission::query()->pluck('slug')->all();

        sort($expected);
        sort($actual);

        $this->assertSame($expected, $actual);
    }

    public function test_all_four_roles_from_claude_md_are_seeded(): void
    {
        $expected = ['owner', 'admin', 'vet', 'breeder'];
        $actual = Role::query()->pluck('slug')->all();

        sort($expected);
        sort($actual);

        $this->assertSame($expected, $actual);
    }

    /**
     * @dataProvider roleMatrix
     *
     * @param  list<string>  $expectedPermissions
     */
    public function test_role_has_exactly_its_documented_permissions(
        string $roleSlug,
        array $expectedPermissions,
    ): void {
        $role = Role::query()->where('slug', $roleSlug)->firstOrFail();
        $actual = $role->permissions()->pluck('slug')->all();

        sort($expectedPermissions);
        sort($actual);

        $this->assertSame($expectedPermissions, $actual, sprintf(
            'Role "%s" permissions do not match the documented matrix.',
            $roleSlug,
        ));
    }

    /**
     * @return array<string, array{0: string, 1: list<string>}>
     */
    public static function roleMatrix(): array
    {
        return [
            'owner'   => ['owner',   ['create_pet', 'update_pet', 'delete_pet', 'create_post', 'delete_post', 'manage_users']],
            'admin'   => ['admin',   ['create_pet', 'update_pet', 'delete_pet', 'create_post', 'delete_post', 'manage_users']],
            'vet'     => ['vet',     ['create_pet', 'update_pet', 'create_post']],
            'breeder' => ['breeder', ['create_pet', 'update_pet', 'delete_pet', 'create_post']],
        ];
    }

    public function test_seeder_is_idempotent(): void
    {
        // Re-running the seeder must not duplicate rows or break the mapping.
        $this->seed();

        $this->assertSame(6, Permission::query()->count());
        $this->assertSame(4, Role::query()->count());
        $this->assertSame(
            6,
            Role::query()->where('slug', 'owner')->firstOrFail()->permissions()->count(),
        );
    }
}
