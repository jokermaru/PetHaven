<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * The first real tenant-owned aggregate (CLAUDE.md > MULTI-TENANCY:
 * "ALL business data must include `organization_id`").
 *
 * Schema decisions:
 *  - `organization_id` cascadeOnDelete — removing a tenant removes its pets.
 *  - `owner_user_id`   cascadeOnDelete — pets disappear with their owner.
 *    (Multi-owner scenarios — e.g. shared custody, breeding partners —
 *    will use a future `pet_user` pivot table, not this column.)
 *  - `species` and `sex` stored as strings, not MySQL ENUMs. The set is
 *    enforced application-side via {@see \App\Enums\PetSpecies} and
 *    {@see \App\Enums\PetSex} (CLAUDE.md > DATABASE RULES: "No
 *    duplicated business logic in DB"). Adding a species is a one-line
 *    PHP change rather than a migration.
 *  - `softDeletes()` because pet records are emotionally significant
 *    and should be recoverable from accidental deletion.
 *  - Both foreign keys auto-index via `constrained()` (Laravel 9+),
 *    matching CLAUDE.md > DATABASE RULES: "Index all foreign keys".
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('pets', function (Blueprint $table): void {
            $table->id();

            $table->foreignId('organization_id')
                ->constrained()
                ->cascadeOnDelete();

            $table->foreignId('owner_user_id')
                ->constrained('users')
                ->cascadeOnDelete();

            $table->string('name', 120);
            $table->string('species', 32);
            $table->string('breed', 120)->nullable();
            $table->date('date_of_birth')->nullable();
            $table->string('sex', 16)->default('unknown');
            $table->string('photo_url', 1024)->nullable();
            $table->text('notes')->nullable();

            $table->timestamps();
            $table->softDeletes();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('pets');
    }
};
