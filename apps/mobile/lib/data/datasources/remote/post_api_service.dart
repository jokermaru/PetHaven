import '../../../core/network/api_client.dart';
import '../../models/comment_model.dart';
import '../../models/post_model.dart';

class PostApiService {
  const PostApiService(this._client);

  final ApiClient _client;

  Future<List<PostModel>> getPosts({int perPage = 20}) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/posts',
      queryParameters: {'per_page': perPage},
    );
    final data = response.data!['data'] as List<dynamic>;
    return data
        .map((item) => PostModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<PostModel> getPost(int id) async {
    final response = await _client.get<Map<String, dynamic>>('/posts/$id');
    return PostModel.fromJson(response.data!['data'] as Map<String, dynamic>);
  }

  Future<PostModel> createPost({required String body, String? title}) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/posts',
      data: {
        if (title != null && title.trim().isNotEmpty) 'title': title.trim(),
        'body': body.trim(),
      },
    );
    return PostModel.fromJson(response.data!['data'] as Map<String, dynamic>);
  }

  Future<List<CommentModel>> getComments(int postId, {int perPage = 50}) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/posts/$postId/comments',
      queryParameters: {'per_page': perPage},
    );
    final data = response.data!['data'] as List<dynamic>;
    return data
        .map((item) => CommentModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<CommentModel> createComment({
    required int postId,
    required String body,
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/posts/$postId/comments',
      data: {'body': body.trim()},
    );
    return CommentModel.fromJson(
      response.data!['data'] as Map<String, dynamic>,
    );
  }
}
