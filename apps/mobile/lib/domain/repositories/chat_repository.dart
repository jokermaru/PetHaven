import '../../core/utils/result.dart';
import '../entities/chat_contact.dart';
import '../entities/chat_message.dart';
import '../entities/conversation.dart';
import '../entities/user.dart';

abstract interface class ChatRepository {
  Future<Result<List<ChatContact>>> getContacts();

  Future<Result<List<User>>> searchContactSuggestions(String query);

  Future<Result<ChatContact>> addContact({required String username});

  Future<Result<Conversation>> getConversation(int conversationId);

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

  Future<Result<void>> sendTypingIndicator({
    required int conversationId,
    required bool isTyping,
  });

  Future<Result<List<int>>> getTypingUserIds(int conversationId);

  Future<Result<void>> markConversationAsRead(int conversationId);
}
