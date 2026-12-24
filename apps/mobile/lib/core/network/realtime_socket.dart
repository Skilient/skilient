import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../models/chat_models.dart';

enum RealtimeConnectionState {
  disconnected,
  connecting,
  authenticating,
  connected,
}

sealed class RealtimeEvent {
  const RealtimeEvent();
}

@immutable
class RealtimeReadyEvent extends RealtimeEvent {
  const RealtimeReadyEvent();
}

@immutable
class RealtimeSubscribedEvent extends RealtimeEvent {
  const RealtimeSubscribedEvent(this.topic);
  final String topic;
}

@immutable
class RealtimeRefusedEvent extends RealtimeEvent {
  const RealtimeRefusedEvent(this.topic, this.reason);
  final String topic;
  final String reason;
}

@immutable
class RealtimeMessageEvent extends RealtimeEvent {
  const RealtimeMessageEvent({
    required this.topic,
    required this.event,
    required this.payload,
    required this.id,
  });

  final String topic;
  final String event;
  final Map<String, dynamic> payload;
  final String id;
}

@immutable
class RealtimePresenceEvent extends RealtimeEvent {
  const RealtimePresenceEvent(this.users);
  final Map<String, PresenceStatus> users;
}

@immutable
class RealtimeDisconnectedEvent extends RealtimeEvent {
  const RealtimeDisconnectedEvent({this.code, this.reason});
  final int? code;
  final String? reason;
}

typedef WebSocketChannelFactory = WebSocketChannel Function(Uri uri);

/// Realtime WebSocket client for `services/realtime/src/hub.ts`.
///
/// Wire protocol:
/// - Client -> Server: `{"type":"auth","token":"<jwt>"}` -> Server: `{"type":"ready"}`
/// - Client -> Server: `{"type":"subscribe","topic":"user:<id>|thread:<id>|feed:<id>|event:<id>"}`
/// - Client -> Server: `{"type":"unsubscribe","topic":"..."}`
/// - Client -> Server: `{"type":"signal","topic":"thread:<id>","event":"typing"}`
/// - Client -> Server: `{"type":"presence","user_ids":[...]}` / `{"type":"presence_opt_out","hidden":bool}`
class RealtimeSocket {
  RealtimeSocket({
    required this.url,
    required this.tokenProvider,
    WebSocketChannelFactory? channelFactory,
    this.initialBackoff = const Duration(seconds: 1),
    this.maxBackoff = const Duration(seconds: 30),
    DateTime Function()? clock,
  })  : _channelFactory = channelFactory ?? WebSocketChannel.connect,
        _clock = clock ?? DateTime.now;

  final String url;
  final Future<String?> Function() tokenProvider;
  final WebSocketChannelFactory _channelFactory;
  final Duration initialBackoff;
  final Duration maxBackoff;
  final DateTime Function() _clock;

  final _eventController = StreamController<RealtimeEvent>.broadcast();
  final _stateController =
      StreamController<RealtimeConnectionState>.broadcast();
  final Set<String> _topics = <String>{};
  final Map<String, DateTime> _lastTypingSent = <String, DateTime>{};

  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;
  Timer? _reconnectTimer;
  bool _shouldConnect = false;
  bool _disposed = false;
  bool _presenceHidden = false;
  int _reconnectAttempt = 0;
  RealtimeConnectionState _state = RealtimeConnectionState.disconnected;

  Stream<RealtimeEvent> get events => _eventController.stream;
  Stream<RealtimeConnectionState> get stateStream => _stateController.stream;
  RealtimeConnectionState get state => _state;
  Set<String> get subscribedTopics => Set.unmodifiable(_topics);

  Future<void> connect() async {
    if (_disposed) return;
    _shouldConnect = true;
    if (_state == RealtimeConnectionState.connected ||
        _state == RealtimeConnectionState.connecting ||
        _state == RealtimeConnectionState.authenticating) {
      return;
    }
    await _openConnection();
  }

  Future<void> disconnect() async {
    _shouldConnect = false;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _reconnectAttempt = 0;
    await _closeSocket();
    _setState(RealtimeConnectionState.disconnected);
  }

  void subscribe(String topic) {
    final added = _topics.add(topic);
    if (added && _state == RealtimeConnectionState.connected) {
      _send({'type': 'subscribe', 'topic': topic});
    }
  }

  void unsubscribe(String topic) {
    final removed = _topics.remove(topic);
    if (removed && _state == RealtimeConnectionState.connected) {
      _send({'type': 'unsubscribe', 'topic': topic});
    }
  }

  void subscribeUser(String userId) => subscribe('user:$userId');
  void subscribeThread(String threadId) => subscribe('thread:$threadId');
  void unsubscribeThread(String threadId) => unsubscribe('thread:$threadId');
  void subscribeFeed(String feedId) => subscribe('feed:$feedId');
  void unsubscribeFeed(String feedId) => unsubscribe('feed:$feedId');
  void subscribeEvent(String eventId) => subscribe('event:$eventId');
  void unsubscribeEvent(String eventId) => unsubscribe('event:$eventId');

  /// Sends a typing indicator on a subscribed thread, throttled to once per second.
  void sendTyping(String threadId) {
    final topic = threadId.startsWith('thread:') ? threadId : 'thread:$threadId';
    if (_state != RealtimeConnectionState.connected || !_topics.contains(topic)) {
      return;
    }
    final now = _clock();
    final prev = _lastTypingSent[topic];
    if (prev != null && now.difference(prev) < const Duration(seconds: 1)) {
      return;
    }
    _lastTypingSent[topic] = now;
    _send({'type': 'signal', 'topic': topic, 'event': 'typing'});
  }

  void queryPresence(List<String> userIds) {
    if (_state != RealtimeConnectionState.connected || userIds.isEmpty) return;
    _send({
      'type': 'presence',
      'user_ids': userIds.take(50).toList(),
    });
  }

  void setPresenceOptOut(bool hidden) {
    _presenceHidden = hidden;
    if (_state == RealtimeConnectionState.connected) {
      _send({'type': 'presence_opt_out', 'hidden': hidden});
    }
  }

  Future<void> _openConnection() async {
    if (_disposed || !_shouldConnect) return;
    _setState(RealtimeConnectionState.connecting);

    final token = await tokenProvider();
    if (_disposed || !_shouldConnect) return;
    if (token == null || token.isEmpty) {
      _setState(RealtimeConnectionState.disconnected);
      _scheduleReconnect();
      return;
    }

    try {
      final channel = _channelFactory(Uri.parse(url));
      _channel = channel;
      _setState(RealtimeConnectionState.authenticating);

      _subscription = channel.stream.listen(
        _onRawMessage,
        onError: (_) => _handleDisconnect(),
        onDone: () => _handleDisconnect(
          code: channel.closeCode,
          reason: channel.closeReason,
        ),
        cancelOnError: false,
      );

      _send({'type': 'auth', 'token': token});
    } catch (_) {
      _handleDisconnect();
    }
  }

  void _onRawMessage(dynamic raw) {
    if (_disposed) return;
    Map<String, dynamic> frame;
    try {
      final decoded = jsonDecode(raw.toString());
      if (decoded is! Map) return;
      frame = Map<String, dynamic>.from(decoded);
    } catch (_) {
      return;
    }

    final type = frame['type']?.toString();
    switch (type) {
      case 'ready':
        _reconnectAttempt = 0;
        _setState(RealtimeConnectionState.connected);
        if (_presenceHidden) {
          _send({'type': 'presence_opt_out', 'hidden': true});
        }
        for (final topic in _topics) {
          _send({'type': 'subscribe', 'topic': topic});
        }
        _emit(const RealtimeReadyEvent());
      case 'subscribed':
        final topic = frame['topic']?.toString() ?? '';
        if (topic.isNotEmpty) _emit(RealtimeSubscribedEvent(topic));
      case 'refused':
        final topic = frame['topic']?.toString() ?? '';
        final reason = frame['reason']?.toString() ?? 'refused';
        _emit(RealtimeRefusedEvent(topic, reason));
      case 'message':
        final payload = frame['payload'] is Map
            ? Map<String, dynamic>.from(frame['payload'] as Map)
            : const <String, dynamic>{};
        _emit(
          RealtimeMessageEvent(
            topic: frame['topic']?.toString() ?? '',
            event: frame['event']?.toString() ?? '',
            payload: payload,
            id: frame['id']?.toString() ?? '',
          ),
        );
      case 'presence':
        final usersRaw = frame['users'];
        if (usersRaw is Map) {
          final parsed = <String, PresenceStatus>{};
          usersRaw.forEach((key, value) {
            if (value is Map) {
              final map = Map<String, dynamic>.from(value);
              final lastRaw = map['last_active_at']?.toString();
              parsed[key.toString()] = PresenceStatus(
                userId: key.toString(),
                online: map['online'] == true,
                lastActiveAt:
                    lastRaw != null ? DateTime.tryParse(lastRaw) : null,
              );
            }
          });
          _emit(RealtimePresenceEvent(parsed));
        }
    }
  }

  void _handleDisconnect({int? code, String? reason}) {
    if (_disposed) return;
    unawaited(_closeSocket());
    _setState(RealtimeConnectionState.disconnected);
    _emit(RealtimeDisconnectedEvent(code: code, reason: reason));
    if (_shouldConnect) {
      _scheduleReconnect();
    }
  }

  void _scheduleReconnect() {
    if (_disposed || !_shouldConnect) return;
    _reconnectTimer?.cancel();
    final factor = pow(2, _reconnectAttempt.clamp(0, 6)).toInt();
    final delayMs = min(
      initialBackoff.inMilliseconds * factor,
      maxBackoff.inMilliseconds,
    );
    _reconnectAttempt++;
    _reconnectTimer = Timer(Duration(milliseconds: delayMs), () {
      if (_shouldConnect && !_disposed) {
        unawaited(_openConnection());
      }
    });
  }

  void _send(Map<String, dynamic> frame) {
    try {
      _channel?.sink.add(jsonEncode(frame));
    } catch (_) {}
  }

  Future<void> _closeSocket() async {
    await _subscription?.cancel();
    _subscription = null;
    try {
      await _channel?.sink.close();
    } catch (_) {}
    _channel = null;
  }

  void _setState(RealtimeConnectionState next) {
    if (_state == next || _disposed) return;
    _state = next;
    if (!_stateController.isClosed) {
      _stateController.add(next);
    }
  }

  void _emit(RealtimeEvent event) {
    if (!_disposed && !_eventController.isClosed) {
      _eventController.add(event);
    }
  }

  Future<void> dispose() async {
    _disposed = true;
    await disconnect();
    await _eventController.close();
    await _stateController.close();
  }
}
