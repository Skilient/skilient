import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:skilient/core/media/media_uploader.dart';

/// Lets the person choose a picture; null when they close the gallery. A provider, so a test can choose one.
final pickImageProvider = Provider<Future<Uint8List?> Function(UploadKind kind)>(
  (ref) => (kind) async {
    // Bigger than web stores (512 and 1500 wide), so the gateway has something to work with, and far under its limit.
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: kind == UploadKind.cover ? 2400 : 1200, imageQuality: 90, requestFullMetadata: false);
    return picked?.readAsBytes();
  },
);
