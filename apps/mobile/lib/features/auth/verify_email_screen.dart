import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/auth/auth_state.dart';
import 'package:skilient/features/auth/signin_code_screen.dart' show CodeProblem;
import 'package:skilient/features/auth/widgets/auth_fields.dart';
import 'package:skilient/features/auth/widgets/auth_frame.dart';
import 'package:skilient/providers.dart';

/// /signup/verify: confirms the address a new account was made with.
class VerifyEmailScreen extends ConsumerWidget {
  const VerifyEmailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(pendingEmailProvider);
    if (pending == null) {
      return AuthFrame(
        title: 'Nothing to confirm here',
        description: const Text('This page only works right after you sign up, on the same phone.'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SkButton(label: 'Sign in', expand: true, onPressed: () => swapPage(context, '/signin')),
            const SizedBox(height: 12),
            SkButton(label: 'Sign up', variant: SkButtonVariant.secondary, expand: true, onPressed: () => swapPage(context, '/signup')),
          ],
        ),
      );
    }
    return AuthFrame(
      title: 'Check your inbox',
      description: Text.rich(
        TextSpan(
          children: [
            const TextSpan(text: 'We sent a 6-digit code to '),
            TextSpan(
              text: pending.email,
              style: TextStyle(fontWeight: FontWeight.w600, color: context.sk.textPrimary),
            ),
            const TextSpan(text: '. Enter it here. The code works for 15 minutes.'),
          ],
        ),
      ),
      footer: Column(
        children: [
          // The email also has a link, which confirms the address in the browser and leaves this page waiting.
          AuthLink('Opened the link in the email instead? Sign in', onPressed: () => swapPage(context, '/signin')),
          AuthLink('Wrong address? Sign up again', onPressed: () => swapPage(context, '/signup')),
        ],
      ),
      child: _VerifyForm(pending),
    );
  }
}

class _VerifyForm extends ConsumerStatefulWidget {
  const _VerifyForm(this.pending);

  final PendingEmail pending;

  @override
  ConsumerState<_VerifyForm> createState() => _VerifyFormState();
}

class _VerifyFormState extends ConsumerState<_VerifyForm> with Submits {
  static const _maxAttempts = 5;

  final _code = TextEditingController();
  late String? _notice = widget.pending.notice;
  int _wrong = 0;
  bool _resending = false;

  @override
  void initState() {
    super.initState();
    _code.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  /// How many tries are left before the wait (web's `wrongCodeMessage`).
  String get _wrongMessage {
    final left = _maxAttempts - _wrong;
    final tried = "That code isn't right (attempt $_wrong of $_maxAttempts).";
    return switch (left) {
      > 1 => '$tried $left attempts remaining.',
      1 => '$tried 1 attempt remaining before a 15-minute wait.',
      _ => '$tried No attempts remaining. Send a new code or wait 15 minutes.',
    };
  }

  Future<void> _confirm() async {
    if (_code.text.length != 6) return;
    setState(() => _notice = null);
    if (await submit(() => ref.read(authRepositoryProvider).verifyEmail(email: widget.pending.email, code: _code.text)) || !mounted || problem == null) return;
    final failure = ApiFailure.from(problem!);
    if (failure.reason != 'invalid_code') return;
    setState(() {
      _wrong = (_wrong + 1).clamp(1, _maxAttempts);
      problem = ApiFailure(kind: failure.kind, service: failure.service, reason: failure.reason, message: _wrongMessage);
    });
  }

  Future<void> _resend() async {
    final cooldown = ref.read(cooldownProvider('verify ${widget.pending.email}').notifier);
    setState(() {
      _resending = true;
      _notice = null;
    });
    final sent = await submit(() => ref.read(authRepositoryProvider).resendVerification(widget.pending.email));
    if (sent) {
      cooldown.start(resendSeconds);
      _code.clear();
    }
    if (mounted) {
      setState(() {
        _resending = false;
        if (sent) {
          _wrong = 0;
          _notice = 'We sent a new code. Older codes stop working.';
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (problem != null) ...[CodeProblem(problem!), const SizedBox(height: 16)],
      if (_notice != null) ...[AuthAlert(_notice!, tone: AlertTone.success), const SizedBox(height: 16)],
      CodeField(controller: _code, onComplete: _confirm),
      const SizedBox(height: 20),
      SkButton(label: 'Confirm email', expand: true, loading: busy && !_resending, onPressed: _code.text.length == 6 && !_resending ? _confirm : null),
      const SizedBox(height: 16),
      Text("Didn't get it? Check spam, then:", textAlign: TextAlign.center, style: context.skText.bodySm),
      ResendButton(cooldown: 'verify ${widget.pending.email}', busy: _resending, onPressed: busy ? null : _resend),
    ],
  );
}
