<?php

declare(strict_types=1);

namespace App\Services;

use App\Events\MessageSent;
use App\Events\UserTyping;
use App\Models\Conversation;
use App\Models\Message;
use App\Models\User;
use App\Repositories\Contracts\ConversationRepositoryInterface;
use App\Repositories\Contracts\MessageRepositoryInterface;
use App\Support\UsernameNormalizer;
use App\Tenancy\TenantManager;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;
use Symfony\Component\HttpKernel\Exception\NotFoundHttpException;

class ChatService extends BaseService
{
    public function __construct(
        private readonly ConversationRepositoryInterface $conversations,
        private readonly MessageRepositoryInterface $messages,
        private readonly TenantManager $tenant,
    ) {}

    public function paginateConversations(User $user, int $perPage = 15): LengthAwarePaginator
    {
        return $this->conversations
            ->paginateForUser($user, $perPage)
            ->through(function (Conversation $conversation) use ($user): Conversation {
                $unreadCount = $this->conversationUnreadCountFor($conversation, $user);
                $conversation->setAttribute('unread_count_for_viewer', $unreadCount);
                $conversation->setAttribute(
                    'has_unread_for_viewer',
                    $unreadCount > 0,
                );

                return $conversation;
            });
    }

    public function getConversationForParticipant(int $conversationId, User $user): Conversation
    {
        $conversation = $this->conversations->findForParticipant($conversationId, $user);

        if ($conversation === null) {
            throw new NotFoundHttpException();
        }

        $conversation->load([
            'participants.profiles',
            'messages' => $this->latestMessageConstraint(),
        ]);
        $unreadCount = $this->conversationUnreadCountFor($conversation, $user);
        $conversation->setAttribute('unread_count_for_viewer', $unreadCount);
        $conversation->setAttribute('has_unread_for_viewer', $unreadCount > 0);

        return $conversation;
    }

    /**
     * @return list<array{
     *     conversation_id: int,
     *     user: User,
     *     added_at: \Illuminate\Support\Carbon|null,
     *     last_active_at: \Illuminate\Support\Carbon|null,
     * }>
     */
    public function listContacts(User $user, string $sort = 'active'): array
    {
        $conversations = Conversation::query()
            ->whereHas('participants', fn ($query) => $query->whereKey($user->id))
            ->with([
                'participants.profiles',
                'messages' => $this->latestMessageConstraint(),
            ])
            ->get();

        /** @var array<int, array{conversation_id: int, user: User, added_at: \Illuminate\Support\Carbon|null, last_active_at: \Illuminate\Support\Carbon|null}> $contacts */
        $contacts = [];

        foreach ($conversations as $conversation) {
            $other = $conversation->participants->first(
                fn (User $participant): bool => $participant->id !== $user->id,
            );

            if ($other === null) {
                continue;
            }

            $lastActiveAt = $conversation->messages->first()?->sent_at;
            $addedAt = $conversation->participants
                ->firstWhere('id', $user->id)
                ?->pivot
                ?->created_at ?? $conversation->created_at;

            $existing = $contacts[$other->id] ?? null;

            if ($existing === null) {
                $contacts[$other->id] = [
                    'conversation_id' => $conversation->id,
                    'user' => $other,
                    'added_at' => $addedAt,
                    'last_active_at' => $lastActiveAt,
                ];

                continue;
            }

            $existingActive = $existing['last_active_at'];
            $shouldReplace = $lastActiveAt !== null
                && ($existingActive === null || $lastActiveAt->gt($existingActive));

            if ($shouldReplace) {
                $contacts[$other->id] = [
                    'conversation_id' => $conversation->id,
                    'user' => $other,
                    'added_at' => $addedAt,
                    'last_active_at' => $lastActiveAt,
                ];
            }
        }

        $values = array_values($contacts);

        usort(
            $values,
            function (array $left, array $right) use ($sort): int {
                if ($sort === 'added') {
                    return ($right['added_at']?->getTimestamp() ?? 0)
                        <=> ($left['added_at']?->getTimestamp() ?? 0);
                }

                $leftActive = $left['last_active_at']?->getTimestamp() ?? 0;
                $rightActive = $right['last_active_at']?->getTimestamp() ?? 0;

                if ($leftActive !== $rightActive) {
                    return $rightActive <=> $leftActive;
                }

                return ($right['added_at']?->getTimestamp() ?? 0)
                    <=> ($left['added_at']?->getTimestamp() ?? 0);
            },
        );

        return $values;
    }

    /**
     * @return array{
     *     conversation_id: int,
     *     user: User,
     *     added_at: \Illuminate\Support\Carbon|null,
     *     last_active_at: \Illuminate\Support\Carbon|null,
     * }
     */
    public function addContactByUsername(User $user, string $username): array
    {
        $organizationId = $this->requireOrganizationId();
        $normalized = UsernameNormalizer::normalize($username);

        if ($normalized === null) {
            throw ValidationException::withMessages([
                'username' => ['The username field is required.'],
            ]);
        }

        /** @var User|null $contactUser */
        $contactUser = User::query()
            ->where('username', $normalized)
            ->with('profiles')
            ->first();

        if ($contactUser === null) {
            throw ValidationException::withMessages([
                'username' => ['No user with that username was found.'],
            ]);
        }

        if ($contactUser->id === $user->id) {
            throw ValidationException::withMessages([
                'username' => ['You cannot add yourself as a contact.'],
            ]);
        }

        $conversation = $this->conversations->findDirectBetweenUsers($user, $contactUser)
            ?? $this->createDirectContactConversation($user, $contactUser);

        $addedAt = $conversation->participants
            ->firstWhere('id', $user->id)
            ?->pivot
            ?->created_at ?? $conversation->created_at;

        return [
            'conversation_id' => $conversation->id,
            'user' => $contactUser,
            'added_at' => $addedAt,
            'last_active_at' => $conversation->messages->first()?->sent_at,
        ];
    }

    /**
     * @return list<User>
     */
    public function searchContactSuggestions(User $user, string $query, int $limit = 8): array
    {
        $normalized = UsernameNormalizer::normalize($query);

        if ($normalized === null || strlen($normalized) < 2) {
            return [];
        }

        return User::query()
            ->whereNotNull('username')
            ->where('username', 'like', $normalized.'%')
            ->whereKeyNot($user->id)
            ->orderBy('username')
            ->limit(max(1, min($limit, 20)))
            ->with('profiles')
            ->get()
            ->all();
    }

    public function createDirectContactConversation(
        User $creator,
        User $contact,
    ): Conversation {
        $organizationId = $this->resolveDirectConversationOrganizationId($creator, $contact);

        return DB::transaction(function () use ($creator, $contact, $organizationId): Conversation {
            /** @var Conversation $conversation */
            $conversation = $this->conversations->create([
                'organization_id' => $organizationId,
                'created_by_user_id' => $creator->id,
            ]);

            $conversation->participants()->sync([
                $creator->id => ['organization_id' => $organizationId],
                $contact->id => ['organization_id' => $organizationId],
            ]);

            return $conversation->load([
                'participants.profiles',
                'messages' => $this->latestMessageConstraint(),
            ]);
        });
    }

    /**
     * @param  list<int>  $participantUserIds
     */
    public function createConversation(
        array $participantUserIds,
        User $creator,
        ?string $initialMessage = null,
    ): Conversation {
        $organizationId = $this->requireOrganizationId();

        return DB::transaction(function () use (
            $participantUserIds,
            $creator,
            $organizationId,
            $initialMessage,
        ): Conversation {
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

            return $conversation->load([
                'participants.profiles',
                'messages.sender.profiles',
            ]);
        });
    }

    public function paginateMessages(int $conversationId, User $user, int $perPage = 15): LengthAwarePaginator
    {
        $conversation = $this->conversations->findForParticipant($conversationId, $user);

        if ($conversation === null) {
            throw new NotFoundHttpException();
        }

        $this->markConversationAsRead($conversation->id, $user);

        return $this->messages->paginateForConversation($conversation->id, $perPage);
    }

    public function markConversationAsRead(int $conversationId, User $user): void
    {
        $conversation = $this->conversations->findForParticipant($conversationId, $user);

        if ($conversation === null) {
            throw new NotFoundHttpException();
        }

        $conversation->participants()->updateExistingPivot($user->id, [
            'last_read_at' => now(),
        ]);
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
                'organization_id' => $conversation->organization_id,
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

    public function broadcastTyping(int $conversationId, User $user, bool $isTyping): void
    {
        $conversation = $this->conversations->findForParticipant($conversationId, $user);

        if ($conversation === null) {
            throw new NotFoundHttpException();
        }

        $cacheKey = $this->typingCacheKey($conversation->id, $user->id);

        if ($isTyping) {
            Cache::put($cacheKey, true, now()->addSeconds(5));
        } else {
            Cache::forget($cacheKey);
        }

        event(new UserTyping($conversation->id, $user, $isTyping));
    }

    /**
     * @return list<int>
     */
    public function listTypingUserIds(int $conversationId, User $user): array
    {
        $conversation = $this->conversations->findForParticipant($conversationId, $user);

        if ($conversation === null) {
            throw new NotFoundHttpException();
        }

        $participantIds = DB::table('conversation_participants')
            ->where('conversation_id', $conversation->id)
            ->where('user_id', '!=', $user->id)
            ->pluck('user_id')
            ->map(fn ($id): int => (int) $id)
            ->all();

        return array_values(array_filter(
            $participantIds,
            fn (int $participantId): bool => Cache::has(
                $this->typingCacheKey($conversation->id, $participantId),
            ),
        ));
    }

    private function typingCacheKey(int $conversationId, int $userId): string
    {
        return "chat:typing:{$conversationId}:{$userId}";
    }

    private function requireOrganizationId(): int
    {
        $organizationId = $this->tenant->id();

        if ($organizationId === null) {
            throw ValidationException::withMessages([
                'organization_id' => ['No organization context for this request.'],
            ]);
        }

        return $organizationId;
    }

    public function conversationUnreadCountFor(Conversation $conversation, User $user): int
    {
        if (! $conversation->relationLoaded('participants')) {
            return 0;
        }

        $participant = $conversation->participants->firstWhere('id', $user->id);
        $lastReadAt = $participant?->pivot?->last_read_at;

        $query = Message::query()
            ->where('conversation_id', $conversation->id)
            ->where('sender_user_id', '!=', $user->id);

        if ($lastReadAt !== null) {
            $query->where('sent_at', '>', $lastReadAt);
        }

        return $query->count();
    }

    /**
     * @return \Closure(\Illuminate\Database\Eloquent\Builder): void
     */
    private function latestMessageConstraint(): \Closure
    {
        return fn ($query) => $query->latest('sent_at')->limit(1);
    }

    private function resolveDirectConversationOrganizationId(
        User $creator,
        User $contact,
    ): int {
        $tenantOrganizationId = $this->requireOrganizationId();

        if ($contact->belongsToOrganization($tenantOrganizationId)) {
            return $tenantOrganizationId;
        }

        $contactOrganizationId = $contact->current_organization_id
            ?? $contact->organizations()->value('organizations.id');

        if ($contactOrganizationId !== null) {
            return (int) $contactOrganizationId;
        }

        return $tenantOrganizationId;
    }
}
