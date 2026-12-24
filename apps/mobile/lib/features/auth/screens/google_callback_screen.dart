import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/skilient_exception.dart';
import '../../../core/providers.dart';
import '../../../core/theme/skilient_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../data/auth_repository.dart';
import '../data/google_pkce.dart';
import '../widgets/auth_scaffold.dart';

/// `/auth/google`: Completes Google OAuth 2.0 PKCE callback redirected from
/// `https://skilient.com/auth/callback` via `skilient://auth/google?code=...&state=...`.
class GoogleCallbackScreen extends ConsumerStatefulWidget {
  const GoogleCallbackScreen({
    super.key,
    required this.code,
    required this.state,
    this.error = '',
  });

  final String code;
  final String state;
  final String error;

  @override
  ConsumerState<GoogleCallbackScreen> createState() =>
      _GoogleCallbackScreenState();
}

class _GoogleCallbackScreenState extends ConsumerState<GoogleCallbackScreen> {
  bool _exchanging = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    unawaited(_completeSignIn());
  }

  @override
  void didUpdateWidget(covariant GoogleCallbackScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.code != widget.code ||
        oldWidget.state != widget.state ||
        oldWidget.error != widget.error) {
      setState(() {
        _exchanging = true;
        _errorMessage = null;
      });
      unawaited(_completeSignIn());
    }
  }

  Future<void> _completeSignIn() async {
    final cache = ref.read(offlineCacheProvider);
    final rawPending = await cache.getPendingGoogleAuth();
    // Always clear pending state immediately so a callback cannot be replayed.
    await cache.clearPendingGoogleAuth();

    if (!mounted) return;

    if (widget.error.trim().isNotEmpty) {
      final err = widget.error.trim().toLowerCase();
      setState(() {
        _exchanging = false;
        _errorMessage = switch (err) {
          'google_domain' => 'Use your university Google account.',
          'access_denied' => 'Google sign-in was cancelled.',
          _ =>
            'Google sign-in could not be completed. Try again or use your university email.',
        };
      });
      return;
    }

    final code = widget.code.trim();
    final state = widget.state.trim();
    if (code.isEmpty || state.isEmpty || rawPending == null) {
      setState(() {
        _exchanging = false;
        _errorMessage =
            'This Google sign-in session expired. Start again from the sign-in screen.';
      });
      return;
    }

    final pendingState = rawPending['state']?.toString() ?? '';
    final verifier = rawPending['codeVerifier']?.toString() ?? '';
    final redirectUri = rawPending['redirectUri']?.toString() ?? '';
    final agreementVersion =
        (rawPending['agreementVersion'] as num?)?.toInt() ?? 0;
    final createdAtMs = (rawPending['createdAtMs'] as num?)?.toInt() ?? 0;

    final pending = PendingGoogleAuth(
      state: pendingState,
      codeVerifier: verifier,
      redirectUri: redirectUri,
      agreementVersion: agreementVersion,
      createdAtMs: createdAtMs,
    );

    if (pendingState != state ||
        verifier.isEmpty ||
        redirectUri.isEmpty ||
        pending.isExpired()) {
      setState(() {
        _exchanging = false;
        _errorMessage =
            'Security check failed for this Google sign-in. Start again from the sign-in screen.';
      });
      return;
    }

    try {
      final result = await ref.read(authRepositoryProvider).signInWithGoogle(
            code: code,
            codeVerifier: verifier,
            redirectUri: redirectUri,
            agreementVersion: agreementVersion,
          );
      if (!mounted) return;
      await ref.read(sessionProvider.notifier).applySession(result.tokens);
      if (mounted) {
        setState(() => _exchanging = false);
      }
    } on SkilientRefusalException catch (err) {
      if (!mounted) return;
      setState(() {
        _exchanging = false;
        _errorMessage = err.reason == 'google_domain'
            ? 'Use your university Google account to sign in to Skilient.'
            : err.message;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _exchanging = false;
        _errorMessage = readableAuthError(err);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return AuthScaffold(
      title: _exchanging ? 'Signing you in' : 'Google sign-in',
      subtitle: _exchanging
          ? 'Verifying your university Google account with Skilient.'
          : 'Could not finish signing in with Google.',
      child: SkilientCard(
        padding: const EdgeInsets.all(22),
        child: _exchanging
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 8),
                  CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: c.accentFill,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Completing sign-in...',
                    style: context.sklText.bodyMedium?.copyWith(color: c.muted),
                  ),
                  const SizedBox(height: 8),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_errorMessage != null) ...[
                    RefusalBanner(
                      key: const Key('google-callback-error'),
                      message: _errorMessage!,
                    ),
                    const SizedBox(height: 18),
                  ],
                  SkilientButton(
                    key: const Key('google-callback-back-btn'),
                    label: 'Back to sign in',
                    expand: true,
                    size: SkilientButtonSize.large,
                    onPressed: () => context.go('/signin'),
                  ),
                ],
              ),
      ),
    );
  }
}
