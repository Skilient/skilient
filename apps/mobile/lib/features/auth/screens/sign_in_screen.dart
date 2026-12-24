import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/skilient_exception.dart';
import '../../../core/providers.dart';
import '../../../core/theme/skilient_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../data/auth_domain_helper.dart';
import '../data/auth_repository.dart';
import '../widgets/auth_scaffold.dart';

enum _SignInTab { password, emailCode }

/// `/signin`: Tabbed Password sign-in (`identity/SigninStatus` +
/// `identity/SignInPassword`) and 6-digit Email OTP (`identity/RequestEmailCode`
/// -> `identity/SignInWithCode`), with inline unconfirmed-email verification.
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({
    super.key,
    this.initialEmail = '',
    this.initialNotice,
  });

  final String initialEmail;
  final String? initialNotice;

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  _SignInTab _tab = _SignInTab.password;
  late final TextEditingController _emailController =
      TextEditingController(text: widget.initialEmail);
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();

  bool _submitting = false;
  bool _googlePending = false;
  bool _resending = false;
  bool _codeSent = false;
  bool _verifyingUnconfirmedEmail = false;
  bool _passwordCaptchaRequired = false;
  bool _showResendCaptcha = false;
  String? _passwordCaptchaToken;
  int _passwordCaptchaReset = 0;
  String? _otpCaptchaToken;
  int _otpCaptchaReset = 0;
  int _retryAfterSeconds = 0;
  int _resendCooldown = 0;
  String? _emailError;
  String? _passwordError;
  String? _codeError;
  String? _bannerError;
  String? _notice;

  Timer? _retryTimer;
  Timer? _cooldownTimer;

  @override
  void initState() {
    super.initState();
    _notice = widget.initialNotice;
  }

  @override
  void dispose() {
    _retryTimer?.cancel();
    _cooldownTimer?.cancel();
    _emailController.dispose();
    _passwordController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _startRetryCountdown(int seconds) {
    _retryTimer?.cancel();
    setState(() => _retryAfterSeconds = seconds);
    if (seconds <= 0) return;
    _retryTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_retryAfterSeconds <= 1) {
        timer.cancel();
        setState(() => _retryAfterSeconds = 0);
      } else {
        setState(() => _retryAfterSeconds -= 1);
      }
    });
  }

  void _startResendCooldown([int seconds = 60]) {
    _cooldownTimer?.cancel();
    setState(() => _resendCooldown = seconds);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendCooldown <= 1) {
        timer.cancel();
        setState(() => _resendCooldown = 0);
      } else {
        setState(() => _resendCooldown -= 1);
      }
    });
  }

  Future<void> _startGoogleSignIn() async {
    setState(() {
      _googlePending = true;
      _bannerError = null;
      _notice = null;
    });
    try {
      await ref.read(authRepositoryProvider).startGoogleOAuth(
            launcher: ref.read(googleAuthLauncherProvider),
            emailHint: _emailController.text.trim(),
          );
      if (mounted) setState(() => _googlePending = false);
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _googlePending = false;
        _bannerError = readableAuthError(err);
      });
    }
  }

  Future<void> _submitPasswordSignIn() async {
    final email = normalizeEmail(_emailController.text);
    final password = _passwordController.text;

    setState(() {
      _emailError = null;
      _passwordError = null;
      _bannerError = null;
      _notice = null;
    });

    if (extractEmailDomain(email) == null) {
      setState(() => _emailError = 'Enter a valid university email address.');
      return;
    }
    if (password.isEmpty) {
      setState(() => _passwordError = 'Enter your password.');
      return;
    }

    if (_passwordCaptchaRequired &&
        (_passwordCaptchaToken == null || _passwordCaptchaToken!.isEmpty)) {
      setState(
        () => _bannerError = 'Complete the human verification check to sign in.',
      );
      return;
    }

    setState(() => _submitting = true);
    final repo = ref.read(authRepositoryProvider);

    try {
      // Pre-check throttling status (never locks out; suggests email code).
      try {
        final status = await repo.signinStatus(email);
        if (status.retryAfterSeconds > 0) {
          _startRetryCountdown(status.retryAfterSeconds);
          if (!mounted) return;
          setState(() {
            _submitting = false;
            if (status.captchaRequired) {
              _passwordCaptchaRequired = true;
            }
            _bannerError =
                'Too many wrong passwords. Wait ${status.retryAfterSeconds}s and try again, or sign in with an emailed code.';
          });
          return;
        }
        if (status.captchaRequired &&
            (_passwordCaptchaToken == null || _passwordCaptchaToken!.isEmpty)) {
          if (!mounted) return;
          setState(() {
            _submitting = false;
            _passwordCaptchaRequired = true;
            _bannerError =
                'Complete the human verification check below, then sign in.';
          });
          return;
        }
      } catch (_) {
        // Proceed to SignInPassword if status check fails transiently.
      }

      final usedCaptcha = _passwordCaptchaToken ?? '';
      final result = await repo.signInPassword(
        email: email,
        password: password,
        captchaToken: usedCaptcha,
      );
      if (!mounted) return;
      if (usedCaptcha.isNotEmpty) {
        _passwordCaptchaToken = null;
        _passwordCaptchaReset += 1;
      }
      await ref.read(sessionProvider.notifier).applySession(result.tokens);
      if (mounted) setState(() => _submitting = false);
    } on SkilientRefusalException catch (err) {
      if (!mounted) return;
      if (err.reason == 'email_not_confirmed') {
        if (!mounted) return;
        setState(() {
          _submitting = false;
          _verifyingUnconfirmedEmail = true;
          _showResendCaptcha = false;
          _codeController.clear();
          _notice =
              'Confirm your email first using the 6-digit code in your inbox, or send a new code below.';
        });
        return;
      }

      var needsCaptcha = _passwordCaptchaRequired ||
          err.reason == 'captcha_required' ||
          err.reason == 'captcha_invalid';

      if (err.reason == 'invalid_credentials' || err.reason == 'retry_later') {
        try {
          final after = await repo.signinStatus(email);
          if (after.captchaRequired) needsCaptcha = true;
          if (after.retryAfterSeconds > 0) {
            _startRetryCountdown(after.retryAfterSeconds);
          }
        } catch (_) {}
      }

      if (!mounted) return;
      if (err.reason != 'captcha_required' && err.reason != 'captcha_invalid') {
        _passwordController.clear();
      }
      setState(() {
        _submitting = false;
        _passwordCaptchaRequired = needsCaptcha;
        if (needsCaptcha) {
          _passwordCaptchaToken = null;
          _passwordCaptchaReset += 1;
        }
        _bannerError = err.message;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        if (_passwordCaptchaRequired) {
          _passwordCaptchaToken = null;
          _passwordCaptchaReset += 1;
        }
        _bannerError = readableAuthError(err);
      });
    }
  }

  Future<void> _requestEmailCode({bool isResend = false}) async {
    final email = normalizeEmail(_emailController.text);
    setState(() {
      _emailError = null;
      _codeError = null;
      _bannerError = null;
      if (!isResend) _notice = null;
    });

    if (extractEmailDomain(email) == null) {
      setState(() => _emailError = 'Enter a valid university email address.');
      return;
    }

    final token = _otpCaptchaToken;
    if (token == null || token.isEmpty) {
      setState(() {
        if (isResend) _showResendCaptcha = true;
        _bannerError = 'Complete the human verification check first.';
      });
      return;
    }

    setState(() {
      if (isResend) {
        _resending = true;
      } else {
        _submitting = true;
      }
    });

    try {
      await ref.read(authRepositoryProvider).requestEmailCode(
            email: email,
            verify: _verifyingUnconfirmedEmail,
            captchaToken: token,
          );
      if (!mounted) return;
      _startResendCooldown(60);
      setState(() {
        _submitting = false;
        _resending = false;
        _codeSent = true;
        _showResendCaptcha = false;
        _otpCaptchaToken = null;
        _otpCaptchaReset += 1;
        _codeController.clear();
        _notice = isResend
            ? 'We sent a new 6-digit code to $email. Older codes stop working.'
            : 'We sent a 6-digit code to $email. Check spam if it does not arrive.';
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _resending = false;
        _otpCaptchaToken = null;
        _otpCaptchaReset += 1;
        _bannerError = readableAuthError(err);
      });
    }
  }

  Future<void> _submitEmailCode() async {
    final email = normalizeEmail(_emailController.text);
    final code = _codeController.text.trim();
    setState(() {
      _codeError = null;
      _bannerError = null;
    });

    if (!kSixDigitCodeRegExp.hasMatch(code)) {
      setState(() => _codeError = 'Enter the 6-digit code from your email.');
      return;
    }

    setState(() => _submitting = true);
    final repo = ref.read(authRepositoryProvider);

    try {
      final tokens = _verifyingUnconfirmedEmail
          ? await repo.verifyEmail(email: email, code: code)
          : await repo.signInWithCode(email: email, code: code);
      if (!mounted) return;
      await ref.read(sessionProvider.notifier).applySession(tokens);
      if (mounted) setState(() => _submitting = false);
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _bannerError = readableAuthError(err);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final sessionError = ref.watch(
      sessionProvider.select((s) => s.errorMessage),
    );
    final effectiveError = _bannerError ?? sessionError;

    if (_verifyingUnconfirmedEmail) {
      return _buildUnconfirmedVerifyView(context, effectiveError);
    }

    return AuthScaffold(
      title: 'Sign in',
      subtitle: 'Use your university email and password, or get a one-time code.',
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'New to Skilient?',
            style: context.sklText.bodyMedium?.copyWith(color: c.muted),
          ),
          TextButton(
            onPressed: () {
              final email = _emailController.text.trim();
              final query = email.isNotEmpty
                  ? '?email=${Uri.encodeQueryComponent(email)}'
                  : '';
              context.go('/signup$query');
            },
            child: const Text('Create account'),
          ),
        ],
      ),
      child: SkilientCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SkilientButton(
              key: const Key('signin-google-btn'),
              label: 'Continue with Google',
              icon: SkilientIcons.globe,
              variant: SkilientButtonVariant.secondary,
              size: SkilientButtonSize.large,
              expand: true,
              loading: _googlePending,
              onPressed: _submitting ? null : _startGoogleSignIn,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Expanded(child: Divider()),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    'or with your email',
                    style: context.sklText.bodySmall?.copyWith(color: c.muted),
                  ),
                ),
                const Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: 16),
            _buildModeTabs(context),
            const SizedBox(height: 18),
            if (_notice != null) ...[
              AuthNoticeBanner(message: _notice!),
              const SizedBox(height: 14),
            ],
            if (effectiveError != null) ...[
              RefusalBanner(
                message: effectiveError,
                onDismiss: _bannerError != null
                    ? () => setState(() => _bannerError = null)
                    : null,
              ),
              const SizedBox(height: 14),
            ],
            TextField(
              key: const Key('signin-email-field'),
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              textInputAction: _tab == _SignInTab.password
                  ? TextInputAction.next
                  : TextInputAction.done,
              autofillHints: const [AutofillHints.username, AutofillHints.email],
              enabled: !(_tab == _SignInTab.emailCode && _codeSent),
              onChanged: (_) {
                if (_emailError != null || _bannerError != null) {
                  setState(() {
                    _emailError = null;
                    _bannerError = null;
                  });
                }
              },
              decoration: InputDecoration(
                labelText: 'University email',
                hintText: 'you@university.edu.pk',
                errorText: _emailError,
              ),
            ),
            const SizedBox(height: 14),
            if (_tab == _SignInTab.password) ...[
              PasswordInputField(
                key: const Key('signin-password-field'),
                controller: _passwordController,
                errorText: _passwordError,
                autofillHints: const [AutofillHints.password],
                onChanged: (_) {
                  if (_passwordError != null) {
                    setState(() => _passwordError = null);
                  }
                },
                onSubmitted: (_) {
                  if (!_submitting && _retryAfterSeconds == 0) {
                    _submitPasswordSignIn();
                  }
                },
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    final email = _emailController.text.trim();
                    final query = email.isNotEmpty
                        ? '?email=${Uri.encodeQueryComponent(email)}'
                        : '';
                    context.push('/forgot-password$query');
                  },
                  child: const Text('Forgot password?'),
                ),
              ),
              const SizedBox(height: 10),
              if (_passwordCaptchaRequired) ...[
                SkilientTurnstileWidget(
                  key: const Key('signin-password-turnstile'),
                  action: 'signin',
                  resetCounter: _passwordCaptchaReset,
                  onTokenChanged: (token) {
                    if (mounted) {
                      setState(() {
                        _passwordCaptchaToken = token;
                        if (token != null) _bannerError = null;
                      });
                    }
                  },
                ),
                const SizedBox(height: 12),
              ],
              SkilientButton(
                key: const Key('signin-password-submit'),
                label: _retryAfterSeconds > 0
                    ? 'Try again in ${_retryAfterSeconds}s'
                    : 'Sign in',
                expand: true,
                size: SkilientButtonSize.large,
                loading: _submitting,
                onPressed: (_retryAfterSeconds > 0 ||
                        (_passwordCaptchaRequired &&
                            (_passwordCaptchaToken == null ||
                                _passwordCaptchaToken!.isEmpty)))
                    ? null
                    : _submitPasswordSignIn,
              ),
              if (_retryAfterSeconds > 0) ...[
                const SizedBox(height: 10),
                SkilientButton(
                  label: 'Email me a sign-in code instead',
                  variant: SkilientButtonVariant.ghost,
                  expand: true,
                  onPressed: () => setState(() {
                    _tab = _SignInTab.emailCode;
                    _bannerError = null;
                  }),
                ),
              ],
            ] else ...[
              if (!_codeSent) ...[
                Text(
                  'We will email a 6-digit one-time code to your university inbox.',
                  style: context.sklText.bodySmall?.copyWith(color: c.muted),
                ),
                const SizedBox(height: 14),
                SkilientTurnstileWidget(
                  key: const Key('signin-otp-turnstile'),
                  action: 'email_code',
                  resetCounter: _otpCaptchaReset,
                  onTokenChanged: (token) {
                    if (mounted) {
                      setState(() {
                        _otpCaptchaToken = token;
                        if (token != null) _bannerError = null;
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),
                SkilientButton(
                  key: const Key('signin-request-code-btn'),
                  label: 'Email me a code',
                  expand: true,
                  size: SkilientButtonSize.large,
                  loading: _submitting,
                  onPressed: (_otpCaptchaToken == null ||
                          _otpCaptchaToken!.isEmpty)
                      ? null
                      : () => _requestEmailCode(),
                ),
              ] else ...[
                OtpCodeField(
                  key: const Key('signin-otp-field'),
                  controller: _codeController,
                  errorText: _codeError,
                  autofocus: true,
                  onChanged: (_) => setState(() => _codeError = null),
                  onSubmitted: (_) => _submitEmailCode(),
                ),
                const SizedBox(height: 16),
                SkilientButton(
                  key: const Key('signin-verify-code-btn'),
                  label: 'Sign in with code',
                  expand: true,
                  size: SkilientButtonSize.large,
                  loading: _submitting,
                  onPressed: _codeController.text.trim().length == 6
                      ? _submitEmailCode
                      : null,
                ),
                if (_showResendCaptcha) ...[
                  const SizedBox(height: 14),
                  SkilientTurnstileWidget(
                    key: const Key('signin-resend-turnstile'),
                    action: 'email_code',
                    resetCounter: _otpCaptchaReset,
                    onTokenChanged: (token) {
                      if (mounted) {
                        setState(() {
                          _otpCaptchaToken = token;
                          if (token != null) _bannerError = null;
                        });
                      }
                    },
                  ),
                ],
                const SizedBox(height: 10),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    TextButton(
                      onPressed: _submitting
                          ? null
                          : () => setState(() {
                                _codeSent = false;
                                _showResendCaptcha = false;
                                _codeController.clear();
                                _notice = null;
                                _bannerError = null;
                              }),
                      child: const Text('Use another email'),
                    ),
                    TextButton(
                      onPressed: (_resendCooldown > 0 || _submitting || _resending)
                          ? null
                          : () {
                              if (_otpCaptchaToken == null ||
                                  _otpCaptchaToken!.isEmpty) {
                                setState(() {
                                  _showResendCaptcha = true;
                                  _bannerError = null;
                                });
                              } else {
                                _requestEmailCode(isResend: true);
                              }
                            },
                      child: Text(
                        _resendCooldown > 0
                            ? 'Resend in ${_resendCooldown}s'
                            : (_showResendCaptcha &&
                                    (_otpCaptchaToken == null ||
                                        _otpCaptchaToken!.isEmpty)
                                ? 'Complete check to resend'
                                : 'Send a new code'),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildModeTabs(BuildContext context) {
    final c = context.skl;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.surfaceSunk,
        borderRadius: SkilientRadii.pillBorder,
        border: Border.all(color: c.glassBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegmentButton(
              key: const Key('signin-tab-password'),
              label: 'Password',
              selected: _tab == _SignInTab.password,
              onTap: () => setState(() {
                _tab = _SignInTab.password;
                _bannerError = null;
                _notice = null;
              }),
            ),
          ),
          Expanded(
            child: _SegmentButton(
              key: const Key('signin-tab-otp'),
              label: 'Email code',
              selected: _tab == _SignInTab.emailCode,
              onTap: () => setState(() {
                _tab = _SignInTab.emailCode;
                _bannerError = null;
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUnconfirmedVerifyView(
    BuildContext context,
    String? effectiveError,
  ) {
    return AuthScaffold(
      title: 'Confirm your email',
      subtitle:
          'Enter the 6-digit code sent to ${normalizeEmail(_emailController.text)}.',
      child: SkilientCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_notice != null) ...[
              AuthNoticeBanner(message: _notice!),
              const SizedBox(height: 14),
            ],
            if (effectiveError != null) ...[
              RefusalBanner(message: effectiveError),
              const SizedBox(height: 14),
            ],
            OtpCodeField(
              controller: _codeController,
              errorText: _codeError,
              autofocus: true,
              onChanged: (_) => setState(() => _codeError = null),
              onSubmitted: (_) => _submitEmailCode(),
            ),
            const SizedBox(height: 16),
            SkilientButton(
              label: 'Confirm email',
              expand: true,
              size: SkilientButtonSize.large,
              loading: _submitting,
              onPressed: _codeController.text.trim().length == 6
                  ? _submitEmailCode
                  : null,
            ),
            if (_showResendCaptcha) ...[
              const SizedBox(height: 14),
              SkilientTurnstileWidget(
                action: 'email_code',
                resetCounter: _otpCaptchaReset,
                onTokenChanged: (token) {
                  if (mounted) {
                    setState(() {
                      _otpCaptchaToken = token;
                      if (token != null) _bannerError = null;
                    });
                  }
                },
              ),
            ],
            const SizedBox(height: 10),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              runSpacing: 4,
              children: [
                TextButton(
                  onPressed: _submitting
                      ? null
                      : () => setState(() {
                            _verifyingUnconfirmedEmail = false;
                            _showResendCaptcha = false;
                            _notice = null;
                            _bannerError = null;
                          }),
                  child: const Text('Back to sign in'),
                ),
                TextButton(
                  onPressed: (_resendCooldown > 0 || _submitting || _resending)
                      ? null
                      : () {
                          if (_otpCaptchaToken == null ||
                              _otpCaptchaToken!.isEmpty) {
                            setState(() {
                              _showResendCaptcha = true;
                              _bannerError = null;
                            });
                          } else {
                            _requestEmailCode(isResend: true);
                          }
                        },
                  child: Text(
                    _resendCooldown > 0
                        ? 'Resend in ${_resendCooldown}s'
                        : 'Send a new code',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return Material(
      color: selected ? c.selectedSolid : Colors.transparent,
      shape: const StadiumBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: SkilientTypography.ui(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : c.muted,
            ),
          ),
        ),
      ),
    );
  }
}
