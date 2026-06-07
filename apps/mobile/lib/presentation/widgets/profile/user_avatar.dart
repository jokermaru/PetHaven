import 'dart:io';

import 'package:flutter/material.dart';

class UserAvatar extends StatelessWidget {
  const UserAvatar({
    required this.name,
    this.imageUrl,
    this.imageFile,
    this.radius = 56,
    this.showEditOverlay = false,
    this.onTap,
    super.key,
  });

  final String name;
  final String? imageUrl;
  final File? imageFile;
  final double radius;
  final bool showEditOverlay;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final initials = name.characters.isEmpty
        ? '?'
        : name.characters.first.toUpperCase();

    final avatar = Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: colorScheme.primary, width: 2),
      ),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: colorScheme.primaryContainer,
        backgroundImage: imageFile != null
            ? FileImage(imageFile!)
            : imageUrl != null
            ? NetworkImage(imageUrl!)
            : null,
        onBackgroundImageError: imageUrl != null ? (_, _) {} : null,
        child: imageFile == null && imageUrl == null
            ? Text(
                initials,
                style: TextStyle(
                  fontSize: radius * 0.85,
                  color: colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              )
            : null,
      ),
    );

    if (!showEditOverlay && onTap == null) {
      return avatar;
    }

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          avatar,
          if (showEditOverlay)
            Positioned(
              right: 0,
              bottom: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: colorScheme.surface, width: 2),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Icon(
                    Icons.camera_alt_rounded,
                    size: radius * 0.28,
                    color: colorScheme.onPrimary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
