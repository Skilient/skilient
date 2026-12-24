import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:skilient_mobile/core/auth/token_store.dart';
import 'package:skilient_mobile/core/models/auth_models.dart';
import 'package:skilient_mobile/core/network/api_config.dart';
import 'package:skilient_mobile/core/network/skilient_rpc_client.dart';
import 'package:skilient_mobile/core/providers.dart';
import 'package:skilient_mobile/core/theme/skilient_theme.dart';
import 'package:skilient_mobile/features/openings/openings_feature.dart';

typedef RpcHandler = Future<http.Response> Function(
  String service,
  String method,
  Map<String, dynamic> body,
  http.Request request,
);

class RecordedRpcCall {
  const RecordedRpcCall({
    required this.service,
    required this.method,
    required this.body,
  });

  final String service;
  final String method;
  final Map<String, dynamic> body;
}

class FakeOpeningsBackend {
  FakeOpeningsBackend({required this.handler});

  final RpcHandler handler;
  final List<RecordedRpcCall> calls = [];

  static const ApiConfig testConfig = ApiConfig(
    apiBaseUrl: 'https://api.skilient.test',
    realtimeUrl: 'wss://rt.skilient.test/realtime',
    mediaBaseUrl: 'https://media.skilient.test',
  );

  SkilientRpcClient createRpcClient() {
    final mockHttp = MockClient((req) async {
      final segments = req.url.pathSegments;
      final rpcIdx = segments.indexOf('rpc');
      final service =
          (rpcIdx >= 0 && rpcIdx + 1 < segments.length) ? segments[rpcIdx + 1] : '';
      final method =
          (rpcIdx >= 0 && rpcIdx + 2 < segments.length) ? segments[rpcIdx + 2] : '';
      final decoded = req.body.trim().isEmpty
          ? <String, dynamic>{}
          : Map<String, dynamic>.from(jsonDecode(req.body) as Map);
      calls.add(RecordedRpcCall(service: service, method: method, body: decoded));
      return handler(service, method, decoded, req);
    });

    final tokens = SessionTokens(
      accessToken: 'test-access-token',
      refreshToken: 'test-refresh-token',
      expiresAt: DateTime.utc(2099, 1, 1),
      sessionId: 'sess-test',
      aal: 'aal1',
    );

    return SkilientRpcClient(
      config: testConfig,
      tokenStore: MemoryTokenStore(tokens),
      httpClient: mockHttp,
      clock: () => DateTime.utc(2026, 12, 23, 12, 0, 0),
    );
  }
}

http.Response jsonOk(Map<String, dynamic> data) =>
    http.Response(jsonEncode(data), 200);

http.Response jsonRefusal({
  int statusCode = 409,
  String code = 'not_now',
  String reason = 'refused',
  required String message,
}) =>
    http.Response(
      jsonEncode({
        'error': {
          'code': code,
          'reason': reason,
          'message': message,
        },
      }),
      statusCode,
    );

/// Builds a test app with GoRouter wired to `OpeningsTabScreen`,
/// `openingsRoutes()`, and stub destination pages capturing navigated routes.
Widget buildOpeningsTestApp({
  required FakeOpeningsBackend backend,
  required String initialLocation,
  List<String>? navigatedRoutes,
}) {
  SkilientTypography.useSystemFallback = true;
  final rpc = backend.createRpcClient();
  final routesLog = navigatedRoutes ?? <String>[];

  Widget destinationStub(String label, GoRouterState state) {
    final full = state.uri.toString();
    if (!routesLog.contains(full)) routesLog.add(full);
    return Scaffold(
      appBar: AppBar(title: Text(label)),
      body: Center(child: Text('ROUTE:$full')),
    );
  }

  final router = GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/openings',
        builder: (_, _) => const OpeningsTabScreen(),
      ),
      ...openingsRoutes(),
      GoRoute(
        path: '/ventures',
        builder: (_, state) => destinationStub('Ventures', state),
      ),
      GoRoute(
        path: '/ventures/new',
        builder: (_, state) => destinationStub('Create Venture', state),
      ),
      GoRoute(
        path: '/ventures/:id',
        builder: (_, state) => destinationStub('Venture Detail', state),
      ),
      GoRoute(
        path: '/societies',
        builder: (_, state) => destinationStub('Societies', state),
      ),
      GoRoute(
        path: '/societies/:slug',
        builder: (_, state) => destinationStub('Society Detail', state),
      ),
      GoRoute(
        path: '/events',
        builder: (_, state) => destinationStub('Events', state),
      ),
      GoRoute(
        path: '/events/:id',
        builder: (_, state) => destinationStub('Event Detail', state),
      ),
      GoRoute(
        path: '/u/:username',
        builder: (_, state) => destinationStub('Profile', state),
      ),
    ],
  );

  return ProviderScope(
    overrides: [
      apiConfigProvider.overrideWithValue(FakeOpeningsBackend.testConfig),
      rpcClientProvider.overrideWithValue(rpc),
    ],
    child: MaterialApp.router(
      theme: SkilientTheme.light(),
      routerConfig: router,
    ),
  );
}
