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
        return $this->participantQuery()
            ->whereHas('participants', fn ($query) => $query->whereKey($user->id))
            ->with(['participants', 'messages' => fn ($query) => $query->latest('sent_at')->limit(1)])
            ->latest()
            ->paginate($perPage);
    }

    public function findForParticipant(int $id, User $user): ?Conversation
    {
        /** @var Conversation|null $conversation */
        $conversation = $this->participantQuery()
            ->whereKey($id)
            ->whereHas('participants', fn ($query) => $query->whereKey($user->id))
            ->with('participants')
            ->first();

        return $conversation;
    }

    public function findDirectBetweenUsers(User $user, User $contact): ?Conversation
    {
        $candidates = $this->participantQuery()
            ->whereHas('participants', fn ($query) => $query->whereKey($user->id))
            ->whereHas('participants', fn ($query) => $query->whereKey($contact->id))
            ->with([
                'participants.profiles',
                'messages' => fn ($query) => $query->latest('sent_at')->limit(1),
            ])
            ->get();

        /** @var Conversation|null $conversation */
        $conversation = $candidates->first(
            fn (Conversation $conversation): bool => $conversation->participants->count() === 2,
        );

        return $conversation;
    }

    /**
     * Participant-scoped reads bypass the tenant global scope so direct
     * messages can span organizations while still belonging to one org row.
     */
    private function participantQuery(): \Illuminate\Database\Eloquent\Builder
    {
        return Conversation::query()->withoutGlobalScope('tenant');
    }
}
