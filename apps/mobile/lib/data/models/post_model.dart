import '../../domain/entities/post.dart';
import 'user_model.dart';

class PostModel extends Post {
  const PostModel({
    required super.id,
    required super.organizationId,
    required super.authorUserId,
    required super.body,
    required super.createdAt,
    super.title,
    super.author,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) => PostModel(
    id: json['id'] as int,
    organizationId: json['organization_id'] as int,
    authorUserId: json['author_user_id'] as int,
    title: json['title'] as String?,
    body: json['body'] as String,
    createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
    author: json['author'] is Map<String, dynamic>
        ? UserModel.fromJson(json['author'] as Map<String, dynamic>)
        : null,
  );
}
