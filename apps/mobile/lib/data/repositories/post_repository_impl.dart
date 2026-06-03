import 'package:dio/dio.dart';

import '../../core/network/api_error_mapper.dart';
import '../../core/utils/result.dart';
import '../../domain/entities/comment.dart';
import '../../domain/entities/post.dart';
import '../../domain/repositories/post_repository.dart';
import '../datasources/remote/post_api_service.dart';

class PostRepositoryImpl implements PostRepository {
  const PostRepositoryImpl(this._postApiService);

  final PostApiService _postApiService;

  @override
  Future<Result<List<Post>>> getPosts({int perPage = 20}) async {
    try {
      return Success(await _postApiService.getPosts(perPage: perPage));
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<Post>> getPost(int id) async {
    try {
      return Success(await _postApiService.getPost(id));
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<Post>> createPost({required String body, String? title}) async {
    try {
      return Success(
        await _postApiService.createPost(body: body, title: title),
      );
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<List<Comment>>> getComments(
    int postId, {
    int perPage = 50,
  }) async {
    try {
      return Success(
        await _postApiService.getComments(postId, perPage: perPage),
      );
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<Comment>> createComment({
    required int postId,
    required String body,
  }) async {
    try {
      return Success(
        await _postApiService.createComment(postId: postId, body: body),
      );
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }
}
