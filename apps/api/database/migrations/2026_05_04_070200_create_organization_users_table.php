<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Pivot for the many-to-many relationship between users and
 * organizations (CLAUDE.md: "Users can belong to multiple organizations").
 *
 * `role` is stored as a string here; the application layer maps roles
 * (owner, vet, breeder, admin) to fine-grained permissions per
 * CLAUDE.md > RBAC ("Use permissions, not hardcoded roles"). Using a
 * string (rather than a MySQL ENUM) lets new roles be added without a
 * migration.
 *
 * Both FKs cascadeOnDelete: a removed user has no memberships, and a
 * removed organization has no members.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('organization_users', function (Blueprint $table): void {
            $table->id();
            $table->foreignId('organization_id')
                ->constrained()
                ->cascadeOnDelete();
            $table->foreignId('user_id')
                ->constrained()
                ->cascadeOnDelete();
            $table->string('role');
            $table->timestamps();

            // A user holds at most one role per organization.
            $table->unique(['organization_id', 'user_id']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('organization_users');
    }
};
