import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/api/gateway_http.dart';
import 'package:skilient/core/auth/auth_repository.dart';
import 'package:skilient/core/config/app_env.dart';
import 'package:skilient/core/native/native_platform.dart';
import 'package:skilient/core/session/session.dart';
import 'package:skilient/gen/skilient/identity/v1/identity.pb.dart' as identity;

/// Sign-in through the gateway's `/auth` routes (docs/mobile/gateway.md).
class LiveAuthRepository implements AuthRepository {
  LiveAuthRepository({
    required this.env,
    required this._store,
    required this._gateway,
    required this._api,
    this._native = const NativePlatform(),
    this._unregisterPushes,
    this._now = DateTime.now,
    Random? random,
  }) : _random = random ?? Random.secure();

  /// A token about to run out is replaced before it is used.
  static const _margin = Duration(seconds: 30);

  /// How long signing out waits for the server before it clears the phone anyway.
  static const _goodbye = Duration(seconds: 8);

  /// About three seconds, as on the web.
  static const _gateTries = 10, _gatePause = Duration(milliseconds: 200);

  final AppEnv env;
  final SessionStore _store;
  final GatewayHttp _gateway;

  /// Two-factor goes through `rpc`, whose client in turn takes its tokens from here.
  final ApiClient Function() _api;
  final NativePlatform _native;
  final Future<void> Function()? _unregisterPushes;
  final DateTime Function() _now;
  final Random _random;
  Future<String?>? _refreshing;

  @override
  bool get googleAvailable => env.googleClientId.isNotEmpty;

  @override
  Future<void> signInWithPassword({required String email, required String password}) async {
    try {
      await _start(
        await _gateway.post('auth/password', {
          'email': email.trim(),
          'password': password,
          'install_id': await _store.installId(),
          'integrity_token': await _integrity(email, 'sign_in'),
        }),
      );
    } on ApiFailure catch (failure) {
      if (failure.reason == 'email_not_confirmed') {
        try {
          await resendVerification(email);
        } on ApiFailure {
          // The code screen, which comes next either way, can ask again.
        }
      }
      rethrow;
    }
  }

  @override
  Future<void> requestSignInCode(String email) => _requestCode(email, verify: false);

  @override
  Future<void> signInWithCode({required String email, required String code}) async =>
      _start(await _gateway.post('auth/code/confirm', {'email': email.trim(), 'code': code.trim(), 'install_id': await _store.installId()}));

  @override
  Future<void> signUp({required String fullName, required String email, required String password, String universityId = ''}) async {
    await _gateway.post('auth/signup', {
      'full_name': fullName.trim(),
      'email': email.trim(),
      'password': password,
      'university_id': universityId,
      'accept_agreement': true,
      'integrity_token': await _integrity(email, 'sign_up'),
    });
  }

  @override
  Future<void> verifyEmail({required String email, required String code}) async => _start(await _gateway.post('auth/verify-email', {'email': email.trim(), 'code': code.trim()}));

  @override
  Future<void> resendVerification(String email) => _requestCode(email, verify: true);

  Future<void> _requestCode(String email, {required bool verify}) async {
    await _gateway.post('auth/code/request', {'email': email.trim(), 'integrity_token': await _integrity(email, 'email_code'), 'verify': verify});
  }

  @override
  Future<bool> signInWithGoogle({required bool acceptAgreement}) async {
    if (!googleAvailable) throw _googleUnavailable;
    // A new value each time: the token carries its hash, so a token seen on its own can't be used.
    final nonce = base64Url.encode([for (var i = 0; i < 32; i++) _random.nextInt(256)]).replaceAll('=', '');
    final String? idToken;
    try {
      idToken = await _native.googleIdToken(serverClientId: env.googleClientId, nonce: nonce);
    } on PlatformException {
      throw _googleUnavailable;
    } on MissingPluginException {
      throw _googleUnavailable;
    }
    if (idToken == null) return false;
    await _start(await _gateway.post('auth/google', {'id_token': idToken, 'nonce': nonce, 'accept_agreement': acceptAgreement, 'install_id': await _store.installId()}));
    return true;
  }

  static const _googleUnavailable = ApiFailure(
    kind: FailureKind.refused,
    service: 'app',
    reason: 'google_unavailable',
    message: "Google sign-in isn't available right now. Use your email and password.",
  );

  @override
  Future<void> requestPasswordReset(String email) async {
    await _gateway.post('auth/reset/request', {'email': email.trim(), 'integrity_token': await _integrity(email, 'password_reset')});
  }

  @override
  Future<void> resetPassword({required String token, required String newPassword}) async =>
      _start(await _gateway.post('auth/reset/confirm', {'token': token, 'new_password': newPassword}));

  @override
  Future<void> verifyTwoFactor(String code) => _secondStep("That code didn't work. Try the newest code in your app.", () async {
    final reply = await _api().identity.verifyTotp(identity.VerifyTotpRequest(code: code.trim()), headers: UserAction().headers);
    return reply.hasSession() ? reply.session : null;
  });

  @override
  Future<void> useBackupCode(String code) => _secondStep("That backup code isn't right, or it was already used.", () async {
    final reply = await _api().identity.useBackupCode(identity.UseBackupCodeRequest(code: code.replaceAll(RegExp(r'[\s-]'), '').toLowerCase()), headers: UserAction().headers);
    return reply.ok && reply.hasSession() ? reply.session : null;
  });

  /// Web's wording for this step (apps/web/lib/actions/mfa.ts), which is more to the point than the reason code's.
  Future<void> _secondStep(String wrong, Future<identity.Session?> Function() check) async {
    ApiFailure refused(String reason, String message, [String requestId = '']) =>
        ApiFailure(kind: FailureKind.refused, service: 'identity', reason: reason, message: message, requestId: requestId);
    final identity.Session? session;
    try {
      session = await check();
    } catch (error) {
      final failure = ApiFailure.from(error);
      if (failure.kind != FailureKind.refused) throw failure;
      throw switch (failure.reason) {
        'rate_limited' || 'too_many_attempts' => refused('too_many_attempts', 'Too many attempts. Wait 15 minutes and try again.', failure.requestId),
        'no_factor' => refused('no_factor', "Two-factor isn't set up on this account.", failure.requestId),
        _ => refused('invalid_code', wrong, failure.requestId),
      };
    }
    if (session == null) throw refused('invalid_code', wrong);
    await _save(session.accessToken, session.refreshToken, session.expiresInSeconds);
  }

  @override
  Future<String?> accessToken({bool forceRefresh = false}) async {
    if (_refreshing case final running?) return running;
    final session = _store.current;
    if (session == null) return null;
    if (!forceRefresh && session.expiresAt.difference(_now()) > _margin) return session.accessToken;
    return _refreshing = _refresh(session).whenComplete(() => _refreshing = null);
  }

  /// Identity replaces the refresh token each time. For ten seconds the old one still gets the same new session, and
  /// after that it ends it. So a refresh whose answer got lost is sent again at once.
  Future<String?> _refresh(Session session) async {
    Future<Map<String, Object?>> send() => _gateway.post('auth/refresh', {'refresh_token': session.refreshToken});
    try {
      final reply = await send().catchError((Object error) => send(), test: (error) => error is ApiFailure && error.kind == FailureKind.offline);
      // Signed out, or signed in as someone else, while this was out: its answer is nobody's now.
      if (!identical(_store.current, session)) return _store.current?.accessToken;
      await _start(reply);
      return _store.current?.accessToken;
    } on ApiFailure catch (failure) {
      if (failure.reason != 'session_ended') rethrow;
      if (identical(_store.current, session)) await _store.clear();
      return null;
    }
  }

  /// The gate is read from the token, and identity hears of the change by event within a moment: wait for it to show
  /// before asking for the token (web's `refreshGate`, apps/web/lib/services/session-actions.ts).
  @override
  Future<void> refreshGate() async {
    final before = _store.current?.claims;
    if (before == null) return;
    for (var i = 0; i < _gateTries; i++) {
      if (i > 0) await Future<void>.delayed(_gatePause);
      try {
        if (_moved(before.gate, await _api().identity.getGateState(identity.GetGateStateRequest()))) break;
      } on Object {
        // The new token is worth having anyway.
        break;
      }
    }
    // One already on its way may have been minted before the gate moved.
    await _refreshing?.then<void>((_) {}, onError: (Object _) {});
    await accessToken(forceRefresh: true);
  }

  /// Whether identity's gate says anything the token doesn't yet, of what a person can change in the app.
  static bool _moved(Map<String, Object?>? token, identity.GetGateStateResponse now) =>
      token?['has_profile'] != now.hasProfile ||
      token?['onboarding_complete'] != now.onboardingComplete ||
      token?['onboarding_step'] != now.onboardingStep ||
      token?['agreement_accepted'] != now.agreementAccepted ||
      token?['status'] != now.status;

  @override
  Future<void> signOut() async {
    try {
      await _sayGoodbye().timeout(_goodbye);
    } on Object {
      // Offline or slow: this phone forgets the session either way.
    } finally {
      await _store.clear();
    }
  }

  Future<void> _sayGoodbye() async {
    String? token;
    try {
      token = await accessToken();
    } on ApiFailure {
      // Offline, or already ended: the phone's own part still has to be done.
    }
    try {
      await _unregisterPushes?.call();
    } on Object {
      // The session still has to end.
    }
    if (token != null) await _gateway.post('auth/signout', const {}, token: token);
  }

  Future<String> _integrity(String email, String action) => _native.integrityToken(cloudProjectNumber: env.integrityProject, email: email, action: action);

  Future<void> _start(Map<String, Object?> reply) async {
    if (reply['session'] case {'access_token': final String access, 'refresh_token': final String refresh, 'expires_in_seconds': final num seconds}) {
      return _save(access, refresh, seconds.toInt());
    }
    throw const ApiFailure(kind: FailureKind.unavailable, message: ApiFailure.unavailableMessage);
  }

  Future<void> _save(String access, String refresh, int seconds) => _store.save(
    Session(
      accessToken: access,
      refreshToken: refresh,
      expiresAt: _now().add(Duration(seconds: seconds)),
    ),
  );
}
