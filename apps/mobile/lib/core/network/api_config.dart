import 'package:flutter/foundation.dart';

/// Environment-driven endpoints for Skilient Mobile.
/// Override via `--dart-define=API_BASE_URL=...`, `--dart-define=REALTIME_URL=...`,
/// and `--dart-define=MEDIA_BASE_URL=...`.
@immutable
class ApiConfig {
  const ApiConfig({
    required this.apiBaseUrl,
    required this.realtimeUrl,
    required this.mediaBaseUrl,
    this.googleClientId,
  });

  factory ApiConfig.fromEnvironment() {
    const api = String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'http://10.0.2.2:3000',
    );
    const rt = String.fromEnvironment(
      'REALTIME_URL',
      defaultValue: 'ws://10.0.2.2:18111/realtime',
    );
    const media = String.fromEnvironment(
      'MEDIA_BASE_URL',
      defaultValue: 'http://10.0.2.2:58100',
    );
    const googleId = String.fromEnvironment(
      'GOOGLE_CLIENT_ID',
      defaultValue: '',
    );
    return ApiConfig(
      apiBaseUrl: _trimTrailingSlash(api),
      realtimeUrl: _trimTrailingSlash(rt),
      mediaBaseUrl: _trimTrailingSlash(media),
      googleClientId: googleId.trim().isEmpty ? null : googleId.trim(),
    );
  }

  final String apiBaseUrl;
  final String realtimeUrl;
  final String mediaBaseUrl;
  final String? googleClientId;

  Uri rpcUri(String service, String method) =>
      Uri.parse('$apiBaseUrl/api/mobile/rpc/$service/$method');

  Uri get healthUri => Uri.parse('$apiBaseUrl/api/mobile/health');
  Uri get cvPdfUri => Uri.parse('$apiBaseUrl/api/mobile/pdf/cv');
  Uri get recordPdfUri => Uri.parse('$apiBaseUrl/api/mobile/pdf/record');

  /// Resolves a stored media path to a full URL when using public buckets.
  String? resolveMediaUrl(String? path, {String bucket = 'avatars'}) {
    if (path == null || path.trim().isEmpty) return null;
    final trimmed = path.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    final cleanPath = trimmed.startsWith('/') ? trimmed.substring(1) : trimmed;
    if (cleanPath.startsWith('$bucket/')) {
      return '$mediaBaseUrl/$cleanPath';
    }
    return '$mediaBaseUrl/$bucket/$cleanPath';
  }

  static String _trimTrailingSlash(String value) =>
      value.endsWith('/') ? value.substring(0, value.length - 1) : value;
}
