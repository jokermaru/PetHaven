<?php

declare(strict_types=1);

namespace App\Repositories\Eloquent;

use App\Models\Pet;
use App\Repositories\BaseRepository;
use App\Repositories\Contracts\PetRepositoryInterface;
use Illuminate\Database\Eloquent\Builder;

class EloquentPetRepository extends BaseRepository implements PetRepositoryInterface
{
    protected function model(): string
    {
        return Pet::class;
    }

    protected function newQuery(): Builder
    {
        return parent::newQuery()->with(['petType', 'petBreed']);
    }
}
