import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/auth/auth_rules.dart';
import 'package:skilient/features/auth/auth_state.dart';
import 'package:skilient/features/auth/signin_screen.dart' show humanCheckMessage;
import 'package:skilient/features/auth/widgets/auth_fields.dart';
import 'package:skilient/features/auth/widgets/auth_frame.dart';
import 'package:skilient/providers.dart';

/// /signin/code: a 6-digit code by email. Always works, even while passwords have to wait, so nobody can lock a
/// student out.
class SigninCodeScreen extends ConsumerWidget {
  const SigninCodeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sentTo = ref.watch(signInCodeSentToProvider);
    final footer = Center(child: AuthLink('Sign in with your password instead', onPressed: () => swapPage(context, '/signin')));
    if (sentTo.isEmpty) {
      return AuthFrame(
        title: 'Sign in with a code',
        description: const Text("Enter your university email. If it has a Skilient account, we'll email you a 6-digit code."),
        footer: footer,
        child: const _RequestForm(),
      );
    }
    return AuthFrame(
      title: 'Check your inbox',
      description: Text.rich(
        TextSpan(
          children: [
            const TextSpan(text: 'If '),
            TextSpan(
              text: maskEmail(sentTo),
              style: TextStyle(fontWeight: FontWeight.w600, color: context.sk.textPrimary),
            ),
            const TextSpan(text: ' has a Skilient account, we sent it a 6-digit code. It works for 15 minutes, once.'),
          ],
        ),
      ),
      footer: footer,
      child: _VerifyForm(sentTo),
    );
  }
}

class _RequestForm extends ConsumerStatefulWidget {
  const _RequestForm();

  @override
  ConsumerState<_RequestForm> createState() => _RequestFormState();
}

class _RequestFormState extends ConsumerState<_RequestForm> with Submits {
  String? _error;

  Future<void> _send() async {
    final email = ref.read(typedEmailProvider);
    setState(() => _error = emailError(email));
    if (_error != null) return;
    final address = normalizeEmail(email);
    final cooldown = ref.read(cooldownProvider('code $address').notifier);
    final sentTo = ref.read(signInCodeSentToProvider.notifier);
    if (!await submit(() => ref.read(authRepositoryProvider).requestSignInCode(address))) return;
    cooldown.start(resendSeconds);
    sentTo.set(address);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (problem != null) ...[CodeProblem(problem!), const SizedBox(height: 16)],
      EmailField(error: _error, textInputAction: TextInputAction.done, onSubmitted: _send),
      const SizedBox(height: 20),
      SkButton(label: 'Email me a code', expand: true, loading: busy, onPressed: _send),
    ],
  );
}

/// Why a code couldn't be sent or checked.
class CodeProblem extends ConsumerWidget {
  const CodeProblem(this.problem, {super.key});

  final Object problem;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final failure = ApiFailure.from(problem);
    return failure.reason == 'captcha_required'
        ? AuthAlert.failure(failure, message: humanCheckMessage, actionLabel: 'Open skilient.com', onAction: () => ref.read(webOpenerProvider).open('/signin'))
        : AuthAlert.failure(failure);
  }
}

class _VerifyForm extends ConsumerStatefulWidget {
  const _VerifyForm(this.email);

  final String email;

  @override
  ConsumerState<_VerifyForm> createState() => _VerifyFormState();
}

class _VerifyFormState extends ConsumerState<_VerifyForm> with Submits {
  final _code = TextEditingController();
  bool _resending = false;
  String? _notice;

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

  Future<void> _signIn() async {
    if (_code.text.length != 6) return;
    setState(() => _notice = null);
    if (await submit(() => ref.read(authRepositoryProvider).signInWithCode(email: widget.email, code: _code.text))) {
      TextInput.finishAutofillContext();
    } else if (mounted && problem != null && ApiFailure.from(problem!).reason == 'too_many_attempts') {
      // No code works now but a new one.
      _code.clear();
    }
  }

  Future<void> _resend() async {
    final cooldown = ref.read(cooldownProvider('code ${widget.email}').notifier);
    setState(() {
      _resending = true;
      _notice = null;
    });
    final sent = await submit(() => ref.read(authRepositoryProvider).requestSignInCode(widget.email));
    if (sent) {
      cooldown.start(resendSeconds);
      _code.clear();
    }
    if (mounted) {
      setState(() {
        _resending = false;
        if (sent) _notice = 'We sent a new code. Older codes stop working.';
      });
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (problem != null) ...[CodeProblem(problem!), const SizedBox(height: 16)],
      if (_notice != null) ...[AuthAlert(_notice!, tone: AlertTone.success), const SizedBox(height: 16)],
      CodeField(controller: _code, onComplete: _signIn),
      const SizedBox(height: 20),
      SkButton(label: 'Sign in', expand: true, loading: busy && !_resending, onPressed: _code.text.length == 6 && !_resending ? _signIn : null),
      const SizedBox(height: 8),
      ResendButton(cooldown: 'code ${widget.email}', busy: _resending, onPressed: busy ? null : _resend),
      AuthLink('Use a different email', onPressed: busy ? null : () => ref.read(signInCodeSentToProvider.notifier).set('')),
    ],
  );
}
