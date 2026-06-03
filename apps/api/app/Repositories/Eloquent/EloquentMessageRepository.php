<?php

declare(strict_types=1);

namespace App\Repositories\Eloquent;

use App\Models\Message;
use App\Repositories\BaseRepository;
use App\Repositories\Contracts\MessageRepositoryInterface;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;

class EloquentMessageRepository extends BaseRepository implements MessageRepositoryInterface
{
    protected function model(): string
    {
        return Message::class;
    }

    public function paginateForConversation(int $conversationId, int $perPage = 15): LengthAwarePaginator
    {
        return $this->newQuery()
            ->where('conversation_id', $conversationId)
            ->with('sender')
            ->oldest('sent_at')
            ->paginate($perPage);
    }
}
