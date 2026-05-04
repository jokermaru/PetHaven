<?php

declare(strict_types=1);

namespace App\Models;

use App\Enums\PetSex;
use App\Enums\PetSpecies;
use App\Tenancy\BelongsToTenant;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\SoftDeletes;

/**
 * Pet — the canonical tenant-owned aggregate in PetHaven.
 *
 * Multi-tenancy: the {@see BelongsToTenant} trait
 *   1. adds a `tenant` global scope filtering every query by
 *      `organization_id` of the request-scoped tenant, and
 *   2. auto-fills `organization_id` on creation,
 * so callers in a tenant context never have to think about it. To
 * cross tenants in a job/admin task, opt out explicitly via
 * `Pet::withoutGlobalScope('tenant')`.
 */
class Pet extends Model
{
    /** @use HasFactory<\Database\Factories\PetFactory> */
    use BelongsToTenant, HasFactory, SoftDeletes;

    /** @var list<string> */
    protected $fillable = [
        'organization_id',
        'owner_user_id',
        'name',
        'species',
        'breed',
        'date_of_birth',
        'sex',
        'photo_url',
        'notes',
    ];

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'date_of_birth' => 'date',
            'species' => PetSpecies::class,
            'sex' => PetSex::class,
        ];
    }

    /**
     * The user who owns this pet (the human, not the tenant).
     *
     * @return BelongsTo<User, static>
     */
    public function owner(): BelongsTo
    {
        return $this->belongsTo(User::class, 'owner_user_id');
    }
}
