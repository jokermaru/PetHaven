import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/errors/failures.dart';
import '../../core/network/network_provider.dart';
import '../../core/utils/result.dart';
import '../../data/datasources/remote/chat_realtime_service.dart';
import '../../data/repositories/chat_repository_impl.dart';
import '../../domain/entities/chat_contact.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/conversation.dart';
import '../../domain/entities/conversation_thread_state.dart';
import '../../domain/entities/typing_event.dart';
import '../../domain/repositories/chat_repository.dart';
import 'auth_provider.dart';

part 'chat_provider.g.dart';

@Riverpod(keepAlive: true)
ChatRepository chatRepository(Ref ref) =>
    ChatRepositoryImpl(ref.watch(chatApiServiceProvider));

@riverpod
Future<List<ChatContact>> chatContacts(Ref ref) async {
  final result = await ref.watch(chatRepositoryProvider).getContacts();
  return switch (result) {
    Success(:final data) => data,
    Err(:final failure) when isMissingTenantFailure(failure) => const [],
    Err(:final failure) => throw failure,
  };
}

@riverpod
Future<Conversation> conversationDetail(Ref ref, int conversationId) async {
  final result = await ref
      .watch(chatRepositoryProvider)
      .getConversation(conversationId);
  return switch (result) {
    Success(:final data) => data,
    Err(:final failure) => throw failure,
  };
}

@Riverpod(keepAlive: true)
class ActiveChatConversationId extends _$ActiveChatConversationId {
  @override
  int? build() => null;

  void set(int? conversationId) {
    state = conversationId;
  }
}

@Riverpod(keepAlive: true)
class Conversations extends _$Conversations {
  final Map<int, StreamSubscription<ChatMessage>> _messageSubscriptions = {};
  final Set<int> _locallyReadConversationIds = {};
  Timer? _pollTimer;
  ChatRealtimeService? _realtime;
  int? _currentUserId;

  @override
  Future<List<Conversation>> build() async {
    ref.onDispose(_tearDown);

    _realtime = ref.read(chatRealtimeServiceProvider);
    _currentUserId = ref.read(authProvider).value?.id;

    final conversations = await _fetchConversations();
    _syncRealtimeSubscriptions(conversations);
    _pollTimer = Timer.periodic(
      const Duration(seconds: 4),
      (_) => unawaited(_pollConversations()),
    );

    return conversations;
  }

  Future<List<Conversation>> _fetchConversations() async {
    final result = await ref.read(chatRepositoryProvider).getConversations();
    return switch (result) {
      Success(:final data) => data,
      Err(:final failure) when isMissingTenantFailure(failure) => const [],
      Err(:final failure) => throw failure,
    };
  }

  void _syncRealtimeSubscriptions(List<Conversation> conversations) {
    final realtime = _realtime;
    if (realtime == null) return;

    final ids = conversations.map((conversation) => conversation.id).toSet();

    for (final id in _messageSubscriptions.keys.toList()) {
      if (!ids.contains(id)) {
        _messageSubscriptions.remove(id)?.cancel();
        realtime.releaseMessages(id);
      }
    }

    for (final id in ids) {
      final hasLiveSubscription = _messageSubscriptions.containsKey(id) &&
          realtime.isMessageStreamActive(id);
      if (hasLiveSubscription) continue;

      _messageSubscriptions.remove(id)?.cancel();
      if (realtime.isMessageStreamActive(id)) {
        realtime.releaseMessages(id);
      }

      _messageSubscriptions[id] = realtime
          .subscribeToConversation(id)
          .listen(_onIncomingMessage, onError: (_) {});
    }
  }

  void _onIncomingMessage(ChatMessage message) {
    if (!ref.mounted) return;

    final current = state.asData?.value;
    if (current == null) return;

    final activeConversationId = ref.read(activeChatConversationIdProvider);
    final fromSelf = message.senderUserId == _currentUserId;
    final isViewing = activeConversationId == message.conversationId;
    final shouldMarkUnread = !fromSelf && !isViewing;

    if (shouldMarkUnread) {
      _locallyReadConversationIds.remove(message.conversationId);
    }

    state = AsyncData(
      _applyIncomingMessage(
        current,
        message,
        incrementUnread: shouldMarkUnread,
        clearUnread: isViewing,
      ),
    );
  }

  List<Conversation> _applyIncomingMessage(
    List<Conversation> conversations,
    ChatMessage message, {
    required bool incrementUnread,
    bool clearUnread = false,
  }) {
    final index = conversations.indexWhere(
      (conversation) => conversation.id == message.conversationId,
    );
    if (index < 0) return conversations;

    final existing = conversations[index];
    if (existing.latestMessage?.id == message.id) return conversations;

    final unreadCount = switch ((clearUnread, incrementUnread)) {
      (true, _) => 0,
      (_, true) => existing.unreadCount + 1,
      _ => existing.unreadCount,
    };

    final updated = existing.copyWith(
      latestMessage: message,
      unreadCount: unreadCount,
      hasUnread: unreadCount > 0,
    );

    final next = [...conversations];
    next[index] = updated;
    next.sort(_compareByLatestActivity);
    return next;
  }

  int _compareByLatestActivity(Conversation left, Conversation right) {
    final leftTime =
        left.latestMessage?.sentAt ??
        left.createdAt ??
        DateTime.fromMillisecondsSinceEpoch(0);
    final rightTime =
        right.latestMessage?.sentAt ??
        right.createdAt ??
        DateTime.fromMillisecondsSinceEpoch(0);

    return rightTime.compareTo(leftTime);
  }

  /// Refreshes from the server without entering a loading state.
  Future<void> refresh() => _pollConversations();

  Future<void> _pollConversations() async {
    if (!ref.mounted) return;

    try {
      final fetched = await _fetchConversations();
      if (!ref.mounted) return;

      final merged = _mergePolledConversations(state.value, fetched);
      if (_conversationsEqual(state.value, merged)) return;

      state = AsyncData(merged);
      _syncRealtimeSubscriptions(merged);
    } on Object {
      // Keep the current list visible if polling fails.
    }
  }

  bool _conversationsEqual(List<Conversation>? current, List<Conversation> next) {
    if (current == null || current.length != next.length) return false;

    for (var i = 0; i < current.length; i++) {
      final left = current[i];
      final right = next[i];
      if (left.id != right.id ||
          left.unreadCount != right.unreadCount ||
          left.hasUnread != right.hasUnread ||
          left.latestMessage?.id != right.latestMessage?.id) {
        return false;
      }
    }

    return true;
  }

  List<Conversation> _mergePolledConversations(
    List<Conversation>? current,
    List<Conversation> fetched,
  ) {
    if (current == null) return fetched;

    final currentById = {for (final conversation in current) conversation.id: conversation};
    final activeConversationId = ref.read(activeChatConversationIdProvider);

    return fetched.map((serverConversation) {
      if (serverConversation.unreadCount == 0) {
        _locallyReadConversationIds.remove(serverConversation.id);
      }

      final localConversation = currentById[serverConversation.id];
      if (localConversation == null) return serverConversation;

      final forceRead = activeConversationId == serverConversation.id ||
          _locallyReadConversationIds.contains(serverConversation.id);

      if (forceRead) {
        return serverConversation.copyWith(
          unreadCount: 0,
          hasUnread: false,
          latestMessage: _latestMessage(
            localConversation.latestMessage,
            serverConversation.latestMessage,
          ),
        );
      }

      final unreadCount = serverConversation.unreadCount > localConversation.unreadCount
          ? serverConversation.unreadCount
          : localConversation.unreadCount;

      return serverConversation.copyWith(
        unreadCount: unreadCount,
        hasUnread: unreadCount > 0,
        latestMessage: _latestMessage(
          localConversation.latestMessage,
          serverConversation.latestMessage,
        ),
      );
    }).toList();
  }

  ChatMessage? _latestMessage(ChatMessage? local, ChatMessage? server) {
    if (local == null) return server;
    if (server == null) return local;

    final localSentAt =
        local.sentAt ?? DateTime.fromMillisecondsSinceEpoch(0);
    final serverSentAt =
        server.sentAt ?? DateTime.fromMillisecondsSinceEpoch(0);

    return serverSentAt.isAfter(localSentAt) ? server : local;
  }

  void markConversationRead(int conversationId) {
    final current = state.value;
    if (current == null) return;

    final index = current.indexWhere(
      (conversation) => conversation.id == conversationId,
    );
    if (index < 0 || current[index].unreadCount == 0) return;

    _locallyReadConversationIds.add(conversationId);

    final next = [...current];
    next[index] = current[index].copyWith(hasUnread: false, unreadCount: 0);
    state = AsyncData(next);
  }

  void _tearDown() {
    _pollTimer?.cancel();
    _pollTimer = null;

    final realtime = _realtime;
    for (final entry in _messageSubscriptions.entries) {
      entry.value.cancel();
      realtime?.releaseMessages(entry.key);
    }
    _messageSubscriptions.clear();
  }
}

/// Keeps inbox websocket subscriptions alive for the whole authenticated session.
@Riverpod(keepAlive: true)
void chatInboxSync(Ref ref) {
  if (ref.watch(authProvider).value == null) return;
  ref.watch(conversationsProvider);
}

@riverpod
int totalUnreadCount(Ref ref) {
  final conversations = ref.watch(conversationsProvider).value;
  if (conversations == null) return 0;

  return conversations.fold<int>(
    0,
    (sum, conversation) => sum + conversation.unreadCount,
  );
}

@riverpod
class ConversationMessages extends _$ConversationMessages {
  StreamSubscription<ChatMessage>? _messageSubscription;
  StreamSubscription<TypingEvent>? _typingSubscription;
  Timer? _pollTimer;
  Timer? _typingHideTimer;
  ChatRealtimeService? _realtime;
  ChatRepository? _repository;
  int? _currentUserId;
  int? _activeConversationId;

  @override
  Future<ConversationThreadState> build(int conversationId) async {
    _tearDown();

    _realtime = ref.read(chatRealtimeServiceProvider);
    _repository = ref.read(chatRepositoryProvider);
    _currentUserId = ref.read(authProvider).value?.id;
    _activeConversationId = conversationId;

    ref.onDispose(() => _tearDown(clearActiveConversation: true));
    _setActiveConversation(conversationId);

    final repository = _repository!;
    final result = await repository.getMessages(conversationId);
    if (!ref.mounted) {
      return const ConversationThreadState(messages: []);
    }

    final messages = switch (result) {
      Success(:final data) => data,
      Err(:final failure) => throw failure,
    };

    _listenToRealtime(conversationId);
    unawaited(_markConversationAsRead(conversationId));

    return ConversationThreadState(messages: messages);
  }

  void _listenToRealtime(int conversationId) {
    final realtime = _realtime;
    final repository = _repository;
    if (realtime == null || repository == null || !ref.mounted) return;

    _messageSubscription = realtime
        .subscribeToConversation(conversationId)
        .listen(_appendMessage, onError: (_) {});

    _typingSubscription = realtime
        .subscribeToTyping(conversationId)
        .listen(_handleTypingEvent, onError: (_) {});

    _pollTimer = Timer.periodic(
      const Duration(seconds: 2),
      (_) => unawaited(_syncThread(conversationId)),
    );
  }

  void _setActiveConversation(int? conversationId) {
    Future<void>.microtask(() {
      if (!ref.mounted) return;
      ref.read(activeChatConversationIdProvider.notifier).set(conversationId);
    });
  }

  void _tearDown({bool clearActiveConversation = false}) {
    _messageSubscription?.cancel();
    _messageSubscription = null;
    _typingSubscription?.cancel();
    _typingSubscription = null;
    _pollTimer?.cancel();
    _pollTimer = null;
    _typingHideTimer?.cancel();
    _typingHideTimer = null;

    final realtime = _realtime;
    final conversationId = _activeConversationId;
    if (realtime != null && conversationId != null) {
      realtime.releaseMessages(conversationId);
      realtime.releaseTyping(conversationId);
    }

    if (clearActiveConversation && conversationId != null) {
      Future<void>.microtask(() {
        if (!ref.mounted) return;
        if (ref.read(activeChatConversationIdProvider) == conversationId) {
          ref.read(activeChatConversationIdProvider.notifier).set(null);
        }
      });
    }
  }

  void appendMessage(ChatMessage message) => _appendMessage(message);

  void _appendMessage(ChatMessage message) {
    if (!ref.mounted) return;

    final current = state.asData?.value;
    if (current == null) return;
    if (current.messages.any((item) => item.id == message.id)) return;

    state = AsyncData(
      current.copyWith(
        messages: [...current.messages, message],
        isOtherTyping: message.senderUserId == _currentUserId
            ? current.isOtherTyping
            : false,
      ),
    );

    if (message.senderUserId != _currentUserId) {
      final conversationId = _activeConversationId;
      if (conversationId != null) {
        unawaited(_markConversationAsRead(conversationId));
      }
    }
  }

  Future<void> _markConversationAsRead(int conversationId) async {
    final repository = _repository;
    if (repository == null || !ref.mounted) return;

    final result = await repository.markConversationAsRead(conversationId);
    if (!ref.mounted || result is! Success<void>) return;

    ref.read(conversationsProvider.notifier).markConversationRead(
      conversationId,
    );
  }

  void _handleTypingEvent(TypingEvent event) {
    if (!ref.mounted || event.userId == _currentUserId) return;

    final current = state.asData?.value;
    if (current == null) return;

    _typingHideTimer?.cancel();

    if (!event.isTyping) {
      state = AsyncData(current.copyWith(isOtherTyping: false));
      return;
    }

    state = AsyncData(current.copyWith(isOtherTyping: true));
    _typingHideTimer = Timer(const Duration(seconds: 4), () {
      if (!ref.mounted) return;

      final latest = state.asData?.value;
      if (latest == null) return;
      state = AsyncData(latest.copyWith(isOtherTyping: false));
    });
  }

  Future<void> _syncThread(int conversationId) async {
    if (!ref.mounted) return;

    final repository = _repository;
    final current = state.asData?.value;
    if (repository == null || current == null) return;

    final messagesResult = await repository.getMessages(conversationId);
    if (!ref.mounted) return;

    final typingResult = await repository.getTypingUserIds(conversationId);
    if (!ref.mounted) return;

    var messages = current.messages;
    var isOtherTyping = current.isOtherTyping;
    var changed = false;

    if (messagesResult is Success<List<ChatMessage>> &&
        messagesResult.data.length > current.messages.length) {
      messages = messagesResult.data;
      changed = true;
    }

    if (typingResult is Success<List<int>>) {
      final nextIsOtherTyping =
          typingResult.data.any((id) => id != _currentUserId);
      if (nextIsOtherTyping != isOtherTyping) {
        isOtherTyping = nextIsOtherTyping;
        changed = true;
      }
    }

    if (changed) {
      state = AsyncData(
        current.copyWith(messages: messages, isOtherTyping: isOtherTyping),
      );
    }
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
    if (result is Success<Conversation>) {
      await ref.read(conversationsProvider.notifier).refresh();
      ref.invalidate(chatContactsProvider);
    }
    return result;
  }

  Future<Result<ChatContact>> addContact({required String username}) async {
    state = const AsyncValue.loading();
    final result = await ref
        .read(chatRepositoryProvider)
        .addContact(username: username);
    state = const AsyncValue.data(null);
    if (result is Success<ChatContact>) {
      await ref.read(conversationsProvider.notifier).refresh();
      ref.invalidate(chatContactsProvider);
    }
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
      ref
          .read(conversationMessagesProvider(conversationId).notifier)
          .appendMessage(result.data);
      await ref.read(conversationsProvider.notifier).refresh();
      ref.invalidate(chatContactsProvider);
    }
    return result;
  }

  Future<void> sendTyping({
    required int conversationId,
    required bool isTyping,
  }) async {
    await ref.read(chatRepositoryProvider).sendTypingIndicator(
      conversationId: conversationId,
      isTyping: isTyping,
    );
  }
}
