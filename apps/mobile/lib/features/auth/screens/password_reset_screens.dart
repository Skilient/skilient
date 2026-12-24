import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers.dart';
import '../../../core/theme/skilient_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../data/auth_domain_helper.dart';
import '../data/auth_repository.dart';
import '../widgets/auth_scaffold.dart';

/// `/forgot-password`: Requests a password reset link via
/// `identity/RequestPasswordReset`.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({
    super.key,
    this.initialEmail = '',
    this.expired = false,
  });

  final String initialEmail;
  final bool expired;

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  late final TextEditingController _emailController =
      TextEditingController(text: widget.initialEmail);
  bool _submitting = false;
  String? _sentTo;
  String? _emailError;
  String? _bannerError;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = normalizeEmail(_emailController.text);
    setState(() {
      _emailError = null;
      _bannerError = null;
    });

    if (extractEmailDomain(email) == null) {
      setState(() => _emailError = 'Enter a valid email address.');
      return;
    }

    setState(() => _submitting = true);
    try {
      await ref
          .read(authRepositoryProvider)
          .requestPasswordReset(email: email);
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _sentTo = email;
      });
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
    return AuthScaffold(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_rounded),
        tooltip: 'Back',
        onPressed: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/signin');
          }
        },
      ),
      title: 'Reset your password',
      subtitle:
          'Enter your university email and we will send a password reset link.',
      footer: Center(
        child: TextButton(
          onPressed: () => context.go('/signin'),
          child: const Text('Back to sign in'),
        ),
      ),
      child: SkilientCard(
        padding: const EdgeInsets.all(20),
        child: _sentTo != null
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AuthNoticeBanner(
                    title: 'Check your inbox',
                    message:
                        'If an account exists for $_sentTo, we sent a reset link. It works for 15 minutes. Check spam if it does not arrive.',
                  ),
                  const SizedBox(height: 16),
                  SkilientButton(
                    label: 'Enter reset token',
                    expand: true,
                    onPressed: () => context.push('/reset-password'),
                  ),
                  const SizedBox(height: 8),
                  SkilientButton(
                    label: 'Back to sign in',
                    expand: true,
                    variant: SkilientButtonVariant.ghost,
                    onPressed: () => context.go('/signin'),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.expired && _bannerError == null) ...[
                    const RefusalBanner(
                      message:
                          'That reset link has expired or was already used. Ask for a new one.',
                    ),
                    const SizedBox(height: 14),
                  ],
                  if (_bannerError != null) ...[
                    RefusalBanner(message: _bannerError!),
                    const SizedBox(height: 14),
                  ],
                  TextField(
                    key: const Key('forgot-email-field'),
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    textInputAction: TextInputAction.done,
                    onChanged: (_) => setState(() => _emailError = null),
                    onSubmitted: (_) => _submit(),
                    decoration: InputDecoration(
                      labelText: 'University email',
                      hintText: 'you@university.edu.pk',
                      errorText: _emailError,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SkilientButton(
                    key: const Key('forgot-submit-btn'),
                    label: 'Send reset link',
                    expand: true,
                    size: SkilientButtonSize.large,
                    loading: _submitting,
                    onPressed: _submit,
                  ),
                ],
              ),
      ),
    );
  }
}

/// `/reset-password`: Sets a new password using a reset link token via
/// `identity/ResetPassword`.
class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key, this.initialToken = ''});

  final String initialToken;

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  late final TextEditingController _tokenController =
      TextEditingController(text: _extractResetToken(widget.initialToken));
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  bool _submitting = false;
  bool _linkExpired = false;
  String? _tokenError;
  String? _passwordError;
  String? _confirmError;
  String? _bannerError;

  static String _extractResetToken(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    final uri = Uri.tryParse(trimmed);
    if (uri != null &&
        uri.hasScheme &&
        uri.queryParameters['token'] != null &&
        uri.queryParameters['token']!.trim().isNotEmpty) {
      return uri.queryParameters['token']!.trim();
    }
    return trimmed;
  }

  @override
  void didUpdateWidget(covariant ResetPasswordScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialToken != widget.initialToken) {
      final nextToken = _extractResetToken(widget.initialToken);
      if (nextToken.isNotEmpty) {
        _tokenController.text = nextToken;
        setState(() {
          _tokenError = null;
          _linkExpired = false;
          _bannerError = null;
        });
      }
    }
  }

  @override
  void dispose() {
    _tokenController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final token = _extractResetToken(_tokenController.text);
    final password = _passwordController.text;
    final confirm = _confirmController.text;

    setState(() {
      _tokenError = null;
      _passwordError = null;
      _confirmError = null;
      _bannerError = null;
      _linkExpired = false;
    });

    var hasError = false;
    if (token.isEmpty) {
      _tokenError = 'Paste the reset link or token from your email.';
      hasError = true;
    }
    final pwErr = validateNewPassword(password);
    if (pwErr != null) {
      _passwordError = pwErr;
      hasError = true;
    }
    if (confirm != password) {
      _confirmError = 'Passwords do not match.';
      hasError = true;
    }
    if (hasError) {
      setState(() {});
      return;
    }

    setState(() => _submitting = true);
    try {
      final tokens = await ref.read(authRepositoryProvider).resetPassword(
            token: token,
            newPassword: password,
          );
      if (!mounted) return;
      if (tokens != null) {
        await ref.read(sessionProvider.notifier).applySession(tokens);
        if (mounted) setState(() => _submitting = false);
      } else {
        context.go('/signin');
      }
    } catch (err) {
      if (!mounted) return;
      final isExpired = err.toString().contains('reset_link_expired');
      setState(() {
        _submitting = false;
        _linkExpired = isExpired;
        _bannerError = readableAuthError(err);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final prefilledFromLink =
        _extractResetToken(widget.initialToken).isNotEmpty;

    return AuthScaffold(
      title: 'Set a new password',
      subtitle: prefilledFromLink
          ? 'Your reset link is ready. Choose a new password (at least 10 characters). Saving it signs you out on every other device.'
          : 'Choose a strong password you have not used elsewhere.',
      footer: Center(
        child: TextButton(
          onPressed: () => context.go('/signin'),
          child: const Text('Back to sign in'),
        ),
      ),
      child: SkilientCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_bannerError != null) ...[
              RefusalBanner(message: _bannerError!),
              if (_linkExpired) ...[
                const SizedBox(height: 10),
                SkilientButton(
                  label: 'Request a new reset link',
                  variant: SkilientButtonVariant.secondary,
                  expand: true,
                  onPressed: () => context.go('/forgot-password?expired=1'),
                ),
              ],
              const SizedBox(height: 14),
            ],
            if (!prefilledFromLink) ...[
              TextField(
                key: const Key('reset-token-field'),
                controller: _tokenController,
                autocorrect: false,
                textInputAction: TextInputAction.next,
                style: SkilientTypography.mono(
                  fontSize: 13.5,
                  color: context.skl.ink,
                ),
                onChanged: (_) => setState(() => _tokenError = null),
                decoration: InputDecoration(
                  labelText: 'Reset link or token',
                  hintText: 'Paste the link or token from your reset email',
                  errorText: _tokenError,
                ),
              ),
              const SizedBox(height: 14),
            ],
            PasswordInputField(
              key: const Key('reset-password-field'),
              controller: _passwordController,
              label: 'New password',
              hintText: 'At least 10 characters',
              showStrengthMeter: true,
              errorText: _passwordError,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newPassword],
              onChanged: (_) => setState(() => _passwordError = null),
            ),
            const SizedBox(height: 14),
            PasswordInputField(
              key: const Key('reset-confirm-field'),
              controller: _confirmController,
              label: 'Type it again',
              errorText: _confirmError,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.newPassword],
              onChanged: (_) => setState(() => _confirmError = null),
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 18),
            SkilientButton(
              key: const Key('reset-submit-btn'),
              label: 'Save password',
              expand: true,
              size: SkilientButtonSize.large,
              loading: _submitting,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
