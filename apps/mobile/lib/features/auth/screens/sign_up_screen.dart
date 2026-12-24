import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/auth_models.dart';
import '../../../core/network/skilient_exception.dart';
import '../../../core/providers.dart';
import '../../../core/theme/skilient_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../data/auth_domain_helper.dart';
import '../data/auth_repository.dart';
import '../widgets/auth_scaffold.dart';

/// `/signup`: Student sign-up with live university email domain detection
/// (`people/DomainDirectory` + `identity/PersonalEmailDomains`), unlisted
/// university request sheet (`people/RequestUniversity`), `identity/SignUp`,
/// and inline 6-digit email verification (`identity/VerifyEmail`).
class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key, this.initialEmail = ''});

  final String initialEmail;

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final TextEditingController _fullNameController = TextEditingController();
  late final TextEditingController _emailController =
      TextEditingController(text: widget.initialEmail);
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _verifyCodeController = TextEditingController();

  DomainDirectoryData _directory = DomainDirectoryData.empty;
  AgreementVersion? _agreement;
  bool _loadingMeta = true;

  String? _selectedUniversityId;
  bool _agreedToTerms = false;
  bool _submitting = false;
  bool _googlePending = false;
  bool _awaitingVerification = false;
  bool _resending = false;
  bool _showResendCaptcha = false;
  String? _captchaToken;
  int _captchaReset = 0;
  String? _resendCaptchaToken;
  int _resendCaptchaReset = 0;
  int _wrongAttempts = 0;
  int _resendCooldown = 0;
  Timer? _cooldownTimer;

  String? _fullNameError;
  String? _emailError;
  String? _universityError;
  String? _passwordError;
  String? _agreementError;
  String? _codeError;
  String? _bannerError;
  String? _notice;

  @override
  void initState() {
    super.initState();
    unawaited(_loadMetadata());
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _verifyCodeController.dispose();
    super.dispose();
  }

  Future<void> _loadMetadata() async {
    final repo = ref.read(authRepositoryProvider);
    try {
      final results = await Future.wait([
        repo.loadDomainDirectory().catchError((_) => DomainDirectoryData.empty),
        repo
            .currentAgreementVersion(withText: true)
            .catchError((_) => const AgreementVersion(version: 1)),
      ]);
      if (!mounted) return;
      setState(() {
        _directory = results[0] as DomainDirectoryData;
        _agreement = results[1] as AgreementVersion;
        _loadingMeta = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingMeta = false);
    }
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

  void _applySuggestedDomain(String domain) {
    final raw = _emailController.text;
    final atIndex = raw.indexOf('@');
    if (atIndex <= 0) return;
    final local = raw.substring(0, atIndex).trim();
    if (local.isEmpty) return;
    setState(() {
      _emailController.text = '$local@$domain';
      _selectedUniversityId = null;
      _emailError = null;
      _bannerError = null;
    });
  }

  Future<void> _startGoogleSignUp() async {
    setState(() {
      _agreementError = null;
      _bannerError = null;
    });
    if (!_agreedToTerms) {
      setState(() {
        _agreementError =
            'Accept the Skilient User Agreement and Privacy Notice to continue.';
      });
      return;
    }
    setState(() => _googlePending = true);
    final repo = ref.read(authRepositoryProvider);
    try {
      var version = _agreement?.version ?? 0;
      if (version <= 0) {
        final fetched = await repo.currentAgreementVersion(withText: false);
        version = fetched.version;
      }
      await repo.startGoogleOAuth(
        launcher: ref.read(googleAuthLauncherProvider),
        emailHint: _emailController.text.trim(),
        agreementVersion: version,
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

  Future<void> _submitSignUp() async {
    final fullName = _fullNameController.text.trim();
    final email = normalizeEmail(_emailController.text);
    final password = _passwordController.text;

    setState(() {
      _fullNameError = null;
      _emailError = null;
      _universityError = null;
      _passwordError = null;
      _agreementError = null;
      _bannerError = null;
    });

    var hasError = false;
    if (fullName.length < 2 || fullName.length > 60) {
      _fullNameError = 'Enter your name (2 to 60 characters).';
      hasError = true;
    }

    if (extractEmailDomain(email) == null) {
      _emailError = 'Enter a valid email address.';
      hasError = true;
    }

    final detection = _directory.isEmpty
        ? null
        : detectUniversity(email, _directory, requireLive: true);
    if (detection != null &&
        detection.errorMessage != null &&
        detection.kind != UniversityDetectionKind.empty) {
      _emailError = detection.errorMessage;
      hasError = true;
    }

    final owners = detection?.kind == UniversityDetectionKind.match
        ? detection!.universities
        : const <DirectoryUniversity>[];
    String chosenUniversityId = '';
    if (owners.length == 1) {
      chosenUniversityId = owners.first.id;
    } else if (owners.length > 1) {
      if (_selectedUniversityId == null ||
          !owners.any((u) => u.id == _selectedUniversityId)) {
        _universityError = 'Choose your university.';
        hasError = true;
      } else {
        chosenUniversityId = _selectedUniversityId!;
      }
    }

    final pwErr = validateNewPassword(password);
    if (pwErr != null) {
      _passwordError = pwErr;
      hasError = true;
    }

    if (!_agreedToTerms) {
      _agreementError =
          'Accept the Skilient User Agreement and Privacy Notice to continue.';
      hasError = true;
    }

    if (_captchaToken == null || _captchaToken!.isEmpty) {
      _bannerError = 'Complete the human verification check to continue.';
      hasError = true;
    }

    if (hasError) {
      setState(() {});
      return;
    }

    setState(() => _submitting = true);
    final repo = ref.read(authRepositoryProvider);

    try {
      var version = _agreement?.version ?? 0;
      if (version <= 0) {
        final fetched = await repo.currentAgreementVersion(withText: false);
        version = fetched.version;
      }

      await repo.signUp(
        fullName: fullName,
        email: email,
        password: password,
        universityId: chosenUniversityId,
        agreementVersion: version,
        captchaToken: _captchaToken ?? '',
      );
      if (!mounted) return;
      _startResendCooldown(60);
      setState(() {
        _submitting = false;
        _awaitingVerification = true;
        _showResendCaptcha = false;
        _captchaToken = null;
        _captchaReset += 1;
        _wrongAttempts = 0;
        _verifyCodeController.clear();
        _notice = 'We sent a 6-digit verification code to $email.';
      });
    } on SkilientRefusalException catch (err) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _captchaToken = null;
        _captchaReset += 1;
        if (err.reason == 'breached_password') {
          _passwordError = err.message;
        } else if (err.reason == 'already_registered' ||
            err.reason == 'personal_email' ||
            err.reason == 'university_not_on_skilient' ||
            err.reason == 'invalid_email') {
          _emailError = err.message;
        } else {
          _bannerError = err.message;
        }
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _captchaToken = null;
        _captchaReset += 1;
        _bannerError = readableAuthError(err);
      });
    }
  }

  Future<void> _submitVerificationCode() async {
    final email = normalizeEmail(_emailController.text);
    final code = _verifyCodeController.text.trim();

    setState(() {
      _codeError = null;
      _bannerError = null;
      _notice = null;
    });

    if (!kSixDigitCodeRegExp.hasMatch(code)) {
      setState(() => _codeError = 'Enter the 6-digit code from the email.');
      return;
    }

    setState(() => _submitting = true);
    try {
      final tokens = await ref.read(authRepositoryProvider).verifyEmail(
            email: email,
            code: code,
          );
      if (!mounted) return;
      await ref.read(sessionProvider.notifier).applySession(tokens);
      if (mounted) setState(() => _submitting = false);
    } on SkilientRefusalException catch (err) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        if (err.reason == 'invalid_code') {
          _wrongAttempts += 1;
          final remaining = (5 - _wrongAttempts).clamp(0, 5);
          if (remaining > 1) {
            _bannerError =
                'That code is not right (attempt $_wrongAttempts of 5). $remaining attempts remaining.';
          } else if (remaining == 1) {
            _bannerError =
                'That code is not right (attempt $_wrongAttempts of 5). 1 attempt remaining before a 15-minute wait.';
          } else {
            _bannerError =
                'No attempts remaining. Send a new code or wait 15 minutes.';
          }
        } else {
          _bannerError = err.message;
        }
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _bannerError = readableAuthError(err);
      });
    }
  }

  Future<void> _resendCode() async {
    final email = normalizeEmail(_emailController.text);
    final token = _resendCaptchaToken;
    if (token == null || token.isEmpty) {
      setState(() {
        _showResendCaptcha = true;
        _bannerError = null;
      });
      return;
    }

    setState(() {
      _resending = true;
      _bannerError = null;
      _notice = null;
    });
    try {
      await ref.read(authRepositoryProvider).requestEmailCode(
            email: email,
            verify: true,
            captchaToken: token,
          );
      if (!mounted) return;
      _startResendCooldown(60);
      setState(() {
        _resending = false;
        _showResendCaptcha = false;
        _resendCaptchaToken = null;
        _resendCaptchaReset += 1;
        _wrongAttempts = 0;
        _verifyCodeController.clear();
        _notice = 'We sent a new code. Older codes stop working.';
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _resending = false;
        _resendCaptchaToken = null;
        _resendCaptchaReset += 1;
        _bannerError = readableAuthError(err);
      });
    }
  }

  Future<void> _showAgreementPreview() async {
    final agreement = _agreement;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) {
        final c = ctx.skl;
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.78,
          minChildSize: 0.45,
          maxChildSize: 0.92,
          builder: (_, scrollController) => Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: c.hairlineStrong,
                      borderRadius: SkilientRadii.pillBorder,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  agreement?.title.isNotEmpty == true
                      ? agreement!.title
                      : 'Skilient User Agreement',
                  style: ctx.sklText.headlineSmall,
                ),
                if (agreement != null && agreement.version > 0) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Version ${agreement.version}',
                    style: SkilientTypography.mono(
                      fontSize: 12,
                      color: c.muted,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 12),
                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollController,
                    child: Text(
                      agreement?.bodyMd.isNotEmpty == true
                          ? agreement!.bodyMd
                          : 'By creating an account on Skilient you agree to our User Agreement and Privacy Notice.',
                      style: ctx.sklText.bodyMedium?.copyWith(height: 1.55),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                SkilientButton(
                  label: 'Close',
                  expand: true,
                  variant: SkilientButtonVariant.secondary,
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_awaitingVerification) {
      return _buildVerifyStep(context);
    }

    final c = context.skl;
    final email = _emailController.text;
    final detection = _directory.isEmpty
        ? null
        : detectUniversity(email, _directory, requireLive: true);
    final owners = detection?.kind == UniversityDetectionKind.match
        ? detection!.universities
        : const <DirectoryUniversity>[];
    final shared = owners.length > 1;
    final matchedSingle = owners.length == 1 ? owners.first : null;

    final typedDomain = extractEmailDomain(email);
    final suggestedDomain = (!_directory.isEmpty &&
            typedDomain != null &&
            detection?.kind == UniversityDetectionKind.unknown)
        ? closestUniversityDomain(typedDomain, _directory, requireLive: true)
        : null;

    final showRequestUniversityLink =
        detection?.kind == UniversityDetectionKind.unknown ||
            detection?.kind == UniversityDetectionKind.notLive;

    return AuthScaffold(
      title: 'Create your account',
      subtitle: 'Use your university email address. We verify campus access automatically.',
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Already have an account?',
            style: context.sklText.bodyMedium?.copyWith(color: c.muted),
          ),
          TextButton(
            onPressed: () => context.go('/signin'),
            child: const Text('Sign in'),
          ),
        ],
      ),
      child: SkilientCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_bannerError != null) ...[
              RefusalBanner(
                message: _bannerError!,
                onDismiss: () => setState(() => _bannerError = null),
              ),
              const SizedBox(height: 14),
            ],
            TextField(
              key: const Key('signup-fullname-field'),
              controller: _fullNameController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              maxLength: 60,
              onChanged: (_) {
                if (_fullNameError != null) {
                  setState(() => _fullNameError = null);
                }
              },
              decoration: InputDecoration(
                labelText: 'Full name',
                hintText: 'Your real name as on campus records',
                counterText: '',
                errorText: _fullNameError,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              key: const Key('signup-email-field'),
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              onChanged: (_) {
                setState(() {
                  _emailError = null;
                  _universityError = null;
                  _selectedUniversityId = null;
                });
              },
              decoration: InputDecoration(
                labelText: 'University email',
                hintText: 'you@university.edu.pk',
                errorText: _emailError,
              ),
            ),
            const SizedBox(height: 8),
            _buildDomainFeedback(
              context,
              detection: detection,
              matchedSingle: matchedSingle,
              suggestedDomain: suggestedDomain,
              showRequestLink: showRequestUniversityLink,
            ),
            if (shared) ...[
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                key: const Key('signup-university-dropdown'),
                initialValue: _selectedUniversityId,
                decoration: InputDecoration(
                  labelText: 'Your university',
                  helperText: 'More than one university uses this email domain.',
                  errorText: _universityError,
                ),
                items: [
                  for (final uni in owners)
                    DropdownMenuItem(value: uni.id, child: Text(uni.name)),
                ],
                onChanged: (value) => setState(() {
                  _selectedUniversityId = value;
                  _universityError = null;
                }),
              ),
            ],
            const SizedBox(height: 14),
            PasswordInputField(
              key: const Key('signup-password-field'),
              controller: _passwordController,
              label: 'Password',
              hintText: 'At least 10 characters',
              showStrengthMeter: true,
              errorText: _passwordError,
              autofillHints: const [AutofillHints.newPassword],
              onChanged: (_) {
                if (_passwordError != null) {
                  setState(() => _passwordError = null);
                }
              },
            ),
            const SizedBox(height: 14),
            InkWell(
              borderRadius: SkilientRadii.wellBorder,
              onTap: () => setState(() {
                _agreedToTerms = !_agreedToTerms;
                _agreementError = null;
              }),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: Checkbox(
                        key: const Key('signup-agreement-checkbox'),
                        value: _agreedToTerms,
                        onChanged: (v) => setState(() {
                          _agreedToTerms = v ?? false;
                          _agreementError = null;
                        }),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'I agree to the ',
                            style: context.sklText.bodySmall
                                ?.copyWith(color: c.muted),
                          ),
                          GestureDetector(
                            onTap: _showAgreementPreview,
                            child: Text(
                              'Skilient User Agreement and Privacy Notice',
                              style: context.sklText.bodySmall?.copyWith(
                                color: c.accentFill,
                                fontWeight: FontWeight.w600,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                          Text(
                            '.',
                            style: context.sklText.bodySmall
                                ?.copyWith(color: c.muted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_agreementError != null) ...[
              const SizedBox(height: 4),
              Text(
                _agreementError!,
                style: context.sklText.bodySmall?.copyWith(color: c.errorInk),
              ),
            ],
            const SizedBox(height: 16),
            SkilientTurnstileWidget(
              key: const Key('signup-turnstile'),
              action: 'signup',
              resetCounter: _captchaReset,
              onTokenChanged: (token) {
                if (mounted) {
                  setState(() {
                    _captchaToken = token;
                    if (token != null) _bannerError = null;
                  });
                }
              },
            ),
            const SizedBox(height: 18),
            SkilientButton(
              key: const Key('signup-submit-btn'),
              label: 'Create account',
              expand: true,
              size: SkilientButtonSize.large,
              loading: _submitting,
              onPressed: (_googlePending ||
                      _captchaToken == null ||
                      _captchaToken!.isEmpty)
                  ? null
                  : _submitSignUp,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Expanded(child: Divider()),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    'or',
                    style: context.sklText.bodySmall?.copyWith(color: c.muted),
                  ),
                ),
                const Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: 16),
            SkilientButton(
              key: const Key('signup-google-btn'),
              label: 'Continue with Google',
              icon: SkilientIcons.globe,
              variant: SkilientButtonVariant.secondary,
              size: SkilientButtonSize.large,
              expand: true,
              loading: _googlePending,
              onPressed: _submitting ? null : _startGoogleSignUp,
            ),
            const SizedBox(height: 8),
            Text(
              'Only your university Google account works.',
              textAlign: TextAlign.center,
              style: context.sklText.bodySmall?.copyWith(color: c.muted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDomainFeedback(
    BuildContext context, {
    required UniversityDetectionResult? detection,
    required DirectoryUniversity? matchedSingle,
    required String? suggestedDomain,
    required bool showRequestLink,
  }) {
    final c = context.skl;
    if (_loadingMeta && _emailController.text.contains('@')) {
      return Row(
        children: [
          SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(strokeWidth: 1.8, color: c.muted),
          ),
          const SizedBox(width: 8),
          Text(
            'Checking university directory...',
            style: context.sklText.bodySmall?.copyWith(color: c.muted),
          ),
        ],
      );
    }

    if (matchedSingle != null) {
      return Container(
        key: const Key('signup-university-match'),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: c.verifiedInk.withValues(alpha: c.isDark ? 0.14 : 0.08),
          borderRadius: SkilientRadii.wellBorder,
          border: Border.all(color: c.verifiedInk.withValues(alpha: 0.35)),
        ),
        child: Row(
          children: [
            Icon(SkilientIcons.verified, size: 18, color: c.verifiedInk),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Signing up as a student of ${matchedSingle.name}.',
                style: context.sklText.bodySmall?.copyWith(
                  color: c.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (detection == null ||
        detection.kind == UniversityDetectionKind.empty ||
        detection.kind == UniversityDetectionKind.invalid) {
      return const SizedBox.shrink();
    }

    final liveError = detection.errorMessage;
    if (liveError == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          liveError,
          key: const Key('signup-domain-error'),
          style: context.sklText.bodySmall?.copyWith(
            color: c.errorInk,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (suggestedDomain != null) ...[
          const SizedBox(height: 8),
          SkilientPill(
            key: const Key('signup-typo-suggestion'),
            label: 'Did you mean @$suggestedDomain?',
            icon: SkilientIcons.check,
            onTap: () => _applySuggestedDomain(suggestedDomain),
          ),
        ],
        if (showRequestLink) ...[
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              key: const Key('signup-request-uni-btn'),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                minimumSize: const Size(0, 34),
              ),
              onPressed: () => showRequestUniversitySheet(
                context,
                initialEmail: _emailController.text.trim(),
              ),
              child: const Text('Request your university'),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildVerifyStep(BuildContext context) {
    final email = normalizeEmail(_emailController.text);
    return AuthScaffold(
      eyebrow: 'Verify email',
      title: 'Check your inbox',
      subtitle: 'Enter the 6-digit code sent to $email to activate your account.',
      child: SkilientCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_notice != null) ...[
              AuthNoticeBanner(message: _notice!),
              const SizedBox(height: 14),
            ],
            if (_bannerError != null) ...[
              RefusalBanner(message: _bannerError!),
              const SizedBox(height: 14),
            ],
            OtpCodeField(
              key: const Key('signup-verify-code-field'),
              controller: _verifyCodeController,
              errorText: _codeError,
              autofocus: true,
              onChanged: (_) => setState(() => _codeError = null),
              onSubmitted: (_) => _submitVerificationCode(),
            ),
            const SizedBox(height: 16),
            SkilientButton(
              key: const Key('signup-verify-submit-btn'),
              label: 'Confirm email',
              expand: true,
              size: SkilientButtonSize.large,
              loading: _submitting,
              onPressed: _verifyCodeController.text.trim().length == 6
                  ? _submitVerificationCode
                  : null,
            ),
            if (_showResendCaptcha) ...[
              const SizedBox(height: 14),
              SkilientTurnstileWidget(
                key: const Key('signup-resend-turnstile'),
                action: 'email_code',
                resetCounter: _resendCaptchaReset,
                onTokenChanged: (token) {
                  if (mounted) {
                    setState(() {
                      _resendCaptchaToken = token;
                      if (token != null) _bannerError = null;
                    });
                  }
                },
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              runSpacing: 4,
              children: [
                TextButton(
                  onPressed: _submitting
                      ? null
                      : () => setState(() {
                            _awaitingVerification = false;
                            _bannerError = null;
                            _notice = null;
                          }),
                  child: const Text('Edit email'),
                ),
                TextButton(
                  onPressed:
                      (_resendCooldown > 0 || _submitting || _resending)
                          ? null
                          : _resendCode,
                  child: Text(
                    _resendCooldown > 0
                        ? 'Send a new code in ${_resendCooldown}s'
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
