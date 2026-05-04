<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\Comment\StoreCommentRequest;
use App\Http\Resources\CommentResource;
use App\Services\CommentService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Symfony\Component\HttpFoundation\Response;

/**
 * Thin HTTP layer for comments nested under `/posts/{post}/comments`.
 * Cross-resource integrity (comment must belong to post in URL) is
 * enforced inside {@see CommentService}.
 */
class CommentController extends Controller
{
    public function __construct(
        private readonly CommentService $comments,
    ) {
    }

    public function index(Request $request, int $post): AnonymousResourceCollection
    {
        $perPage = max(1, min(100, (int) $request->integer('per_page', 15)));

        return CommentResource::collection(
            $this->comments->paginateForPost($post, $perPage),
        );
    }

    public function store(StoreCommentRequest $request, int $post): JsonResponse
    {
        /** @var \App\Models\User $user */
        $user = $request->user();

        $comment = $this->comments->createForPost($post, $request->validated(), $user);

        return CommentResource::make($comment)
            ->response()
            ->setStatusCode(Response::HTTP_CREATED);
    }

    public function destroy(int $post, int $comment): JsonResponse
    {
        $this->comments->deleteForPost($post, $comment);

        return response()->json(null, Response::HTTP_NO_CONTENT);
    }
}
