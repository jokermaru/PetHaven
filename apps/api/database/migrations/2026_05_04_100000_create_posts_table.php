<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Community-feed posts (CLAUDE.md > MULTI-TENANCY: every post lives in
 * exactly one organization).
 *
 * Schema decisions:
 *  - `organization_id` and `author_user_id` cascadeOnDelete per CLAUDE.md
 *    > DATABASE RULES. Both auto-indexed via `constrained()`.
 *  - `title` is optional — short-form posts are valid. `body` is required.
 *  - **No `update_post` permission** is defined in CLAUDE.md > RBAC, so
 *    posts are intentionally write-once + delete (Twitter-style). Edit
 *    history is a future ticket and will need its own migration +
 *    permission slug.
 *  - `softDeletes()` so a moderator action is recoverable and so the
 *    associated comments don't lose their thread context immediately.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('posts', function (Blueprint $table): void {
            $table->id();

            $table->foreignId('organization_id')
                ->constrained()
                ->cascadeOnDelete();

            $table->foreignId('author_user_id')
                ->constrained('users')
                ->cascadeOnDelete();

            $table->string('title', 200)->nullable();
            $table->text('body');

            $table->timestamps();
            $table->softDeletes();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('posts');
    }
};
