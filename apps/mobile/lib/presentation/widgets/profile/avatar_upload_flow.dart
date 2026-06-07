import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/utils/avatar_picker_flow.dart';
import '../../../core/utils/result.dart';
import '../../providers/auth_provider.dart';

class AvatarUploadFlow {
  AvatarUploadFlow._();

  static Future<void> show({
    required BuildContext context,
    required WidgetRef ref,
    required bool hasAvatar,
  }) async {
    final action = await AvatarPickerFlow.showActionSheet(
      context: context,
      allowRemove: hasAvatar,
    );

    if (!context.mounted || action == null) {
      return;
    }

    switch (action) {
      case AvatarPickerAction.remove:
        await _removeAvatar(context, ref);
      case AvatarPickerAction.camera:
        await _pickAndUpload(context, ref, ImageSource.camera);
      case AvatarPickerAction.gallery:
        await _pickAndUpload(context, ref, ImageSource.gallery);
    }
  }

  static Future<void> _pickAndUpload(
    BuildContext context,
    WidgetRef ref,
    ImageSource source,
  ) async {
    final prepared = await AvatarPickerFlow.pickAndPrepare(context, source);

    if (prepared == null || !context.mounted) {
      return;
    }

    await _uploadAvatar(context, ref, prepared);
  }

  static Future<void> _uploadAvatar(
    BuildContext context,
    WidgetRef ref,
    File prepared,
  ) async {
    final messenger = ScaffoldMessenger.of(context);

    messenger.showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 12),
            Text('Uploading avatar...'),
          ],
        ),
        duration: Duration(minutes: 1),
      ),
    );

    final result = await ref
        .read(authProvider.notifier)
        .uploadAvatar(file: prepared);

    if (!context.mounted) {
      return;
    }

    messenger.hideCurrentSnackBar();

    switch (result) {
      case Success():
        messenger.showSnackBar(
          const SnackBar(content: Text('Avatar updated')),
        );
      case Err(:final failure):
        messenger.showSnackBar(
          SnackBar(content: Text('Upload failed: $failure')),
        );
    }
  }

  static Future<void> _removeAvatar(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final result = await ref.read(authProvider.notifier).removeAvatar();

    if (!context.mounted) {
      return;
    }

    switch (result) {
      case Success():
        messenger.showSnackBar(
          const SnackBar(content: Text('Avatar removed')),
        );
      case Err(:final failure):
        messenger.showSnackBar(
          SnackBar(content: Text('Could not remove avatar: $failure')),
        );
    }
  }
}
