import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/fakes/fakes.dart';
import 'package:skilient/core/push/firebase_transport.dart';
import 'package:skilient/core/push/live_push_client.dart';
import 'package:skilient/core/push/notification_shade.dart';
import 'package:skilient/core/push/push_client.dart';
import 'package:skilient/core/push/push_crypto.dart';
import 'package:skilient/core/push/push_notice.dart';
import 'package:skilient/core/push/push_registration.dart';
import 'package:skilient/gen/skilient/notify/v1/notify.connect.spec.dart';
import 'package:skilient/gen/skilient/notify/v1/notify.pb.dart';

import '../support/fakes.dart';

class FakeTransport implements PushTransport {
  ShadePermission allowed = ShadePermission.notAsked, answer = ShadePermission.granted;
  bool broken = false;
  String? address = 'fcm-1';
  int deleted = 0;
  bool? active;
  final incoming = StreamController<Map<String, Object?>>.broadcast();
  final refreshed = StreamController<String>.broadcast();

  @override
  Future<void> start() async => broken ? throw PlatformException(code: 'no-play-services') : null;
  @override
  Future<ShadePermission> permission() async => allowed;
  @override
  Future<ShadePermission> requestPermission() async => allowed = answer;
  @override
  Future<void> setActive(bool active) async => this.active = active;
  @override
  Future<String?> token() async => address;
  @override
  Stream<String> get tokens => refreshed.stream;
  @override
  Stream<Map<String, Object?>> get messages => incoming.stream;
  @override
  Future<void> deleteToken() async => deleted++;
}

class FakeShade implements NotificationShade {
  final shown = <PushNotice>[];
  final cleared = <String>[];
  int emptied = 0;
  String? launch;
  void Function(String path)? open;

  @override
  Future<void> start({void Function(String path)? onOpen}) async => open = onOpen;
  @override
  Future<void> show(PushNotice notice) async => shown.add(notice);
  @override
  Future<void> clear(String tag) async => cleared.add(tag);
  @override
  Future<void> clearAll() async => emptied++;
  @override
  Future<String?> launchPath() async => launch;
}

void main() {
  final vectors = jsonDecode(File('test/core/push/push_vectors.json').readAsStringSync()) as Map<String, Object?>;
  final phone = vectors['phone']! as Map<String, Object?>;
  final keys = PushKeys.decode({'private': phone['d'], 'auth': phone['shared']})!;
  Map<String, Object?> push(int i) => {'v': '1', 'p': ((vectors['pushes']! as List<Object?>)[i]! as Map<String, Object?>)['body']};
  const chat = '00000000-0000-4000-8000-0000000000c1';

  late FakeTransport transport;
  late FakeShade shade;
  late MemoryStore storage;
  late List<SaveAppDeviceRequest> saved;
  late List<String> removed;
  Object? refuse;
  bool signedIn = true;
  DateTime now = DateTime(2027);

  setUp(() {
    transport = FakeTransport();
    shade = FakeShade();
    storage = MemoryStore();
    saved = [];
    removed = [];
    refuse = null;
    signedIn = true;
    now = DateTime(2027);
  });

  LivePushClient client({bool configured = true, String version = '1.0'}) {
    final api = FakeApiClient(
      (b) => b
        ..unary(NotifyService.saveAppDevice, (request, _) {
          if (refuse != null) throw refuse!;
          saved.add(request);
          return SaveAppDeviceResponse();
        })
        ..unary(NotifyService.deleteAppDevice, (request, _) {
          if (refuse != null) throw refuse!;
          removed.add(request.fcmToken);
          return DeleteAppDeviceResponse();
        }),
    );
    return LivePushClient(transport: configured ? transport : null, shade: shade, storage: storage, api: () => api, version: version, signedIn: () => signedIn, now: () => now);
  }

  /// A phone that turned pushes on earlier, with the key the vectors are encrypted to.
  Future<LivePushClient> turnedOn({String version = '1.0'}) async {
    transport.allowed = ShadePermission.granted;
    await PushRegistration(keys: keys, token: 'fcm-1', version: '1.0', savedAt: now.millisecondsSinceEpoch).write(storage);
    final push = client(version: version);
    await push.start();
    await pumpEventQueue();
    return push;
  }

  test('a build without Firebase, or a phone without Play services, answers unavailable and never throws', () async {
    for (final push in [client(configured: false), client()]) {
      transport.broken = true;
      expect(await push.permission(), PushPermission.unavailable);
      expect(await push.enable(), PushPermission.unavailable);
      expect(await push.initialOpen(), isNull);
      push.setVisibleThread(chat);
      await push.clearThread(chat);
      await push.disable();
      await push.sessionEnded();
    }
    expect(saved, isEmpty);
  });

  test('turning pushes on makes a key and registers it; turning them off undoes both', () async {
    final push = client();
    expect(await push.permission(), PushPermission.notAsked);
    expect(await push.enable(), PushPermission.granted);
    expect(await push.permission(), PushPermission.granted);
    expect((saved.single.platform, saved.single.fcmToken, saved.single.appVersion), ('android', 'fcm-1', '1.0'));
    expect((fromBase64Url(saved.single.p256dh).length, fromBase64Url(saved.single.auth).length), (65, 16));
    expect(transport.active, isTrue);

    await push.disable();
    expect(removed, ['fcm-1']);
    expect(storage.values, isEmpty);
    expect((transport.deleted, transport.active, shade.emptied), (1, false, 1));
    expect(await push.permission(), PushPermission.notAsked);

    await push.enable();
    expect(saved.last.p256dh, isNot(saved.first.p256dh));
  });

  test('a person who says no is not registered', () async {
    transport.answer = ShadePermission.denied;
    final push = client();
    expect(await push.enable(), PushPermission.denied);
    expect(await push.permission(), PushPermission.denied);
    expect(saved, isEmpty);
    expect(storage.values, isEmpty);
  });

  test('when registering fails, pushes stay off and the reason comes back', () async {
    refuse = connect.ConnectException(connect.Code.unavailable, 'x', cause: const SocketException('down'));
    final push = client();
    expect((await failureOf(push.enable())).kind, FailureKind.offline);
    expect(await push.permission(), PushPermission.notAsked);
    expect(storage.values, isEmpty);
  });

  test('turning pushes off without a connection still makes them unreadable here', () async {
    final push = await turnedOn();
    refuse = connect.ConnectException(connect.Code.unavailable, 'x', cause: const SocketException('down'));
    await push.disable();
    transport.incoming.add({'v': '1', 'p': ((vectors['pushes']! as List<Object?>).first! as Map<String, Object?>)['body']});
    await pumpEventQueue();
    expect(storage.values, isEmpty);
    expect(shade.shown, isEmpty);
  });

  test('a new Firebase token, or a new app version, is registered with the same key', () async {
    final push = await turnedOn();
    expect(saved, isEmpty);
    transport.refreshed.add('fcm-2');
    await pumpEventQueue();
    expect((saved.single.fcmToken, saved.single.p256dh), ('fcm-2', phone['point']));

    await push.sessionEnded();
    saved.clear();
    transport = FakeTransport();
    await turnedOn(version: '1.1');
    expect((saved.single.fcmToken, saved.single.appVersion), ('fcm-1', '1.1'));
  });

  test('notify is told of the phone again at the first start of another day, in case it dropped it', () async {
    await turnedOn();
    expect(saved, isEmpty);
    now = now.add(const Duration(hours: 23));
    await client().start();
    await pumpEventQueue();
    expect(saved, isEmpty);
    now = now.add(const Duration(hours: 2));
    await client().start();
    await pumpEventQueue();
    expect(saved.single.fcmToken, 'fcm-1');
    await client().start();
    await pumpEventQueue();
    expect(saved, hasLength(1));
  });

  test('nothing is registered for someone signed out', () async {
    signedIn = false;
    transport.address = 'fcm-9';
    await turnedOn();
    expect(saved, isEmpty);
  });

  test('a push is shown, except for the chat on screen', () async {
    final live = await turnedOn();
    live.setVisibleThread(chat);
    transport.incoming
      ..add(push(0))
      ..add(push(1));
    await pumpEventQueue();
    expect(shade.shown.map((n) => n.title), ['Your event starts in an hour']);

    live.setVisibleThread('00000000-0000-4000-8000-0000000000c2');
    transport.incoming.add(push(0));
    await pumpEventQueue();
    expect(shade.shown.last.path, '/chat/$chat');

    await live.clearThread(chat);
    expect(shade.cleared, ['thread:$chat']);
  });

  test('a push that cannot be read is dropped', () async {
    await turnedOn();
    transport.incoming
      ..add({'v': '1', 'p': 'bm90IGEgcHVzaA'})
      ..add({'title': 'plain'});
    await pumpEventQueue();
    expect(shade.shown, isEmpty);
  });

  test('taps while the app runs are streamed; the one that started it is given once', () async {
    shade.launch = '/post/1';
    final push = client();
    expect(await push.initialOpen(), '/post/1');
    expect(await push.initialOpen(), isNull);
    final opened = push.opens.first;
    shade.open!('/chat/$chat');
    expect(await opened, '/chat/$chat');
  });

  test('chats and everything else have their own channels, and one notification per tag', () {
    PushNotice notice(String tag) => PushNotice(title: 't', body: 'b', path: '/', tag: tag);
    final message = LocalNotificationShade.detailsFor(notice('thread:$chat')), other = LocalNotificationShade.detailsFor(notice('event1'));
    expect((message.channelId, message.channelName, message.tag), ('messages', 'Messages', 'thread:$chat'));
    expect((other.channelId, other.channelName, other.tag), ('other', 'Everything else', 'event1'));
  });
}
