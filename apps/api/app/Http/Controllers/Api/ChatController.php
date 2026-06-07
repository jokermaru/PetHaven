<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\Chat\StoreChatContactRequest;
use App\Http\Requests\Chat\StoreConversationRequest;
use App\Http\Requests\Chat\StoreMessageRequest;
use App\Http\Requests\Chat\StoreTypingRequest;
use App\Http\Resources\ChatContactResource;
use App\Http\Resources\ConversationResource;
use App\Http\Resources\MessageResource;
use App\Http\Resources\UserResource;
use App\Services\ChatService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Symfony\Component\HttpFoundation\Response;

class ChatController extends Controller
{
    public function __construct(
        private readonly ChatService $chat,
    ) {
    }

    public function conversations(Request $request): AnonymousResourceCollection
    {
        /** @var \App\Models\User $user */
        $user = $request->user();
        $perPage = max(1, min(100, (int) $request->integer('per_page', 15)));

        return ConversationResource::collection(
            $this->chat->paginateConversations($user, $perPage)
        );
    }

    public function contacts(Request $request): AnonymousResourceCollection
    {
        /** @var \App\Models\User $user */
        $user = $request->user();
        $sort = $request->string('sort', 'active')->toString();

        if (! in_array($sort, ['active', 'added'], true)) {
            $sort = 'active';
        }

        return ChatContactResource::collection(
            $this->chat->listContacts($user, $sort),
        );
    }

    public function contactSuggestions(Request $request): AnonymousResourceCollection
    {
        /** @var \App\Models\User $user */
        $user = $request->user();

        return UserResource::collection(
            $this->chat->searchContactSuggestions(
                $user,
                $request->string('q', '')->toString(),
            ),
        );
    }

    public function storeContact(StoreChatContactRequest $request): JsonResponse
    {
        /** @var \App\Models\User $user */
        $user = $request->user();

        return ChatContactResource::make(
            $this->chat->addContactByUsername(
                $user,
                $request->string('username')->toString(),
            ),
        )
            ->response()
            ->setStatusCode(Response::HTTP_CREATED);
    }

    public function show(Request $request, int $conversation): ConversationResource
    {
        /** @var \App\Models\User $user */
        $user = $request->user();

        return ConversationResource::make(
            $this->chat->getConversationForParticipant($conversation, $user),
        );
    }

    public function storeConversation(StoreConversationRequest $request): JsonResponse
    {
        /** @var \App\Models\User $user */
        $user = $request->user();

        $conversation = $this->chat->createConversation(
            participantUserIds: $request->validated('participant_user_ids'),
            creator: $user,
            initialMessage: $request->validated('initial_message'),
        );

        return ConversationResource::make($conversation)
            ->response()
            ->setStatusCode(Response::HTTP_CREATED);
    }

    public function messages(Request $request, int $conversation): AnonymousResourceCollection
    {
        /** @var \App\Models\User $user */
        $user = $request->user();
        $perPage = max(1, min(100, (int) $request->integer('per_page', 15)));

        return MessageResource::collection(
            $this->chat->paginateMessages($conversation, $user, $perPage)
        );
    }

    public function markRead(Request $request, int $conversation): Response
    {
        /** @var \App\Models\User $user */
        $user = $request->user();

        $this->chat->markConversationAsRead($conversation, $user);

        return response()->noContent();
    }

    public function storeMessage(StoreMessageRequest $request, int $conversation): JsonResponse
    {
        /** @var \App\Models\User $user */
        $user = $request->user();

        $message = $this->chat->sendMessage(
            conversationId: $conversation,
            sender: $user,
            body: $request->string('body')->toString(),
        );

        return MessageResource::make($message)
            ->response()
            ->setStatusCode(Response::HTTP_CREATED);
    }

    public function storeTyping(StoreTypingRequest $request, int $conversation): Response
    {
        /** @var \App\Models\User $user */
        $user = $request->user();

        $this->chat->broadcastTyping(
            conversationId: $conversation,
            user: $user,
            isTyping: $request->boolean('is_typing'),
        );

        return response()->noContent();
    }

    public function typing(Request $request, int $conversation): JsonResponse
    {
        /** @var \App\Models\User $user */
        $user = $request->user();

        return response()->json([
            'data' => [
                'user_ids' => $this->chat->listTypingUserIds($conversation, $user),
            ],
        ]);
    }
}
