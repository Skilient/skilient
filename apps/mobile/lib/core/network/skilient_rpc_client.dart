import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

import '../auth/token_store.dart';
import '../models/auth_models.dart';
import '../models/profile_models.dart';
import 'api_config.dart';
import 'skilient_exception.dart';

/// Stateless HTTP client for `POST /api/mobile/rpc/{service}/{Method}` with:
/// - Proactive 10-minute JWT refresh when TTL < 60s
/// - Reactive single-retry refresh on HTTP 401
/// - Async lock (Completer) coalescing concurrent refreshes into one network call
/// - Automatic `X-Request-Id` and `Idempotency-Key` UUID headers
class SkilientRpcClient {
  SkilientRpcClient({
    required this.config,
    required this.tokenStore,
    http.Client? httpClient,
    DateTime Function()? clock,
    this.onSessionExpired,
    this.onTokensRefreshed,
    this.timeout = const Duration(seconds: 25),
    this.refreshBuffer = const Duration(seconds: 60),
  })  : _http = httpClient ?? http.Client(),
        _clock = clock ?? _defaultClock;

  static DateTime _defaultClock() => DateTime.now().toUtc();

  final ApiConfig config;
  final TokenStore tokenStore;
  final http.Client _http;
  final DateTime Function() _clock;
  final VoidCallback? onSessionExpired;
  final void Function(SessionTokens tokens)? onTokensRefreshed;
  final Duration timeout;
  final Duration refreshBuffer;
  final Uuid _uuid = const Uuid();

  /// Single in-flight refresh completer shared across concurrent callers.
  Completer<SessionTokens?>? _refreshInFlight;

  /// Exact set of public (unauthenticated) RPCs matching `MOBILE_RPC_ALLOWLIST`.
  static const Set<String> publicRpcs = {
    'identity/SignInPassword',
    'identity/RequestEmailCode',
    'identity/SignInWithCode',
    'identity/SignInWithGoogle',
    'identity/SignUp',
    'identity/VerifyEmail',
    'identity/Refresh',
    'identity/SigninStatus',
    'identity/CurrentAgreementVersion',
    'identity/PersonalEmailDomains',
    'identity/RequestPasswordReset',
    'identity/ResetPassword',
    'identity/SecurityNotMe',
    'people/DomainDirectory',
    'people/ListUniversities',
    'people/RequestUniversity',
    'people/ConfirmUniversityRequest',
    'people/UnsubscribeUniversityRequest',
    'content/PublicPost',
    'community/PublicEvent',
    'community/StartGuestRegistration',
    'community/ConfirmGuestRegistration',
    'community/GuestTicket',
    'community/UpdateGuestRegistration',
    'credentials/OpenSharedCv',
    'credentials/VerifyCv',
    'credentials/PublicKeys',
    'credentials/OpenRecordShare',
    'credentials/VerifyRecordEntry',
    'credentials/VerifyRecordTranscript',
    'market/PortalsState',
    'market/LandingStats',
    'market/JobPublic',
    'market/CompetitionPublic',
    'market/OrgInvitePreview',
    'billing/PublicPlans',
    'billing/PublicPricingExtras',
  };

  bool isPublicRpc(String service, String method) =>
      publicRpcs.contains('$service/$method');

  /// Fetches `/api/mobile/health` to verify backend reachability and URLs.
  Future<MobileHealth> checkHealth() async {
    final requestId = _uuid.v4();
    try {
      final response = await _http.get(
        config.healthUri,
        headers: {
          'Accept': 'application/json',
          'X-Request-Id': requestId,
        },
      ).timeout(timeout);
      if (response.statusCode != 200) {
        throw SkilientRefusalException.fromHttpResponse(
          statusCode: response.statusCode,
          rawBody: response.body,
          requestId: response.headers['x-request-id'] ?? requestId,
        );
      }
      final decoded = jsonDecode(response.body);
      return MobileHealth.fromJson(
        decoded is Map ? Map<String, dynamic>.from(decoded) : const {},
      );
    } on SkilientRefusalException {
      rethrow;
    } catch (e) {
      throw SkilientNetworkException('Could not reach Skilient right now.', e);
    }
  }

  /// Read-only RPC helper (no Idempotency-Key).
  Future<Map<String, dynamic>> query(
    String service,
    String method, [
    Map<String, dynamic>? body,
  ]) =>
      call(service, method, body: body, isMutation: false);

  /// State-changing RPC helper (attaches UUID `Idempotency-Key`).
  Future<Map<String, dynamic>> mutate(
    String service,
    String method, [
    Map<String, dynamic>? body,
    String? idempotencyKey,
  ]) =>
      call(
        service,
        method,
        body: body,
        isMutation: true,
        idempotencyKey: idempotencyKey,
      );

  /// Unauthenticated public RPC helper.
  Future<Map<String, dynamic>> publicCall(
    String service,
    String method, [
    Map<String, dynamic>? body,
    bool isMutation = false,
  ]) =>
      call(
        service,
        method,
        body: body,
        authenticated: false,
        isMutation: isMutation,
      );

  /// Invokes `POST /api/mobile/rpc/{service}/{method}`.
  Future<Map<String, dynamic>> call(
    String service,
    String method, {
    Map<String, dynamic>? body,
    bool? authenticated,
    bool isMutation = false,
    String? idempotencyKey,
  }) async {
    final requiresAuth = authenticated ?? !isPublicRpc(service, method);
    final effectiveIdempotencyKey =
        isMutation ? (idempotencyKey ?? _uuid.v4()) : idempotencyKey;

    String? token;
    if (requiresAuth) {
      final stored = await _getValidToken();
      if (stored == null) {
        throw const SkilientRefusalException(
          statusCode: 401,
          code: 'no_session',
          reason: 'not_signed_in',
          message: 'Your session expired. Sign in again to continue.',
        );
      }
      token = stored.accessToken;
    }

    try {
      return await _executeRpc(
        service: service,
        method: method,
        body: body ?? const {},
        bearerToken: requiresAuth ? token : null,
        idempotencyKey: effectiveIdempotencyKey,
      );
    } on SkilientRefusalException catch (err) {
      if (requiresAuth && err.statusCode == 401 && token != null) {
        final refreshed = await refreshSession(failedAccessToken: token);
        if (refreshed != null) {
          return _executeRpc(
            service: service,
            method: method,
            body: body ?? const {},
            bearerToken: refreshed.accessToken,
            idempotencyKey: effectiveIdempotencyKey,
          );
        }
      }
      rethrow;
    }
  }

  /// Ensures we have a fresh access token, refreshing proactively if TTL < 60s.
  Future<SessionTokens?> _getValidToken() async {
    final stored = await tokenStore.read();
    if (stored == null) return null;
    if (stored.isExpiringWithin(refreshBuffer, now: _clock())) {
      return refreshSession(failedAccessToken: stored.accessToken);
    }
    return stored;
  }

  /// Returns the freshest valid access token (used by RealtimeSocket & PdfDownloader).
  Future<String?> getFreshAccessToken() async {
    final tokens = await _getValidToken();
    return tokens?.accessToken;
  }

  /// Rotates the refresh token via `identity/Refresh` under an async mutex so
  /// parallel callers share one refresh request.
  Future<SessionTokens?> refreshSession({String? failedAccessToken}) async {
    // If a refresh is already running, await the same result synchronously.
    final inFlight = _refreshInFlight;
    if (inFlight != null) {
      return inFlight.future;
    }

    // Acquire the lock synchronously BEFORE any `await` so concurrent callers
    // coalesce onto this exact Completer.
    final completer = Completer<SessionTokens?>();
    _refreshInFlight = completer;

    try {
      final current = await tokenStore.read();
      if (current == null || current.refreshToken.isEmpty) {
        completer.complete(null);
        return null;
      }
      if (failedAccessToken != null &&
          current.accessToken != failedAccessToken &&
          !current.isExpiringWithin(refreshBuffer, now: _clock())) {
        completer.complete(current);
        return current;
      }

      final result = await _executeRpc(
        service: 'identity',
        method: 'Refresh',
        body: {'refreshToken': current.refreshToken},
        bearerToken: null,
        idempotencyKey: null,
      );

      final sessionMap = result['session'] is Map
          ? Map<String, dynamic>.from(result['session'] as Map)
          : result;
      final nextTokens = SessionTokens.fromRpcSession(
        sessionMap,
        now: _clock(),
      );
      if (nextTokens.accessToken.isEmpty || nextTokens.refreshToken.isEmpty) {
        await _expireSession();
        completer.complete(null);
        return null;
      }

      await tokenStore.write(nextTokens);
      onTokensRefreshed?.call(nextTokens);
      completer.complete(nextTokens);
      return nextTokens;
    } on SkilientRefusalException catch (err) {
      if (err.isNoSession || err.isForbidden || err.statusCode == 400) {
        await _expireSession();
      }
      if (!completer.isCompleted) completer.complete(null);
      return null;
    } catch (_) {
      if (!completer.isCompleted) completer.complete(null);
      return null;
    } finally {
      _refreshInFlight = null;
    }
  }

  Future<void> _expireSession() async {
    await tokenStore.clear();
    onSessionExpired?.call();
  }

  Future<Map<String, dynamic>> _executeRpc({
    required String service,
    required String method,
    required Map<String, dynamic> body,
    required String? bearerToken,
    required String? idempotencyKey,
  }) async {
    final requestId = _uuid.v4();
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'X-Request-Id': requestId,
    };
    if (bearerToken != null && bearerToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $bearerToken';
    }
    if (idempotencyKey != null && idempotencyKey.isNotEmpty) {
      headers['Idempotency-Key'] = idempotencyKey;
    }

    http.Response response;
    try {
      response = await _http
          .post(
            config.rpcUri(service, method),
            headers: headers,
            body: jsonEncode(body),
          )
          .timeout(timeout);
    } catch (e) {
      throw SkilientNetworkException(
        'Connection interrupted. Check your network and try again.',
        e,
      );
    }

    final echoedRequestId = response.headers['x-request-id'] ?? requestId;
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw SkilientRefusalException.fromHttpResponse(
        statusCode: response.statusCode,
        rawBody: response.body,
        requestId: echoedRequestId,
      );
    }

    if (response.body.trim().isEmpty) {
      return const {};
    }
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
      return {'data': decoded};
    } catch (e) {
      throw SkilientNetworkException('Unexpected response from server.', e);
    }
  }
}
