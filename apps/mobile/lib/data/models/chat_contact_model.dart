import '../../domain/entities/chat_contact.dart';
import 'user_model.dart';

class ChatContactModel extends ChatContact {
  const ChatContactModel({
    required super.conversationId,
    required super.user,
    super.addedAt,
    super.lastActiveAt,
  });

  factory ChatContactModel.fromJson(Map<String, dynamic> json) =>
      ChatContactModel(
        conversationId: json['conversation_id'] as int,
        user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
        addedAt: DateTime.tryParse(json['added_at'] as String? ?? ''),
        lastActiveAt: DateTime.tryParse(json['last_active_at'] as String? ?? ''),
      );
}
