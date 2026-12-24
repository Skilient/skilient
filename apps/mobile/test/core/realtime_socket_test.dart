import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:skilient_mobile/core/network/realtime_socket.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class _FakeWebSocketChannel implements WebSocketChannel {
  final _incoming = StreamController<dynamic>.broadcast();
  final _outgoing = StreamController<dynamic>.broadcast();
  final List<Map<String, dynamic>> sentFrames = [];

  _FakeWebSocketChannel() {
    _outgoing.stream.listen((raw) {
      sentFrames.add(Map<String, dynamic>.from(jsonDecode(raw.toString()) as Map));
    });
  }

  void pushFromServer(Map<String, dynamic> frame) {
    _incoming.add(jsonEncode(frame));
  }

  @override
  int? get closeCode => null;

  @override
  String? get closeReason => null;

  @override
  String? get protocol => null;

  @override
  Future<void> get ready => Future.value();

  @override
  Stream<dynamic> get stream => _incoming.stream;

  @override
  WebSocketSink get sink => _FakeSink(_outgoing.sink, _incoming);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSink implements WebSocketSink {
  _FakeSink(this._out, this._in);
  final StreamSink<dynamic> _out;
  final StreamController<dynamic> _in;

  @override
  void add(dynamic data) => _out.add(data);

  @override
  void addError(Object error, [StackTrace? stackTrace]) =>
      _out.addError(error, stackTrace);

  @override
  Future<dynamic> addStream(Stream<dynamic> stream) => _out.addStream(stream);

  @override
  Future<dynamic> close([int? closeCode, String? closeReason]) async {
    await _out.close();
    if (!_in.isClosed) await _in.close();
  }

  @override
  Future<dynamic> get done => _out.done;
}

void main() {
  group('RealtimeSocket', () {
    test('authenticates, auto-subscribes topics, delivers events and throttles typing',
        () async {
      late _FakeWebSocketChannel fakeChannel;
      var now = DateTime.utc(2026, 12, 23, 12, 0, 0);

      final socket = RealtimeSocket(
        url: 'wss://rt.skilient.test/realtime',
        tokenProvider: () async => 'jwt-abc',
        channelFactory: (_) {
          fakeChannel = _FakeWebSocketChannel();
          return fakeChannel;
        },
        clock: () => now,
      );

      final events = <RealtimeEvent>[];
      final sub = socket.events.listen(events.add);

      // Queue topic before connecting
      socket.subscribeUser('u-1');
      socket.subscribeThread('t-1');
      await socket.connect();
      await Future<void>.delayed(Duration.zero);

      expect(fakeChannel.sentFrames.first, {'type': 'auth', 'token': 'jwt-abc'});

      // Server confirms ready -> client auto-subscribes both topics
      fakeChannel.pushFromServer({'type': 'ready'});
      await Future<void>.delayed(Duration.zero);

      expect(socket.state, RealtimeConnectionState.connected);
      expect(
        fakeChannel.sentFrames.where((f) => f['type'] == 'subscribe').length,
        2,
      );

      // Incoming message & presence frames
      fakeChannel.pushFromServer({
        'type': 'message',
        'topic': 'thread:t-1',
        'event': 'message.new',
        'payload': {'id': 'm-1', 'body': 'Hello'},
        'id': 'ev-1',
      });
      fakeChannel.pushFromServer({
        'type': 'presence',
        'users': {
          'u-2': {'online': true, 'last_active_at': '2026-12-23T12:00:00Z'},
        },
      });
      await Future<void>.delayed(Duration.zero);

      expect(events.whereType<RealtimeReadyEvent>().length, 1);
      final msg = events.whereType<RealtimeMessageEvent>().single;
      expect(msg.topic, 'thread:t-1');
      expect(msg.event, 'message.new');
      expect(msg.payload['body'], 'Hello');

      final presence = events.whereType<RealtimePresenceEvent>().single;
      expect(presence.users['u-2']?.online, isTrue);

      // Typing throttled to once per second
      socket.sendTyping('t-1');
      socket.sendTyping('t-1');
      await Future<void>.delayed(Duration.zero);
      expect(
        fakeChannel.sentFrames.where((f) => f['type'] == 'signal').length,
        1,
      );

      now = now.add(const Duration(seconds: 2));
      socket.sendTyping('t-1');
      await Future<void>.delayed(Duration.zero);
      expect(
        fakeChannel.sentFrames.where((f) => f['type'] == 'signal').length,
        2,
      );

      // Presence opt-out & unsubscribe
      socket.setPresenceOptOut(true);
      socket.unsubscribeThread('t-1');
      await Future<void>.delayed(Duration.zero);

      expect(
        fakeChannel.sentFrames.any(
          (f) => f['type'] == 'presence_opt_out' && f['hidden'] == true,
        ),
        isTrue,
      );
      expect(
        fakeChannel.sentFrames.any(
          (f) => f['type'] == 'unsubscribe' && f['topic'] == 'thread:t-1',
        ),
        isTrue,
      );

      await sub.cancel();
      await socket.dispose();
    });
  });
}
