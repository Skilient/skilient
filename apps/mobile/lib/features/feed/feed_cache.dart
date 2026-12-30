import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:skilient/gen/skilient/content/v1/content.pb.dart';
import 'package:skilient/providers.dart';

/// The last first page of Home, so the app opens on posts instead of an empty screen.
abstract interface class FeedCache {
  Future<FeedPageResponse?> read(String userId);
  Future<void> write(String userId, FeedPageResponse page);
  Future<void> clear();
}

/// In the app's cache folder, which Android neither backs up nor shows to other apps.
class FileFeedCache implements FeedCache {
  const FileFeedCache();

  static Future<File> _file() async => File('${(await getApplicationCacheDirectory()).path}/feed.bin');

  @override
  Future<FeedPageResponse?> read(String userId) async {
    try {
      final bytes = await (await _file()).readAsBytes();
      // The owner's id is in front: a page kept for someone else is never shown.
      final owner = userId.codeUnits;
      if (bytes.length < owner.length) return null;
      for (var i = 0; i < owner.length; i++) {
        if (bytes[i] != owner[i]) return null;
      }
      return FeedPageResponse.fromBuffer(bytes.sublist(owner.length));
    } on Object {
      return null;
    }
  }

  @override
  Future<void> write(String userId, FeedPageResponse page) async {
    try {
      await (await _file()).writeAsBytes([...userId.codeUnits, ...page.writeToBuffer()]);
    } on Object {
      // The next start waits for the network instead.
    }
  }

  @override
  Future<void> clear() async {
    try {
      await (await _file()).delete();
    } on Object {
      // There was none.
    }
  }
}

/// Emptied when the person signs out.
final feedCacheProvider = Provider<FeedCache>((ref) {
  const cache = FileFeedCache();
  ref.listen(viewerIdProvider, (before, after) {
    if (before != null && before != after) cache.clear();
  });
  return cache;
});
