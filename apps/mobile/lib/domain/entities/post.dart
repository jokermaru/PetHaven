import 'user.dart';

class Post {
  const Post({
    required this.id,
    required this.organizationId,
    required this.authorUserId,
    required this.body,
    required this.createdAt,
    this.title,
    this.author,
  });

  final int id;
  final int organizationId;
  final int authorUserId;
  final String body;
  final DateTime? createdAt;
  final String? title;
  final User? author;
}
