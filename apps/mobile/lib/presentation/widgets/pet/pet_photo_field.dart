import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/pet_image_picker_flow.dart';

class PetPhotoField extends StatelessWidget {
  const PetPhotoField({
    required this.localFile,
    required this.remoteUrl,
    required this.onLocalFileChanged,
    required this.onRemoveRemote,
    this.enabled = true,
    this.showLabel = false,
    super.key,
  });

  final File? localFile;
  final String? remoteUrl;
  final ValueChanged<File?> onLocalFileChanged;
  final VoidCallback onRemoveRemote;
  final bool enabled;
  final bool showLabel;

  bool get _hasPhoto =>
      localFile != null || (remoteUrl != null && remoteUrl!.isNotEmpty);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showLabel) ...[
          Text(
            'Pet photo',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
        ],
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: enabled ? () => _openPicker(context) : null,
            borderRadius: BorderRadius.circular(28),
            child: SizedBox(
              width: 132,
              child: Column(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: ColoredBox(
                            color: const Color(0xFFE8EDF2),
                            child: _buildPreview(),
                          ),
                        ),
                      ),
                      if (enabled)
                        Positioned(
                          right: 8,
                          bottom: 8,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: AppTheme.primary,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: const Padding(
                              padding: EdgeInsets.all(8),
                              child: Icon(
                                Icons.camera_alt_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _hasPhoto ? 'Change photo' : 'Add photo',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPreview() {
    if (localFile != null) {
      return Image.file(localFile!, fit: BoxFit.cover);
    }

    if (remoteUrl != null && remoteUrl!.isNotEmpty) {
      return Image.network(
        remoteUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const _Placeholder(),
      );
    }

    return const _Placeholder();
  }

  Future<void> _openPicker(BuildContext context) async {
    final action = await PetImagePickerFlow.showActionSheet(
      context: context,
      allowRemove: _hasPhoto,
    );

    if (!context.mounted || action == null) return;

    switch (action) {
      case PetImagePickerAction.remove:
        onLocalFileChanged(null);
        onRemoveRemote();
      case PetImagePickerAction.camera:
        final file = await PetImagePickerFlow.pickAndPrepare(
          context,
          ImageSource.camera,
        );
        if (file != null) onLocalFileChanged(file);
      case PetImagePickerAction.gallery:
        final file = await PetImagePickerFlow.pickAndPrepare(
          context,
          ImageSource.gallery,
        );
        if (file != null) onLocalFileChanged(file);
    }
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Icon(Icons.pets, size: 40, color: Color(0xFF9CA3AF)),
    );
  }
}
