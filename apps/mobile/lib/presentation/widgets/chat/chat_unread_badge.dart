import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

class ChatUnreadBadge extends StatelessWidget {
  const ChatUnreadBadge({required this.count, super.key});

  final int count;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();

    final label = count > 99 ? '99+' : '$count';
    final size = switch (label.length) {
      1 => 24.0,
      2 => 26.0,
      _ => 28.0,
    };
    final fontSize = switch (label.length) {
      1 => 12.0,
      2 => 11.0,
      _ => 9.0,
    };

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppTheme.primary,
        shape: BoxShape.circle,
      ),
      child: Text(
        label,
        style: TextStyle(
          color: Colors.white,
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          height: 1,
        ),
      ),
    );
  }
}
