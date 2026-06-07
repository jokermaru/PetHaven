<?php

declare(strict_types=1);

namespace App\Models;

use App\Enums\PetSex;
use App\Enums\PetSpecies;
use App\Tenancy\BelongsToTenant;
use Database\Factories\PetFactory;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\SoftDeletes;

class Pet extends Model
{
    /** @use HasFactory<PetFactory> */
    use BelongsToTenant, HasFactory, SoftDeletes;

    /** @var list<string> */
    protected $fillable = [
        'organization_id',
        'owner_user_id',
        'name',
        'pet_type_id',
        'pet_breed_id',
        'species',
        'breed',
        'date_of_birth',
        'sex',
        'photo_url',
        'notes',
    ];

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'date_of_birth' => 'date',
            'species' => PetSpecies::class,
            'sex' => PetSex::class,
        ];
    }

    /**
     * @return BelongsTo<User, static>
     */
    public function owner(): BelongsTo
    {
        return $this->belongsTo(User::class, 'owner_user_id');
    }

    /**
     * @return BelongsTo<PetType, static>
     */
    public function petType(): BelongsTo
    {
        return $this->belongsTo(PetType::class);
    }

    /**
     * @return BelongsTo<PetBreed, static>
     */
    public function petBreed(): BelongsTo
    {
        return $this->belongsTo(PetBreed::class);
    }
}
