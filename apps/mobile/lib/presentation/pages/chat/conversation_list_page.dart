import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/chat_contact.dart';
import '../../../domain/entities/conversation.dart';
import '../../../domain/entities/user.dart';
import '../../providers/auth_provider.dart';
import '../../providers/chat_provider.dart';
import '../../widgets/chat/add_contact_dialog.dart';
import '../../widgets/chat/chat_unread_badge.dart';
import '../../widgets/common/floating_pill_nav_bar.dart';

class ConversationListPage extends ConsumerStatefulWidget {
  const ConversationListPage({super.key});

  @override
  ConsumerState<ConversationListPage> createState() =>
      _ConversationListPageState();
}

class _ConversationListPageState extends ConsumerState<ConversationListPage> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _showAddContactDialog() async {
    final added = await AddContactDialog.show(context);

    if (added == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Contact added')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final conversationsAsync = ref.watch(conversationsProvider);
    final contactsAsync = ref.watch(chatContactsProvider);
    final currentUser = ref.watch(authProvider).value;
    return Scaffold(
      extendBody: true,
      backgroundColor: AppTheme.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _MessageHeader(
                searchController: _searchCtrl,
                onSearchChanged: (value) =>
                    setState(() => _query = value.trim()),
                onBack: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.goNamed('organization');
                  }
                },
              ),
              Expanded(
                child: conversationsAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, _) => Center(
                    child: Text('Unable to load chats: $error'),
                  ),
                  data: (conversations) {
                    final filtered = _filterConversations(
                      conversations,
                      currentUser,
                    );

                    return RefreshIndicator(
                      onRefresh: () async {
                        await ref.read(conversationsProvider.notifier).refresh();
                        ref.invalidate(chatContactsProvider);
                      },
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(
                          20,
                          18,
                          20,
                          FloatingPillNavBar.scrollBottomPadding,
                        ),
                        children: [
                          _ChatContactsSection(
                            contactsAsync: contactsAsync,
                            onAddTap: _showAddContactDialog,
                            onContactTap: (contact) => context.goNamed(
                              'chat.detail',
                              pathParameters: {
                                'id': contact.conversationId.toString(),
                              },
                              extra: contact.user,
                            ),
                          ),
                          const SizedBox(height: 22),
                          if (filtered.isEmpty)
                            const Padding(
                              padding: EdgeInsets.only(top: 80),
                              child: Center(
                                child: Text('No conversations yet.'),
                              ),
                            )
                          else
                            ...filtered.map(
                              (conversation) => Padding(
                                padding: const EdgeInsets.only(bottom: 14),
                                child: _ConversationCard(
                                  conversation: conversation,
                                  currentUserId: currentUser?.id,
                                  onTap: () => context.goNamed(
                                    'chat.detail',
                                    pathParameters: {
                                      'id': conversation.id.toString(),
                                    },
                                    extra: _otherParticipant(
                                      conversation,
                                      currentUser?.id,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: FloatingPillNavBar(),
          ),
        ],
      ),
    );
  }

  List<Conversation> _filterConversations(
    List<Conversation> conversations,
    User? currentUser,
  ) {
    if (_query.isEmpty) return conversations;

    final query = _query.toLowerCase();
    return conversations.where((conversation) {
      final other = _otherParticipant(conversation, currentUser?.id);
      final name = other?.name.toLowerCase() ?? '';
      final subtitle = _participantSubtitle(other).toLowerCase();
      final preview = conversation.latestMessage?.body.toLowerCase() ?? '';
      return name.contains(query) ||
          subtitle.contains(query) ||
          preview.contains(query);
    }).toList();
  }
}

class _MessageHeader extends StatelessWidget {
  const _MessageHeader({
    required this.onBack,
    required this.searchController,
    required this.onSearchChanged,
  });

  final VoidCallback onBack;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.viewPaddingOf(context).top;

    return Container(
      padding: EdgeInsets.fromLTRB(20, topPadding + 12, 20, 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _HeaderIconButton(
                icon: Icons.arrow_back_ios_new_rounded,
                onTap: onBack,
              ),
              const SizedBox(width: 12),
              Text(
                'Message',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppTheme.text,
                ),
              ),
              const Spacer(),
              _HeaderIconButton(
                icon: Icons.more_horiz_rounded,
                onTap: () {},
              ),
            ],
          ),
          const SizedBox(height: 16),
          _SearchField(
            controller: searchController,
            onChanged: onSearchChanged,
          ),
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
          width: 42,
          height: 42,
          child: Icon(icon, size: 20, color: AppTheme.text),
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: 'Search',
        prefixIcon: const Icon(Icons.search_rounded),
        filled: true,
        fillColor: const Color(0xFFF1F3F4),
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.4),
          ),
        ),
      ),
    );
  }
}

class _ChatContactsSection extends StatelessWidget {
  const _ChatContactsSection({
    required this.contactsAsync,
    required this.onAddTap,
    required this.onContactTap,
  });

  final AsyncValue<List<ChatContact>> contactsAsync;
  final VoidCallback onAddTap;
  final ValueChanged<ChatContact> onContactTap;

  @override
  Widget build(BuildContext context) {
    final contacts =
        contactsAsync.maybeWhen(data: (data) => data, orElse: () => <ChatContact>[]);
    final storyColors = [
      const Color(0xFFF4A261),
      const Color(0xFF6EC6B8),
      const Color(0xFF7CB9FF),
      const Color(0xFFB794F6),
    ];

    return SizedBox(
      height: 108,
      child: contactsAsync.when(
            loading: () => ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 3,
              separatorBuilder: (_, index) => const SizedBox(width: 14),
              itemBuilder: (_, index) => index == 0
                  ? _ContactAvatar(label: 'Add', icon: Icons.add, onTap: onAddTap)
                  : const _ContactAvatar(label: '...', showPlaceholder: true),
            ),
            error: (_, _) => ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _ContactAvatar(label: 'Add', icon: Icons.add, onTap: onAddTap),
              ],
            ),
            data: (_) => ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: contacts.length + 1,
              separatorBuilder: (_, index) => const SizedBox(width: 14),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _ContactAvatar(
                    label: 'Add',
                    icon: Icons.add,
                    onTap: onAddTap,
                  );
                }

                final contact = contacts[index - 1];
                final username = contact.user.username;

                return _ContactAvatar(
                  label: contact.user.name,
                  subtitle: username != null ? '@$username' : null,
                  imageUrl: contact.user.avatarUrl,
                  initials: contact.user.name.characters.first.toUpperCase(),
                  ringColor: storyColors[(index - 1) % storyColors.length],
                  onTap: () => onContactTap(contact),
                );
              },
            ),
          ),
    );
  }
}

class _ContactAvatar extends StatelessWidget {
  const _ContactAvatar({
    required this.label,
    this.subtitle,
    this.imageUrl,
    this.initials,
    this.icon,
    this.ringColor,
    this.onTap,
    this.showPlaceholder = false,
  });

  final String label;
  final String? subtitle;
  final String? imageUrl;
  final String? initials;
  final IconData? icon;
  final Color? ringColor;
  final VoidCallback? onTap;
  final bool showPlaceholder;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 68,
        child: Column(
          children: [
            Container(
              width: 58,
              height: 58,
              padding: const EdgeInsets.all(2.5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: ringColor != null
                    ? Border.all(color: ringColor!, width: 2)
                    : Border.all(color: const Color(0xFFE5E7EB), width: 2),
              ),
              child: CircleAvatar(
                backgroundColor: const Color(0xFFF3F4F6),
                backgroundImage:
                    imageUrl != null ? NetworkImage(imageUrl!) : null,
                child: showPlaceholder
                    ? null
                    : imageUrl == null
                    ? (icon != null
                          ? Icon(icon, color: AppTheme.text)
                          : Text(
                              initials ?? '?',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppTheme.text,
                              ),
                            ))
                    : null,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppTheme.text,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 2),
              Text(
                subtitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.text.withValues(alpha: 0.45),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ConversationCard extends StatelessWidget {
  const _ConversationCard({
    required this.conversation,
    required this.currentUserId,
    required this.onTap,
  });

  final Conversation conversation;
  final int? currentUserId;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final other = _otherParticipant(conversation, currentUserId);
    final name = other?.name ?? 'Conversation #${conversation.id}';
    final subtitle = _participantSubtitle(other);
    final sentAt = conversation.latestMessage?.sentAt;
    final unreadCount = conversation.unreadCount;

    return Material(
      color: Colors.white,
      elevation: 3,
      shadowColor: Colors.black.withValues(alpha: 0.06),
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              _ParticipantAvatar(user: other),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppTheme.text,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: const Color(0xFF9CA3AF),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 52,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (sentAt != null)
                      Text(
                        _formatRelativeTime(sentAt),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppTheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    if (unreadCount > 0) ...[
                      const SizedBox(height: 8),
                      ChatUnreadBadge(count: unreadCount),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ParticipantAvatar extends StatelessWidget {
  const _ParticipantAvatar({required this.user});

  final User? user;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: const Color(0xFFF3F4F6),
          backgroundImage: user?.avatarUrl != null
              ? NetworkImage(user!.avatarUrl!)
              : null,
          child: user?.avatarUrl == null
              ? Text(
                  (user?.name.isNotEmpty ?? false)
                      ? user!.name.characters.first.toUpperCase()
                      : '?',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.text,
                  ),
                )
              : null,
        ),
        Positioned(
          right: 2,
          bottom: 2,
          child: Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: AppTheme.primary,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
          ),
        ),
      ],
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

String _participantSubtitle(User? user) {
  if (user == null) return 'PetHaven member';

  final persona = user.personas.isNotEmpty
      ? user.personas.first.label
      : 'Member';
  final handle = user.username;

  if (handle != null) {
    return '@$handle · $persona';
  }

  return persona;
}

String _formatRelativeTime(DateTime time) {
  final diff = DateTime.now().difference(time);

  if (diff.inMinutes < 1) return 'now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}min';
  if (diff.inHours < 24) return '${diff.inHours}hr';
  if (diff.inDays < 7) return '${diff.inDays}d';
  return '${time.month}/${time.day}';
}
