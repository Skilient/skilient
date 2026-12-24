import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;

import '../models/json_helpers.dart';
import 'skilient_exception.dart';
import 'skilient_rpc_client.dart';

@immutable
class EncodedImage {
  const EncodedImage({
    required this.bytes,
    required this.width,
    required this.height,
  });

  final Uint8List bytes;
  final int width;
  final int height;
}

@immutable
class UploadedMedia {
  const UploadedMedia({
    required this.path,
    required this.bytes,
    this.width = 0,
    this.height = 0,
  });

  final String path;
  final int bytes;
  final int width;
  final int height;

  Map<String, dynamic> toMediaJson() => {
        'path': path,
        'width': width,
        'height': height,
      };
}

/// Encodes and resizes a picked image to stripped-EXIF WebP.
abstract class ImageEncoder {
  Future<EncodedImage> encodeWebp(
    Uint8List input, {
    int maxDimension = 1920,
    int quality = 82,
  });
}

/// Uses Android's native `Bitmap.compress(WEBP_LOSSY)` via MainActivity's
/// MethodChannel for fast, zero-bloat WebP encoding on mid-range devices.
class AndroidMethodChannelWebpEncoder implements ImageEncoder {
  static const _channel = MethodChannel('com.skilient.mobile/image_encoder');

  @override
  Future<EncodedImage> encodeWebp(
    Uint8List input, {
    int maxDimension = 1920,
    int quality = 82,
  }) async {
    try {
      final result = await _channel.invokeMapMethod<String, dynamic>(
        'encodeWebp',
        {
          'bytes': input,
          'maxDimension': maxDimension,
          'quality': quality,
        },
      );
      if (result != null && result['bytes'] is Uint8List) {
        return EncodedImage(
          bytes: result['bytes'] as Uint8List,
          width: (result['width'] as num?)?.toInt() ?? 0,
          height: (result['height'] as num?)?.toInt() ?? 0,
        );
      }
    } on MissingPluginException {
      // Fall through to pure-Dart inspection when running in headless unit tests.
    }

    final decoded = img.decodeImage(input);
    return EncodedImage(
      bytes: input,
      width: decoded?.width ?? 0,
      height: decoded?.height ?? 0,
    );
  }
}

/// Uploads WebP images and PDFs directly to Azure Blob Storage SAS URLs
/// provisioned by `media/CreateUpload`.
class MediaUploader {
  MediaUploader({
    required this.rpcClient,
    ImageEncoder? encoder,
    http.Client? httpClient,
  })  : _encoder = encoder ?? AndroidMethodChannelWebpEncoder(),
        _http = httpClient ?? http.Client();

  final SkilientRpcClient rpcClient;
  final ImageEncoder _encoder;
  final http.Client _http;

  /// Encodes image bytes to WebP, requests a SAS link via `media/CreateUpload`,
  /// and PUTs directly to Azure Blob Storage.
  Future<UploadedMedia> uploadImage({
    required String bucket,
    required Uint8List bytes,
    String folder = '',
    int maxDimension = 1920,
    int quality = 82,
  }) async {
    final encoded = await _encoder.encodeWebp(
      bytes,
      maxDimension: maxDimension,
      quality: quality,
    );

    final createRes = await rpcClient.mutate('media', 'CreateUpload', {
      'bucket': bucket,
      'mime': 'image/webp',
      'bytes': encoded.bytes.length,
      'folder': folder,
    });

    final path = readString(createRes, 'path');
    final uploadUrl = readString(createRes, 'url');
    final rawHeaders = readMap(createRes, 'headers') ?? const {};
    if (path.isEmpty || uploadUrl.isEmpty) {
      throw const SkilientNetworkException('Upload link was missing from server.');
    }

    final putHeaders = <String, String>{
      for (final e in rawHeaders.entries) e.key: e.value.toString(),
      'Content-Type': 'image/webp',
    };

    final putResponse = await _http.put(
      Uri.parse(uploadUrl),
      headers: putHeaders,
      body: encoded.bytes,
    );
    if (putResponse.statusCode < 200 || putResponse.statusCode >= 300) {
      throw SkilientNetworkException(
        'Direct media upload failed (HTTP ${putResponse.statusCode}).',
      );
    }

    return UploadedMedia(
      path: path,
      bytes: encoded.bytes.length,
      width: encoded.width,
      height: encoded.height,
    );
  }

  /// Requests a SAS upload URL for an `application/pdf` file and PUTs directly.
  Future<UploadedMedia> uploadPdf({
    required String bucket,
    required Uint8List bytes,
    String folder = '',
  }) async {
    final createRes = await rpcClient.mutate('media', 'CreateUpload', {
      'bucket': bucket,
      'mime': 'application/pdf',
      'bytes': bytes.length,
      'folder': folder,
    });

    final path = readString(createRes, 'path');
    final uploadUrl = readString(createRes, 'url');
    final rawHeaders = readMap(createRes, 'headers') ?? const {};
    if (path.isEmpty || uploadUrl.isEmpty) {
      throw const SkilientNetworkException('Upload link was missing from server.');
    }

    final putHeaders = <String, String>{
      for (final e in rawHeaders.entries) e.key: e.value.toString(),
      'Content-Type': 'application/pdf',
    };

    final putResponse = await _http.put(
      Uri.parse(uploadUrl),
      headers: putHeaders,
      body: bytes,
    );
    if (putResponse.statusCode < 200 || putResponse.statusCode >= 300) {
      throw SkilientNetworkException(
        'Direct PDF upload failed (HTTP ${putResponse.statusCode}).',
      );
    }

    return UploadedMedia(path: path, bytes: bytes.length);
  }
}
