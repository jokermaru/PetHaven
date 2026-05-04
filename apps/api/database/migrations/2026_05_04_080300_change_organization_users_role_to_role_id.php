<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Replace the free-form `role` string on `organization_users` with a
 * `role_id` FK to the new `roles` table.
 *
 * Why `restrictOnDelete` (and not `cascadeOnDelete` per CLAUDE.md)?
 * Cascading here would silently delete every membership using a role
 * when that role is removed — a destructive footgun. `restrictOnDelete`
 * forces an admin to reassign members before a role can be deleted.
 *
 * No data backfill is performed: in development we run `migrate:fresh`,
 * and any production deploy will need a custom data-migration step
 * (lookup string → roles.id) before this migration is applied.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('organization_users', function (Blueprint $table): void {
            $table->dropColumn('role');
        });

        Schema::table('organization_users', function (Blueprint $table): void {
            $table->foreignId('role_id')
                ->after('user_id')
                ->constrained('roles')
                ->restrictOnDelete();
        });
    }

    public function down(): void
    {
        Schema::table('organization_users', function (Blueprint $table): void {
            $table->dropConstrainedForeignId('role_id');
        });

        Schema::table('organization_users', function (Blueprint $table): void {
            $table->string('role')->after('user_id');
        });
    }
};
