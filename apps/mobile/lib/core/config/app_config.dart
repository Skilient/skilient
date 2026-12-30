/// What the gateway tells the app at start (`GET /api/app/config`, docs/mobile/gateway.md).
class AppConfig {
  const AppConfig({required this.realtimeUrl, required this.mediaUrl, this.minBuild = 0, this.recruiterPortal = false, this.universityPortal = false});

  final Uri realtimeUrl;

  /// The public media host: image paths hang off it by bucket.
  final Uri mediaUrl;

  /// The oldest build that still works; an older one asks the person to update.
  final int minBuild;
  final bool recruiterPortal;
  final bool universityPortal;

  /// The address of a public image, or null when there is none (web's `publicImageUrl`).
  String? imageUrl(String bucket, String? path) {
    if (path == null || path.isEmpty) return null;
    final base = mediaUrl.toString().replaceFirst(RegExp(r'/$'), '');
    return '$base/$bucket/${path.split('/').map(Uri.encodeComponent).join('/')}';
  }
}

abstract interface class ConfigRepository {
  /// The last known config, from memory or disk; null on a first start.
  AppConfig? get current;

  /// Fetches the config; falls back to the last known one when offline. Throws `ApiFailure` when there is none.
  Future<AppConfig> load();
}
