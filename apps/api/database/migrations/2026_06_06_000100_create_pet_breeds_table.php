<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('pet_breeds', function (Blueprint $table): void {
            $table->id();
            $table->foreignId('pet_type_id')
                ->constrained('pet_types')
                ->cascadeOnDelete();
            $table->string('name', 120);
            $table->timestamps();

            $table->unique(['pet_type_id', 'name']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('pet_breeds');
    }
};
