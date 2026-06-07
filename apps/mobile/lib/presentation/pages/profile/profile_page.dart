import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/pet.dart';
import '../../providers/auth_provider.dart';
import '../../providers/pet_provider.dart';
import '../../widgets/common/floating_pill_nav_bar.dart';
import '../../widgets/common/shell_tab_app_bar.dart';
import '../../widgets/profile/avatar_upload_flow.dart';
import '../../widgets/profile/user_avatar.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(authProvider);
    final petsAsync = ref.watch(petsProvider);
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: const ShellTabAppBar(showProfileTitle: false),
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (user) => user == null
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Not signed in'),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => context.goNamed('login'),
                      child: const Text('Sign In'),
                    ),
                  ],
                ),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(
                  24,
                  16,
                  24,
                  FloatingPillNavBar.scrollBottomPadding,
                ),
                children: [
                  Text(
                    'Profile',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppTheme.text,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 16),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          UserAvatar(
                            name: user.name,
                            imageUrl: user.avatarUrl,
                            radius: 40,
                            showEditOverlay: true,
                            onTap: () => AvatarUploadFlow.show(
                              context: context,
                              ref: ref,
                              hasAvatar: user.avatarUrl != null,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user.name,
                                  style: Theme.of(context).textTheme.titleLarge
                                      ?.copyWith(
                                        color: colorScheme.onSurface,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                                if (user.username != null) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    '@${user.username}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Your Pets',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _PetShortcutRow(petsAsync: petsAsync),
                  const SizedBox(height: 28),
                  Text(
                    'Your Organization',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const _OrganizationShortcutRow(),
                  const SizedBox(height: 28),
                  _ProfileLinkCard(
                    icon: Icons.person_outline,
                    label: 'Account',
                    onTap: () => context.pushNamed('profile.edit'),
                  ),
                  const SizedBox(height: 10),
                  _ProfileLinkCard(
                    icon: Icons.people_alt_outlined,
                    label: 'Contacts',
                    onTap: () => context.pushNamed('chat'),
                  ),
                  const SizedBox(height: 10),
                  _ProfileLinkCard(
                    icon: Icons.business_outlined,
                    label: 'Organization',
                    onTap: () => context.goNamed('organization'),
                  ),
                  const SizedBox(height: 10),
                  _ProfileLinkCard(
                    icon: Icons.calendar_month_outlined,
                    label: 'Calendar',
                  ),
                  const SizedBox(height: 10),
                  const _ProfileLinkCard(
                    icon: Icons.settings_outlined,
                    label: 'Settings',
                  ),
                  const SizedBox(height: 40),
                  _LogoutButton(
                    onTap: () async {
                      await ref.read(authProvider.notifier).logout();
                      if (context.mounted) context.goNamed('landing');
                    },
                  ),
                ],
              ),
      ),
    );
  }
}

class _ProfileShortcutStyle {
  _ProfileShortcutStyle._();

  static const double size = 90;
  static const double radius = 16;
  static const double addSize = size / 2;
  static const double addRadius = radius / 2;
}

class _ShortcutTile extends StatelessWidget {
  const _ShortcutTile({required this.label, this.imageUrl, this.onTap});

  final String label;
  final String? imageUrl;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final image = ClipRRect(
      borderRadius: BorderRadius.circular(_ProfileShortcutStyle.radius),
      child: SizedBox(
        width: _ProfileShortcutStyle.size,
        height: _ProfileShortcutStyle.size,
        child: ColoredBox(
          color: colorScheme.secondaryContainer,
          child: imageUrl != null
              ? Image.network(
                  imageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) =>
                      Icon(Icons.pets, color: colorScheme.onSecondaryContainer),
                )
              : Icon(Icons.pets, color: colorScheme.onSecondaryContainer),
        ),
      ),
    );

    final content = Column(
      children: [
        image,
        const SizedBox(height: 8),
        SizedBox(
          width: _ProfileShortcutStyle.size + 8,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );

    if (onTap == null) {
      return content;
    }

    return InkWell(
      borderRadius: BorderRadius.circular(_ProfileShortcutStyle.radius),
      onTap: onTap,
      child: content,
    );
  }
}

class _AddShortcutTile extends StatelessWidget {
  const _AddShortcutTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final labelStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
      color: Colors.transparent,
      fontWeight: FontWeight.w700,
    );

    return InkWell(
      borderRadius: BorderRadius.circular(_ProfileShortcutStyle.addRadius),
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: _ProfileShortcutStyle.size,
            width: _ProfileShortcutStyle.size,
            child: Center(
              child: Container(
                width: _ProfileShortcutStyle.addSize,
                height: _ProfileShortcutStyle.addSize,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(
                    _ProfileShortcutStyle.addRadius,
                  ),
                  border: Border.all(color: colorScheme.outline, width: 2),
                ),
                child: Icon(
                  Icons.add,
                  size: 20,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: _ProfileShortcutStyle.size + 8,
            child: Text(
              '\u00A0',
              maxLines: 1,
              textAlign: TextAlign.center,
              style: labelStyle,
            ),
          ),
        ],
      ),
    );
  }
}

class _PetShortcutRow extends StatelessWidget {
  const _PetShortcutRow({required this.petsAsync});

  final AsyncValue<List<Pet>> petsAsync;

  @override
  Widget build(BuildContext context) {
    return petsAsync.when(
      loading: () => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _ShortcutTile(label: 'loading'),
          const SizedBox(width: 16),
          _AddShortcutTile(onTap: () => context.pushNamed('pets.new')),
        ],
      ),
      error: (error, stackTrace) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _ShortcutTile(label: 'pets'),
          const SizedBox(width: 16),
          _AddShortcutTile(onTap: () => context.pushNamed('pets.new')),
        ],
      ),
      data: (pets) {
        final visiblePets = pets.take(2).toList();
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final pet in visiblePets) ...[
              _ShortcutTile(
                label: pet.name,
                imageUrl: pet.photoUrl,
                onTap: () => context.goNamed(
                  'pets.edit',
                  pathParameters: {'id': pet.id.toString()},
                  extra: pet,
                ),
              ),
              const SizedBox(width: 16),
            ],
            _AddShortcutTile(onTap: () => context.pushNamed('pets.new')),
          ],
        );
      },
    );
  }
}

class _OrganizationShortcutRow extends StatelessWidget {
  const _OrganizationShortcutRow();

  @override
  Widget build(BuildContext context) {
    // Placeholder until user organizations are wired to the API.
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _AddShortcutTile(
          onTap: () => context.goNamed('organization'),
        ),
      ],
    );
  }
}

class _ProfileLinkCard extends StatelessWidget {
  const _ProfileLinkCard({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(icon, color: colorScheme.onSurfaceVariant),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LogoutButton extends StatelessWidget {
  const _LogoutButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.text,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Center(
            child: Text(
              'Logout',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

