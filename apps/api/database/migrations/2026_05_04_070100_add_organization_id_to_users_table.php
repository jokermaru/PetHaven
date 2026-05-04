<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Adds `current_organization_id` to `users` — a pointer to the user's
 * currently-active tenant. Used to scope queries when a user belongs
 * to multiple organizations (CLAUDE.md > MULTI-TENANCY).
 *
 * `nullOnDelete` (NOT cascade) is intentional: a user who loses their
 * "current" org should keep their account and remain a member of any
 * other organizations they belong to. Cascading would silently delete
 * users when their active tenant is removed — the wrong semantic.
 *
 * Membership itself lives in the `organization_users` pivot table,
 * where `cascadeOnDelete` *is* correct (no membership without an org).
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table): void {
            $table->foreignId('current_organization_id')
                ->nullable()
                ->after('id')
                ->constrained('organizations')
                ->nullOnDelete();
        });
    }

    public function down(): void
    {
        Schema::table('users', function (Blueprint $table): void {
            $table->dropConstrainedForeignId('current_organization_id');
        });
    }
};
