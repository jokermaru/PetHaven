import 'package:dio/dio.dart';

import '../../core/network/api_error_mapper.dart';
import '../../core/utils/result.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/conversation.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/remote/chat_api_service.dart';

class ChatRepositoryImpl implements ChatRepository {
  const ChatRepositoryImpl(this._chatApiService);

  final ChatApiService _chatApiService;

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
}
