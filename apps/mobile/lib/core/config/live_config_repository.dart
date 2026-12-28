import 'dart:convert';

import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/api/gateway_http.dart';
import 'package:skilient/core/config/app_config.dart';
import 'package:skilient/core/storage/key_value_store.dart';

/// `GET /api/app/config`, with the last answer kept on disk so the app starts without a connection.
class LiveConfigRepository implements ConfigRepository {
  LiveConfigRepository({required GatewayHttp gateway, required KeyValueStore storage}) : _gateway = gateway, _storage = storage;

  static const storageKey = 'app_config';

  final GatewayHttp _gateway;
  final KeyValueStore _storage;
  AppConfig? _current;

  @override
  AppConfig? get current => _current;

  /// Reads the last known config, at start.
  Future<void> restore() async {
    try {
      final saved = await _storage.read(storageKey);
      if (saved != null) _current ??= parse(jsonDecode(saved));
    } on Exception {
      // Unreadable: the next load replaces it.
    }
  }

  @override
  Future<AppConfig> load() async {
    try {
      final json = await _gateway.get('config');
      final config = parse(json);
      if (config == null) throw const ApiFailure(kind: FailureKind.unavailable, message: ApiFailure.unavailableMessage);
      _current = config;
      try {
        await _storage.write(storageKey, jsonEncode(json));
      } on Exception {
        // It is still in memory; the next start asks again.
      }
      return config;
    } on ApiFailure {
      if (_current case final known?) return known;
      rethrow;
    }
  }

  static AppConfig? parse(Object? json) {
    if (json is! Map<String, Object?>) return null;
    Uri? address(String key) {
      final url = json[key] is String ? Uri.tryParse(json[key]! as String) : null;
      return url != null && url.host.isNotEmpty && (url.isScheme('https') || url.isScheme('http')) ? url : null;
    }

    final realtime = address('realtime_url'), media = address('media_url');
    if (realtime == null || media == null) return null;
    final minBuild = json['min_build'];
    final portals = json['portals'];
    return AppConfig(
      realtimeUrl: realtime,
      mediaUrl: media,
      minBuild: minBuild is num ? minBuild.toInt() : 0,
      recruiterPortal: portals is Map && portals['recruiter'] == true,
      universityPortal: portals is Map && portals['university'] == true,
    );
  }
}
