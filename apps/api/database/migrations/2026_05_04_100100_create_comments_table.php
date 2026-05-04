<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Comments on community posts.
 *
 * `organization_id` is denormalized here (it could be derived from
 * `post.organization_id`) so the {@see \App\Tenancy\BelongsToTenant}
 * trait can scope every query without joining `posts`. CLAUDE.md is
 * explicit: "ALL business data must include `organization_id`".
 *
 * Cascade decisions:
 *  - org deleted   → all comments go (matches posts).
 *  - post deleted  → comments under it go (you can't comment on nothing).
 *  - author deleted → their comments go (no orphaned authors).
 *
 * Like {@see posts}, no `update_*` permission is defined, so comments
 * are write-once + delete. Edits are a future ticket.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('comments', function (Blueprint $table): void {
            $table->id();

            $table->foreignId('organization_id')
                ->constrained()
                ->cascadeOnDelete();

            $table->foreignId('post_id')
                ->constrained()
                ->cascadeOnDelete();

            $table->foreignId('author_user_id')
                ->constrained('users')
                ->cascadeOnDelete();

            $table->text('body');

            $table->timestamps();
            $table->softDeletes();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('comments');
    }
};
