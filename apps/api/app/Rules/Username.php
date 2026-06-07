<?php

declare(strict_types=1);

namespace App\Rules;

use Closure;
use Illuminate\Contracts\Validation\ValidationRule;

class Username implements ValidationRule
{
    public function validate(string $attribute, mixed $value, Closure $fail): void
    {
        if (! is_string($value)) {
            $fail('The username must be a string.');

            return;
        }

        $username = ltrim(strtolower(trim($value)), '@');

        if (strlen($username) < 3 || strlen($username) > 30) {
            $fail('The username must be between 3 and 30 characters.');

            return;
        }

        if (str_contains($username, '..')) {
            $fail('The username cannot contain consecutive periods.');

            return;
        }

        if (! preg_match('/^[a-z0-9](?:[a-z0-9._]*[a-z0-9])?$/', $username)) {
            $fail('The username may only contain letters, numbers, periods, and underscores.');
        }
    }
}
