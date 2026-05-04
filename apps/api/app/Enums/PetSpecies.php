<?php

declare(strict_types=1);

namespace App\Enums;

/**
 * Closed set of supported species.
 *
 * Persisted as a string column on `pets.species` (CLAUDE.md > DATABASE
 * RULES: "No business logic in DB" — we don't lock the schema with a
 * MySQL ENUM). Authoritative validation happens here and in
 * {@see \App\Http\Requests\Pet\StorePetRequest}.
 */
enum PetSpecies: string
{
    case Dog = 'dog';
    case Cat = 'cat';
    case Bird = 'bird';
    case Rabbit = 'rabbit';
    case Reptile = 'reptile';
    case Fish = 'fish';
    case Other = 'other';

    /** @return list<string> */
    public static function values(): array
    {
        return array_map(static fn (self $c): string => $c->value, self::cases());
    }
}
