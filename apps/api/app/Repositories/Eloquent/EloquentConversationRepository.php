<?php

declare(strict_types=1);

namespace App\Repositories\Eloquent;

use App\Models\Conversation;
use App\Models\User;
use App\Repositories\BaseRepository;
use App\Repositories\Contracts\ConversationRepositoryInterface;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;

class EloquentConversationRepository extends BaseRepository implements ConversationRepositoryInterface
{
    protected function model(): string
    {
        return Conversation::class;
    }

    public function paginateForUser(User $user, int $perPage = 15): LengthAwarePaginator
    {
        return $this->newQuery()
            ->whereHas('participants', fn ($query) => $query->whereKey($user->id))
            ->with(['participants', 'messages' => fn ($query) => $query->latest('sent_at')->limit(1)])
            ->latest()
            ->paginate($perPage);
    }

    public function findForParticipant(int $id, User $user): ?Conversation
    {
        /** @var Conversation|null $conversation */
        $conversation = $this->newQuery()
            ->whereKey($id)
            ->whereHas('participants', fn ($query) => $query->whereKey($user->id))
            ->with('participants')
            ->first();

        return $conversation;
    }
}
