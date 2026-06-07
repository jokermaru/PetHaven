<?php

declare(strict_types=1);

namespace App\Http\Requests\Chat;

use App\Rules\Username;
use App\Support\UsernameNormalizer;
use Illuminate\Foundation\Http\FormRequest;

class StoreChatContactRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    protected function prepareForValidation(): void
    {
        if ($this->has('username')) {
            $this->merge([
                'username' => UsernameNormalizer::normalize($this->input('username')),
            ]);
        }
    }

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            'username' => ['required', 'string', 'max:30', new Username()],
        ];
    }
}
