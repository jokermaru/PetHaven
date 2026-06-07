<?php

declare(strict_types=1);

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class PetType extends Model
{
    /** @var list<string> */
    protected $fillable = [
        'name',
    ];

    /**
     * @return HasMany<PetBreed, static>
     */
    public function breeds(): HasMany
    {
        return $this->hasMany(PetBreed::class);
    }
}
