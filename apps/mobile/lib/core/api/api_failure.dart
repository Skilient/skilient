import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:connectrpc/connect.dart' as connect;
import 'package:skilient/core/refusals/refusal_wording.g.dart';

enum FailureKind {
  /// No connection, or it dropped before an answer.
  offline,

  /// Our side is down or broken: worth trying again.
  unavailable,

  /// The session is over: sign in again.
  signedOut,

  /// A typed refusal the person can be shown.
  refused,
}

/// Why a call didn't work, in words a person can be shown. Every failure the app handles is one of these: catch an
/// `Object` and call `ApiFailure.from`.
class ApiFailure implements Exception {
  const ApiFailure({required this.kind, required this.message, this.service = '', this.reason = '', this.values = const [], this.requestId = '', this.code, this.retryAfter = Duration.zero});

  final FailureKind kind;

  /// A full sentence.
  final String message;

  /// Which service refused; `app` for the gateway itself.
  final String service;

  /// The service's reason code (`x-refusal`); empty for a failure that isn't a refusal. Decide on this, never on the
  /// message.
  final String reason;
  final List<Object> values;
  final String requestId;
  final connect.Code? code;

  /// How long to wait before trying again (`slow_down`); zero when the server didn't say.
  final Duration retryAfter;

  bool get canRetry => kind == FailureKind.offline || kind == FailureKind.unavailable;

  static const offlineMessage = "You're offline. Check your connection and try again.";
  static const unavailableMessage = 'Something went wrong on our side. Try again.';
  static const signedOutMessage = 'Your session expired. Sign in again to continue.';
  static const rateLimitedMessage = "You're doing that too often. Try again later.";

  static ApiFailure from(Object error, {String requestId = ''}) {
    if (error is ApiFailure) return error;
    if (error is connect.ConnectException) {
      final reason = error.metadata['x-refusal'] ?? '';
      final service = error.metadata['x-refusal-service'] ?? '';
      final id = error.metadata['x-request-id'] ?? requestId;
      if (reason.isEmpty && _isOffline(error.cause)) return ApiFailure(kind: FailureKind.offline, message: offlineMessage, requestId: id, code: error.code);
      if (error.code == connect.Code.unauthenticated) {
        return ApiFailure(kind: FailureKind.signedOut, message: signedOutMessage, service: service, reason: reason, requestId: id, code: error.code);
      }
      const ours = {connect.Code.unavailable, connect.Code.deadlineExceeded, connect.Code.internal, connect.Code.unknown};
      if (reason.isEmpty || ours.contains(error.code)) {
        return ApiFailure(kind: FailureKind.unavailable, message: unavailableMessage, service: service, reason: reason, requestId: id, code: error.code);
      }
      final values = _values(error.metadata['x-refusal-values']);
      return ApiFailure(
        kind: FailureKind.refused,
        message: wording(service, reason, values, rateLimited: error.code == connect.Code.resourceExhausted),
        service: service,
        reason: reason,
        values: values,
        requestId: id,
        code: error.code,
      );
    }
    if (_isOffline(error)) return ApiFailure(kind: FailureKind.offline, message: offlineMessage, requestId: requestId);
    return ApiFailure(kind: FailureKind.unavailable, message: unavailableMessage, requestId: requestId);
  }

  /// The gateway's own refusals of an `rpc` call, which carry no message (apps/web/lib/app-gateway/wording.ts).
  static const _gatewayWording = {
    'gate': 'Finish setting up your account first.',
    'use_website': 'This kind of account works on skilient.com. Open it in your browser.',
    'not_available': "This version of the app can't do that. Update it and try again.",
  };

  /// Today's wording for a refusal as a sentence (web's `translate`).
  static String wording(String service, String reason, List<Object> values, {bool rateLimited = false}) {
    final text = service == 'app' ? _gatewayWording[reason] : refusalWording[service]?[reason];
    if (text == null) return rateLimited ? rateLimitedMessage : sentence(reason.replaceAll('_', ' '));
    var i = 0;
    return sentence(text.replaceAllMapped('%', (_) => i < values.length ? '${values[i++]}' : '%'));
  }

  static String sentence(String message) {
    final text = message.trim();
    if (text.isEmpty) return "That didn't work.";
    return '${text[0].toUpperCase()}${text.substring(1)}${RegExp(r'[.!?]$').hasMatch(text) ? '' : '.'}';
  }

  static bool _isOffline(Object? error) => error is SocketException || error is TimeoutException || error is HandshakeException;

  static List<Object> _values(String? raw) {
    if (raw == null) return const [];
    try {
      final parsed = jsonDecode(raw);
      return parsed is List ? [for (final v in parsed) if (v is String || v is num) v as Object] : const [];
    } on FormatException {
      return const [];
    }
  }

  @override
  String toString() => 'ApiFailure(${kind.name}${service.isEmpty ? '' : ', $service'}${reason.isEmpty ? '' : ', $reason'})';
}
