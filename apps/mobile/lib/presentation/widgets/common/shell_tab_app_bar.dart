import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/chat_provider.dart';
import '../chat/chat_unread_badge.dart';
import 'user_profile_app_bar_title.dart';

class ShellTabAppBar extends ConsumerWidget implements PreferredSizeWidget {
  const ShellTabAppBar({
    this.actions = const [],
    this.showProfileTitle = true,
    super.key,
  });

  final List<Widget> actions;
  final bool showProfileTitle;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;

    return AppBar(
      automaticallyImplyLeading: false,
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      backgroundColor:
          showProfileTitle ? null : colorScheme.surface,
      title: showProfileTitle ? const UserProfileAppBarTitle() : null,
      actions: [
        ...actions,
        const _ShellChatButton(),
        const SizedBox(width: 8),
      ],
    );
  }
}

class _ShellChatButton extends ConsumerWidget {
  const _ShellChatButton();

  static const double _size = 40;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final totalUnread = ref.watch(
      totalUnreadCountProvider.select((count) => count),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Material(
        color: colorScheme.surfaceContainerHigh,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.goNamed('chat'),
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: _size,
            height: _size,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Icon(
                  Icons.chat_bubble_outline,
                  size: 22,
                  color: colorScheme.primary,
                ),
                if (totalUnread > 0)
                  Positioned(
                    top: -2,
                    right: -2,
                    child: ChatUnreadBadge(count: totalUnread),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
