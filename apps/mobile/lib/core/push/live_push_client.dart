import 'dart:async';

import 'package:flutter/services.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/push/firebase_transport.dart';
import 'package:skilient/core/push/notification_shade.dart';
import 'package:skilient/core/push/push_client.dart';
import 'package:skilient/core/push/push_crypto.dart';
import 'package:skilient/core/push/push_notice.dart';
import 'package:skilient/core/push/push_registration.dart';
import 'package:skilient/core/storage/key_value_store.dart';
import 'package:skilient/gen/skilient/notify/v1/notify.pb.dart';

/// App pushes over Firebase, encrypted to a key made on this phone (docs/mobile/plan.md §6).
class LivePushClient implements PushClient {
  /// Without a [transport] (a build with no Firebase settings) everything answers `unavailable`.
  LivePushClient({required this._transport, required this._shade, required this._storage, required this._api, required this._version, required this._signedIn, this._now = DateTime.now});

  final PushTransport? _transport;
  final NotificationShade _shade;
  final KeyValueStore _storage;
  final ApiClient Function() _api;
  final String _version;
  final bool Function() _signedIn;
  final DateTime Function() _now;

  /// Notify drops a phone whose pushes keep failing. Telling it again at the first start of each day brings one back.
  static const _tellAgain = Duration(days: 1);

  final _opens = StreamController<String>.broadcast();
  String? _launchPath;
  String? _visibleThread;

  /// Set once the transport is up; null while it isn't, or can't be.
  PushTransport? _live;
  Future<void>? _starting;

  /// Once, at start: gets ready to receive, and tells notify if this phone's address changed while the app was closed.
  Future<void> start() => _starting ??= () async {
    final transport = _transport;
    if (transport == null) return;
    try {
      await transport.start();
      await _shade.start(onOpen: _opens.add);
      _launchPath = await _shade.launchPath();
      _live = transport;
    } on Object {
      // No Google Play services, most likely.
      return;
    }
    transport.messages.listen((data) => unawaited(_receive(data)));
    transport.tokens.listen((token) => unawaited(_reregister(token)));
    unawaited(_reregister());
  }();

  Future<void> _receive(Map<String, Object?> data) async {
    try {
      await showPush(data, storage: _storage, shade: _shade, skip: (notice) => notice.threadId != null && notice.threadId == _visibleThread);
    } on PlatformException {
      // It is still in the bell or the chat.
    }
  }

  /// A new address or app version, or a day gone by, while pushes are on. One that fails is sent again at the next start.
  Future<void> _reregister([String? token]) async {
    try {
      final registration = await PushRegistration.read(_storage);
      await _live?.setActive(registration != null);
      if (registration == null || !_signedIn()) return;
      final address = token ?? await _live?.token();
      final told = Duration(milliseconds: _now().millisecondsSinceEpoch - registration.savedAt);
      if (address == null || (address == registration.token && _version == registration.version && told < _tellAgain)) return;
      await _register(registration.keys, address);
    } on Exception {
      // Offline, or our side is down.
    }
  }

  Future<void> _register(PushKeys keys, String token) async {
    await _api().notify.saveAppDevice(
      SaveAppDeviceRequest(platform: 'android', fcmToken: token, p256dh: toBase64Url(keys.publicKey), auth: toBase64Url(keys.auth), appVersion: _version),
    );
    // Turned off while this was out: leave it off.
    if (await PushRegistration.read(_storage) == null) return;
    await PushRegistration(keys: keys, token: token, version: _version, savedAt: _now().millisecondsSinceEpoch).write(_storage);
  }

  @override
  Future<PushPermission> permission() async {
    await start();
    final transport = _live;
    if (transport == null) return PushPermission.unavailable;
    final on = await PushRegistration.read(_storage) != null;
    return switch (await transport.permission()) {
      ShadePermission.denied => PushPermission.denied,
      // Older Androids allow notifications without asking, but nobody has turned them on in the app yet.
      ShadePermission.granted => on ? PushPermission.granted : PushPermission.notAsked,
      ShadePermission.notAsked => PushPermission.notAsked,
    };
  }

  /// Throws an [ApiFailure] when the phone allows it but registering didn't work; pushes are then still off.
  @override
  Future<PushPermission> enable() async {
    await start();
    final transport = _live;
    if (transport == null) return PushPermission.unavailable;
    if (await transport.requestPermission() != ShadePermission.granted) return PushPermission.denied;
    final before = await PushRegistration.read(_storage);
    final registration = before ?? PushRegistration(keys: PushKeys.generate());
    try {
      await transport.setActive(true);
      final token = await transport.token();
      if (token == null) return PushPermission.unavailable;
      // First, so a push sent the moment notify knows this phone can be read.
      if (before == null) await registration.write(_storage);
      await _register(registration.keys, token);
      return PushPermission.granted;
    } catch (error) {
      if (before == null) await _forget();
      throw ApiFailure.from(error);
    }
  }

  @override
  Future<void> disable() async {
    final registration = await PushRegistration.read(_storage);
    // This phone first: from here on it can't read a push, whatever happens to the calls.
    final forgotten = _forget();
    try {
      if (registration != null && registration.token.isNotEmpty) await _api().notify.deleteAppDevice(DeleteAppDeviceRequest(fcmToken: registration.token));
    } on Exception {
      // The deleted Firebase token tells notify the same at its next push.
    }
    await forgotten;
  }

  /// The session ended on its own: this phone stops showing that person's pushes.
  Future<void> sessionEnded() async {
    if (await PushRegistration.read(_storage) != null) await _forget();
  }

  Future<void> _forget() async {
    try {
      await _storage.delete(PushRegistration.storageKey);
      if (_live == null) return;
      await _shade.clearAll();
      await _live?.setActive(false);
      await _live?.deleteToken();
    } on Exception {
      // The key is gone, or will be written over.
    }
  }

  @override
  Stream<String> get opens => _opens.stream;

  @override
  Future<String?> initialOpen() async {
    await start();
    final path = _launchPath;
    _launchPath = null;
    return path;
  }

  @override
  void setVisibleThread(String? threadId) => _visibleThread = threadId;

  @override
  Future<void> clearThread(String threadId) async {
    if (_live == null) return;
    try {
      await _shade.clear(PushNotice.threadTag(threadId));
    } on PlatformException {
      // It stays in the shade until it is tapped.
    }
  }
}
