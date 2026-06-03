import '../../domain/entities/chat_message.dart';
import 'user_model.dart';

class ChatMessageModel extends ChatMessage {
  const ChatMessageModel({
    required super.id,
    required super.organizationId,
    required super.conversationId,
    required super.senderUserId,
    required super.body,
    required super.sentAt,
    super.sender,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: json['id'] as int,
      organizationId: json['organization_id'] as int,
      conversationId: json['conversation_id'] as int,
      senderUserId: json['sender_user_id'] as int,
      body: json['body'] as String,
      sentAt: DateTime.tryParse(json['sent_at'] as String? ?? ''),
      sender: json['sender'] is Map<String, dynamic>
          ? UserModel.fromJson(json['sender'] as Map<String, dynamic>)
          : null,
    );
  }
}
