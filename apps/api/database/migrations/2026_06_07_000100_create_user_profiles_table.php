<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('user_profiles', function (Blueprint $table): void {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->string('profile_type', 32);
            $table->timestamps();

            $table->unique(['user_id', 'profile_type']);
            $table->index('profile_type');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('user_profiles');
    }
};
