import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/widgets.dart';

/// Where photos come from. The app keeps them on disk (`lib/core/live.dart` switches that on); tests, which have no
/// disk cache, load them plainly.
abstract final class SkImages {
  static ImageProvider Function(String url) provider = plain;

  static ImageProvider plain(String url) => NetworkImage(url);

  static ImageProvider cached(String url) => CachedNetworkImageProvider(url, cacheKey: cacheKey(url));

  /// A signed link is different every time for the same photo, so its photo is kept under the address alone.
  static String cacheKey(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.queryParameters.containsKey('sig')) return url;
    return uri.replace(query: '').toString();
  }

  /// Forgets every photo, when someone signs out: chat images are theirs alone.
  static Future<void> forget() async {
    PaintingBinding.instance.imageCache.clear();
    if (provider != cached) return;
    try {
      await CachedNetworkImageProvider.defaultCacheManager.emptyCache();
    } on Exception {
      // The cache ages out on its own.
    }
  }
}
