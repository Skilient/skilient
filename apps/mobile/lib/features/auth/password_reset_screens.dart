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

/// /forgot-password: asks for the email with the reset link.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> with Submits {
  String? _error, _sentTo;

  Future<void> _send() async {
    final email = ref.read(typedEmailProvider);
    setState(() => _error = emailError(email));
    if (_error != null) return;
    final address = normalizeEmail(email);
    if (await submit(() => ref.read(authRepositoryProvider).requestPasswordReset(address))) setState(() => _sentTo = address);
  }

  @override
  Widget build(BuildContext context) {
    final failure = problem == null ? null : ApiFailure.from(problem!);
    return AuthFrame(
      title: 'Reset your password',
      description: const Text("Enter your university email and we'll send you a link to choose a new password."),
      footer: Center(child: AuthLink('Back to sign in', onPressed: () => swapPage(context, '/signin'))),
      child: _sentTo != null
          ? AuthAlert(
              "If an account exists for $_sentTo, we've sent a reset link. It works once, for one hour. Check spam if it doesn't arrive.",
              tone: AlertTone.success,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (failure != null) ...[
                  failure.reason == 'captcha_required'
                      ? AuthAlert.failure(
                          failure,
                          message: humanCheckMessage,
                          actionLabel: 'Open skilient.com',
                          onAction: () => ref.read(webOpenerProvider).open('/forgot-password'),
                        )
                      : AuthAlert.failure(failure),
                  const SizedBox(height: 16),
                ],
                EmailField(error: _error, textInputAction: TextInputAction.done, onSubmitted: _send),
                const SizedBox(height: 20),
                SkButton(label: 'Send reset link', expand: true, loading: busy, onPressed: _send),
              ],
            ),
    );
  }
}

/// /reset-password?token=: chooses the new password, from the link in the email.
class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key, required this.token});

  final String? token;

  @override
  ConsumerState<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> with Submits {
  final _password = TextEditingController();
  final _again = TextEditingController();
  String? _passwordError, _againError;
  late bool _expired = !RegExp(r'^[A-Za-z0-9_-]{16,200}$').hasMatch(widget.token ?? '');

  @override
  void dispose() {
    _password.dispose();
    _again.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _passwordError = newPasswordError(_password.text);
      _againError = _password.text == _again.text ? null : "The two passwords don't match.";
    });
    if (_passwordError != null || _againError != null) return;
    if (await submit(() => ref.read(authRepositoryProvider).resetPassword(token: widget.token!, newPassword: _password.text))) {
      TextInput.finishAutofillContext();
      return;
    }
    if (!mounted || problem == null) return;
    final failure = ApiFailure.from(problem!);
    setState(() {
      switch (failure.reason) {
        case 'reset_link_expired':
          _expired = true;
        case 'breached_password' || 'same_password':
          problem = null;
          _passwordError = failure.message;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_expired) {
      return AuthFrame(
        title: 'This link has expired',
        description: const Text('Reset links work once, for one hour. Ask for a new one.'),
        child: SkButton(label: 'Send a new link', expand: true, onPressed: () => swapPage(context, '/forgot-password')),
      );
    }
    return AuthFrame(
      title: 'Choose a new password',
      description: const Text('At least $passwordMin characters. Saving it signs you out on every other device.'),
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (problem != null) ...[AuthAlert.failure(ApiFailure.from(problem!)), const SizedBox(height: 16)],
            PasswordField(label: 'New password', controller: _password, isNew: true, meter: true, error: _passwordError, textInputAction: TextInputAction.next),
            const SizedBox(height: 16),
            PasswordField(label: 'Type it again', controller: _again, isNew: true, error: _againError, textInputAction: TextInputAction.done, onSubmitted: _save),
            const SizedBox(height: 20),
            SkButton(label: 'Save password', expand: true, loading: busy, onPressed: _save),
          ],
        ),
      ),
    );
  }
}
