import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/api/gateway_http.dart';
import 'package:skilient/core/api/live_api_client.dart';
import 'package:skilient/core/media/media_uploader.dart';

/// An image ready to send.
typedef ShrunkImage = ({Uint8List bytes, String contentType});

/// Makes an image no larger than it needs to be, or returns null for something that isn't one.
typedef ShrinkImage = Future<ShrunkImage?> Function(Uint8List bytes, UploadKind kind);

/// `POST /api/app/upload`, after shrinking the image on the phone (a photo straight from the camera is over the
/// gateway's limits, and slow to send).
class LiveMediaUploader implements MediaUploader {
  LiveMediaUploader({required GatewayHttp gateway, required AccessToken accessToken, ShrinkImage shrink = shrinkImage})
    : _gateway = gateway,
      _accessToken = accessToken,
      _shrink = shrink;

  static const _mb = 1024 * 1024;

  final GatewayHttp _gateway;
  final AccessToken _accessToken;
  final ShrinkImage _shrink;

  @override
  Future<UploadedImage> upload(Uint8List bytes, {required UploadKind kind, String? threadId, void Function(double progress)? onProgress}) async {
    if (kind == UploadKind.chat && (threadId == null || threadId.isEmpty)) throw ArgumentError.notNull('threadId');
    final image = await _shrink(bytes, kind);
    if (image == null) throw _refused('not_an_image', "That file isn't an image we can read. Use JPEG, PNG or WebP.");
    if (image.bytes.length > (kind == UploadKind.cover ? 8 : 5) * _mb) throw _refused('too_large', 'That image is too large. Choose a smaller one.');

    final query = Uri(queryParameters: {'kind': kind.name, if (kind == UploadKind.chat) 'thread': threadId}).query;
    Future<Map<String, Object?>> send(String? token) =>
        _gateway.upload('upload?$query', image.bytes, contentType: image.contentType, token: token, onProgress: onProgress);
    final token = await _accessToken();
    Map<String, Object?> reply;
    try {
      reply = await send(token);
    } on ApiFailure catch (failure) {
      if (failure.kind != FailureKind.signedOut || token == null) rethrow;
      var fresh = await _accessToken();
      if (fresh == token) fresh = await _accessToken(forceRefresh: true);
      if (fresh == null) rethrow;
      reply = await send(fresh);
    }
    if (reply case {'path': final String path, 'width': final num width, 'height': final num height}) {
      return UploadedImage(path: path, width: width.toInt(), height: height.toInt());
    }
    throw const ApiFailure(kind: FailureKind.unavailable, message: ApiFailure.unavailableMessage);
  }

  static ApiFailure _refused(String reason, String message) => ApiFailure(kind: FailureKind.refused, service: 'app', reason: reason, message: message);
}

/// The shorter side to shrink to so the image still fills what the server keeps: 2,000 px on the longer side of a post
/// or chat image, 512 × 512 for an avatar and 1,500 × 500 for a cover (apps/web/lib/images/reencode.ts). Null when the
/// image is already within it.
int? shortSideFor(UploadKind kind, int width, int height) {
  final double scale = switch (kind) {
    UploadKind.post || UploadKind.chat => 2000 / max(width, height),
    UploadKind.avatar => 512 / min(width, height),
    UploadKind.cover => max(1500 / width, 500 / height),
  };
  return scale >= 1 ? null : max(1, (min(width, height) * scale).round());
}

/// Smaller files than this go as they are when their size is right.
const _smallEnough = 1536 * 1024;

Future<ShrunkImage?> shrinkImage(Uint8List bytes, UploadKind kind) async {
  final int width, height;
  try {
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    final image = await ui.ImageDescriptor.encoded(buffer);
    (width, height) = (image.width, image.height);
    image.dispose();
    buffer.dispose();
  } on Object {
    return null;
  }
  final type = contentTypeOf(bytes);
  final side = shortSideFor(kind, width, height);
  if (type != null && side == null && bytes.length <= _smallEnough) return (bytes: bytes, contentType: type);
  // JPEG has no transparency, so anything that may have some becomes WebP.
  final jpeg = type == 'image/jpeg';
  final short = side ?? min(width, height);
  try {
    // The compressor keeps each side at least this long: given the shorter one twice, it doesn't matter which way up
    // the camera stored the photo.
    final shrunk = await FlutterImageCompress.compressWithList(bytes, minWidth: short, minHeight: short, quality: 85, format: jpeg ? CompressFormat.jpeg : CompressFormat.webp);
    return shrunk.isEmpty ? null : (bytes: shrunk, contentType: jpeg ? 'image/jpeg' : 'image/webp');
  } on Exception {
    // The gateway shrinks it too, if it is small enough to send.
    return type == null ? null : (bytes: bytes, contentType: type);
  }
}

/// The type from the bytes, of the three the gateway takes.
String? contentTypeOf(Uint8List bytes) {
  bool at(int offset, List<int> magic) {
    if (bytes.length < offset + magic.length) return false;
    for (var i = 0; i < magic.length; i++) {
      if (bytes[offset + i] != magic[i]) return false;
    }
    return true;
  }

  if (at(0, const [0xff, 0xd8, 0xff])) return 'image/jpeg';
  if (at(0, const [0x89, 0x50, 0x4e, 0x47])) return 'image/png';
  if (at(0, const [0x52, 0x49, 0x46, 0x46]) && at(8, const [0x57, 0x45, 0x42, 0x50])) return 'image/webp';
  return null;
}
