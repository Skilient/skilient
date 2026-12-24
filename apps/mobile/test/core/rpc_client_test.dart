import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:skilient_mobile/core/auth/token_store.dart';
import 'package:skilient_mobile/core/models/auth_models.dart';
import 'package:skilient_mobile/core/network/api_config.dart';
import 'package:skilient_mobile/core/network/skilient_exception.dart';
import 'package:skilient_mobile/core/network/skilient_rpc_client.dart';

void main() {
  const config = ApiConfig(
    apiBaseUrl: 'https://api.skilient.test',
    realtimeUrl: 'wss://rt.skilient.test/realtime',
    mediaBaseUrl: 'https://media.skilient.test',
  );

  SessionTokens makeTokens({
    String access = 'at-1',
    String refresh = 'rt-1',
    Duration ttl = const Duration(minutes: 10),
  }) {
    return SessionTokens(
      accessToken: access,
      refreshToken: refresh,
      expiresAt: DateTime.utc(2026, 12, 23, 12, 0, 0).add(ttl),
      sessionId: 'sess-1',
      aal: 'aal1',
    );
  }

  group('SkilientRpcClient', () {
    test('attaches Bearer, X-Request-Id, and Idempotency-Key on mutations only',
        () async {
      final seenRequests = <http.Request>[];
      final mockClient = MockClient((req) async {
        seenRequests.add(req);
        return http.Response(jsonEncode({'ok': true}), 200);
      });

      final store = MemoryTokenStore(makeTokens());
      final rpc = SkilientRpcClient(
        config: config,
        tokenStore: store,
        httpClient: mockClient,
        clock: () => DateTime.utc(2026, 12, 23, 12, 0, 0),
      );

      await rpc.query('people', 'GetShell');
      await rpc.mutate('content', 'CreatePost', {'body': 'Shipped v1'});
      await rpc.publicCall('people', 'DomainDirectory');

      expect(seenRequests.length, 3);

      // Query
      expect(
        seenRequests[0].url.toString(),
        'https://api.skilient.test/api/mobile/rpc/people/GetShell',
      );
      expect(seenRequests[0].headers['Authorization'], 'Bearer at-1');
      expect(seenRequests[0].headers['X-Request-Id'], isNotEmpty);
      expect(seenRequests[0].headers['Idempotency-Key'], isNull);

      // Mutation
      expect(seenRequests[1].headers['Authorization'], 'Bearer at-1');
      expect(seenRequests[1].headers['Idempotency-Key'], isNotEmpty);

      // Public RPC never attaches Authorization
      expect(seenRequests[2].headers['Authorization'], isNull);
    });

    test('proactively refreshes access token when TTL is under 60 seconds',
        () async {
      var refreshCalls = 0;
      String? shellAuthHeader;
      final mockClient = MockClient((req) async {
        if (req.url.path.endsWith('/identity/Refresh')) {
          refreshCalls++;
          expect(req.headers['Authorization'], isNull);
          return http.Response(
            jsonEncode({
              'session': {
                'accessToken': 'at-fresh',
                'refreshToken': 'rt-fresh',
                'expiresInSeconds': 600,
                'sessionId': 'sess-1',
                'aal': 'aal1',
              },
            }),
            200,
          );
        }
        shellAuthHeader = req.headers['Authorization'];
        return http.Response(jsonEncode({'me': {}}), 200);
      });

      final store = MemoryTokenStore(
        makeTokens(access: 'at-expiring', ttl: const Duration(seconds: 30)),
      );
      final rpc = SkilientRpcClient(
        config: config,
        tokenStore: store,
        httpClient: mockClient,
        clock: () => DateTime.utc(2026, 12, 23, 12, 0, 0),
      );

      await rpc.query('people', 'GetShell');

      expect(refreshCalls, 1);
      expect(shellAuthHeader, 'Bearer at-fresh');
      expect((await store.read())?.accessToken, 'at-fresh');
    });

    test('coalesces concurrent 401 refreshes into a single Refresh call',
        () async {
      var refreshCalls = 0;
      final refreshGate = Completer<void>();

      final mockClient = MockClient((req) async {
        if (req.url.path.endsWith('/identity/Refresh')) {
          refreshCalls++;
          await refreshGate.future;
          return http.Response(
            jsonEncode({
              'session': {
                'accessToken': 'at-2',
                'refreshToken': 'rt-2',
                'expiresInSeconds': 600,
                'sessionId': 'sess-1',
                'aal': 'aal1',
              },
            }),
            200,
          );
        }
        if (req.headers['Authorization'] == 'Bearer at-1') {
          return http.Response(
            jsonEncode({
              'error': {
                'code': 'no_session',
                'reason': 'expired',
                'message': 'Your session expired.',
              },
            }),
            401,
          );
        }
        expect(req.headers['Authorization'], 'Bearer at-2');
        return http.Response(jsonEncode({'ok': true}), 200);
      });

      final store = MemoryTokenStore(makeTokens(access: 'at-1'));
      final rpc = SkilientRpcClient(
        config: config,
        tokenStore: store,
        httpClient: mockClient,
        clock: () => DateTime.utc(2026, 12, 23, 12, 0, 0),
      );

      final futures = List.generate(
        5,
        (i) => rpc.query('people', 'GetShell', {'i': i}),
      );
      // Allow all 5 requests to receive 401 and enter refresh lock.
      await Future<void>.delayed(const Duration(milliseconds: 20));
      refreshGate.complete();

      final results = await Future.wait(futures);
      expect(results.length, 5);
      expect(refreshCalls, 1);
      expect((await store.read())?.refreshToken, 'rt-2');
    });

    test('parses structured refusal envelope and values', () async {
      final mockClient = MockClient((_) async {
        return http.Response(
          jsonEncode({
            'error': {
              'code': 'limit',
              'reason': 'too_many_pins',
              'message': 'You can pin up to 3 threads.',
              'values': [3],
            },
          }),
          409,
          headers: {'x-request-id': 'req-12345678'},
        );
      });

      final rpc = SkilientRpcClient(
        config: config,
        tokenStore: MemoryTokenStore(makeTokens()),
        httpClient: mockClient,
        clock: () => DateTime.utc(2026, 12, 23, 12, 0, 0),
      );

      await expectLater(
        () => rpc.mutate('messaging', 'PinThread', {'threadId': 't1'}),
        throwsA(
          isA<SkilientRefusalException>()
              .having((e) => e.statusCode, 'statusCode', 409)
              .having((e) => e.code, 'code', 'limit')
              .having((e) => e.reason, 'reason', 'too_many_pins')
              .having((e) => e.message, 'message', 'You can pin up to 3 threads.')
              .having((e) => e.values, 'values', [3])
              .having((e) => e.requestId, 'requestId', 'req-12345678'),
        ),
      );
    });

    test('clears session and invokes callback when refresh fails with 401',
        () async {
      var expiredCalled = false;
      final mockClient = MockClient((req) async {
        return http.Response(
          jsonEncode({
            'error': {
              'code': 'no_session',
              'reason': 'revoked',
              'message': 'Session revoked.',
            },
          }),
          401,
        );
      });

      final store = MemoryTokenStore(makeTokens());
      final rpc = SkilientRpcClient(
        config: config,
        tokenStore: store,
        httpClient: mockClient,
        clock: () => DateTime.utc(2026, 12, 23, 12, 0, 0),
        onSessionExpired: () => expiredCalled = true,
      );

      await expectLater(
        () => rpc.query('people', 'GetShell'),
        throwsA(isA<SkilientRefusalException>()),
      );
      expect(expiredCalled, isTrue);
      expect(await store.read(), isNull);
    });

    test('checkHealth parses mobile gateway health payload', () async {
      final mockClient = MockClient((req) async {
        expect(req.url.toString(), 'https://api.skilient.test/api/mobile/health');
        return http.Response(
          jsonEncode({
            'ok': true,
            'apiVersion': 1,
            'realtimeUrl': 'wss://realtime.skilient.com/realtime',
            'mediaConfigured': true,
            'mediaUrl': 'https://media.skilient.com',
            'turnstileSiteKey': '0x4AAAAAAFFbJwq6Iyo1_JPY',
            'googleClientId': '123456.apps.googleusercontent.com',
          }),
          200,
        );
      });

      final rpc = SkilientRpcClient(
        config: config,
        tokenStore: MemoryTokenStore(),
        httpClient: mockClient,
      );

      final health = await rpc.checkHealth();
      expect(health.ok, isTrue);
      expect(health.apiVersion, 1);
      expect(health.realtimeUrl, 'wss://realtime.skilient.com/realtime');
      expect(health.mediaConfigured, isTrue);
      expect(health.turnstileSiteKey, '0x4AAAAAAFFbJwq6Iyo1_JPY');
      expect(health.googleClientId, '123456.apps.googleusercontent.com');
    });
  });
}
