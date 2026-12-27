import 'dart:typed_data';

enum UploadKind { post, chat, avatar, cover }

class UploadedImage {
  const UploadedImage({required this.path, required this.width, required this.height});

  /// The stored path, to give to the service that attaches it.
  final String path;
  final int width;
  final int height;
}

/// Sends an image through the gateway, which re-encodes it and strips where and when it was taken.
abstract interface class MediaUploader {
  /// [threadId] is required for a chat image. [onProgress] goes from 0 to 1. Throws `ApiFailure`.
  Future<UploadedImage> upload(Uint8List bytes, {required UploadKind kind, String? threadId, void Function(double progress)? onProgress});
}
