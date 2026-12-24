import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/skilient_exception.dart';
import '../../../core/theme/skilient_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../data/auth_domain_helper.dart';
import '../data/auth_repository.dart';

/// Shared Obsidian & Cool Alabaster Liquid Glass layout shell for Auth, Gate,
/// and Onboarding screens. Adapts cleanly to Light and Dark themes.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.eyebrow,
    this.leading,
    this.trailing,
    this.footer,
    this.maxWidth = 480,
    this.useBeliefTitle = false,
  });

  final String title;
  final String? subtitle;
  final String? eyebrow;
  final Widget? leading;
  final Widget? trailing;
  final Widget child;
  final Widget? footer;
  final double maxWidth;
  final bool useBeliefTitle;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return Scaffold(
      backgroundColor: c.surface,
      body: Stack(
        children: [
          // Subtle top ambient Liquid Glass glow (zero harsh gradients on buttons)
          Positioned(
            top: -120,
            left: -80,
            right: -80,
            height: 280,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -0.4),
                    radius: 0.9,
                    colors: [
                      c.accentFill.withValues(alpha: c.isDark ? 0.14 : 0.08),
                      c.signal.withValues(alpha: c.isDark ? 0.06 : 0.03),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          if (leading != null) ...[
                            leading!,
                            const SizedBox(width: 8),
                          ],
                          const SkilientLogo(height: 26),
                          const Spacer(),
                          ?trailing,
                        ],
                      ),
                      const SizedBox(height: 28),
                      if (eyebrow != null) ...[
                        Text(
                          eyebrow!.toUpperCase(),
                          style: SkilientTypography.mono(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.0,
                            color: c.muted,
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                      Text(
                        title,
                        style: useBeliefTitle
                            ? SkilientTypography.belief(
                                fontSize: 30,
                                fontWeight: FontWeight.w500,
                                color: c.ink,
                              )
                            : context.sklText.displayMedium,
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          subtitle!,
                          style: context.sklText.bodyMedium?.copyWith(
                            color: c.muted,
                          ),
                        ),
                      ],
                      const SizedBox(height: 22),
                      child,
                      if (footer != null) ...[
                        const SizedBox(height: 20),
                        footer!,
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Calm success or informational notice banner matching `RefusalBanner` geometry.
class AuthNoticeBanner extends StatelessWidget {
  const AuthNoticeBanner({
    super.key,
    required this.message,
    this.title,
    this.isPositive = true,
  });

  final String message;
  final String? title;
  final bool isPositive;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final tint = isPositive ? c.verifiedInk : c.infoInk;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tint.withValues(alpha: c.isDark ? 0.14 : 0.09),
        borderRadius: SkilientRadii.wellBorder,
        border: Border.all(color: tint.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isPositive ? SkilientIcons.check : SkilientIcons.shield,
            size: 18,
            color: tint,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null && title!.isNotEmpty) ...[
                  Text(
                    title!,
                    style: SkilientTypography.ui(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: tint,
                    ),
                  ),
                  const SizedBox(height: 2),
                ],
                Text(
                  message,
                  style: SkilientTypography.ui(
                    fontSize: 13,
                    color: c.ink,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Password text field with visibility toggle and optional live strength meter.
class PasswordInputField extends StatefulWidget {
  const PasswordInputField({
    super.key,
    required this.controller,
    this.label = 'Password',
    this.hintText,
    this.errorText,
    this.showStrengthMeter = false,
    this.textInputAction = TextInputAction.done,
    this.autofillHints,
    this.onSubmitted,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final String? hintText;
  final String? errorText;
  final bool showStrengthMeter;
  final TextInputAction textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;

  @override
  State<PasswordInputField> createState() => _PasswordInputFieldState();
}

class _PasswordInputFieldState extends State<PasswordInputField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final value = widget.controller.text;
    final score = evaluatePasswordStrength(value);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: widget.controller,
          obscureText: _obscure,
          autocorrect: false,
          enableSuggestions: false,
          textInputAction: widget.textInputAction,
          autofillHints: widget.autofillHints,
          onSubmitted: widget.onSubmitted,
          onChanged: (v) {
            if (widget.showStrengthMeter) setState(() {});
            widget.onChanged?.call(v);
          },
          decoration: InputDecoration(
            labelText: widget.label,
            hintText: widget.hintText,
            errorText: widget.errorText,
            suffixIcon: IconButton(
              onPressed: () => setState(() => _obscure = !_obscure),
              tooltip: _obscure ? 'Show password' : 'Hide password',
              icon: Icon(
                _obscure
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                size: 20,
                color: c.muted,
              ),
            ),
          ),
        ),
        if (widget.showStrengthMeter && value.isNotEmpty) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 0; i < 4; i++) ...[
                Expanded(
                  child: AnimatedContainer(
                    duration: SkilientMotion.base,
                    height: 4,
                    decoration: BoxDecoration(
                      borderRadius: SkilientRadii.pillBorder,
                      color: i < score
                          ? _strengthColor(c, score)
                          : c.hairline,
                    ),
                  ),
                ),
                if (i < 3) const SizedBox(width: 6),
              ],
            ],
          ),
          const SizedBox(height: 4),
          Text(
            _strengthLabel(score, value.length),
            style: context.sklText.bodySmall?.copyWith(color: c.muted),
          ),
        ],
      ],
    );
  }

  Color _strengthColor(SkilientColors c, int score) {
    if (score <= 1) return c.errorInk;
    if (score == 2) return c.warningInk;
    if (score == 3) return c.accentFill;
    return c.verifiedInk;
  }

  String _strengthLabel(int score, int length) {
    if (length < 10) return 'Use at least 10 characters.';
    if (score <= 2) return 'Fair password. Adding symbols or length helps.';
    if (score == 3) return 'Good password.';
    return 'Strong password.';
  }
}

/// 6-digit numeric OTP / TOTP input styled with JetBrains Mono tabular spacing.
class OtpCodeField extends StatelessWidget {
  const OtpCodeField({
    super.key,
    required this.controller,
    this.label = '6-digit code',
    this.errorText,
    this.autofocus = false,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final String? errorText;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      autofocus: autofocus,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.done,
      textAlign: TextAlign.center,
      maxLength: 6,
      autofillHints: const [AutofillHints.oneTimeCode],
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      style: SkilientTypography.mono(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        letterSpacing: 8,
        color: context.skl.ink,
      ),
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        labelText: label,
        hintText: '000000',
        counterText: '',
        errorText: errorText,
      ),
    );
  }
}

/// Formats an arbitrary error into a clean, user-safe message string.
String readableAuthError(Object error) {
  if (error is SkilientRefusalException) {
    return error.message;
  }
  if (error is SkilientNetworkException) {
    return error.message;
  }
  return 'Something went wrong on our side. Try again in a moment.';
}

/// Bottom sheet allowing students from unlisted universities to request launch
/// notification via `people/RequestUniversity`.
Future<void> showRequestUniversitySheet(
  BuildContext context, {
  String initialEmail = '',
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(ctx).bottom,
      ),
      child: _RequestUniversitySheetBody(initialEmail: initialEmail),
    ),
  );
}

class _RequestUniversitySheetBody extends ConsumerStatefulWidget {
  const _RequestUniversitySheetBody({required this.initialEmail});

  final String initialEmail;

  @override
  ConsumerState<_RequestUniversitySheetBody> createState() =>
      _RequestUniversitySheetBodyState();
}

class _RequestUniversitySheetBodyState
    extends ConsumerState<_RequestUniversitySheetBody> {
  late final TextEditingController _emailController =
      TextEditingController(text: widget.initialEmail);
  final TextEditingController _uniNameController = TextEditingController();
  bool _consent = true;
  bool _submitting = false;
  String? _captchaToken;
  int _captchaReset = 0;
  String? _error;
  RequestUniversityResult? _result;

  @override
  void dispose() {
    _emailController.dispose();
    _uniNameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    final uniName = _uniNameController.text.trim();
    if (extractEmailDomain(email) == null) {
      setState(() => _error = 'Enter a valid university email address.');
      return;
    }
    if (uniName.length < 2) {
      setState(() => _error = 'Enter your university name.');
      return;
    }
    if (!_consent) {
      setState(() => _error = 'Confirm that we may email you when it opens.');
      return;
    }
    if (_captchaToken == null || _captchaToken!.isEmpty) {
      setState(() => _error = 'Complete the human verification check first.');
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final res = await ref.read(authRepositoryProvider).requestUniversity(
            email: email,
            universityName: uniName,
            consent: _consent,
            captchaToken: _captchaToken ?? '',
          );
      if (!mounted) return;
      setState(() {
        _result = res;
        _captchaToken = null;
        _captchaReset += 1;
        _submitting = false;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _error = readableAuthError(err);
        _captchaToken = null;
        _captchaReset += 1;
        _submitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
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
          const SizedBox(height: 16),
          Text(
            'Request your university',
            style: context.sklText.headlineSmall,
          ),
          const SizedBox(height: 6),
          Text(
            'Leave your university email and name. We will notify you as soon as sign-ups open for your campus.',
            style: context.sklText.bodyMedium?.copyWith(color: c.muted),
          ),
          const SizedBox(height: 18),
          if (_result != null) ...[
            AuthNoticeBanner(
              title: _result!.status == 'exists'
                  ? 'Already on the list'
                  : 'Request recorded',
              message: _result!.university.isNotEmpty
                  ? 'We recorded your request for ${_result!.university}. Check your inbox to confirm.'
                  : 'We recorded your university request. Check your inbox to confirm.',
            ),
            const SizedBox(height: 16),
            SkilientButton(
              label: 'Done',
              expand: true,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ] else ...[
            if (_error != null) ...[
              RefusalBanner(message: _error!),
              const SizedBox(height: 14),
            ],
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              decoration: const InputDecoration(
                labelText: 'University email',
                hintText: 'you@university.edu.pk',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _uniNameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'University name',
                hintText: 'For example NUST or FAST-NUCES',
              ),
            ),
            const SizedBox(height: 12),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _consent,
              onChanged: (v) => setState(() => _consent = v ?? false),
              title: Text(
                'Email me once when my university opens on Skilient.',
                style: context.sklText.bodySmall?.copyWith(color: c.ink),
              ),
            ),
            const SizedBox(height: 12),
            SkilientTurnstileWidget(
              key: const Key('request-university-turnstile'),
              action: 'request_university',
              resetCounter: _captchaReset,
              onTokenChanged: (token) {
                if (mounted) {
                  setState(() {
                    _captchaToken = token;
                    if (token != null) _error = null;
                  });
                }
              },
            ),
            const SizedBox(height: 16),
            SkilientButton(
              key: const Key('request-university-submit-btn'),
              label: 'Submit request',
              expand: true,
              loading: _submitting,
              onPressed: (_captchaToken == null || _captchaToken!.isEmpty)
                  ? null
                  : _submit,
            ),
          ],
        ],
      ),
    );
  }
}
