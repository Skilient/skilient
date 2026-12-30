import 'dart:convert';

import 'package:skilient/core/push/push_crypto.dart';
import 'package:skilient/core/storage/key_value_store.dart';

/// This phone's pushes, in its encrypted storage. There is one while pushes are on: without it nothing that arrives
/// can be read, which is how turning them off, or signing out without a connection, works at once.
class PushRegistration {
  const PushRegistration({required this.keys, this.token = '', this.version = '', this.savedAt = 0});

  static const storageKey = 'push';

  final PushKeys keys;

  /// The Firebase token and app version notify was last told; empty until it has been.
  final String token;
  final String version;

  /// When that was, in milliseconds since the epoch.
  final int savedAt;

  static Future<PushRegistration?> read(KeyValueStore storage) async {
    try {
      final raw = await storage.read(storageKey);
      final json = raw == null ? null : jsonDecode(raw);
      if (json is! Map<String, Object?>) return null;
      final keys = PushKeys.decode(json['keys']);
      if (keys == null) return null;
      String text(String key) => json[key] is String ? json[key]! as String : '';
      return PushRegistration(keys: keys, token: text('token'), version: text('version'), savedAt: json['saved_at'] is int ? json['saved_at']! as int : 0);
    } on Exception {
      return null;
    }
  }

  Future<void> write(KeyValueStore storage) => storage.write(storageKey, jsonEncode({'keys': keys.encode(), 'token': token, 'version': version, 'saved_at': savedAt}));
}
