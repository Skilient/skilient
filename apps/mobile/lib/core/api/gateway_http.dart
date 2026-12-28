import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/api/app_identity.dart';
import 'package:skilient/core/config/app_env.dart';
import 'package:uuid/uuid.dart';

/// The gateway's plain HTTP routes: `/auth/*`, `/config` and `/upload` (docs/mobile/gateway.md). Every failure is an
/// [ApiFailure] with the gateway's own words.
class GatewayHttp {
  GatewayHttp({required this.env, required this.identity, required this._client, this.deadline = const Duration(seconds: 30)});

  final AppEnv env;
  final AppIdentity identity;
  final http.Client _client;

  /// A preview's first answer after an idle spell takes up to 20 seconds.
  final Duration deadline;

  Future<Map<String, Object?>> get(String path) => _send('GET', path, null);

  /// [idempotencyKey] is the same when the same thing is sent again; a new one is made without it.
  Future<Map<String, Object?>> post(String path, Map<String, Object?> body, {String? token, String? idempotencyKey}) =>
      _send('POST', path, utf8.encode(jsonEncode(body)), contentType: 'application/json', token: token, idempotencyKey: idempotencyKey);

  /// Sends [bytes] as the body. [onProgress] counts what has left the app, from 0 to 1.
  Future<Map<String, Object?>> upload(String path, Uint8List bytes, {required String contentType, required String? token, void Function(double)? onProgress}) =>
      // 5 MB over a slow mobile connection takes more than a minute.
      _send('POST', path, bytes, contentType: contentType, token: token, onProgress: onProgress, limit: const Duration(minutes: 3));

  Future<Map<String, Object?>> _send(
    String method,
    String path,
    List<int>? body, {
    String? contentType,
    String? token,
    String? idempotencyKey,
    void Function(double)? onProgress,
    Duration? limit,
  }) async {
    final requestId = const Uuid().v4();
    final stop = Completer<void>();
    final request = http.AbortableStreamedRequest(method, Uri.parse('${env.apiBase}/$path'), abortTrigger: stop.future)
      ..followRedirects = false
      ..headers.addAll({
        'accept': 'application/json',
        'user-agent': identity.userAgent,
        'x-app-build': identity.build,
        'x-request-id': requestId,
        ...env.accessHeaders,
        'content-type': ?contentType,
        if (token != null) 'authorization': 'Bearer $token',
        if (method == 'POST') 'idempotency-key': idempotencyKey ?? const Uuid().v4(),
      });
    final timer = Timer(limit ?? deadline, stop.complete);
    try {
      if (body == null) {
        unawaited(request.sink.close());
      } else {
        request.contentLength = body.length;
        unawaited(request.sink.addStream(_chunks(body, onProgress)).then((_) => request.sink.close(), onError: (Object _) {}));
      }
      final response = await http.Response.fromStream(await _client.send(request));
      final json = _object(response.body);
      if (response.statusCode >= 200 && response.statusCode < 300 && json != null) return json;
      throw _failure(response.statusCode, json, requestId);
    } on ApiFailure {
      rethrow;
    } on Exception catch (error) {
      // Timed out with a connection: our side is slow. Anything else at this level is the connection itself.
      if (stop.isCompleted && error is! SocketException) throw ApiFailure(kind: FailureKind.unavailable, message: ApiFailure.unavailableMessage, requestId: requestId);
      throw ApiFailure(kind: FailureKind.offline, message: ApiFailure.offlineMessage, requestId: requestId);
    } finally {
      timer.cancel();
    }
  }

  static Stream<List<int>> _chunks(List<int> bytes, void Function(double)? onProgress) async* {
    const size = 32 * 1024;
    for (var at = 0; at < bytes.length; at += size) {
      final end = at + size < bytes.length ? at + size : bytes.length;
      yield bytes.sublist(at, end);
      onProgress?.call(end / bytes.length);
    }
  }

  static Map<String, Object?>? _object(String body) {
    try {
      final json = jsonDecode(body);
      return json is Map<String, Object?> ? json : null;
    } on FormatException {
      return null;
    }
  }

  static ApiFailure _failure(int status, Map<String, Object?>? json, String requestId) {
    final error = json?['error'];
    // Not the gateway's own answer (Cloudflare's page, or the gateway is off).
    if (error is! Map<String, Object?>) return ApiFailure(kind: FailureKind.unavailable, message: ApiFailure.unavailableMessage, requestId: requestId);
    String text(String key) => error[key] is String ? error[key]! as String : '';
    final reason = text('reason');
    final kind = switch (reason) {
      'session_ended' || 'token_invalid' || 'user_token_invalid' => FailureKind.signedOut,
      _ => status >= 500 ? FailureKind.unavailable : FailureKind.refused,
    };
    final fallback = switch (kind) {
      FailureKind.signedOut => ApiFailure.signedOutMessage,
      FailureKind.unavailable => ApiFailure.unavailableMessage,
      _ => ApiFailure.wording(text('service'), reason, const [], rateLimited: status == 429),
    };
    final values = error['values'];
    final wait = error['retry_after_seconds'];
    return ApiFailure(
      kind: kind,
      message: text('message').isEmpty ? fallback : text('message'),
      service: text('service'),
      reason: reason,
      values: values is List
          ? [
              for (final v in values)
                if (v is String || v is num) v as Object,
            ]
          : const [],
      requestId: json?['request_id'] is String ? json!['request_id']! as String : requestId,
      retryAfter: Duration(seconds: wait is num ? wait.ceil() : 0),
    );
  }
}
