<?php

declare(strict_types=1);

namespace App\Http\Requests\Auth;

use App\Rules\UserPersona;
use App\Rules\Username;
use App\Support\UsernameNormalizer;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rules\Password;

class RegisterRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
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
        return [
            'name' => ['required', 'string', 'max:255'],
            'username' => ['required', 'string', 'max:30', new Username(), 'unique:users,username'],
            'personas' => ['required', 'array', 'min:1'],
            'personas.*' => ['required', 'string', new UserPersona()],
            'email' => ['required', 'email', 'max:255', 'unique:users,email'],
            'password' => ['required', 'confirmed', Password::min(8)],
            'device_name' => ['sometimes', 'string', 'max:100'],
            'date_of_birth' => ['sometimes', 'nullable', 'date', 'before_or_equal:today'],
        ];
    }
}
