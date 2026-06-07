<?php

declare(strict_types=1);

namespace App\Support;

final class UsernameNormalizer
{
    public static function normalize(?string $value): ?string
    {
        if ($value === null) {
            return null;
        }

        $normalized = ltrim(strtolower(trim($value)), '@');

        return $normalized === '' ? null : $normalized;
    }
}
