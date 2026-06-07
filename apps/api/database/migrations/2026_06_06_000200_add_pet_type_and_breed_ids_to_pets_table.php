<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('pets', function (Blueprint $table): void {
            $table->foreignId('pet_type_id')
                ->nullable()
                ->after('name')
                ->constrained('pet_types')
                ->nullOnDelete();

            $table->foreignId('pet_breed_id')
                ->nullable()
                ->after('pet_type_id')
                ->constrained('pet_breeds')
                ->nullOnDelete();
        });
    }

    public function down(): void
    {
        Schema::table('pets', function (Blueprint $table): void {
            $table->dropConstrainedForeignId('pet_breed_id');
            $table->dropConstrainedForeignId('pet_type_id');
        });
    }
};
