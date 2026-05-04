<?php

namespace App\Models;

// use Illuminate\Contracts\Auth\MustVerifyEmail;
use App\Tenancy\TenantManager;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    /** @use HasFactory<\Database\Factories\UserFactory> */
    use HasApiTokens, HasFactory, Notifiable;

    /**
     * The attributes that are mass assignable.
     *
     * @var list<string>
     */
    protected $fillable = [
        'name',
        'email',
        'password',
        'current_organization_id',
    ];

    /**
     * The attributes that should be hidden for serialization.
     *
     * @var list<string>
     */
    protected $hidden = [
        'password',
        'remember_token',
    ];

    /**
     * Get the attributes that should be cast.
     *
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'password' => 'hashed',
        ];
    }

    /**
     * Organisations this user is a member of (CLAUDE.md > MULTI-TENANCY:
     * "Users can belong to multiple organizations").
     *
     * @return BelongsToMany<Organization>
     */
    public function organizations(): BelongsToMany
    {
        return $this->belongsToMany(Organization::class, 'organization_users')
            ->withPivot('role_id')
            ->withTimestamps();
    }

    /**
     * The organisation the user is currently acting on. Updated by a
     * "switch organisation" endpoint (future ticket); used as the
     * fallback when no `X-Organization-ID` header is present.
     *
     * @return BelongsTo<Organization, User>
     */
    public function currentOrganization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'current_organization_id');
    }

    /**
     * Membership check used by the {@see \App\Http\Middleware\ResolveTenant}
     * middleware. Hits the pivot table, never trusts client input.
     */
    public function belongsToOrganization(int $organizationId): bool
    {
        return $this->organizations()->whereKey($organizationId)->exists();
    }

    /**
     * The role this user holds inside the given organisation.
     *
     * Returns null if the user is not a member of that organisation.
     */
    public function roleInOrganization(int $organizationId): ?Role
    {
        $pivot = $this->organizations()
            ->whereKey($organizationId)
            ->first()
            ?->pivot;

        return $pivot ? Role::find($pivot->role_id) : null;
    }

    /**
     * Per-request memo of "permissions this user has in this tenant",
     * keyed by organisation id. Avoids re-querying the role+permission
     * tables on every middleware/policy check.
     *
     * @var array<int, array<int, true>>
     */
    private array $permissionCache = [];

    /**
     * Permission check (CLAUDE.md: "Use permissions, not hardcoded roles").
     *
     * Resolution order: explicit `$organization` argument → current
     * tenant resolved by the `tenant` middleware via {@see TenantManager}.
     * Returns false (not throw) when no tenant context is available —
     * keep middleware in charge of producing the right HTTP response.
     */
    public function hasPermission(string $permissionSlug, ?Organization $organization = null): bool
    {
        $organization ??= app(TenantManager::class)->get();

        if ($organization === null) {
            return false;
        }

        $orgId = $organization->id;

        if (! isset($this->permissionCache[$orgId])) {
            $role = $this->roleInOrganization($orgId);

            if ($role === null) {
                $this->permissionCache[$orgId] = [];

                return false;
            }

            $this->permissionCache[$orgId] = $role
                ->permissions()
                ->pluck('slug')
                ->flip()
                ->map(fn () => true)
                ->all();
        }

        return isset($this->permissionCache[$orgId][$permissionSlug]);
    }
}
