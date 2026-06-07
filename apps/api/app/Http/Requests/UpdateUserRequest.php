<?php

declare(strict_types=1);

namespace App\Http\Requests;

use App\Rules\UserPersona;
use App\Rules\Username;
use App\Support\UsernameNormalizer;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

/**
 * Validation for PATCH /api/users/{user}.
 */
class UpdateUserRequest extends FormRequest
{
    public function authorize(): bool
    {
        return (int) $this->route('user') === $this->user()?->id;
    }

    /**
     * @return array<string, mixed>
     */
    protected function prepareForValidation(): void
    {
        if ($this->has('username')) {
            $this->merge([
                'username' => UsernameNormalizer::normalize($this->input('username')),
            ]);
        }
    }

    public function rules(): array
    {
        $userId = $this->route('user');

        return [
            'name' => ['sometimes', 'string', 'max:255'],
            'username' => [
                'sometimes',
                'string',
                'max:30',
                new Username(),
                Rule::unique('users', 'username')->ignore($userId),
            ],
            'email' => [
                'sometimes',
                'email',
                'max:255',
                Rule::unique('users', 'email')->ignore($userId),
            ],
            'personas' => ['sometimes', 'array', 'min:1'],
            'personas.*' => ['required', 'string', new UserPersona()],
            'date_of_birth' => ['sometimes', 'nullable', 'date', 'before_or_equal:today'],
        ];
    }
}
