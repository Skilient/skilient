import 'dart:async';
import 'dart:io';

import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/app_identity.dart';
import 'package:skilient/core/api/gateway_http.dart';
import 'package:skilient/core/api/live_api_client.dart';
import 'package:skilient/core/auth/live_auth_repository.dart';
import 'package:skilient/core/config/app_env.dart';
import 'package:skilient/core/config/live_config_repository.dart';
import 'package:skilient/core/gate/web_gate.dart';
import 'package:skilient/core/media/live_media_uploader.dart';
import 'package:skilient/core/push/firebase_transport.dart';
import 'package:skilient/core/push/live_push_client.dart';
import 'package:skilient/core/push/notification_shade.dart';
import 'package:skilient/core/realtime/live_realtime_client.dart';
import 'package:skilient/core/session/secure_session_store.dart';
import 'package:skilient/core/session/session.dart';
import 'package:skilient/core/storage/key_value_store.dart';
import 'package:skilient/core/ui/image_source.dart';
import 'package:skilient/core/web/live_web_opener.dart';

/// The real implementation of everything in lib/core, wired together. `main` awaits [start] and overrides the
/// providers in lib/providers.dart with these.
class LiveCore {
  /// Only for tests: the app uses [start].
  @visibleForTesting
  LiveCore({
    required this.env,
    required this.identity,
    required KeyValueStore secure,
    required KeyValueStore preferences,
    required http.Client client,
    required PushTransport? pushTransport,
    required NotificationShade shade,
    connect.HttpClient? connectClient,
    OpenSocket? openSocket,
  }) : session = SecureSessionStore(secure),
       web = LiveWebOpener(env.webUrl) {
    final gateway = GatewayHttp(env: env, identity: identity, client: client);
    auth = LiveAuthRepository(env: env, store: session, gateway: gateway, api: () => api, unregisterPushes: () => push.disable());
    api = LiveApiClient(env: env, identity: identity, accessToken: auth.accessToken, httpClient: connectClient);
    config = LiveConfigRepository(gateway: gateway, storage: preferences);
    media = LiveMediaUploader(gateway: gateway, accessToken: auth.accessToken);
    realtime = openSocket == null
        ? LiveRealtimeClient(flavor: env.flavor, config: config, accessToken: auth.accessToken)
        : LiveRealtimeClient(flavor: env.flavor, config: config, accessToken: auth.accessToken, openSocket: openSocket);
    push = LivePushClient(transport: pushTransport, shade: shade, storage: secure, api: () => api, version: identity.version, signedIn: () => session.current != null);
    session.changes.listen(_sessionChanged);
  }

  final AppEnv env;
  final AppIdentity identity;
  final SecureSessionStore session;
  final LiveWebOpener web;
  final gate = const WebGate();
  late final LiveAuthRepository auth;
  late final ApiClient api;
  late final LiveConfigRepository config;
  late final LiveMediaUploader media;
  late final LiveRealtimeClient realtime;
  late final LivePushClient push;
  AppLifecycleListener? _lifecycle;
  String? _userId;

  /// Builds everything for [env] and reads what the phone remembers, so the first screen is the right one. It doesn't
  /// wait for the network. Call it once, after `WidgetsFlutterBinding.ensureInitialized()`.
  static Future<LiveCore> start(AppEnv env) async {
    SkImages.provider = SkImages.cached;
    final core = LiveCore(
      env: env,
      identity: await AppIdentity.read(),
      secure: const SecureKeyValueStore(),
      preferences: PreferencesStore(),
      client: IOClient(HttpClient()..connectionTimeout = const Duration(seconds: 10)),
      pushTransport: FirebaseTransport.configured(env) ? FirebaseTransport(env) : null,
      shade: LocalNotificationShade(),
    );
    await core.restore();
    return core;
  }

  @visibleForTesting
  Future<void> restore() async {
    await Future.wait([session.load(), config.restore()]);
    _userId = session.current?.claims?.userId;
    _lifecycle ??= AppLifecycleListener(onStateChange: realtime.lifecycleChanged);
    config.load().ignore();
    push.start().ignore();
  }

  /// Whatever ended the session, the phone keeps nothing live of that person's.
  void _sessionChanged(Session? next) {
    final userId = next?.claims?.userId;
    final before = _userId;
    _userId = userId;
    if (before == null || before == userId) return;
    realtime.close().ignore();
    push.sessionEnded().ignore();
    SkImages.forget().ignore();
  }

  void dispose() => _lifecycle?.dispose();
}
