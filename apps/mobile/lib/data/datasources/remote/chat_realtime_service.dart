import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../../../core/constants/api_constants.dart';
import '../../../domain/entities/typing_event.dart';
import '../../datasources/local/token_storage_service.dart';
import '../../models/chat_message_model.dart';

class ChatRealtimeService {
  ChatRealtimeService({required this.tokenStorage, Dio? dio})
    : _dio = dio ?? Dio();

  final TokenStorageService tokenStorage;
  final Dio _dio;

  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _socketSubscription;
  Completer<String>? _socketIdCompleter;
  final Map<String, StreamController<ChatMessageModel>> _controllers = {};
  final Map<String, StreamController<TypingEvent>> _typingControllers = {};
  final Map<String, int> _messageListenerCounts = {};
  final Map<String, int> _typingListenerCounts = {};
  final Set<String> _subscribedChannels = {};
  final Set<String> _pendingSubscriptions = {};
  bool _isConnecting = false;

  Stream<ChatMessageModel> subscribeToConversation(int conversationId) {
    final channelName = _channelName(conversationId);
    _messageListenerCounts[channelName] =
        (_messageListenerCounts[channelName] ?? 0) + 1;
    final controller = _controllers.putIfAbsent(
      channelName,
      () => StreamController<ChatMessageModel>.broadcast(),
    );

    unawaited(_ensureChannelSubscribed(channelName));

    return controller.stream;
  }

  Stream<TypingEvent> subscribeToTyping(int conversationId) {
    final channelName = _channelName(conversationId);
    _typingListenerCounts[channelName] =
        (_typingListenerCounts[channelName] ?? 0) + 1;
    final controller = _typingControllers.putIfAbsent(
      channelName,
      () => StreamController<TypingEvent>.broadcast(),
    );

    unawaited(_ensureChannelSubscribed(channelName));

    return controller.stream;
  }

  bool isMessageStreamActive(int conversationId) {
    return _controllers.containsKey(_channelName(conversationId));
  }

  void releaseMessages(int conversationId) {
    final channelName = _channelName(conversationId);
    final currentCount = _messageListenerCounts[channelName] ?? 0;
    if (currentCount <= 0) return;

    final nextCount = currentCount - 1;
    if (nextCount > 0) {
      _messageListenerCounts[channelName] = nextCount;
      return;
    }

    _messageListenerCounts.remove(channelName);
    _controllers.remove(channelName);
    _maybeUnsubscribeChannel(channelName);
  }

  void releaseTyping(int conversationId) {
    final channelName = _channelName(conversationId);
    final currentCount = _typingListenerCounts[channelName] ?? 0;
    if (currentCount <= 0) return;

    final nextCount = currentCount - 1;
    if (nextCount > 0) {
      _typingListenerCounts[channelName] = nextCount;
      return;
    }

    _typingListenerCounts.remove(channelName);
    _typingControllers.remove(channelName);
    _maybeUnsubscribeChannel(channelName);
  }

  Future<void> _ensureChannelSubscribed(String channelName) async {
    if (_subscribedChannels.contains(channelName) ||
        _pendingSubscriptions.contains(channelName)) {
      return;
    }

    _pendingSubscriptions.add(channelName);

    try {
      await _connect();
      await _subscribe(channelName);
    } catch (_) {
      _pendingSubscriptions.remove(channelName);
      _scheduleResubscribe(channelName);
    }
  }

  void _scheduleResubscribe(String channelName) {
    Future<void>.delayed(const Duration(seconds: 3), () {
      if (!_isChannelActive(channelName)) return;
      if (_subscribedChannels.contains(channelName)) return;
      unawaited(_ensureChannelSubscribed(channelName));
    });
  }

  bool _isChannelActive(String channelName) {
    return _controllers.containsKey(channelName) ||
        _typingControllers.containsKey(channelName);
  }

  Future<void> unsubscribeFromConversation(int conversationId) async {
    releaseMessages(conversationId);
    releaseTyping(conversationId);
  }

  void _maybeUnsubscribeChannel(String channelName) {
    if (_controllers.containsKey(channelName) ||
        _typingControllers.containsKey(channelName)) {
      return;
    }

    _subscribedChannels.remove(channelName);
    _pendingSubscriptions.remove(channelName);
    _send({
      'event': 'pusher:unsubscribe',
      'data': {'channel': channelName},
    });
  }

  String _channelName(int conversationId) =>
      'private-conversation.$conversationId';

  Future<void> disconnect() async {
    await _socketSubscription?.cancel();
    await _channel?.sink.close();
    _socketSubscription = null;
    _channel = null;
    _socketIdCompleter = null;
    _isConnecting = false;
    _subscribedChannels.clear();
    _pendingSubscriptions.clear();
  }

  Future<void> _connect() async {
    if (_channel != null) return;
    if (_isConnecting) {
      await _socketIdCompleter?.future;
      return;
    }

    _isConnecting = true;
    _socketIdCompleter = Completer<String>();
    _channel = WebSocketChannel.connect(ApiConstants.reverbWebSocketUri);
    _socketSubscription = _channel!.stream.listen(
      _handleRawEvent,
      onError: _handleSocketFailure,
      onDone: _handleSocketFailure,
    );

    try {
      await _socketIdCompleter!.future.timeout(
        const Duration(seconds: 10),
        onTimeout: () =>
            throw TimeoutException('WebSocket connection timed out'),
      );
    } catch (_) {
      await disconnect();
      rethrow;
    } finally {
      _isConnecting = false;
    }
  }

  Future<void> _subscribe(String channelName) async {
    final socketId = await _socketIdCompleter!.future;
    final auth = await _authorizeChannel(channelName, socketId);

    _send({
      'event': 'pusher:subscribe',
      'data': {'auth': auth, 'channel': channelName},
    });
  }

  Future<String> _authorizeChannel(String channelName, String socketId) async {
    final token = await tokenStorage.readToken();

    if (token == null) {
      throw StateError('Cannot subscribe to chat without an auth token.');
    }

    final response = await _dio.post<Map<String, dynamic>>(
      ApiConstants.broadcastAuthUrl,
      data: {'socket_id': socketId, 'channel_name': channelName},
      options: Options(
        contentType: Headers.formUrlEncodedContentType,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ),
    );

    return response.data!['auth'] as String;
  }

  void _handleRawEvent(dynamic raw) {
    final event = jsonDecode(raw as String) as Map<String, dynamic>;
    final eventName = event['event'] as String?;

    if (eventName == 'pusher:connection_established') {
      final data = _decodeData(event['data']);
      _socketIdCompleter?.complete(data['socket_id'] as String);
      return;
    }

    if (eventName == 'pusher:ping') {
      _send({'event': 'pusher:pong', 'data': {}});
      return;
    }

    if (eventName == 'pusher_internal:subscription_succeeded') {
      final data = _decodeData(event['data']);
      final channel = data['channel'] as String?;
      if (channel != null) {
        _pendingSubscriptions.remove(channel);
        _subscribedChannels.add(channel);
      }
      return;
    }

    if (eventName == 'pusher:subscription_error') {
      final data = _decodeData(event['data']);
      final channel = data['channel'] as String?;
      if (channel != null) {
        _subscribedChannels.remove(channel);
        _pendingSubscriptions.remove(channel);
        _scheduleResubscribe(channel);
      }
      return;
    }

    final channelName = event['channel'] as String?;
    final data = _decodeData(event['data']);

    if (_isTypingEvent(eventName)) {
      final typingController = _typingControllers[channelName];
      if (typingController == null || typingController.isClosed) return;

      final userId = data['user_id'];
      final isTyping = data['is_typing'];
      if (userId is! num) return;

      final isTypingValue = switch (isTyping) {
        bool value => value,
        num value => value != 0,
        _ => false,
      };

      typingController.add(
        TypingEvent(userId: userId.toInt(), isTyping: isTypingValue),
      );
      return;
    }

    if (!_isMessageEvent(eventName)) return;

    final controller = _controllers[channelName];
    if (controller == null || controller.isClosed) return;

    final messageJson = _toJsonMap(data['message']);
    if (messageJson.isEmpty) return;

    try {
      final message = ChatMessageModel.fromJson(messageJson);
      controller.add(message);
    } on Object {
      // Ignore malformed realtime payloads.
    }
  }

  bool _isTypingEvent(String? eventName) {
    if (eventName == null) return false;
    return eventName == 'user.typing' || eventName.endsWith('user.typing');
  }

  bool _isMessageEvent(String? eventName) {
    if (eventName == null) return false;
    return eventName == 'message.sent' ||
        eventName.endsWith('message.sent') ||
        eventName.endsWith('MessageSent');
  }

  void _handleSocketFailure([Object? error, StackTrace? stackTrace]) {
    _channel = null;
    _socketIdCompleter = null;
    _isConnecting = false;
    _subscribedChannels.clear();
    _pendingSubscriptions.clear();

    final channelNames = {
      ..._controllers.keys,
      ..._typingControllers.keys,
    };
    for (final channelName in channelNames) {
      unawaited(_ensureChannelSubscribed(channelName));
    }
  }

  Map<String, dynamic> _decodeData(dynamic data) {
    if (data is String) {
      final decoded = jsonDecode(data);
      return _toJsonMap(decoded);
    }
    return _toJsonMap(data);
  }

  Map<String, dynamic> _toJsonMap(dynamic value) {
    if (value == null) return {};
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);

    try {
      final normalized = jsonDecode(jsonEncode(value));
      if (normalized is Map) {
        return Map<String, dynamic>.from(normalized);
      }
    } on Object {
      // Fall through to empty map.
    }

    return {};
  }

  void _send(Map<String, dynamic> payload) {
    _channel?.sink.add(jsonEncode(payload));
  }
}
