import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../../../core/constants/api_constants.dart';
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

  Stream<ChatMessageModel> subscribeToConversation(int conversationId) {
    final channelName = 'private-conversation.$conversationId';
    final controller = StreamController<ChatMessageModel>();
    _controllers[channelName] = controller;

    controller.onListen = () async {
      try {
        await _connect();
        await _subscribe(channelName);
      } catch (error, stackTrace) {
        controller.addError(error, stackTrace);
      }
    };

    controller.onCancel = () async {
      await unsubscribeFromConversation(conversationId);
      await controller.close();
    };

    return controller.stream;
  }

  Future<void> unsubscribeFromConversation(int conversationId) async {
    final channelName = 'private-conversation.$conversationId';
    _controllers.remove(channelName);
    _send({
      'event': 'pusher:unsubscribe',
      'data': {'channel': channelName},
    });
  }

  Future<void> disconnect() async {
    await _socketSubscription?.cancel();
    await _channel?.sink.close();
    _socketSubscription = null;
    _channel = null;
    _socketIdCompleter = null;
  }

  Future<void> _connect() async {
    if (_channel != null) return;

    _socketIdCompleter = Completer<String>();
    _channel = WebSocketChannel.connect(ApiConstants.reverbWebSocketUri);
    _socketSubscription = _channel!.stream.listen(
      _handleRawEvent,
      onError: _addSocketError,
      onDone: () {
        _channel = null;
        _socketIdCompleter = null;
      },
    );

    await _socketIdCompleter!.future.timeout(
      const Duration(seconds: 10),
      onTimeout: () => throw TimeoutException('WebSocket connection timed out'),
    );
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

    if (eventName != 'message.sent') return;

    final channelName = event['channel'] as String?;
    final controller = _controllers[channelName];
    if (controller == null || controller.isClosed) return;

    final data = _decodeData(event['data']);
    final message = ChatMessageModel.fromJson(
      data['message'] as Map<String, dynamic>,
    );
    controller.add(message);
  }

  Map<String, dynamic> _decodeData(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return jsonDecode(data as String) as Map<String, dynamic>;
  }

  void _send(Map<String, dynamic> payload) {
    _channel?.sink.add(jsonEncode(payload));
  }

  void _addSocketError(Object error, StackTrace stackTrace) {
    for (final controller in _controllers.values) {
      if (!controller.isClosed) controller.addError(error, stackTrace);
    }
  }
}
