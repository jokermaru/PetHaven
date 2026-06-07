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
    this.hasUnread = false,
    this.unreadCount = 0,
  });

  final int id;
  final int organizationId;
  final int createdByUserId;
  final DateTime? createdAt;
  final List<User> participants;
  final ChatMessage? latestMessage;
  final bool hasUnread;
  final int unreadCount;

  Conversation copyWith({
    int? id,
    int? organizationId,
    int? createdByUserId,
    DateTime? createdAt,
    List<User>? participants,
    ChatMessage? latestMessage,
    bool? hasUnread,
    int? unreadCount,
  }) {
    return Conversation(
      id: id ?? this.id,
      organizationId: organizationId ?? this.organizationId,
      createdByUserId: createdByUserId ?? this.createdByUserId,
      createdAt: createdAt ?? this.createdAt,
      participants: participants ?? this.participants,
      latestMessage: latestMessage ?? this.latestMessage,
      hasUnread: hasUnread ?? this.hasUnread,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}
