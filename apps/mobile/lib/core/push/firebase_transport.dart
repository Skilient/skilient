import 'dart:ui' show DartPluginRegistrant;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/config/app_env.dart';
import 'package:skilient/core/push/notification_shade.dart';
import 'package:skilient/core/push/push_notice.dart';
import 'package:skilient/core/push/push_registration.dart';
import 'package:skilient/core/storage/key_value_store.dart';

/// Whether the phone lets the app show notifications.
enum ShadePermission { notAsked, granted, denied }

/// What carries pushes to this phone.
abstract interface class PushTransport {
  /// Throws when this phone can't receive any.
  Future<void> start();
  Future<ShadePermission> permission();
  Future<ShadePermission> requestPermission();

  /// Whether to keep an address for this phone at all: off until the person turns pushes on.
  Future<void> setActive(bool active);

  /// Where to send this phone's pushes; null without Google Play services. Throws an [ApiFailure] while Google can't
  /// be reached.
  Future<String?> token();
  Stream<String> get tokens;
  Future<void> deleteToken();

  /// Data messages while the app is in front. The rest go to [showBackgroundPush].
  Stream<Map<String, Object?>> get messages;
}

/// Firebase Cloud Messaging, set up from the build's own values and not Google's Gradle plugin.
class FirebaseTransport implements PushTransport {
  FirebaseTransport(this._env);

  static bool configured(AppEnv env) => [env.firebaseApiKey, env.firebaseAppId, env.firebaseSenderId, env.firebaseProjectId].every((value) => value.isNotEmpty);

  final AppEnv _env;
  FirebaseMessaging get _messaging => FirebaseMessaging.instance;

  @override
  Future<void> start() async {
    await Firebase.initializeApp(
      options: FirebaseOptions(apiKey: _env.firebaseApiKey, appId: _env.firebaseAppId, messagingSenderId: _env.firebaseSenderId, projectId: _env.firebaseProjectId),
    );
    FirebaseMessaging.onBackgroundMessage(showBackgroundPush);
  }

  @override
  Future<ShadePermission> permission() async => _read(await _messaging.getNotificationSettings());
  @override
  Future<ShadePermission> requestPermission() async => _read(await _messaging.requestPermission());

  static ShadePermission _read(NotificationSettings settings) => switch (settings.authorizationStatus) {
    AuthorizationStatus.authorized || AuthorizationStatus.provisional => ShadePermission.granted,
    AuthorizationStatus.notDetermined => ShadePermission.notAsked,
    _ => ShadePermission.denied,
  };

  @override
  Future<void> setActive(bool active) => _messaging.setAutoInitEnabled(active);

  // Firebase's newer register() gives an installation id, which needs another field in the send request. The contract
  // (SaveAppDevice.fcm_token) and notify's sender use the token.
  @override
  Future<String?> token() async {
    try {
      // ignore: deprecated_member_use
      return await _messaging.getToken();
    } on FirebaseException catch (error) {
      // No Google Play services: there will never be one.
      if (error.message?.contains('MISSING_INSTANCEID_SERVICE') ?? false) return null;
      throw const ApiFailure(kind: FailureKind.offline, message: ApiFailure.offlineMessage);
    }
  }

  @override
  // ignore: deprecated_member_use
  Stream<String> get tokens => _messaging.onTokenRefresh;
  @override
  // ignore: deprecated_member_use
  Future<void> deleteToken() => _messaging.deleteToken();

  @override
  Stream<Map<String, Object?>> get messages => FirebaseMessaging.onMessage.map((message) => message.data);
}

/// Runs in an isolate of its own while the app is in the background or closed, so it builds the little it needs.
@pragma('vm:entry-point')
Future<void> showBackgroundPush(RemoteMessage message) async {
  DartPluginRegistrant.ensureInitialized();
  final shade = LocalNotificationShade();
  await showPush(message.data, storage: const SecureKeyValueStore(), shade: shade, start: shade.start);
}

/// Shows one push, unless pushes are off, it isn't for this phone, or [skip] says no.
Future<void> showPush(
  Map<String, Object?> data, {
  required KeyValueStore storage,
  required NotificationShade shade,
  Future<void> Function()? start,
  bool Function(PushNotice notice)? skip,
}) async {
  final registration = await PushRegistration.read(storage);
  if (registration == null) return;
  final notice = await PushNotice.open(data, registration.keys);
  if (notice == null || (skip?.call(notice) ?? false)) return;
  await start?.call();
  await shade.show(notice);
}
