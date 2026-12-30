import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:skilient/core/api/live_api_client.dart';
import 'package:skilient/core/config/app_config.dart';
import 'package:skilient/core/config/app_env.dart';
import 'package:skilient/core/realtime/realtime_client.dart';
import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// One open connection to the hub.
abstract interface class RealtimeSocket {
  /// Text frames; the stream ends when the connection does, for whatever reason.
  Stream<String> get frames;

  /// Why the hub closed it; null when the connection just went.
  int? get closeCode;
  void send(String frame);
  void close();
}

typedef OpenSocket = RealtimeSocket Function(Uri url);

/// The realtime hub's protocol (the top of services/realtime/src/hub.ts), as apps/web/lib/realtime/client.ts speaks it.
class LiveRealtimeClient implements RealtimeClient {
  LiveRealtimeClient({required this.flavor, required this._config, required this._accessToken, this._openSocket = _IoSocket.new, this._now = DateTime.now, Random? random})
    : _random = random ?? Random();

  static const closeAfterBackground = Duration(seconds: 60);
  static const typingEvery = Duration(seconds: 2);

  /// From opening the socket to the hub's `ready`; a sleeping preview takes most of it.
  static const _readyWithin = Duration(seconds: 25);

  /// How long the hub has to answer when the app comes back to a socket that may have died meanwhile.
  static const _answerWithin = Duration(seconds: 5);
  static const _presenceBatch = 50;
  static const _authRequired = 4401;

  final AppFlavor flavor;
  final ConfigRepository _config;
  final AccessToken _accessToken;
  final OpenSocket _openSocket;
  final DateTime Function() _now;
  final Random _random;

  final _statuses = StreamController<RealtimeStatus>.broadcast();
  final _presence = StreamController<Map<String, Presence>>.broadcast();
  final _topics = <String, Set<MultiStreamController<RealtimeMessage>>>{};
  final _lastTyping = <String, DateTime>{};
  final _presenceWaiting = <String>{};
  bool? _presenceHidden;

  RealtimeStatus _status = RealtimeStatus.offline;

  /// Someone is signed in and wants the socket: it is reopened until [close].
  bool _wanted = false;
  DateTime? _backgroundSince;
  Timer? _backgroundTimer, _retryTimer, _readyTimer, _answerTimer;
  int _failures = 0;

  /// The hub refused a token and a new one was fetched at once; not again until it has let us in.
  bool _triedNewToken = false;
  RealtimeSocket? _socket;

  /// Changes with every attempt, so what an abandoned one still says is ignored.
  Object _attempt = Object();

  @override
  RealtimeStatus get status => _status;
  @override
  Stream<RealtimeStatus> get statuses => _statuses.stream;
  @override
  Stream<Map<String, Presence>> get presence => _presence.stream;

  bool get _online => _status == RealtimeStatus.online;

  @override
  Stream<RealtimeMessage> subscribe(String topic) => Stream.multi((listener) {
    final listeners = _topics.putIfAbsent(topic, () => {});
    listeners.add(listener);
    if (listeners.length == 1 && _online) _send({'type': 'subscribe', 'topic': topic});
    listener.onCancel = () {
      listeners.remove(listener);
      if (listeners.isNotEmpty || !identical(_topics[topic], listeners)) return;
      _topics.remove(topic);
      if (_online) _send({'type': 'unsubscribe', 'topic': topic});
    };
  }, isBroadcast: true);

  @override
  void typing(String threadId) {
    final topic = threadTopic(threadId);
    if (!_online || !_topics.containsKey(topic)) return;
    final now = _now();
    final last = _lastTyping[threadId];
    if (last != null && now.difference(last) < typingEvery) return;
    _lastTyping[threadId] = now;
    _send({'type': 'signal', 'topic': topic, 'event': 'typing'});
  }

  @override
  void requestPresence(Iterable<String> userIds) {
    // One bad id would make the hub close the socket.
    _presenceWaiting.addAll(userIds.map((id) => id.toLowerCase()).where(_uuid.hasMatch));
    if (_online) _askPresence();
  }

  static final _uuid = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$');

  void _askPresence() {
    final ids = _presenceWaiting.toList();
    _presenceWaiting.clear();
    for (var at = 0; at < ids.length; at += _presenceBatch) {
      _send({'type': 'presence', 'user_ids': ids.sublist(at, min(at + _presenceBatch, ids.length))});
    }
  }

  @override
  void setPresenceHidden(bool hidden) {
    _presenceHidden = hidden;
    if (_online) _send({'type': 'presence_opt_out', 'hidden': hidden});
  }

  @override
  Future<void> connect() async {
    _wanted = true;
    if (_status != RealtimeStatus.offline || _backgroundSince != null) return;
    _failures = 0;
    await _open();
  }

  @override
  Future<void> close() async {
    _wanted = false;
    _triedNewToken = false;
    _presenceWaiting.clear();
    // The next person's setting is their own.
    _presenceHidden = null;
    _lastTyping.clear();
    _drop();
  }

  /// The app moved to or from the foreground.
  void lifecycleChanged(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        final since = _backgroundSince;
        _backgroundSince = null;
        _backgroundTimer?.cancel();
        if (!_wanted || since == null) return;
        // The phone may have frozen the app before the timer fired.
        if (_now().difference(since) >= closeAfterBackground) _drop();
        if (_online) {
          _checkAlive();
        } else if (_status == RealtimeStatus.offline) {
          _failures = 0;
          unawaited(_open());
        }
      case AppLifecycleState.paused || AppLifecycleState.hidden || AppLifecycleState.detached:
        if (_backgroundSince != null) return;
        _backgroundSince = _now();
        _backgroundTimer = Timer(closeAfterBackground, _drop);
      case AppLifecycleState.inactive:
        // A dialog or the notification shade over the app: still in front.
        break;
    }
  }

  /// Any frame proves the connection; asking about nobody makes the hub send one.
  void _checkAlive() {
    _send({'type': 'presence', 'user_ids': const <String>[]});
    _answerTimer?.cancel();
    _answerTimer = Timer(_answerWithin, () {
      _drop();
      unawaited(_open());
    });
  }

  Future<void> _open({bool newToken = false}) async {
    _retryTimer?.cancel();
    _retryTimer = null;
    final attempt = _attempt = Object();
    bool stale() => !identical(attempt, _attempt);
    _set(RealtimeStatus.connecting);
    try {
      final config = _config.current ?? await _config.load();
      final url = config.realtimeUrl;
      AppEnv.checkHost(flavor, url.host);
      if (flavor != AppFlavor.dev && !url.isScheme('https')) throw StateError('Realtime must be https.');
      final token = await _accessToken(forceRefresh: newToken);
      if (stale()) return;
      if (token == null) {
        // Signed out: whoever signs in next calls connect.
        _wanted = false;
        return _drop();
      }
      final base = url.path.endsWith('/') ? url.path.substring(0, url.path.length - 1) : url.path;
      final socket = _socket = _openSocket(url.replace(scheme: url.isScheme('https') ? 'wss' : 'ws', path: '$base/realtime'));
      _readyTimer = Timer(_readyWithin, () => _lost(attempt));
      // Queued until the connection is up.
      socket.send(jsonEncode({'type': 'auth', 'token': token}));
      socket.frames.listen(
        (frame) {
          if (!stale()) _receive(frame);
        },
        onError: (Object _) => _lost(attempt),
        onDone: () => _lost(attempt, socket.closeCode),
        cancelOnError: true,
      );
    } on Object {
      // Offline, or our side is down.
      _lost(attempt);
    }
  }

  void _receive(String raw) {
    _answerTimer?.cancel();
    final Object? frame;
    try {
      frame = jsonDecode(raw);
    } on FormatException {
      return;
    }
    if (frame is! Map<String, Object?>) return;
    final topic = frame['topic'];
    switch (frame['type']) {
      case 'ready':
        _readyTimer?.cancel();
        _failures = 0;
        _triedNewToken = false;
        _set(RealtimeStatus.online);
        // Before anything else: signing in to the hub has just made them visible.
        if (_presenceHidden case final hidden?) _send({'type': 'presence_opt_out', 'hidden': hidden});
        for (final topic in _topics.keys) {
          _send({'type': 'subscribe', 'topic': topic});
        }
        _askPresence();
      case 'subscribed' when topic is String:
        _deliver(RealtimeMessage(topic: topic, event: RealtimeMessage.subscribed));
      case 'refused' when topic is String && frame['reason'] == 'unavailable':
        // The hub couldn't ask the topic's owner, which isn't a no.
        final attempt = _attempt;
        Timer(const Duration(seconds: 3), () {
          if (identical(attempt, _attempt) && _online && _topics.containsKey(topic)) _send({'type': 'subscribe', 'topic': topic});
        });
      case 'message' when topic is String && frame['event'] is String:
        final payload = frame['payload'];
        final id = frame['id'];
        _deliver(RealtimeMessage(topic: topic, event: frame['event']! as String, payload: payload is Map<String, Object?> ? payload : const {}, id: id is String ? id : ''));
      case 'presence' when frame['users'] is Map<String, Object?>:
        final users = {
          for (final MapEntry(:key, :value) in (frame['users']! as Map<String, Object?>).entries)
            if (value is Map<String, Object?>)
              key: Presence(online: value['online'] == true, lastActiveAt: value['last_active_at'] is String ? DateTime.tryParse(value['last_active_at']! as String) : null),
        };
        if (users.isNotEmpty) _presence.add(users);
    }
  }

  void _deliver(RealtimeMessage message) {
    for (final listener in [...?_topics[message.topic]]) {
      listener.add(message);
    }
  }

  void _lost(Object attempt, [int? closeCode]) {
    if (!identical(attempt, _attempt)) return;
    _drop();
    if (!_wanted || _backgroundSince != null) return;
    if (closeCode == _authRequired && !_triedNewToken) {
      _triedNewToken = true;
      return unawaited(_open(newToken: true));
    }
    // Half to all of 0.5, 1, 2, 4, 8, then 15 seconds, so phones don't all come back at once after a restart.
    final longest = min(15000, 500 * pow(2, min(_failures++, 5)));
    _retryTimer = Timer(Duration(milliseconds: (longest * (0.5 + _random.nextDouble() / 2)).round()), () => unawaited(_open()));
  }

  void _drop() {
    _attempt = Object();
    for (final timer in [_retryTimer, _readyTimer, _answerTimer]) {
      timer?.cancel();
    }
    _socket?.close();
    _socket = null;
    _set(RealtimeStatus.offline);
  }

  void _send(Map<String, Object?> frame) => _socket?.send(jsonEncode(frame));

  void _set(RealtimeStatus next) {
    if (next == _status) return;
    _statuses.add(_status = next);
  }
}

/// A WebSocket that pings every 20 seconds and ends when the answer doesn't come.
class _IoSocket implements RealtimeSocket {
  _IoSocket(Uri url) : _channel = IOWebSocketChannel.connect(url, pingInterval: const Duration(seconds: 20), connectTimeout: const Duration(seconds: 20)) {
    // The same failure ends [frames].
    _channel.ready.ignore();
  }

  final WebSocketChannel _channel;

  @override
  Stream<String> get frames => _channel.stream.where((frame) => frame is String).cast<String>();
  @override
  int? get closeCode => _channel.closeCode;
  @override
  void send(String frame) => _channel.sink.add(frame);
  @override
  void close() => _channel.sink.close(1000).ignore();
}
