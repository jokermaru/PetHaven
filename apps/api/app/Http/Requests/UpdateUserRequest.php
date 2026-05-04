<?php

declare(strict_types=1);

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

/**
 * Validation for PATCH /api/users/{user}.
 *
 * Per CLAUDE.md, all input is validated server-side. Authorization is
 * enforced separately via policies (added in a later ticket); for now
 * this just shapes and validates the payload, keeping the controller thin.
 */
class UpdateUserRequest extends FormRequest
{
    public function authorize(): bool
    {
        // Replaced with a policy check (e.g. `$this->user()->can('update', $target)`)
        // once auth + policies land. Default-deny is set elsewhere; allow until then.
        return true;
    }

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        $userId = $this->route('user');

        return [
            'name' => ['sometimes', 'string', 'max:255'],
            'email' => [
                'sometimes',
                'email',
                'max:255',
                Rule::unique('users', 'email')->ignore($userId),
            ],
            'password' => ['sometimes', 'string', 'min:8'],
        ];
    }
}
