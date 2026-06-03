import 'chat_message.dart';
import 'user.dart';

class Conversation {
  const Conversation({
    required this.id,
    required this.organizationId,
    required this.createdByUserId,
    required this.createdAt,
    this.participants = const [],
    this.latestMessage,
  });

  final int id;
  final int organizationId;
  final int createdByUserId;
  final DateTime? createdAt;
  final List<User> participants;
  final ChatMessage? latestMessage;
}
