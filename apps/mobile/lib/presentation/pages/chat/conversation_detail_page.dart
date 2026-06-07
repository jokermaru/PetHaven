import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/result.dart';
import '../../../domain/entities/chat_message.dart';
import '../../../domain/entities/conversation.dart';
import '../../../domain/entities/user.dart';
import '../../providers/auth_provider.dart';
import '../../providers/chat_provider.dart';
import '../../widgets/chat/typing_indicator.dart';

class ConversationDetailPage extends ConsumerStatefulWidget {
  const ConversationDetailPage({
    required this.conversationId,
    this.initialParticipant,
    super.key,
  });

  final int conversationId;
  final User? initialParticipant;

  @override
  ConsumerState<ConversationDetailPage> createState() =>
      _ConversationDetailPageState();
}

class _ConversationDetailPageState
    extends ConsumerState<ConversationDetailPage> {
  final _messageCtrl = TextEditingController();
  final _messageFocusNode = FocusNode();
  Timer? _typingStopTimer;
  bool _isTypingActive = false;

  @override
  void initState() {
    super.initState();
    _messageCtrl.addListener(_onMessageChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _messageFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _typingStopTimer?.cancel();
    _isTypingActive = false;
    _messageCtrl.removeListener(_onMessageChanged);
    _messageFocusNode.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  void _onMessageChanged() {
    final hasText = _messageCtrl.text.trim().isNotEmpty;
    if (!hasText) {
      _stopTyping();
      return;
    }

    if (!_isTypingActive) {
      _isTypingActive = true;
      unawaited(
        ref
            .read(chatMutationsProvider.notifier)
            .sendTyping(conversationId: widget.conversationId, isTyping: true),
      );
    }

    _typingStopTimer?.cancel();
    _typingStopTimer = Timer(const Duration(seconds: 2), _stopTyping);
  }

  void _stopTyping() {
    _typingStopTimer?.cancel();
    if (!_isTypingActive) return;

    _isTypingActive = false;
    unawaited(
      ref
          .read(chatMutationsProvider.notifier)
          .sendTyping(conversationId: widget.conversationId, isTyping: false),
    );
  }

  Future<void> _send() async {
    final body = _messageCtrl.text.trim();
    if (body.isEmpty) return;

    _stopTyping();

    final result = await ref
        .read(chatMutationsProvider.notifier)
        .sendMessage(conversationId: widget.conversationId, body: body);
    if (!mounted) return;
    if (result is Success) {
      _messageCtrl.clear();
      _messageFocusNode.requestFocus();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.failureOrNull?.message ?? 'Send failed')),
      );
    }
  }

  User? _resolveOtherParticipant() {
    final currentUserId = ref.watch(authProvider).value?.id;

    final fromConversation = ref
        .watch(conversationDetailProvider(widget.conversationId))
        .maybeWhen(
          data: (conversation) =>
              _otherParticipant(conversation, currentUserId),
          orElse: () => null,
        );
    if (fromConversation != null) return fromConversation;

    if (widget.initialParticipant != null) return widget.initialParticipant;

    final fromContacts = ref
        .watch(chatContactsProvider)
        .maybeWhen(
          data: (contacts) {
            for (final contact in contacts) {
              if (contact.conversationId == widget.conversationId) {
                return contact.user;
              }
            }
            return null;
          },
          orElse: () => null,
        );
    if (fromContacts != null) return fromContacts;

    return ref
        .watch(conversationMessagesProvider(widget.conversationId))
        .maybeWhen(
          data: (thread) {
            for (final message in thread.messages) {
              final sender = message.sender;
              if (sender != null && sender.id != currentUserId) {
                return sender;
              }
            }
            return null;
          },
          orElse: () => null,
        );
  }

  @override
  Widget build(BuildContext context) {
    final threadAsync = ref.watch(
      conversationMessagesProvider(widget.conversationId),
    );
    final currentUserId = ref.watch(authProvider).value?.id;
    final isSending = ref.watch(chatMutationsProvider).isLoading;
    final otherParticipant = _resolveOtherParticipant();

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Column(
        children: [
          _ConversationDetailHeader(
            participant: otherParticipant,
            onBack: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.goNamed('chat');
              }
            },
            onSettings: () {},
          ),
          Expanded(
            child: threadAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) =>
                  Center(child: Text('Unable to load messages: $error')),
              data: (thread) {
                final messages = thread.messages;
                final isOtherTyping = thread.isOtherTyping;

                if (messages.isEmpty && !isOtherTyping) {
                  return const Center(child: Text('No messages yet.'));
                }

                return ListView.separated(
                  reverse: true,
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length + 1,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return _AnimatedTypingSlot(visible: isOtherTyping);
                    }

                    final message = messages[messages.length - index];
                    final isMine = message.senderUserId == currentUserId;

                    return _MessageBubble(message: message, isMine: isMine);
                  },
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageCtrl,
                      focusNode: _messageFocusNode,
                      autofocus: true,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: const InputDecoration(
                        hintText: 'Write a message...',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: isSending ? null : _send,
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedTypingSlot extends StatelessWidget {
  const _AnimatedTypingSlot({required this.visible});

  final bool visible;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      reverseDuration: const Duration(milliseconds: 220),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        final slide =
            Tween<Offset>(
              begin: const Offset(0, 0.4),
              end: Offset.zero,
            ).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            );

        return FadeTransition(
          opacity: animation,
          child: SlideTransition(position: slide, child: child),
        );
      },
      layoutBuilder: (currentChild, previousChildren) {
        return Stack(
          alignment: Alignment.centerLeft,
          clipBehavior: Clip.none,
          children: [...previousChildren, ?currentChild],
        );
      },
      child: visible
          ? const TypingIndicator(key: ValueKey('typing-indicator'))
          : const SizedBox(
              key: ValueKey('typing-hidden'),
              width: double.infinity,
              height: 0,
            ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message, required this.isMine});

  final ChatMessage message;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final bubbleColor = isMine ? AppTheme.primary : const Color(0xFFE5E7EB);
    final textColor = isMine ? Colors.white : AppTheme.text;

    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.75,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: bubbleColor,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft: Radius.circular(isMine ? 16 : 4),
              bottomRight: Radius.circular(isMine ? 4 : 16),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Text(
              message.body,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: textColor, height: 1.35),
            ),
          ),
        ),
      ),
    );
  }
}

class _ConversationDetailHeader extends StatelessWidget {
  const _ConversationDetailHeader({
    required this.participant,
    required this.onBack,
    required this.onSettings,
  });

  final User? participant;
  final VoidCallback onBack;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.viewPaddingOf(context).top;
    final displayName = participant?.name ?? 'Conversation';

    return Container(
      padding: EdgeInsets.fromLTRB(20, topPadding + 12, 20, 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: Row(
        children: [
          _HeaderIconButton(
            icon: Icons.arrow_back_ios_new_rounded,
            onTap: onBack,
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            radius: 20,
            backgroundColor: const Color(0xFFF3F4F6),
            backgroundImage: participant?.avatarUrl != null
                ? NetworkImage(participant!.avatarUrl!)
                : null,
            child: participant?.avatarUrl == null
                ? Text(
                    displayName.characters.first.toUpperCase(),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.text,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  displayName,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppTheme.text,
                  ),
                ),
                if (participant?.username != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    '@${participant!.username}',
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: const Color(0xFF9CA3AF),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
          _HeaderIconButton(icon: Icons.more_horiz_rounded, onTap: onSettings),
        ],
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, size: 20, color: AppTheme.text),
        ),
      ),
    );
  }
}

User? _otherParticipant(Conversation conversation, int? currentUserId) {
  if (conversation.participants.isEmpty) return null;

  if (currentUserId == null) return conversation.participants.first;

  for (final participant in conversation.participants) {
    if (participant.id != currentUserId) return participant;
  }

  return conversation.participants.first;
}
