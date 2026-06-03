import 'user.dart';

class Comment {
  const Comment({
    required this.id,
    required this.organizationId,
    required this.postId,
    required this.authorUserId,
    required this.body,
    required this.createdAt,
    this.author,
  });

  final int id;
  final int organizationId;
  final int postId;
  final int authorUserId;
  final String body;
  final DateTime? createdAt;
  final User? author;
}
