<?php

declare(strict_types=1);

namespace App\Http\Requests\Post;

use Illuminate\Foundation\Http\FormRequest;

/**
 * Validation for `POST /api/v1/posts`.
 *
 * Authorisation lives on the route (`permission:create_post`).
 * `author_user_id` and `organization_id` are NOT accepted from the
 * client — they're set server-side from the acting user and the
 * resolved tenant respectively.
 */
class StorePostRequest extends FormRequest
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
            'title' => ['nullable', 'string', 'max:200'],
            'body' => ['required', 'string', 'min:1', 'max:10000'],
        ];
    }
}
