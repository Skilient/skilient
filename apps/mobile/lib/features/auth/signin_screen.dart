import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/auth/auth_rules.dart';
import 'package:skilient/features/auth/auth_state.dart';
import 'package:skilient/features/auth/widgets/auth_fields.dart';
import 'package:skilient/features/auth/widgets/auth_frame.dart';
import 'package:skilient/providers.dart';

/// Said when the server wants proof that a person is there. The app proves it without a puzzle, so there is nothing
/// to complete here: another try, or the website.
const humanCheckMessage = "We couldn't check that this phone is genuine. Try again, or carry on at skilient.com.";

/// /signin: Google, or a password, or a code by email (web's `SigninForm`).
class SigninScreen extends ConsumerStatefulWidget {
  const SigninScreen({super.key});

  @override
  ConsumerState<SigninScreen> createState() => _SigninScreenState();
}

/// The wait after too many wrong passwords. One for the phone: the server decides whose it is.
const _passwordWait = 'password';

class _SigninScreenState extends ConsumerState<SigninScreen> with Submits {
  final _password = TextEditingController();
  String? _emailError, _passwordError;
  bool _google = false;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    final email = ref.read(typedEmailProvider);
    setState(() {
      _emailError = emailError(email);
      _passwordError = _password.text.isEmpty ? 'Enter your password.' : null;
      _google = false;
    });
    if (_emailError != null || _passwordError != null || ref.read(cooldownProvider(_passwordWait)) > 0) return;
    final cooldown = ref.read(cooldownProvider(_passwordWait).notifier);
    final pending = ref.read(pendingEmailProvider.notifier);
    if (await submit(() => ref.read(authRepositoryProvider).signInWithPassword(email: normalizeEmail(email), password: _password.text))) {
      TextInput.finishAutofillContext();
      return;
    }
    final failure = problem == null ? null : ApiFailure.from(problem!);
    if (failure == null || !mounted) return;
    switch (failure.reason) {
      case 'email_not_confirmed':
        // The gateway has just asked for a new code.
        setState(() => problem = null);
        pending.set(normalizeEmail(email), notice: failure.message);
        ref.read(cooldownProvider('verify ${normalizeEmail(email)}').notifier).start(resendSeconds);
        await context.push('/signup/verify');
      case 'slow_down':
        cooldown.start(waitSeconds(failure));
        _password.clear();
      case 'invalid_credentials':
        _password.clear();
    }
  }

  Future<void> _continueWithGoogle() async {
    setState(() {
      _emailError = _passwordError = null;
      _google = true;
    });
    // Nothing happens when they close Google's picker. A new account accepts the agreement on its own page next.
    await submit(() => ref.read(authRepositoryProvider).signInWithGoogle(acceptAgreement: false));
  }

  void _emailCode() => context.push('/signin/code');

  @override
  Widget build(BuildContext context) {
    final wait = ref.watch(cooldownProvider(_passwordWait));
    final notice = ref.watch(sessionEndedNoticeProvider);
    final failure = problem == null ? null : ApiFailure.from(problem!);
    return AuthFrame(
      title: 'Welcome back',
      footer: Center(child: AuthLink('New to Skilient? Sign up with your university email', onPressed: busy ? null : () => swapPage(context, '/signup'))),
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (ref.watch(authRepositoryProvider).googleAvailable) ...[
              SkButton(
                label: 'Continue with Google',
                icon: Ph.googleLogo,
                variant: SkButtonVariant.secondary,
                expand: true,
                loading: busy && _google,
                onPressed: busy && !_google ? null : _continueWithGoogle,
              ),
              const SizedBox(height: 20),
              const OrDivider('or with your email'),
              const SizedBox(height: 20),
            ],
            if (failure != null) ...[
              switch (failure.reason) {
                'slow_down' || 'rate_limited' => AuthAlert.failure(failure, actionLabel: 'Email me a code', onAction: _emailCode),
                'captcha_required' => AuthAlert.failure(
                  failure,
                  message: humanCheckMessage,
                  actionLabel: 'Open skilient.com',
                  onAction: () => ref.read(webOpenerProvider).open('/signin'),
                ),
                _ => AuthAlert.failure(failure),
              },
              const SizedBox(height: 16),
            ] else if (notice != null) ...[
              AuthAlert(notice),
              const SizedBox(height: 16),
            ],
            EmailField(error: _emailError, textInputAction: TextInputAction.next),
            const SizedBox(height: 16),
            PasswordField(controller: _password, error: _passwordError, textInputAction: TextInputAction.done, onSubmitted: _signIn),
            Align(
              alignment: Alignment.centerRight,
              child: AuthLink('Forgot password?', onPressed: busy ? null : () => context.push('/forgot-password')),
            ),
            const SizedBox(height: 8),
            SkButton(label: wait > 0 ? 'Try again in ${wait}s' : 'Sign in', expand: true, loading: busy && !_google, onPressed: wait > 0 || (busy && _google) ? null : _signIn),
            const SizedBox(height: 4),
            AuthLink('Email me a sign-in code instead', onPressed: busy ? null : _emailCode),
          ],
        ),
      ),
    );
  }
}
