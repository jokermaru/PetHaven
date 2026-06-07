<?php

declare(strict_types=1);

namespace App\Http\Requests\Pet;

use App\Enums\PetSex;
use App\Tenancy\TenantManager;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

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
        $organizationId = app(TenantManager::class)->id();

        return [
            'name' => ['required', 'string', 'max:120'],
            'pet_type_id' => ['required', 'integer', Rule::exists('pet_types', 'id')],
            'pet_breed_id' => [
                'nullable',
                'integer',
                Rule::exists('pet_breeds', 'id')
                    ->where('pet_type_id', (int) $this->input('pet_type_id')),
            ],
            'date_of_birth' => ['nullable', 'date', 'before_or_equal:today'],
            'sex' => ['nullable', 'string', Rule::in(PetSex::values())],
            'photo_url' => ['nullable', 'url', 'max:1024'],
            'notes' => ['nullable', 'string', 'max:5000'],
            'owner_user_id' => [
                'nullable',
                'integer',
                Rule::exists('organization_users', 'user_id')
                    ->where('organization_id', $organizationId),
            ],
        ];
    }
}
