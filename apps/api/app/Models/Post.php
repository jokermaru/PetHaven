<?php

declare(strict_types=1);

namespace App\Models;

use App\Tenancy\BelongsToTenant;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;

/**
 * Community-feed post.
 *
 * Tenant-scoped via {@see BelongsToTenant} (auto-filtered reads,
 * auto-filled `organization_id` on insert). Posts are write-once +
 * delete — no editing endpoint exists, see migration docblock.
 */
class Post extends Model
{
    /** @use HasFactory<\Database\Factories\PostFactory> */
    use BelongsToTenant, HasFactory, SoftDeletes;

    /** @var list<string> */
    protected $fillable = [
        'organization_id',
        'author_user_id',
        'title',
        'body',
    ];

    /**
     * @return BelongsTo<User, static>
     */
    public function author(): BelongsTo
    {
        return $this->belongsTo(User::class, 'author_user_id');
    }

    /**
     * @return HasMany<Comment>
     */
    public function comments(): HasMany
    {
        return $this->hasMany(Comment::class);
    }
}
