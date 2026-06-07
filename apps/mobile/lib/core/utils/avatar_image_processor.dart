import 'dart:io';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path/path.dart' as p;

/// Client-side avatar preparation before upload.
class AvatarImageProcessor {
  const AvatarImageProcessor();

  static const int standardSize = 256;
  static const int highSize = 512;

  Future<File> prepareForUpload(String sourcePath) async {
    final directory = p.dirname(sourcePath);
    final outputPath = p.join(
      directory,
      'avatar_upload_${DateTime.now().millisecondsSinceEpoch}.webp',
    );

    final result = await FlutterImageCompress.compressAndGetFile(
      sourcePath,
      outputPath,
      format: CompressFormat.webp,
      quality: 85,
      minWidth: standardSize,
      minHeight: standardSize,
      keepExif: false,
    );

    if (result == null) {
      throw const AvatarImageProcessorException('Unable to compress avatar.');
    }

    return File(result.path);
  }
}

class AvatarImageProcessorException implements Exception {
  const AvatarImageProcessorException(this.message);

  final String message;

  @override
  String toString() => message;
}
