import '../../../core/network/api_client.dart';
import '../../models/chat_message_model.dart';
import '../../models/conversation_model.dart';

class ChatApiService {
  const ChatApiService(this._client);

  final ApiClient _client;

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
}
