import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/network/network_provider.dart';
import '../../core/utils/result.dart';
import '../../data/repositories/chat_repository_impl.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/conversation.dart';
import '../../domain/repositories/chat_repository.dart';

part 'chat_provider.g.dart';

@Riverpod(keepAlive: true)
ChatRepository chatRepository(Ref ref) =>
    ChatRepositoryImpl(ref.watch(chatApiServiceProvider));

@riverpod
Future<List<Conversation>> conversations(Ref ref) async {
  final result = await ref.watch(chatRepositoryProvider).getConversations();
  return switch (result) {
    Success(:final data) => data,
    Err(:final failure) => throw failure,
  };
}

@riverpod
Stream<List<ChatMessage>> conversationMessages(
  Ref ref,
  int conversationId,
) async* {
  final repository = ref.watch(chatRepositoryProvider);
  final realtime = ref.watch(chatRealtimeServiceProvider);
  final result = await repository.getMessages(conversationId);
  final messages = switch (result) {
    Success(:final data) => data.toList(),
    Err(:final failure) => throw failure,
  };

  ref.onDispose(() {
    realtime.unsubscribeFromConversation(conversationId);
  });

  yield List.unmodifiable(messages);

  await for (final message in realtime.subscribeToConversation(
    conversationId,
  )) {
    if (messages.any((item) => item.id == message.id)) continue;
    messages.add(message);
    yield List.unmodifiable(messages);
  }
}

@Riverpod(keepAlive: true)
class ChatMutations extends _$ChatMutations {
  @override
  FutureOr<void> build() {}

  Future<Result<Conversation>> createConversation({
    required List<int> participantUserIds,
    String? initialMessage,
  }) async {
    state = const AsyncValue.loading();
    final result = await ref
        .read(chatRepositoryProvider)
        .createConversation(
          participantUserIds: participantUserIds,
          initialMessage: initialMessage,
        );
    state = const AsyncValue.data(null);
    if (result is Success<Conversation>) ref.invalidate(conversationsProvider);
    return result;
  }

  Future<Result<ChatMessage>> sendMessage({
    required int conversationId,
    required String body,
  }) async {
    state = const AsyncValue.loading();
    final result = await ref
        .read(chatRepositoryProvider)
        .sendMessage(conversationId: conversationId, body: body);
    state = const AsyncValue.data(null);
    if (result is Success<ChatMessage>) {
      ref.invalidate(conversationMessagesProvider(conversationId));
      ref.invalidate(conversationsProvider);
    }
    return result;
  }
}
