<?php

declare(strict_types=1);

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class PetBreed extends Model
{
    /** @var list<string> */
    protected $fillable = [
        'pet_type_id',
        'name',
    ];

    /**
     * @return BelongsTo<PetType, static>
     */
    public function petType(): BelongsTo
    {
        return $this->belongsTo(PetType::class);
    }
}
