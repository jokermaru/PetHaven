<?php

declare(strict_types=1);

namespace App\Http\Requests\Pet;

use Illuminate\Foundation\Http\FormRequest;

class UploadPetPhotoRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user() !== null;
    }

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        $maxKb = (int) config('avatars.max_upload_kb', 5120);

        return [
            'photo' => ['required', 'image', 'mimes:jpg,jpeg,png,webp', "max:{$maxKb}"],
        ];
    }
}
