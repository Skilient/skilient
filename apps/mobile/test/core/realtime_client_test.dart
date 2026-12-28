import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:fake_async/fake_async.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/config/app_config.dart';
import 'package:skilient/core/config/app_env.dart';
import 'package:skilient/core/fakes/fakes.dart';
import 'package:skilient/core/realtime/live_realtime_client.dart';
import 'package:skilient/core/realtime/realtime_client.dart';

const _thread = '00000000-0000-4000-8000-0000000000c1';
const _topic = 'thread:$_thread';

class FakeSocket implements RealtimeSocket {
  FakeSocket(this.url);

  final Uri url;
  final sent = <Map<String, Object?>>[];
  final _frames = StreamController<String>();
  bool closed = false;

  @override
  int? closeCode;
  @override
  Stream<String> get frames => _frames.stream;
  @override
  void send(String frame) => sent.add(jsonDecode(frame) as Map<String, Object?>);
  @override
  void close() => closed = true;

  void receive(Map<String, Object?> frame) => _frames.add(jsonEncode(frame));
  void ready() => receive({'type': 'ready'});

  /// The connection goes, with the hub's [code] if it gave one.
  void die([int? code]) {
    closeCode = code;
    _frames.close();
  }

  Iterable<Map<String, Object?>> of(String type) => sent.where((f) => f['type'] == type);
}

class World {
  World(this.async, {AppConfig? config, AppFlavor flavor = AppFlavor.preview}) {
    client = LiveRealtimeClient(
      flavor: flavor,
      config: FakeConfigRepository(config ?? AppConfig(realtimeUrl: Uri.parse('https://pr-7-rt.skilient.com'), mediaUrl: Uri.parse('https://m.test'))),
      accessToken: ({bool forceRefresh = false}) async {
        tokenCalls.add(forceRefresh);
        if (tokenFailure != null) throw tokenFailure!;
        return signedOut ? null : 'token-${tokenCalls.length}';
      },
      openSocket: (url) {
        sockets.add(FakeSocket(url));
        return sockets.last;
      },
      now: () => DateTime(2026).add(async.elapsed),
      random: Random(1),
    );
  }

  final FakeAsync async;
  late final LiveRealtimeClient client;
  final sockets = <FakeSocket>[];
  final tokenCalls = <bool>[];
  Object? tokenFailure;
  bool signedOut = false;

  FakeSocket get socket => sockets.last;

  void online() {
    client.connect();
    async.flushMicrotasks();
    socket.ready();
    async.flushMicrotasks();
  }
}

void main() {
  void world(String description, void Function(World w, FakeAsync async) body, {AppConfig? config, AppFlavor flavor = AppFlavor.preview}) =>
      test(description, () => fakeAsync((async) => body(World(async, config: config, flavor: flavor), async)));

  world('signs in with the token, then listens to what was asked for', (w, async) {
    final events = <String>[];
    w.client.subscribe(_topic).listen((m) => events.add(m.event));
    w.client.subscribe(_topic).listen((m) => events.add('${m.event} again'));
    final statuses = <RealtimeStatus>[];
    w.client.statuses.listen(statuses.add);
    w.online();
    expect('${w.socket.url}', 'wss://pr-7-rt.skilient.com/realtime');
    expect(w.socket.sent.first, {'type': 'auth', 'token': 'token-1'});
    expect(w.socket.of('subscribe'), [
      {'type': 'subscribe', 'topic': _topic},
    ]);
    w.socket.receive({'type': 'subscribed', 'topic': _topic});
    w.socket.receive({
      'type': 'message',
      'topic': _topic,
      'event': 'message.sent',
      'payload': {'message_id': 'm1'},
      'id': 'n1',
    });
    async.flushMicrotasks();
    expect(events, ['subscribed', 'subscribed again', 'message.sent', 'message.sent again']);
    expect(statuses, [RealtimeStatus.connecting, RealtimeStatus.online]);

    w.client.connect();
    async.flushMicrotasks();
    expect(w.sockets, hasLength(1));
  });

  world('the last listener leaving ends the subscription', (w, async) {
    w.online();
    final first = w.client.subscribe(_topic).listen((_) {}), second = w.client.subscribe(_topic).listen((_) {});
    expect(w.socket.of('subscribe'), hasLength(1));
    first.cancel();
    expect(w.socket.of('unsubscribe'), isEmpty);
    second.cancel();
    expect(w.socket.of('unsubscribe'), hasLength(1));
  });

  world('after a lost connection it comes back, subscribes again and says so', (w, async) {
    final events = <String>[];
    w.client.subscribe(_topic).listen((m) => events.add(m.event));
    w.client.setPresenceHidden(true);
    w.online();
    w.socket.receive({'type': 'subscribed', 'topic': _topic});
    w.socket.die();
    async.flushMicrotasks();
    expect(w.client.status, RealtimeStatus.offline);

    async.elapse(const Duration(milliseconds: 500));
    expect(w.sockets, hasLength(2));
    w.socket.ready();
    async.flushMicrotasks();
    // Hidden before anything is asked for, since signing in shows the person as online.
    expect(w.socket.sent.map((f) => f['type']), ['auth', 'presence_opt_out', 'subscribe']);
    w.socket.receive({'type': 'subscribed', 'topic': _topic});
    async.flushMicrotasks();
    expect(events, ['subscribed', 'subscribed']);
  });

  world('waits longer after each failure, up to 15 seconds, and starts over once it is in', (w, async) {
    w.client.connect();
    async.flushMicrotasks();
    final waits = <int>[];
    for (var i = 0; i < 8; i++) {
      final from = async.elapsed, before = w.sockets.length;
      w.socket.die();
      while (w.sockets.length == before) {
        async.elapse(const Duration(milliseconds: 50));
      }
      waits.add((async.elapsed - from).inMilliseconds);
    }
    for (final (i, longest) in [500, 1000, 2000, 4000, 8000, 15000, 15000, 15000].indexed) {
      expect(waits[i], inInclusiveRange(longest ~/ 2, longest + 50), reason: 'attempt $i');
    }
    w.socket.ready();
    async.flushMicrotasks();
    w.socket.die();
    async.elapse(const Duration(milliseconds: 550));
    expect(w.sockets, hasLength(10));
  });

  world('a refused token is replaced at once, but only once in a row', (w, async) {
    w.client.connect();
    async.flushMicrotasks();
    w.socket.die(4401);
    async.flushMicrotasks();
    expect(w.tokenCalls, [false, true]);
    w.socket.die(4401);
    async.flushMicrotasks();
    expect(w.sockets, hasLength(2));
    async.elapse(const Duration(seconds: 1));
    expect(w.tokenCalls, [false, true, false]);

    w.socket.ready();
    async.flushMicrotasks();
    w.socket.die(4401);
    async.flushMicrotasks();
    expect(w.tokenCalls.last, isTrue);
  });

  world('no token means signed out, and it stops; offline it keeps trying', (w, async) {
    w.tokenFailure = const ApiFailure(kind: FailureKind.offline, message: 'x');
    w.client.connect();
    async.elapse(const Duration(seconds: 5));
    expect(w.sockets, isEmpty);
    expect(w.tokenCalls.length, greaterThan(2));

    w
      ..tokenFailure = null
      ..signedOut = true;
    async.elapse(const Duration(seconds: 20));
    final calls = w.tokenCalls.length;
    async.elapse(const Duration(minutes: 5));
    expect(w.tokenCalls, hasLength(calls));
    expect((w.sockets, w.client.status), (isEmpty, RealtimeStatus.offline));
  });

  world('closing is final until the next connect', (w, async) {
    w.online();
    final socket = w.socket;
    w.client.close();
    expect(socket.closed, isTrue);
    async.elapse(const Duration(minutes: 5));
    expect(w.sockets, hasLength(1));
    w.online();
    expect(w.sockets, hasLength(2));
    // What was one person's setting isn't sent for the next.
    expect(w.socket.of('presence_opt_out'), isEmpty);
  });

  world('closes a minute after the app leaves the screen and comes back with it', (w, async) {
    w.online();
    w.client.lifecycleChanged(AppLifecycleState.inactive);
    async.elapse(const Duration(minutes: 2));
    expect(w.socket.closed, isFalse);

    w.client.lifecycleChanged(AppLifecycleState.hidden);
    w.client.lifecycleChanged(AppLifecycleState.paused);
    async.elapse(const Duration(seconds: 59));
    expect(w.socket.closed, isFalse);
    async.elapse(const Duration(seconds: 1));
    expect((w.socket.closed, w.client.status), (true, RealtimeStatus.offline));
    async.elapse(const Duration(minutes: 5));
    expect(w.sockets, hasLength(1));

    w.client.lifecycleChanged(AppLifecycleState.resumed);
    async.flushMicrotasks();
    expect(w.sockets, hasLength(2));
  });

  world('a connection lost in the background waits for the app to come back', (w, async) {
    w.online();
    w.client.lifecycleChanged(AppLifecycleState.paused);
    w.socket.die();
    async.elapse(const Duration(seconds: 30));
    expect(w.sockets, hasLength(1));
    w.client.lifecycleChanged(AppLifecycleState.resumed);
    async.flushMicrotasks();
    expect(w.sockets, hasLength(2));
  });

  world('coming back quickly checks that the connection still answers', (w, async) {
    w.online();
    void away() {
      w.client.lifecycleChanged(AppLifecycleState.paused);
      async.elapse(const Duration(seconds: 10));
      w.client.lifecycleChanged(AppLifecycleState.resumed);
    }

    away();
    expect(w.socket.sent.last, {'type': 'presence', 'user_ids': <Object>[]});
    w.socket.receive({'type': 'presence', 'users': <String, Object>{}});
    async.elapse(const Duration(seconds: 10));
    expect(w.sockets, hasLength(1));

    away();
    async.elapse(const Duration(seconds: 5));
    expect(w.sockets, hasLength(2));
    expect(w.sockets.first.closed, isTrue);
  });

  world('a hub that never answers is given up on', (w, async) {
    w.client.connect();
    async.elapse(const Duration(seconds: 27));
    expect(w.sockets, hasLength(2));
    expect(w.sockets.first.closed, isTrue);
  });

  world('typing is sent at most once every two seconds for each thread', (w, async) {
    const other = '00000000-0000-4000-8000-0000000000c2';
    w.client.typing(_thread);
    w.online();
    w.client.typing(_thread);
    expect(w.socket.of('signal'), isEmpty, reason: 'not listening to the thread');
    w.client.subscribe(_topic).listen((_) {});
    w.client.subscribe(threadTopic(other)).listen((_) {});
    for (var i = 0; i < 20; i++) {
      w.client.typing(_thread);
      async.elapse(const Duration(milliseconds: 250));
    }
    expect(w.socket.of('signal'), List.filled(3, {'type': 'signal', 'topic': _topic, 'event': 'typing'}));
    w.client.typing(other);
    expect(w.socket.of('signal'), hasLength(4));
  });

  world('presence is asked for 50 at a time, without anything the hub would refuse', (w, async) {
    String id(int i) => '00000000-0000-4000-8000-${'$i'.padLeft(12, '0')}';
    // Asked before it is open: sent once it is.
    w.client.requestPresence([for (var i = 0; i < 120; i++) id(i), 'not-an-id']);
    w.online();
    expect(w.socket.of('presence').map((f) => (f['user_ids']! as List<Object?>).length), [50, 50, 20]);

    final seen = <Map<String, Presence>>[];
    w.client.presence.listen(seen.add);
    w.socket.receive({
      'type': 'presence',
      'users': {
        id(1): {'online': true, 'last_active_at': '2026-12-28T10:00:00.000Z'},
        id(2): {'online': false, 'last_active_at': null},
      },
    });
    async.flushMicrotasks();
    expect(seen.single[id(1)]!.online, isTrue);
    expect(seen.single[id(1)]!.lastActiveAt, DateTime.utc(2026, 12, 28, 10));
    expect((seen.single[id(2)]!.online, seen.single[id(2)]!.lastActiveAt), (false, null));
  });

  world('a topic the hub could not check is asked for again; a refused one is not', (w, async) {
    w.client.subscribe(_topic).listen((_) {});
    w.online();
    w.socket.receive({'type': 'refused', 'topic': _topic, 'reason': 'unavailable'});
    async.elapse(const Duration(seconds: 3));
    expect(w.socket.of('subscribe'), hasLength(2));
    w.socket.receive({'type': 'refused', 'topic': _topic, 'reason': 'not_allowed'});
    async.elapse(const Duration(minutes: 1));
    expect(w.socket.of('subscribe'), hasLength(2));
  });

  world(
    'a preview build never opens a socket to production',
    (w, async) {
      w.client.connect();
      async.elapse(const Duration(minutes: 1));
      expect((w.sockets, w.tokenCalls), (isEmpty, isEmpty));
    },
    config: AppConfig(realtimeUrl: Uri.parse('https://realtime.skilient.com'), mediaUrl: Uri.parse('https://m.test')),
  );
}
