import 'user.dart';

class ChatContact {
  const ChatContact({
    required this.conversationId,
    required this.user,
    this.addedAt,
    this.lastActiveAt,
  });

  final int conversationId;
  final User user;
  final DateTime? addedAt;
  final DateTime? lastActiveAt;
}
