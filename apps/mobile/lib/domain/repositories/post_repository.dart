import '../../core/utils/result.dart';
import '../entities/comment.dart';
import '../entities/post.dart';

abstract interface class PostRepository {
  Future<Result<List<Post>>> getPosts({int perPage = 20});

  Future<Result<Post>> getPost(int id);

  Future<Result<Post>> createPost({required String body, String? title});

  Future<Result<List<Comment>>> getComments(int postId, {int perPage = 50});

  Future<Result<Comment>> createComment({
    required int postId,
    required String body,
  });
}
