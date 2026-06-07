<?php

declare(strict_types=1);

namespace App\Rules;

use App\Models\UserProfile;
use Closure;
use Illuminate\Contracts\Validation\ValidationRule;

class UserPersona implements ValidationRule
{
    public function validate(string $attribute, mixed $value, Closure $fail): void
    {
        if (! is_string($value) || ! in_array($value, UserProfile::TYPES, true)) {
            $fail('The selected persona is invalid.');
        }
    }
}
