<?php

declare(strict_types=1);

namespace App\Http\Requests\Pet;

use App\Enums\PetSex;
use App\Tenancy\TenantManager;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

/**
 * Validation for `PATCH /api/v1/pets/{pet}`.
 *
 * Mirrors {@see StorePetRequest} but every field is optional (PATCH
 * semantics). Transferring ownership is allowed — the new owner must
 * still be a member of the current tenant.
 */
class UpdatePetRequest extends FormRequest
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
        $organizationId = app(TenantManager::class)->id();

        return [
            'name' => ['sometimes', 'string', 'max:120'],
            'pet_type_id' => ['sometimes', 'integer', Rule::exists('pet_types', 'id')],
            'pet_breed_id' => [
                'sometimes',
                'nullable',
                'integer',
                Rule::exists('pet_breeds', 'id')
                    ->where('pet_type_id', (int) $this->input('pet_type_id')),
            ],
            'date_of_birth' => ['sometimes', 'nullable', 'date', 'before_or_equal:today'],
            'sex' => ['sometimes', 'nullable', 'string', Rule::in(PetSex::values())],
            'photo_url' => ['sometimes', 'nullable', 'url', 'max:1024'],
            'notes' => ['sometimes', 'nullable', 'string', 'max:5000'],
            'owner_user_id' => [
                'sometimes',
                'integer',
                Rule::exists('organization_users', 'user_id')
                    ->where('organization_id', $organizationId),
            ],
        ];
    }
}
