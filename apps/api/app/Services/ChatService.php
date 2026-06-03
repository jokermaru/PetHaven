<?php

declare(strict_types=1);

namespace App\Services;

use App\Events\MessageSent;
use App\Models\Conversation;
use App\Models\Message;
use App\Models\User;
use App\Repositories\Contracts\ConversationRepositoryInterface;
use App\Repositories\Contracts\MessageRepositoryInterface;
use App\Tenancy\TenantManager;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;
use Symfony\Component\HttpKernel\Exception\NotFoundHttpException;

class ChatService extends BaseService
{
    public function __construct(
        private readonly ConversationRepositoryInterface $conversations,
        private readonly MessageRepositoryInterface $messages,
        private readonly TenantManager $tenant,
    ) {
    }

    public function paginateConversations(User $user, int $perPage = 15): LengthAwarePaginator
    {
        return $this->conversations->paginateForUser($user, $perPage);
    }

    /**
     * @param  list<int>  $participantUserIds
     */
    public function createConversation(array $participantUserIds, User $creator, ?string $initialMessage = null): Conversation
    {
        return DB::transaction(function () use ($participantUserIds, $creator, $initialMessage): Conversation {
            $organizationId = $this->tenant->id();

            if ($organizationId === null) {
                throw ValidationException::withMessages([
                    'organization_id' => ['No organization context for this request.'],
                ]);
            }

            $participantUserIds = array_values(array_unique([
                $creator->id,
                ...$participantUserIds,
            ]));

            $validParticipantCount = DB::table('organization_users')
                ->where('organization_id', $organizationId)
                ->whereIn('user_id', $participantUserIds)
                ->count();

            if ($validParticipantCount !== count($participantUserIds)) {
                throw ValidationException::withMessages([
                    'participant_user_ids' => ['All participants must belong to the current organization.'],
                ]);
            }

            /** @var Conversation $conversation */
            $conversation = $this->conversations->create([
                'created_by_user_id' => $creator->id,
            ]);

            $conversation->participants()->sync(
                collect($participantUserIds)
                    ->mapWithKeys(fn (int $userId): array => [
                        $userId => ['organization_id' => $organizationId],
                    ])
                    ->all()
            );

            if ($initialMessage !== null && $initialMessage !== '') {
                $this->sendMessage($conversation->id, $creator, $initialMessage);
            }

            return $conversation->load(['participants', 'messages.sender']);
        });
    }

    public function paginateMessages(int $conversationId, User $user, int $perPage = 15): LengthAwarePaginator
    {
        $conversation = $this->conversations->findForParticipant($conversationId, $user);

        if ($conversation === null) {
            throw new NotFoundHttpException();
        }

        return $this->messages->paginateForConversation($conversation->id, $perPage);
    }

    public function sendMessage(int $conversationId, User $sender, string $body): Message
    {
        return DB::transaction(function () use ($conversationId, $sender, $body): Message {
            $conversation = $this->conversations->findForParticipant($conversationId, $sender);

            if ($conversation === null) {
                throw new NotFoundHttpException();
            }

            /** @var Message $message */
            $message = $this->messages->create([
                'conversation_id' => $conversation->id,
                'sender_user_id' => $sender->id,
                'body' => $body,
                'sent_at' => now(),
            ]);

            $message->load('sender');
            event(new MessageSent($message));

            return $message;
        });
    }
}
