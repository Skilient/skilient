import 'dart:async';

import 'package:connectrpc/connect.dart' as connect;
import 'package:connectrpc/protobuf.dart';
import 'package:connectrpc/protocol/connect.dart' as protocol;
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/api/app_identity.dart';
import 'package:skilient/core/api/connect_http.dart';
import 'package:skilient/core/config/app_env.dart';
import 'package:uuid/uuid.dart';

/// `AuthRepository.accessToken`.
typedef AccessToken = Future<String?> Function({bool forceRefresh});

/// Calls through the app gateway (docs/mobile/gateway.md, "rpc").
class LiveApiClient implements ApiClient {
  LiveApiClient({required this._env, required this._identity, required this._accessToken, connect.HttpClient? httpClient, Duration? deadline})
    : _deadline = deadline ?? defaultDeadline(_env.flavor) {
    transport = protocol.Transport(
      baseUrl: '${_env.apiBase}/rpc',
      codec: const ProtoCodec(),
      httpClient: httpClient ?? connectHttpClient(_env.apiBase),
      interceptors: [_intercept],
    );
  }

  /// A local `next dev` compiles on demand. Production is always up, so waiting longer than this there only hides an
  /// outage.
  static Duration defaultDeadline(AppFlavor flavor) => switch (flavor) {
    AppFlavor.prod => const Duration(seconds: 15),
    AppFlavor.dev => const Duration(seconds: 30),
    AppFlavor.preview => AppEnv.previewDeadline,
  };

  final AppEnv _env;
  final AppIdentity _identity;
  final AccessToken _accessToken;
  final Duration _deadline;

  @override
  late final connect.Transport transport;

  connect.AnyFn<I, O> _intercept<I extends Object, O extends Object>(connect.AnyFn<I, O> next) => (request) async {
    final headers = request.headers;
    final read = request.spec.idempotency == connect.Idempotency.noSideEffects;
    final requestId = headers['x-request-id'] ??= const Uuid().v4();
    if (!read) headers['idempotency-key'] ??= const Uuid().v4();
    headers['user-agent'] = _identity.userAgent;
    headers['x-app-build'] = _identity.build;
    headers['connect-timeout-ms'] = '${_deadline.inMilliseconds}';
    _env.accessHeaders.forEach((name, value) => headers[name] = value);

    final limit = connect.CancelableSignal(parent: request.signal);
    final call = switch (request) {
      connect.UnaryRequest<I, O>(:final message) => connect.UnaryRequest<I, O>(request.spec, request.url, headers, message, limit),
      connect.StreamRequest<I, O>(:final message) => connect.StreamRequest<I, O>(request.spec, request.url, headers, message, limit),
    };

    Future<connect.Response<I, O>> send(String? token) async {
      if (token == null) {
        headers.remove('authorization');
      } else {
        headers['authorization'] = 'Bearer $token';
      }
      try {
        return await next(call);
      } catch (error) {
        // Only a read is safe to send again without knowing whether the first one arrived.
        if (!read || !_dropped(error)) rethrow;
        return next(call);
      }
    }

    Timer? timer;
    try {
      final token = await _accessToken();
      timer = Timer(_deadline, () => limit.cancel(connect.ConnectException(connect.Code.deadlineExceeded, 'No answer in time')));
      try {
        return await send(token);
      } on connect.ConnectException catch (error) {
        if (error.code != connect.Code.unauthenticated || token == null) rethrow;
        // Another call may have refreshed the token while this one was out.
        var fresh = await _accessToken();
        if (fresh == token) fresh = await _accessToken(forceRefresh: true);
        if (fresh == null) rethrow;
        return await send(fresh);
      }
    } catch (error) {
      throw _named(error, requestId);
    } finally {
      timer?.cancel();
    }
  };

  static bool _dropped(Object error) => switch (error) {
    ConnectionLost(:final dropped) => dropped,
    connect.ConnectException(cause: ConnectionLost(:final dropped)) => dropped,
    _ => false,
  };

  /// The same failure with an id on it, for the reference an error screen shows: the gateway's when it answered, and
  /// the app's own for a call that got no answer.
  static Object _named(Object error, String requestId) {
    if (error is ApiFailure) return error;
    if (error is connect.ConnectException) return error..metadata['x-request-id'] ??= requestId;
    final code = error is ConnectionLost ? connect.Code.unavailable : connect.Code.internal;
    return connect.ConnectException(code, 'The call failed', cause: error, metadata: connect.Headers()..['x-request-id'] = requestId);
  }
}
