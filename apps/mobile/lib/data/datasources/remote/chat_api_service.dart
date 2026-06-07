import '../../../core/network/api_client.dart';
import '../../models/chat_contact_model.dart';
import '../../models/chat_message_model.dart';
import '../../models/conversation_model.dart';
import '../../models/user_model.dart';

class ChatApiService {
  const ChatApiService(this._client);

  final ApiClient _client;

  Future<List<ChatContactModel>> getContacts() async {
    final response = await _client.get<Map<String, dynamic>>(
      '/conversations/contacts',
    );
    final data = response.data!['data'] as List<dynamic>;
    return data
        .map((item) => ChatContactModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<UserModel>> searchContactSuggestions(String query) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/conversations/contacts/suggestions',
      queryParameters: {'q': query},
    );
    final data = response.data!['data'] as List<dynamic>;

    return data
        .map((item) => UserModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<ChatContactModel> addContact({required String username}) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/conversations/contacts',
      data: {'username': username},
    );
    return ChatContactModel.fromJson(
      response.data!['data'] as Map<String, dynamic>,
    );
  }

  Future<ConversationModel> getConversation(int conversationId) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/conversations/$conversationId',
    );
    return ConversationModel.fromJson(
      response.data!['data'] as Map<String, dynamic>,
    );
  }

  Future<List<ConversationModel>> getConversations({int perPage = 20}) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/conversations',
      queryParameters: {'per_page': perPage},
    );
    final data = response.data!['data'] as List<dynamic>;
    return data
        .map((item) => ConversationModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<ConversationModel> createConversation({
    required List<int> participantUserIds,
    String? initialMessage,
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/conversations',
      data: {
        'participant_user_ids': participantUserIds,
        if (initialMessage != null && initialMessage.trim().isNotEmpty)
          'initial_message': initialMessage.trim(),
      },
    );
    return ConversationModel.fromJson(
      response.data!['data'] as Map<String, dynamic>,
    );
  }

  Future<List<ChatMessageModel>> getMessages(
    int conversationId, {
    int perPage = 50,
  }) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/conversations/$conversationId/messages',
      queryParameters: {'per_page': perPage},
    );
    final data = response.data!['data'] as List<dynamic>;
    return data
        .map((item) => ChatMessageModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<ChatMessageModel> sendMessage({
    required int conversationId,
    required String body,
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/conversations/$conversationId/messages',
      data: {'body': body.trim()},
    );
    return ChatMessageModel.fromJson(
      response.data!['data'] as Map<String, dynamic>,
    );
  }

  Future<void> sendTypingIndicator({
    required int conversationId,
    required bool isTyping,
  }) async {
    await _client.post<void>(
      '/conversations/$conversationId/typing',
      data: {'is_typing': isTyping},
    );
  }

  Future<List<int>> getTypingUserIds(int conversationId) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/conversations/$conversationId/typing',
    );
    final data = response.data!['data'] as Map<String, dynamic>;
    final userIds = data['user_ids'] as List<dynamic>? ?? const [];

    return userIds.map((id) => (id as num).toInt()).toList();
  }

  Future<void> markConversationAsRead(int conversationId) async {
    await _client.post<void>('/conversations/$conversationId/read');
  }
}
