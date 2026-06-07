import '../../domain/entities/conversation.dart';
import 'chat_message_model.dart';
import 'user_model.dart';

class ConversationModel extends Conversation {
  const ConversationModel({
    required super.id,
    required super.organizationId,
    required super.createdByUserId,
    required super.createdAt,
    super.participants,
    super.latestMessage,
    super.hasUnread,
    super.unreadCount,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    final participants = (json['participants'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(UserModel.fromJson)
        .toList();

    return ConversationModel(
      id: json['id'] as int,
      organizationId: json['organization_id'] as int,
      createdByUserId: json['created_by_user_id'] as int,
      participants: participants,
      latestMessage: json['latest_message'] is Map<String, dynamic>
          ? ChatMessageModel.fromJson(
              json['latest_message'] as Map<String, dynamic>,
            )
          : null,
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
      hasUnread: json['has_unread'] as bool? ?? false,
      unreadCount: json['unread_count'] as int? ?? 0,
    );
  }
}
