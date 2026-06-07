import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/errors/failures.dart';
import '../../core/network/network_provider.dart';
import '../../core/utils/result.dart';
import '../../data/repositories/post_repository_impl.dart';
import '../../domain/entities/comment.dart';
import '../../domain/entities/post.dart';
import '../../domain/repositories/post_repository.dart';

part 'post_provider.g.dart';

@Riverpod(keepAlive: true)
PostRepository postRepository(Ref ref) =>
    PostRepositoryImpl(ref.watch(postApiServiceProvider));

@riverpod
Future<List<Post>> posts(Ref ref) async {
  final result = await ref.watch(postRepositoryProvider).getPosts();
  return switch (result) {
    Success(:final data) => data,
    Err(:final failure) when isMissingTenantFailure(failure) => const [],
    Err(:final failure) => throw failure,
  };
}

@riverpod
Future<Post> post(Ref ref, int id) async {
  final result = await ref.watch(postRepositoryProvider).getPost(id);
  return switch (result) {
    Success(:final data) => data,
    Err(:final failure) => throw failure,
  };
}

@riverpod
Future<List<Comment>> comments(Ref ref, int postId) async {
  final result = await ref.watch(postRepositoryProvider).getComments(postId);
  return switch (result) {
    Success(:final data) => data,
    Err(:final failure) => throw failure,
  };
}

@Riverpod(keepAlive: true)
class PostMutations extends _$PostMutations {
  @override
  FutureOr<void> build() {}

  Future<Result<Post>> createPost({required String body, String? title}) async {
    state = const AsyncValue.loading();
    final result = await ref
        .read(postRepositoryProvider)
        .createPost(body: body, title: title);
    state = const AsyncValue.data(null);
    if (result is Success<Post>) ref.invalidate(postsProvider);
    return result;
  }

  Future<Result<Comment>> createComment({
    required int postId,
    required String body,
  }) async {
    state = const AsyncValue.loading();
    final result = await ref
        .read(postRepositoryProvider)
        .createComment(postId: postId, body: body);
    state = const AsyncValue.data(null);
    if (result is Success<Comment>) {
      ref.invalidate(commentsProvider(postId));
      ref.invalidate(postProvider(postId));
    }
    return result;
  }
}
