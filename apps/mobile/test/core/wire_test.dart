import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:connectrpc/http2.dart' as h2;
import 'package:flutter_test/flutter_test.dart';
// The other end of connectrpc's own HTTP/2 library.
// ignore: depend_on_referenced_packages
import 'package:http2/http2.dart' as http2;
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/api/connect_http.dart';
import 'package:skilient/core/api/live_api_client.dart';
import 'package:skilient/core/config/app_config.dart';
import 'package:skilient/core/config/app_env.dart';
import 'package:skilient/core/fakes/fakes.dart';
import 'package:skilient/core/realtime/live_realtime_client.dart';
import 'package:skilient/core/realtime/realtime_client.dart';
import 'package:skilient/gen/skilient/messaging/v1/messaging.pb.dart';
import 'package:skilient/gen/skilient/notify/v1/notify.pb.dart';

import 'support/fakes.dart';

/// Over real sockets on this computer: what the libraries under the clients do when a connection fails.
void main() {
  late HttpOverrides? overrides;
  setUpAll(() {
    overrides = HttpOverrides.current;
    HttpOverrides.global = null;
  });
  tearDownAll(() => HttpOverrides.global = overrides);

  AppEnv env(int port) => AppEnv(flavor: AppFlavor.dev, webUrl: Uri.parse('http://127.0.0.1:$port'));
  Future<String?> token({bool forceRefresh = false}) async => 'token';

  group('rpc over HTTP/1.1', () {
    test('a call and its answer', () async {
      final server = await HttpServer.bind('127.0.0.1', 0);
      addTearDown(() => server.close(force: true));
      final seen = <String>[];
      server.listen((request) async {
        final body = await request.fold<List<int>>([], (all, chunk) => [...all, ...chunk]);
        seen.add('${request.method} ${request.uri.path} ${request.headers.contentType} ${SaveAppDeviceRequest.fromBuffer(body).platform}');
        request.response.headers.set('content-type', 'application/proto');
        request.response.add(SaveAppDeviceResponse().writeToBuffer());
        await request.response.close();
      });
      final api = LiveApiClient(env: env(server.port), identity: testIdentity, accessToken: token);
      await api.notify.saveAppDevice(SaveAppDeviceRequest(platform: 'android'));
      expect(seen, ['POST /api/app/rpc/skilient.notify.v1.NotifyService/SaveAppDevice application/proto android']);
    });

    test('nothing listening is offline', () async {
      final server = await ServerSocket.bind('127.0.0.1', 0);
      final port = server.port;
      await server.close();
      final failure = await failureOf(LiveApiClient(env: env(port), identity: testIdentity, accessToken: token).messaging.myThreads(MyThreadsRequest()));
      expect((failure.kind, failure.requestId.length), (FailureKind.offline, 36));
    });
  });

  group('rpc over HTTP/2', () {
    late ServerSocket server;
    final requests = <Map<String, String>>[];
    var dropNext = 0;

    setUp(() async {
      requests.clear();
      dropNext = 0;
      server = await ServerSocket.bind('127.0.0.1', 0);
      server.listen((socket) {
        final connection = http2.ServerTransportConnection.viaSocket(socket);
        connection.incomingStreams.listen((stream) {
          stream.incomingMessages.listen(
            (message) {
              if (message is http2.HeadersStreamMessage) requests.add({for (final h in message.headers) utf8.decode(h.name): utf8.decode(h.value)});
            },
            onError: (Object _) {},
            // An empty last frame isn't delivered as a message: only the end is.
            onDone: () {
              if (dropNext > 0) {
                dropNext--;
                return socket.destroy();
              }
              stream
                ..sendHeaders([http2.Header.ascii(':status', '200'), http2.Header.ascii('content-type', 'application/proto')])
                ..sendData(const [], endStream: true);
            },
          );
        }, onError: (Object _) {});
      });
    });
    tearDown(() => server.close());

    LiveApiClient client() => LiveApiClient(
      env: env(server.port),
      identity: testIdentity,
      accessToken: token,
      httpClient: reportLostConnections(h2.createHttpClient(transport: Http2Connections())),
    );

    test('calls share one connection', () async {
      final api = client();
      await Future.wait([api.messaging.myThreads(MyThreadsRequest()), api.notify.unreadCount(UnreadCountRequest())]);
      expect(requests.map((r) => r['authorization']), ['Bearer token', 'Bearer token']);
    });

    test('a read survives a connection that drops while it waits; a write says it is offline', () async {
      dropNext = 1;
      final api = client();
      await api.messaging.myThreads(MyThreadsRequest());
      expect(requests, hasLength(2));

      dropNext = 1;
      final failure = await failureOf(api.notify.saveAppDevice(SaveAppDeviceRequest()));
      expect(failure.kind, FailureKind.offline);
      expect(requests, hasLength(3));

      await api.messaging.myThreads(MyThreadsRequest());
      expect(requests, hasLength(4));
    });

    test('an attempt to connect that hangs is given up on, and the next call starts a new one', () async {
      var opened = 0;
      final connections = Http2Connections(connectTimeout: const Duration(milliseconds: 50), open: () => opened++ == 0 ? _Stuck() : h2.Http2ClientTransport());
      final api = LiveApiClient(
        env: env(server.port),
        identity: testIdentity,
        accessToken: token,
        httpClient: reportLostConnections(h2.createHttpClient(transport: connections)),
      );
      expect((await failureOf(api.messaging.myThreads(MyThreadsRequest()))).kind, FailureKind.offline);
      await api.messaging.myThreads(MyThreadsRequest());
      expect(opened, 2);
    });
  });

  group('realtime', () {
    late HttpServer server;
    final sockets = <WebSocket>[];
    final frames = <Object?>[];

    setUp(() async {
      sockets.clear();
      frames.clear();
      server = await HttpServer.bind('127.0.0.1', 0);
      server.listen((request) async {
        expect(request.uri.path, '/realtime');
        final socket = await WebSocketTransformer.upgrade(request);
        sockets.add(socket);
        socket.listen((raw) {
          final frame = jsonDecode('$raw') as Map<String, Object?>;
          frames.add(frame['type'] == 'auth' ? 'auth ${frame['token']}' : frame['type']);
          if (frame['type'] == 'auth') socket.add(frame['token'] == 'bad' ? '' : '{"type":"ready"}');
          if (frame['type'] == 'auth' && frame['token'] == 'bad') socket.close(4401, 'bad_token');
          if (frame['type'] == 'subscribe') socket.add(jsonEncode({'type': 'subscribed', 'topic': frame['topic']}));
        });
      });
    });
    tearDown(() => server.close(force: true));

    test("the hub's refusal is told from a lost connection, and both come back", () async {
      final client = LiveRealtimeClient(
        flavor: AppFlavor.dev,
        config: FakeConfigRepository(AppConfig(realtimeUrl: Uri.parse('http://127.0.0.1:${server.port}'), mediaUrl: Uri.parse('http://127.0.0.1'))),
        accessToken: ({bool forceRefresh = false}) async => forceRefresh ? 'good' : 'bad',
      );
      addTearDown(client.close);
      final live = StreamIterator(client.subscribe('user:$fakeUserId').where((m) => m.event == RealtimeMessage.subscribed));
      unawaited(client.connect());
      expect(await live.moveNext().timeout(const Duration(seconds: 5)), isTrue);
      expect(frames, ['auth bad', 'auth good', 'subscribe']);

      await sockets.last.close();
      expect(await live.moveNext().timeout(const Duration(seconds: 5)), isTrue);
      expect(sockets.length, greaterThanOrEqualTo(3));
      await live.cancel();
    });
  });
}

class _Stuck implements h2.Http2ClientTransport {
  @override
  Future<http2.ClientTransportStream> makeRequest(Uri uri, List<http2.Header> headers) => Completer<http2.ClientTransportStream>().future;
}
