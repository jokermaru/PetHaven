<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\Post\StorePostRequest;
use App\Http\Resources\PostResource;
use App\Services\PostService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Symfony\Component\HttpFoundation\Response;

/**
 * Thin HTTP layer for community posts. Per CLAUDE.md > RBAC there is
 * no `update_post` permission; posts are write-once + delete. Edits
 * are deferred to a future ticket.
 */
class PostController extends Controller
{
    public function __construct(
        private readonly PostService $posts,
    ) {
    }

    public function index(Request $request): AnonymousResourceCollection
    {
        $perPage = max(1, min(100, (int) $request->integer('per_page', 15)));

        return PostResource::collection($this->posts->paginate($perPage));
    }

    public function store(StorePostRequest $request): JsonResponse
    {
        /** @var \App\Models\User $user */
        $user = $request->user();

        $post = $this->posts->create($request->validated(), $user);

        return PostResource::make($post)
            ->response()
            ->setStatusCode(Response::HTTP_CREATED);
    }

    public function show(int $post): PostResource
    {
        return new PostResource($this->posts->getById($post));
    }

    public function destroy(int $post): JsonResponse
    {
        $this->posts->delete($post);

        return response()->json(null, Response::HTTP_NO_CONTENT);
    }
}
