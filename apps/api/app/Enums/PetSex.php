<?php

declare(strict_types=1);

namespace App\Enums;

/**
 * Biological sex of a pet. Stored as a string on `pets.sex`.
 * `Unknown` is the default for newly-imported animals whose sex
 * hasn't been recorded yet.
 */
enum PetSex: string
{
    case Male = 'male';
    case Female = 'female';
    case Unknown = 'unknown';

    /** @return list<string> */
    public static function values(): array
    {
        return array_map(static fn (self $c): string => $c->value, self::cases());
    }
}
