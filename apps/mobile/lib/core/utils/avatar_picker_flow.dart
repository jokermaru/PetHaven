import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

import 'avatar_image_processor.dart';

enum AvatarPickerAction { camera, gallery, remove }

class AvatarPickerFlow {
  AvatarPickerFlow._();

  static const _processor = AvatarImageProcessor();
  static final _picker = ImagePicker();

  static Future<AvatarPickerAction?> showActionSheet({
    required BuildContext context,
    bool allowRemove = false,
  }) {
    return showModalBottomSheet<AvatarPickerAction>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take Photo'),
              onTap: () => Navigator.pop(context, AvatarPickerAction.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from Gallery'),
              onTap: () => Navigator.pop(context, AvatarPickerAction.gallery),
            ),
            if (allowRemove)
              ListTile(
                leading: Icon(
                  Icons.delete_outline,
                  color: Theme.of(context).colorScheme.error,
                ),
                title: Text(
                  'Remove Photo',
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
                onTap: () => Navigator.pop(context, AvatarPickerAction.remove),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  static Future<File?> pickAndPrepare(
    BuildContext context,
    ImageSource source,
  ) async {
    final picked = await _picker.pickImage(
      source: source,
      maxWidth: 2048,
      maxHeight: 2048,
      imageQuality: 92,
    );

    if (picked == null || !context.mounted) {
      return null;
    }

    final cropped = await ImageCropper().cropImage(
      sourcePath: picked.path,
      aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
      compressQuality: 92,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Crop Avatar',
          toolbarColor: Theme.of(context).colorScheme.primary,
          toolbarWidgetColor: Theme.of(context).colorScheme.onPrimary,
          initAspectRatio: CropAspectRatioPreset.square,
          lockAspectRatio: true,
          cropStyle: CropStyle.circle,
          hideBottomControls: false,
        ),
        IOSUiSettings(
          title: 'Crop Avatar',
          aspectRatioLockEnabled: true,
          resetAspectRatioEnabled: false,
          cropStyle: CropStyle.circle,
        ),
      ],
    );

    if (cropped == null) {
      return null;
    }

    try {
      return await _processor.prepareForUpload(cropped.path);
    } on AvatarImageProcessorException {
      return null;
    } finally {
      if (File(cropped.path).existsSync()) {
        await File(cropped.path).delete();
      }
    }
  }
}
