import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class FloatingPillNavBar extends StatelessWidget {
  const FloatingPillNavBar({
    this.selectedIndex,
    this.onItemSelected,
    super.key,
  });

  /// List bottom padding so scroll content clears the floating nav.
  static const double scrollBottomPadding = 148;

  final int? selectedIndex;
  final ValueChanged<int>? onItemSelected;

  static const _items = [
    _PillNavItem(
      routeName: 'home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
      label: 'Home',
    ),
    _PillNavItem(
      routeName: 'discover',
      icon: Icons.shopping_bag_outlined,
      selectedIcon: Icons.shopping_bag,
      label: 'Discover',
    ),
    _PillNavItem(
      routeName: 'pets',
      icon: Icons.pets_outlined,
      selectedIcon: Icons.pets,
      label: 'Pets',
    ),
    _PillNavItem(
      routeName: 'organization',
      icon: Icons.groups_outlined,
      selectedIcon: Icons.groups,
      label: 'Organization',
    ),
    _PillNavItem(
      routeName: 'profile',
      icon: Icons.person_outline,
      selectedIcon: Icons.person,
      label: 'Profile',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: SafeArea(
        minimum: const EdgeInsets.fromLTRB(28, 0, 28, 28),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            height: 68,
            constraints: const BoxConstraints(maxWidth: 420),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF1F1F1F).withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(36),
              border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.22),
                  blurRadius: 32,
                  offset: const Offset(0, 16),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final entry in _items.indexed)
                  _PillNavButton(
                    item: entry.$2,
                    isSelected: selectedIndex == entry.$1,
                    onTap: () {
                      if (onItemSelected != null) {
                        onItemSelected!(entry.$1);
                        return;
                      }
                      context.goNamed(entry.$2.routeName);
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PillNavButton extends StatelessWidget {
  const _PillNavButton({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  final _PillNavItem item;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final selectedColor = Theme.of(context).colorScheme.primary;

    return Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 52,
          height: 52,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected ? Colors.white : Colors.transparent,
            ),
            child: Icon(
              isSelected ? item.selectedIcon : item.icon,
              color: isSelected ? selectedColor : Colors.white70,
              size: 24,
            ),
          ),
        ),
      ),
    );
  }
}

class _PillNavItem {
  const _PillNavItem({
    required this.routeName,
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final String routeName;
  final IconData icon;
  final IconData selectedIcon;
  final String label;
}
