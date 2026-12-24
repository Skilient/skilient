import 'dart:convert';

import 'package:flutter/foundation.dart';

/// Structured error returned by the Skilient Mobile API Gateway:
/// `{ "error": { "code": "...", "reason": "...", "message": "...", "values": [...] } }`
@immutable
class SkilientRefusalException implements Exception {
  const SkilientRefusalException({
    required this.statusCode,
    required this.code,
    required this.reason,
    required this.message,
    this.values = const [],
    this.requestId,
  });

  final int statusCode;
  final String code;
  final String reason;
  final String message;
  final List<Object> values;
  final String? requestId;

  bool get isNoSession => statusCode == 401 || code == 'no_session';
  bool get isPaymentRequired => statusCode == 402 || code == 'payment_required';
  bool get isForbidden => statusCode == 403 || code == 'forbidden';
  bool get isNotFound => statusCode == 404 || code == 'not_found';
  bool get isConflict =>
      statusCode == 409 ||
      code == 'duplicate' ||
      code == 'not_now' ||
      code == 'limit';
  bool get isRateLimited => statusCode == 429 || code == 'rate_limited';
  bool get isUnavailable => statusCode >= 500 || code == 'unavailable';

  static SkilientRefusalException fromHttpResponse({
    required int statusCode,
    required String rawBody,
    String? requestId,
  }) {
    try {
      final decoded = jsonDecode(rawBody);
      if (decoded is Map && decoded['error'] is Map) {
        final err = Map<String, dynamic>.from(decoded['error'] as Map);
        final rawValues = err['values'];
        final parsedValues = rawValues is List
            ? rawValues.whereType<Object>().toList()
            : const <Object>[];
        return SkilientRefusalException(
          statusCode: statusCode,
          code: err['code']?.toString() ?? _fallbackCode(statusCode),
          reason: err['reason']?.toString() ?? _fallbackCode(statusCode),
          message: err['message']?.toString() ??
              'Something went wrong on our side. Try again.',
          values: parsedValues,
          requestId: requestId,
        );
      }
    } catch (_) {}

    final code = _fallbackCode(statusCode);
    return SkilientRefusalException(
      statusCode: statusCode,
      code: code,
      reason: code,
      message: statusCode == 401
          ? 'Your session expired. Sign in again to continue.'
          : 'Something went wrong on our side. Try again.',
      requestId: requestId,
    );
  }

  static String _fallbackCode(int status) {
    switch (status) {
      case 400:
      case 413:
        return 'invalid_input';
      case 401:
        return 'no_session';
      case 402:
        return 'payment_required';
      case 403:
        return 'forbidden';
      case 404:
        return 'not_found';
      case 409:
        return 'not_now';
      case 429:
        return 'rate_limited';
      default:
        return 'unavailable';
    }
  }

  @override
  String toString() =>
      'SkilientRefusalException($statusCode, code: $code, reason: $reason, message: $message)';
}

@immutable
class SkilientNetworkException implements Exception {
  const SkilientNetworkException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => 'SkilientNetworkException($message)';
}
