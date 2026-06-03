<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\Chat\StoreConversationRequest;
use App\Http\Requests\Chat\StoreMessageRequest;
use App\Http\Resources\ConversationResource;
use App\Http\Resources\MessageResource;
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
}
