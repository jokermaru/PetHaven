<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Permissions are also global (CLAUDE.md lists six: create_pet,
 * update_pet, delete_pet, create_post, delete_post, manage_users).
 * Application code checks permissions (`$user->hasPermission(...)`),
 * never hardcoded role names — per CLAUDE.md > RBAC.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('permissions', function (Blueprint $table): void {
            $table->id();
            $table->string('slug')->unique();
            $table->string('name');
            $table->string('description')->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('permissions');
    }
};
