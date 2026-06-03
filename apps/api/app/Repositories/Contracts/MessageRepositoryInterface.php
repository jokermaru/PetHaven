<?php

declare(strict_types=1);

namespace App\Repositories\Contracts;

use Illuminate\Contracts\Pagination\LengthAwarePaginator;

interface MessageRepositoryInterface extends RepositoryInterface
{
    public function paginateForConversation(int $conversationId, int $perPage = 15): LengthAwarePaginator;
}
