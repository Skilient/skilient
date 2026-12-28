import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/auth/widgets/auth_fields.dart';
import 'package:skilient/features/auth/widgets/auth_frame.dart';
import 'package:skilient/providers.dart';

/// /signin/mfa: the second step, with the authenticator app or a backup code (web's `MfaForm`).
class MfaScreen extends ConsumerStatefulWidget {
  const MfaScreen({super.key});

  @override
  ConsumerState<MfaScreen> createState() => _MfaScreenState();
}

class _MfaScreenState extends ConsumerState<MfaScreen> with Submits {
  final _code = TextEditingController();
  final _backup = TextEditingController();
  bool _useBackup = false;

  /// Shown under the field: the code itself was wrong.
  String? _wrong;

  @override
  void initState() {
    super.initState();
    _code.addListener(() => setState(() {}));
    _backup.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _code.dispose();
    _backup.dispose();
    super.dispose();
  }

  String get _backupCode => _backup.text.replaceAll(RegExp(r'[\s-]'), '').toLowerCase();
  bool get _complete => _useBackup ? RegExp(r'^[0-9a-z]{10}$').hasMatch(_backupCode) : _code.text.length == 6;

  Future<void> _continue() async {
    if (!_complete) return;
    setState(() => _wrong = null);
    final auth = ref.read(authRepositoryProvider);
    if (await submit(() => _useBackup ? auth.useBackupCode(_backupCode) : auth.verifyTwoFactor(_code.text)) || !mounted || problem == null) return;
    final failure = ApiFailure.from(problem!);
    if (failure.reason == 'invalid_code') {
      setState(() {
        problem = null;
        _wrong = _useBackup ? "That backup code isn't right, or it was already used." : "That code didn't work. Try the newest code in your app.";
      });
    }
    _code.clear();
  }

  void _switch() => setState(() {
    _useBackup = !_useBackup;
    _wrong = null;
    problem = null;
  });

  @override
  Widget build(BuildContext context) => AuthFrame(
    title: 'Enter your code',
    description: const Text('Open your authenticator app and enter the 6-digit code for Skilient, or use one of your backup codes.'),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (problem != null) ...[AuthAlert.failure(ApiFailure.from(problem!)), const SizedBox(height: 16)],
        if (_useBackup) ...[
          SkField(
            label: 'Backup code',
            controller: _backup,
            hint: 'xxxxx-xxxxx',
            error: _wrong,
            autofocus: true,
            keyboardType: TextInputType.visiblePassword,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _continue(),
          ),
          const SizedBox(height: 12),
          Text("Using a backup code turns two-factor off. We'll email you, and you can set it up again in Settings.", style: context.skText.bodySm),
        ] else
          CodeField(label: 'Authenticator code', controller: _code, error: _wrong, onComplete: _continue),
        const SizedBox(height: 20),
        SkButton(label: 'Continue', expand: true, loading: busy, onPressed: _complete || busy ? _continue : null),
        const SizedBox(height: 8),
        AuthLink(_useBackup ? 'Use my authenticator app' : 'Use a backup code instead', onPressed: busy ? null : _switch),
        SignOutLink(label: 'Use a different account', enabled: !busy),
      ],
    ),
  );
}

/// Ends the session on this phone; the router then goes back to the start.
class SignOutLink extends ConsumerStatefulWidget {
  const SignOutLink({super.key, this.label = 'Sign out', this.enabled = true});

  final String label;
  final bool enabled;

  @override
  ConsumerState<SignOutLink> createState() => _SignOutLinkState();
}

class _SignOutLinkState extends ConsumerState<SignOutLink> with Submits {
  @override
  Widget build(BuildContext context) => SkButton(
    label: widget.label,
    variant: SkButtonVariant.ghost,
    loading: busy,
    onPressed: widget.enabled ? () => submit(ref.read(authRepositoryProvider).signOut) : null,
  );
}
