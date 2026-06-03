import '../../domain/entities/comment.dart';
import 'user_model.dart';

class CommentModel extends Comment {
  const CommentModel({
    required super.id,
    required super.organizationId,
    required super.postId,
    required super.authorUserId,
    required super.body,
    required super.createdAt,
    super.author,
  });

  factory CommentModel.fromJson(Map<String, dynamic> json) => CommentModel(
    id: json['id'] as int,
    organizationId: json['organization_id'] as int,
    postId: json['post_id'] as int,
    authorUserId: json['author_user_id'] as int,
    body: json['body'] as String,
    createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
    author: json['author'] is Map<String, dynamic>
        ? UserModel.fromJson(json['author'] as Map<String, dynamic>)
        : null,
  );
}
