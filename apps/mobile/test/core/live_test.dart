import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/fakes/fakes.dart';
import 'package:skilient/core/gate/gate.dart';
import 'package:skilient/core/live.dart';
import 'package:skilient/core/push/firebase_transport.dart';
import 'package:skilient/core/push/push_client.dart';
import 'package:skilient/core/push/push_crypto.dart';
import 'package:skilient/core/push/push_registration.dart';
import 'package:skilient/core/realtime/realtime_client.dart';
import 'package:skilient/core/session/secure_session_store.dart';
import 'package:skilient/core/ui/image_source.dart';
import 'package:skilient/gen/skilient/messaging/v1/messaging.pb.dart';

import 'push/push_client_test.dart' show FakeShade, FakeTransport;
import 'realtime_client_test.dart' show FakeSocket;
import 'support/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('everything works together, and a session that ends leaves nothing live', () async {
    final secure = MemoryStore();
    await SecureSessionStore(secure).save(fakeSession());
    await PushRegistration(keys: PushKeys.generate(), token: 'fcm-1', version: '0.1.0').write(secure);
    var ended = false;
    final gateway = FakeGateway(
      (r) => r.url.path.endsWith('config')
          ? json({'realtime_url': 'https://pr-7-rt.skilient.com', 'media_url': 'https://media.test', 'min_build': 0, 'portals': <String, Object?>{}})
          : ended
          ? refusal(401, 'session_ended')
          : json({}),
    );
    final rpc = FakeConnectHttp([(call) => ended ? connectRefusal(401, 'unauthenticated', 'token_invalid') : protoReply()]);
    final sockets = <FakeSocket>[];
    final transport = FakeTransport()..allowed = ShadePermission.granted;
    final core = LiveCore(
      env: previewEnv,
      identity: testIdentity,
      secure: secure,
      preferences: MemoryStore(),
      client: gateway.client,
      connectClient: rpc.call,
      pushTransport: transport,
      shade: FakeShade(),
      openSocket: (url) {
        sockets.add(FakeSocket(url));
        return sockets.last;
      },
    );
    addTearDown(core.dispose);
    await core.restore();
    await pumpEventQueue();

    expect(core.gate.stage(core.session.current?.claims), AppStage.ready);
    expect(core.config.current, isNotNull);
    expect(await core.push.permission(), PushPermission.granted);
    await core.api.messaging.myThreads(MyThreadsRequest());
    await core.realtime.connect();
    sockets.single.ready();
    await pumpEventQueue();
    expect(core.realtime.status, RealtimeStatus.online);

    ended = true;
    await failureOf(core.api.messaging.myThreads(MyThreadsRequest()));
    await pumpEventQueue();
    expect(core.session.current, isNull);
    expect(core.realtime.status, RealtimeStatus.offline);
    expect(sockets.single.closed, isTrue);
    expect(secure.values.keys, isNot(contains(PushRegistration.storageKey)));
    expect(core.gate.stage(core.session.current?.claims), AppStage.signedOut);
  });

  test('signing out goes the whole way: notify, identity, then the phone', () async {
    final secure = MemoryStore();
    await SecureSessionStore(secure).save(fakeSession());
    await PushRegistration(keys: PushKeys.generate(), token: 'fcm-1', version: '0.1.0').write(secure);
    final gateway = FakeGateway((_) => json({}));
    final rpc = FakeConnectHttp([(_) => protoReply()]);
    final core = LiveCore(
      env: previewEnv,
      identity: testIdentity,
      secure: secure,
      preferences: MemoryStore(),
      client: gateway.client,
      connectClient: rpc.call,
      pushTransport: FakeTransport(),
      shade: FakeShade(),
    );
    addTearDown(core.dispose);
    await core.restore();
    await core.auth.signOut();
    expect(rpc.calls.map((c) => c.url.pathSegments.last), ['DeleteAppDevice']);
    expect(gateway.paths, contains('auth/signout'));
    expect(core.session.current, isNull);
    expect(secure.values, isEmpty);
  });

  test('a signed photo link is kept under its address, any other under the whole of it', () {
    expect(SkImages.cacheKey('https://a.blob.test/chat-media/t/1.webp?sv=1&sig=abc'), SkImages.cacheKey('https://a.blob.test/chat-media/t/1.webp?sv=1&sig=def'));
    expect(SkImages.cacheKey('https://a.test/1.webp?v=2'), 'https://a.test/1.webp?v=2');
  });
}
