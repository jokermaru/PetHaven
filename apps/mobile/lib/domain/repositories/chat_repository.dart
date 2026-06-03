import '../../core/utils/result.dart';
import '../entities/chat_message.dart';
import '../entities/conversation.dart';

abstract interface class ChatRepository {
  Future<Result<List<Conversation>>> getConversations({int perPage = 20});

  Future<Result<Conversation>> createConversation({
    required List<int> participantUserIds,
    String? initialMessage,
  });

  Future<Result<List<ChatMessage>>> getMessages(
    int conversationId, {
    int perPage = 50,
  });

  Future<Result<ChatMessage>> sendMessage({
    required int conversationId,
    required String body,
  });
}
