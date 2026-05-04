<?php

declare(strict_types=1);

namespace App\Models;

use App\Tenancy\BelongsToTenant;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\SoftDeletes;

/**
 * A comment on a {@see Post}.
 *
 * Tenant-scoped via {@see BelongsToTenant}. Each comment also belongs
 * to a post; the controller/service layer verifies the comment in the
 * URL actually lives under the post in the URL (defense against URL
 * tampering — `/posts/1/comments/999` where comment 999 belongs to
 * post 2 returns 404).
 */
class Comment extends Model
{
    /** @use HasFactory<\Database\Factories\CommentFactory> */
    use BelongsToTenant, HasFactory, SoftDeletes;

    /** @var list<string> */
    protected $fillable = [
        'organization_id',
        'post_id',
        'author_user_id',
        'body',
    ];

    /**
     * @return BelongsTo<Post, static>
     */
    public function post(): BelongsTo
    {
        return $this->belongsTo(Post::class);
    }

    /**
     * @return BelongsTo<User, static>
     */
    public function author(): BelongsTo
    {
        return $this->belongsTo(User::class, 'author_user_id');
    }
}
