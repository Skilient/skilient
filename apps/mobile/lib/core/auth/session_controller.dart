import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/auth_models.dart';
import '../models/json_helpers.dart';
import '../models/shell_models.dart';
import '../network/skilient_exception.dart';
import '../providers.dart';
import 'gate_evaluator.dart';

enum SessionStatus {
  loading,
  unauthenticated,
  authenticated,
}

@immutable
class SessionState {
  const SessionState({
    this.status = SessionStatus.loading,
    this.tokens,
    this.gateState,
    this.hasVerifiedFactor = false,
    this.shell,
    this.errorMessage,
  });

  final SessionStatus status;
  final SessionTokens? tokens;
  final GateState? gateState;
  final bool hasVerifiedFactor;
  final ShellData? shell;
  final String? errorMessage;

  bool get isSignedIn =>
      status == SessionStatus.authenticated && tokens != null;

  GateDecision get gateDecision {
    if (status == SessionStatus.loading) {
      return const GateDecision.unauthenticated();
    }
    return evaluateGate(
      signedIn: isSignedIn,
      aal: tokens?.aal,
      hasVerifiedFactor: hasVerifiedFactor,
      state: gateState,
    );
  }

  SessionState copyWith({
    SessionStatus? status,
    SessionTokens? tokens,
    bool clearTokens = false,
    GateState? gateState,
    bool clearGateState = false,
    bool? hasVerifiedFactor,
    ShellData? shell,
    bool clearShell = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SessionState(
      status: status ?? this.status,
      tokens: clearTokens ? null : (tokens ?? this.tokens),
      gateState: clearGateState ? null : (gateState ?? this.gateState),
      hasVerifiedFactor: hasVerifiedFactor ?? this.hasVerifiedFactor,
      shell: clearShell ? null : (shell ?? this.shell),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class SessionController extends Notifier<SessionState> {
  @override
  SessionState build() => const SessionState(status: SessionStatus.loading);

  /// Restores persisted tokens from Keystore and evaluates the user's gate state.
  Future<void> bootstrap() async {
    state = state.copyWith(status: SessionStatus.loading, clearError: true);
    final tokenStore = ref.read(tokenStoreProvider);
    final tokens = await tokenStore.read();
    if (tokens == null) {
      state = const SessionState(status: SessionStatus.unauthenticated);
      return;
    }
    state = state.copyWith(
      status: SessionStatus.authenticated,
      tokens: tokens,
    );
    await refreshGateAndShell();
  }

  /// Stores freshly issued tokens after sign-in, email OTP, Google, or MFA step-up.
  Future<void> applySession(SessionTokens tokens) async {
    await ref.read(tokenStoreProvider).write(tokens);
    state = state.copyWith(
      status: SessionStatus.authenticated,
      tokens: tokens,
      clearError: true,
    );
    await refreshGateAndShell();
  }

  /// Called by RPC client when token rotation succeeds silently in the background.
  void onTokensRotated(SessionTokens tokens) {
    if (state.status == SessionStatus.authenticated) {
      state = state.copyWith(tokens: tokens);
    }
  }

  /// Re-reads `identity/GetGateState`, `identity/ListAuthenticators`, and `people/GetShell`.
  Future<void> refreshGateAndShell() async {
    final rpc = ref.read(rpcClientProvider);
    final realtime = ref.read(realtimeSocketProvider);

    try {
      final results = await Future.wait([
        rpc.query('identity', 'GetGateState'),
        rpc.query('identity', 'ListAuthenticators'),
      ]);

      final gateState = GateState.fromJson(results[0]);
      final authenticators = readMapList(results[1], 'authenticators');
      final hasVerifiedFactor = authenticators.any(
        (a) => readBool(a, 'verified', fallback: true),
      );

      final decision = evaluateGate(
        signedIn: true,
        aal: state.tokens?.aal,
        hasVerifiedFactor: hasVerifiedFactor,
        state: gateState,
      );

      if (decision.kind == GateDestinationKind.signOutInvalidAccount) {
        await clearLocalSession(
          errorMessage: decision.signOutReason == 'portal_closed'
              ? 'This account portal is currently closed.'
              : 'Use an eligible university email to continue.',
        );
        return;
      }

      ShellData? shell = state.shell;
      if (decision.isReady) {
        try {
          final shellJson = await rpc.query('people', 'GetShell');
          shell = ShellData.fromJson(shellJson);
          ref.read(shellCountsProvider.notifier).update(shell.badges);
          if (shell.me.userId.isNotEmpty) {
            realtime.subscribeUser(shell.me.userId);
            unawaited(realtime.connect());
          }
        } catch (_) {
          // Shell hydrate failure shouldn't kick the user out.
        }
      }

      state = state.copyWith(
        status: SessionStatus.authenticated,
        gateState: gateState,
        hasVerifiedFactor: hasVerifiedFactor,
        shell: shell,
        clearError: true,
      );
    } on SkilientRefusalException catch (err) {
      if (err.isNoSession) {
        await clearLocalSession(errorMessage: err.message);
      } else {
        state = state.copyWith(errorMessage: err.message);
      }
    } catch (_) {
      state = state.copyWith(
        errorMessage: 'Could not verify your session. Check your connection.',
      );
    }
  }

  /// Signs out on the server (`local` | `others` | `global`) and clears local state.
  Future<void> signOut({String scope = 'local'}) async {
    final rpc = ref.read(rpcClientProvider);
    try {
      await rpc.mutate('identity', 'SignOut', {'scope': scope});
    } catch (_) {
      // Proceed with local sign-out even if offline.
    }
    if (scope != 'others') {
      await clearLocalSession();
    }
  }

  Future<void> clearLocalSession({String? errorMessage}) async {
    await ref.read(tokenStoreProvider).clear();
    await ref.read(offlineCacheProvider).clearUserData();
    await ref.read(realtimeSocketProvider).disconnect();
    ref.read(shellCountsProvider.notifier).reset();
    state = SessionState(
      status: SessionStatus.unauthenticated,
      errorMessage: errorMessage,
    );
  }
}
