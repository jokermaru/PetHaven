import 'chat_message.dart';

class ConversationThreadState {
  const ConversationThreadState({
    required this.messages,
    this.isOtherTyping = false,
  });

  final List<ChatMessage> messages;
  final bool isOtherTyping;

  ConversationThreadState copyWith({
    List<ChatMessage>? messages,
    bool? isOtherTyping,
  }) {
    return ConversationThreadState(
      messages: messages ?? this.messages,
      isOtherTyping: isOtherTyping ?? this.isOtherTyping,
    );
  }
}
