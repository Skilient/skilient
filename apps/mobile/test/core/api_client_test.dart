import 'dart:async';
import 'dart:io';

import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/api/connect_http.dart';
import 'package:skilient/core/api/live_api_client.dart';
import 'package:skilient/core/config/app_env.dart';
import 'package:skilient/gen/skilient/messaging/v1/messaging.pb.dart';
import 'package:skilient/gen/skilient/notify/v1/notify.pb.dart';

import 'support/fake_time.dart';
import 'support/fakes.dart';

/// Hands out `token-1`, then the next one for each refresh.
class Tokens {
  int refreshes = 0;
  int slow = 0;
  bool ended = false, signedOut = false;
  Object? failure;
  Future<String?>? _running;

  Future<String?> call({bool forceRefresh = false}) async {
    if (failure != null) throw failure!;
    if (signedOut) return null;
    if (!forceRefresh) return 'token-${refreshes + 1}';
    return _running ??= Future<String?>.delayed(Duration.zero, () {
      _running = null;
      if (ended) return null;
      return 'token-${++refreshes + 1}';
    });
  }
}

void main() {
  LiveApiClient client(FakeConnectHttp http, Tokens tokens, {AppEnv? env}) =>
      LiveApiClient(env: env ?? previewEnv, identity: testIdentity, accessToken: tokens.call, httpClient: reportLostConnections(http.call));

  connect.HttpResponse unauthenticated(SentCall _) => connectRefusal(401, 'unauthenticated', 'token_invalid');

  test('a call goes to the gateway with everything it needs to know', () async {
    final http = FakeConnectHttp([(_) => protoReply()]);
    final api = client(http, Tokens());
    await api.messaging.myThreads(MyThreadsRequest());
    await api.notify.saveAppDevice(SaveAppDeviceRequest(platform: 'android'));
    final [read, write] = http.calls;

    expect('${read.url}', 'https://pr-7.skilient.com/api/app/rpc/skilient.messaging.v1.MessagingService/MyThreads');
    expect(read.headers, containsPair('authorization', 'Bearer token-1'));
    expect(read.headers, containsPair('content-type', 'application/proto'));
    expect(read.headers, containsPair('user-agent', 'Skilient Android 0.1.0 (Pixel 8)'));
    expect(read.headers, containsPair('x-app-build', '42'));
    expect(read.headers, containsPair('cf-access-client-id', 'access-id'));
    expect(read.headers, containsPair('cf-access-client-secret', 'access-secret'));
    expect(read.headers, containsPair('connect-timeout-ms', '90000'));
    expect(read.headers, isNot(contains('idempotency-key')));
    expect(write.headers['idempotency-key'], hasLength(36));
    expect(write.headers['x-request-id'], isNot(read.headers['x-request-id']));
  });

  test('a local build sends no Access headers, and someone signed out no token', () async {
    final http = FakeConnectHttp([(_) => protoReply()]);
    final env = AppEnv(flavor: AppFlavor.dev, webUrl: Uri.parse('http://localhost:3000'), accessId: 'id', accessSecret: 'secret');
    await client(http, Tokens()..signedOut = true, env: env).messaging.myThreads(MyThreadsRequest());
    expect(http.calls.single.headers.keys, isNot(anyOf(contains('cf-access-client-id'), contains('authorization'))));
  });

  test('two calls refused together share one refresh, and each is repeated once', () async {
    final tokens = Tokens();
    final http = FakeConnectHttp([(call) => call.headers['authorization'] == 'Bearer token-1' ? unauthenticated(call) : protoReply()]);
    final api = client(http, tokens);
    await Future.wait([api.messaging.myThreads(MyThreadsRequest()), api.notify.unreadCount(UnreadCountRequest())]);
    expect(tokens.refreshes, 1);
    expect(http.calls.map((c) => c.headers['authorization']), ['Bearer token-1', 'Bearer token-1', 'Bearer token-2', 'Bearer token-2']);
  });

  test('a call refused after someone else refreshed uses their token', () async {
    final tokens = Tokens();
    final slow = Completer<connect.HttpResponse>();
    final http = FakeConnectHttp([(_) => slow.future, (_) => protoReply()]);
    final call = client(http, tokens).messaging.myThreads(MyThreadsRequest());
    await pumpEventQueue();
    await tokens(forceRefresh: true);
    slow.complete(connectRefusal(401, 'unauthenticated', 'token_invalid'));
    await call;
    expect(tokens.refreshes, 1);
    expect(http.calls.last.headers['authorization'], 'Bearer token-2');
  });

  test('a repeated write keeps its idempotency key and its request id', () async {
    final http = FakeConnectHttp([unauthenticated, (_) => protoReply()]);
    final action = UserAction();
    await client(http, Tokens()).notify.saveAppDevice(SaveAppDeviceRequest(), headers: action.headers);
    expect(http.calls.map((c) => c.headers['idempotency-key']), [action.key, action.key]);
    expect(http.calls.map((c) => c.headers['x-request-id']).toSet(), hasLength(1));
  });

  test('a second refusal, or a session that ended, is signed out', () async {
    final twice = FakeConnectHttp([unauthenticated]);
    expect((await failureOf(client(twice, Tokens()).messaging.myThreads(MyThreadsRequest()))).kind, FailureKind.signedOut);
    expect(twice.calls, hasLength(2));

    final over = FakeConnectHttp([unauthenticated]);
    expect((await failureOf(client(over, Tokens()..ended = true).messaging.myThreads(MyThreadsRequest()))).kind, FailureKind.signedOut);
    expect(over.calls, hasLength(1));
  });

  test('a read whose connection dropped is sent once more; a write is not', () async {
    Never drop(SentCall _) => throw const HttpException('Connection closed before full header was received');
    final read = FakeConnectHttp([drop, (_) => protoReply()]);
    await client(read, Tokens()).messaging.myThreads(MyThreadsRequest());
    expect(read.calls, hasLength(2));

    final write = FakeConnectHttp([drop, (_) => protoReply()]);
    final failure = await failureOf(client(write, Tokens()).notify.saveAppDevice(SaveAppDeviceRequest()));
    expect(failure.kind, FailureKind.offline);
    expect(write.calls, hasLength(1));

    final cut = FakeConnectHttp([(_) => connect.HttpResponse(200, connect.Headers()..['content-type'] = 'application/proto', Stream.error(StateError('gone')), connect.Headers())]);
    expect((await failureOf(client(cut, Tokens()).messaging.myThreads(MyThreadsRequest()))).kind, FailureKind.offline);
    expect(cut.calls, hasLength(2));
  });

  test('without a connection the failure is offline, sent once, and still has its request id', () async {
    final http = FakeConnectHttp([(_) => throw const SocketException('Failed host lookup')]);
    final failure = await failureOf(client(http, Tokens()).messaging.myThreads(MyThreadsRequest()));
    expect(failure.kind, FailureKind.offline);
    expect(failure.requestId, http.calls.single.headers['x-request-id']);
  });

  test("an answer's own request id is the one shown", () async {
    final http = FakeConnectHttp([(_) => connectRefusal(404, 'not_found', 'no_thread')..header['x-request-id'] = 'from-the-gateway']);
    expect((await failureOf(client(http, Tokens()).messaging.myThreads(MyThreadsRequest()))).requestId, 'from-the-gateway');
  });

  test("a refresh that can't be done is what the call fails with", () async {
    final http = FakeConnectHttp([unauthenticated]);
    const offline = ApiFailure(kind: FailureKind.offline, message: ApiFailure.offlineMessage);
    expect(await failureOf(client(http, Tokens()..failure = offline).messaging.myThreads(MyThreadsRequest())), same(offline));
    expect(http.calls, isEmpty);
  });

  test('a call with no answer ends at the deadline as an outage', () {
    fakeAsync((async) {
      final http = FakeConnectHttp([(_) => Completer<connect.HttpResponse>().future]);
      ApiFailure? failure;
      failureOf(client(http, Tokens()).messaging.myThreads(MyThreadsRequest())).then((f) => failure = f);
      async.elapse(AppEnv.previewDeadline - const Duration(seconds: 1));
      expect(failure, isNull);
      async.elapse(const Duration(seconds: 2));
      expect(failure!.kind, FailureKind.unavailable);
      expect(failure!.requestId, isNotEmpty);
      expect(async.pendingTimers, isEmpty);
    });
  });

  test('a failure never repeats what was in the call', () async {
    final http = FakeConnectHttp([(_) => throw const SocketException('Failed host lookup')]);
    final caught = await client(http, Tokens()).notify.saveAppDevice(SaveAppDeviceRequest(fcmToken: 'secret-token')).then<Object?>((_) => null, onError: (Object e) => e);
    for (final text in ['$caught', '${(caught! as connect.ConnectException).cause}', '${ApiFailure.from(caught)}']) {
      expect(text, isNot(anyOf(contains('secret-token'), contains('token-1'), contains('access-secret'))));
    }
  });
}
