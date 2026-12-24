import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/theme/skilient_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../data/auth_domain_helper.dart';
import '../data/auth_repository.dart';
import '../widgets/auth_scaffold.dart';

enum _MfaMode { totp, backup }

/// `/signin/mfa`: Two-factor challenge supporting 6-digit authenticator TOTP
/// (`identity/VerifyTotp`) and 10-character backup code fallback
/// (`identity/UseBackupCode`).
class MfaChallengeScreen extends ConsumerStatefulWidget {
  const MfaChallengeScreen({super.key});

  @override
  ConsumerState<MfaChallengeScreen> createState() => _MfaChallengeScreenState();
}

class _MfaChallengeScreenState extends ConsumerState<MfaChallengeScreen> {
  _MfaMode _mode = _MfaMode.totp;
  final TextEditingController _totpController = TextEditingController();
  final TextEditingController _backupController = TextEditingController();

  bool _submitting = false;
  String? _fieldError;
  String? _bannerError;

  @override
  void dispose() {
    _totpController.dispose();
    _backupController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _fieldError = null;
      _bannerError = null;
    });

    final repo = ref.read(authRepositoryProvider);

    if (_mode == _MfaMode.totp) {
      final code = _totpController.text.trim();
      if (!kSixDigitCodeRegExp.hasMatch(code)) {
        setState(
          () => _fieldError =
              'Enter the 6-digit code from your authenticator app.',
        );
        return;
      }

      setState(() => _submitting = true);
      try {
        final tokens = await repo.verifyTotp(code);
        if (!mounted) return;
        await ref.read(sessionProvider.notifier).applySession(tokens);
        if (mounted) setState(() => _submitting = false);
      } catch (err) {
        if (!mounted) return;
        _totpController.clear();
        setState(() {
          _submitting = false;
          _bannerError = readableAuthError(err);
        });
      }
      return;
    }

    final normalized = normalizeBackupCode(_backupController.text);
    if (!kBackupCodeRegExp.hasMatch(normalized)) {
      setState(
        () => _fieldError = 'Enter one of your 10-character backup codes.',
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final result = await repo.useBackupCode(normalized);
      if (!mounted) return;
      if (!result.ok || result.tokens == null) {
        setState(() {
          _submitting = false;
          _bannerError =
              'That backup code is not right, or it was already used.';
        });
        return;
      }
      await ref.read(sessionProvider.notifier).applySession(result.tokens!);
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
    final canSubmit = _mode == _MfaMode.totp
        ? _totpController.text.trim().length == 6
        : normalizeBackupCode(_backupController.text).length == 10;

    return AuthScaffold(
      eyebrow: 'Two-factor verification',
      title: _mode == _MfaMode.totp
          ? 'Enter your authenticator code'
          : 'Use a backup code',
      subtitle: _mode == _MfaMode.totp
          ? 'Open your authenticator app and enter the current 6-digit code.'
          : 'Enter one of the 10-character backup codes you saved when turning on two-factor.',
      child: SkilientCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_bannerError != null) ...[
              RefusalBanner(message: _bannerError!),
              const SizedBox(height: 14),
            ],
            if (_mode == _MfaMode.totp) ...[
              OtpCodeField(
                key: const Key('mfa-totp-field'),
                controller: _totpController,
                label: 'Authenticator code',
                errorText: _fieldError,
                autofocus: true,
                onChanged: (_) => setState(() => _fieldError = null),
                onSubmitted: (_) {
                  if (canSubmit && !_submitting) _submit();
                },
              ),
            ] else ...[
              TextField(
                key: const Key('mfa-backup-field'),
                controller: _backupController,
                autocorrect: false,
                autofocus: true,
                textInputAction: TextInputAction.done,
                style: SkilientTypography.mono(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.5,
                  color: c.ink,
                ),
                onChanged: (_) => setState(() => _fieldError = null),
                onSubmitted: (_) {
                  if (canSubmit && !_submitting) _submit();
                },
                decoration: InputDecoration(
                  labelText: 'Backup code',
                  hintText: 'xxxxx-xxxxx',
                  errorText: _fieldError,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Using a backup code turns two-factor off. We will email you, and you can set it up again in Settings.',
                style: context.sklText.bodySmall?.copyWith(color: c.muted),
              ),
            ],
            const SizedBox(height: 18),
            SkilientButton(
              key: const Key('mfa-submit-btn'),
              label: 'Continue',
              expand: true,
              size: SkilientButtonSize.large,
              loading: _submitting,
              onPressed: canSubmit ? _submit : null,
            ),
            const SizedBox(height: 10),
            SkilientButton(
              key: const Key('mfa-toggle-mode-btn'),
              label: _mode == _MfaMode.totp
                  ? 'Use a backup code instead'
                  : 'Use my authenticator app',
              variant: SkilientButtonVariant.ghost,
              expand: true,
              onPressed: _submitting
                  ? null
                  : () => setState(() {
                        _bannerError = null;
                        _fieldError = null;
                        _mode = _mode == _MfaMode.totp
                            ? _MfaMode.backup
                            : _MfaMode.totp;
                      }),
            ),
            SkilientButton(
              label: 'Use a different account',
              variant: SkilientButtonVariant.ghost,
              expand: true,
              onPressed: _submitting
                  ? null
                  : () => ref.read(sessionProvider.notifier).signOut(),
            ),
          ],
        ),
      ),
    );
  }
}
