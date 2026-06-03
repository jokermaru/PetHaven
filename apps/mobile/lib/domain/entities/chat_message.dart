import 'user.dart';

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.organizationId,
    required this.conversationId,
    required this.senderUserId,
    required this.body,
    required this.sentAt,
    this.sender,
  });

  final int id;
  final int organizationId;
  final int conversationId;
  final int senderUserId;
  final String body;
  final DateTime? sentAt;
  final User? sender;
}
