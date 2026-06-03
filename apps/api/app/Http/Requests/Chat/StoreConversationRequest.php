<?php

declare(strict_types=1);

namespace App\Http\Requests\Chat;

use Illuminate\Foundation\Http\FormRequest;

class StoreConversationRequest extends FormRequest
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
        return [
            'participant_user_ids' => ['required', 'array', 'min:1', 'max:20'],
            'participant_user_ids.*' => ['integer', 'distinct', 'exists:users,id'],
            'initial_message' => ['nullable', 'string', 'min:1', 'max:5000'],
        ];
    }
}
