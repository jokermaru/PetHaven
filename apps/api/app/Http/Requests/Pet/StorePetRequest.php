<?php

declare(strict_types=1);

namespace App\Http\Requests\Pet;

use App\Enums\PetSex;
use App\Enums\PetSpecies;
use App\Tenancy\TenantManager;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

/**
 * Validation for `POST /api/v1/pets`.
 *
 * Authorization is performed by the route-level `permission:create_pet`
 * middleware (CLAUDE.md > RBAC) — the FormRequest only validates
 * input shape and tenant-aware constraints.
 *
 * Notable rules:
 *  - `owner_user_id` must reference a user who is a member of the
 *    current tenant. We check the pivot directly so the rule can't be
 *    fooled by passing a user from another organisation.
 */
class StorePetRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        $tenantId = app(TenantManager::class)->id();

        return [
            'name' => ['required', 'string', 'max:120'],
            'species' => ['required', 'string', Rule::in(PetSpecies::values())],
            'breed' => ['nullable', 'string', 'max:120'],
            'date_of_birth' => ['nullable', 'date', 'before_or_equal:today'],
            'sex' => ['nullable', 'string', Rule::in(PetSex::values())],
            'photo_url' => ['nullable', 'url', 'max:1024'],
            'notes' => ['nullable', 'string', 'max:5000'],
            'owner_user_id' => [
                'nullable',
                'integer',
                Rule::exists('organization_users', 'user_id')
                    ->where('organization_id', $tenantId),
            ],
        ];
    }
}
