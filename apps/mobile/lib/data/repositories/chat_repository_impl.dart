import 'package:dio/dio.dart';

import '../../core/network/api_error_mapper.dart';
import '../../core/utils/result.dart';
import '../../domain/entities/chat_contact.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/conversation.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/remote/chat_api_service.dart';

class ChatRepositoryImpl implements ChatRepository {
  const ChatRepositoryImpl(this._chatApiService);

  final ChatApiService _chatApiService;

  @override
  Future<Result<List<ChatContact>>> getContacts() async {
    try {
      return Success(await _chatApiService.getContacts());
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<List<User>>> searchContactSuggestions(String query) async {
    try {
      return Success(await _chatApiService.searchContactSuggestions(query));
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<ChatContact>> addContact({required String username}) async {
    try {
      return Success(await _chatApiService.addContact(username: username));
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<Conversation>> getConversation(int conversationId) async {
    try {
      return Success(await _chatApiService.getConversation(conversationId));
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<List<Conversation>>> getConversations({
    int perPage = 20,
  }) async {
    try {
      return Success(await _chatApiService.getConversations(perPage: perPage));
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<Conversation>> createConversation({
    required List<int> participantUserIds,
    String? initialMessage,
  }) async {
    try {
      return Success(
        await _chatApiService.createConversation(
          participantUserIds: participantUserIds,
          initialMessage: initialMessage,
        ),
      );
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<List<ChatMessage>>> getMessages(
    int conversationId, {
    int perPage = 50,
  }) async {
    try {
      return Success(
        await _chatApiService.getMessages(conversationId, perPage: perPage),
      );
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<ChatMessage>> sendMessage({
    required int conversationId,
    required String body,
  }) async {
    try {
      return Success(
        await _chatApiService.sendMessage(
          conversationId: conversationId,
          body: body,
        ),
      );
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<void>> sendTypingIndicator({
    required int conversationId,
    required bool isTyping,
  }) async {
    try {
      await _chatApiService.sendTypingIndicator(
        conversationId: conversationId,
        isTyping: isTyping,
      );
      return const Success(null);
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<List<int>>> getTypingUserIds(int conversationId) async {
    try {
      return Success(await _chatApiService.getTypingUserIds(conversationId));
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<void>> markConversationAsRead(int conversationId) async {
    try {
      await _chatApiService.markConversationAsRead(conversationId);
      return const Success(null);
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }
}
