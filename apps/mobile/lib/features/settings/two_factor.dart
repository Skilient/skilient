import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/auth/widgets/auth_fields.dart' show CodeField, Submits, TickRow;
import 'package:skilient/features/auth/widgets/auth_frame.dart' show AlertTone, AuthAlert;
import 'package:skilient/features/me/shared/parts.dart';
import 'package:skilient/features/me/shared/share_links.dart' show CopyAndShare;
import 'package:skilient/features/settings/security_data.dart';
import 'package:skilient/gen/skilient/identity/v1/identity.connect.client.dart' show IdentityServiceClient;
import 'package:skilient/gen/skilient/identity/v1/identity.pb.dart';
import 'package:skilient/providers.dart';
import 'package:skilient/shared/time.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens the authenticator app on this phone with the new account filled in; false when there is none. A provider, so
/// a test can stand in for the phone.
final openAuthenticatorProvider = Provider<Future<bool> Function(Uri otpauth)>(
  (ref) => (otpauth) async {
    try {
      return await launchUrl(otpauth, mode: LaunchMode.externalApplication);
    } on PlatformException {
      return false;
    }
  },
);

/// Two-factor (web's `TwoFactorPanel`): authenticator apps, and backup codes shown once.
class TwoFactorSection extends ConsumerStatefulWidget {
  const TwoFactorSection({super.key});

  @override
  ConsumerState<TwoFactorSection> createState() => _TwoFactorSectionState();
}

class _TwoFactorSectionState extends ConsumerState<TwoFactorSection> with Submits {
  EnrollTotpResponse? _enrolling;
  List<String>? _codes;
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  IdentityServiceClient get _identity => ref.read(apiClientProvider).identity;

  Future<void> _start() async {
    EnrollTotpResponse? enrolling;
    final started = await submit(() async {
      try {
        enrolling = await _identity.enrollTotp(EnrollTotpRequest(), headers: UserAction().headers);
      } catch (error) {
        refuseAs(
          error,
          (reason) => switch (reason) {
            'too_many_factors' => 'You can add up to 5 authenticators. Remove one first.',
            // Adding another needs this session to have passed two-factor.
            _ => 'Sign out and back in with your authenticator code, then add another.',
          },
        );
      }
    });
    if (!started) return;
    _code.clear();
    setState(() => _enrolling = enrolling);
  }

  /// [first] is whether this turns two-factor on: only then are backup codes made.
  Future<void> _confirm({required bool first}) async {
    if (_code.text.length != 6) return;
    // All read now: what follows the code is done even if the person has left the page.
    final auth = ref.read(authRepositoryProvider);
    final store = ref.read(sessionStoreProvider);
    final identity = _identity;
    List<String>? codes;
    final confirmed = await submit(() async {
      try {
        final reply = await identity.verifyTotp(
          VerifyTotpRequest(factorId: _enrolling!.factorId, code: _code.text),
          headers: UserAction().headers,
        );
        await keepSession(store, reply.session);
      } catch (error) {
        refuseAs(
          error,
          (reason) => switch (reason) {
            'no_factor' || 'not_found' => 'This set-up has expired. Start again.',
            _ => "That code didn't work. Check your app's clock and try the newest code.",
          },
        );
      }
      // It is on from here: nothing below may say otherwise.
      await settled(identity.logSecurityEvent(LogSecurityEventRequest(kind: 'mfa_enrolled'), headers: UserAction().headers));
      if (first) codes = await _makeCodes(identity).then<List<String>?>((codes) => codes, onError: (Object _) => null);
      await settled(auth.refreshGate());
    });
    if (!confirmed || !mounted) return;
    ref
      ..invalidate(twoFactorProvider)
      ..invalidate(securityEventsProvider);
    setState(() {
      _enrolling = null;
      _codes = codes;
    });
    if (first && codes == null) showSkToast(context, "Two-factor is on, but backup codes couldn't be made. Make them below.");
  }

  static Future<List<String>> _makeCodes(IdentityServiceClient identity) async =>
      (await identity.createBackupCodes(CreateBackupCodesRequest(), headers: UserAction().headers)).codes;

  Future<void> _newCodes(UserAction _) async {
    try {
      final codes = await _makeCodes(_identity);
      if (!mounted) return;
      setState(() => _codes = codes);
      ref.invalidate(twoFactorProvider);
    } catch (error) {
      refuseAs(
        error,
        (reason) => reason == 'rate_limited' ? "You've made new codes too often. Try again in an hour." : 'Sign out and back in with your authenticator code, then try again.',
      );
    }
  }

  Future<void> _remove(String factorId, UserAction action) async {
    final auth = ref.read(authRepositoryProvider);
    try {
      // Identity records this one in the account's activity itself.
      await _identity.removeTotp(RemoveTotpRequest(factorId: factorId), headers: action.headers);
    } catch (error) {
      refuseAs(
        error,
        (reason) => const {'not_found', 'no_factor'}.contains(reason)
            ? "That authenticator isn't on your account."
            : "Couldn't turn two-factor off. Sign in again with your code, then retry.",
      );
    }
    await settled(auth.refreshGate());
    if (!mounted) return;
    ref
      ..invalidate(twoFactorProvider)
      ..invalidate(securityEventsProvider);
  }

  @override
  Widget build(BuildContext context) {
    if (_codes case final codes?) return _BackupCodes(codes, onDone: () => setState(() => _codes = null));
    return SkAsync(
      value: ref.watch(twoFactorProvider),
      onRetry: () => ref.invalidate(twoFactorProvider),
      loading: (_) => const BlocksLoading([110]),
      builder: (context, state) => _enrolling == null ? _state(context, state) : _enroll(context, _enrolling!, first: state.apps.isEmpty),
    );
  }

  Widget _state(BuildContext context, TwoFactor state) {
    final text = context.skText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('After your password, Skilient asks for a code from an authenticator app. Optional for students.', style: text.bodySm),
        const SizedBox(height: 12),
        if (problem != null) ...[AuthAlert.failure(ApiFailure.from(problem!)), const SizedBox(height: 12)],
        if (state.apps.isEmpty)
          SkButton(label: 'Set up two-factor', loading: busy, onPressed: _start)
        else ...[
          const Align(
            alignment: Alignment.centerLeft,
            child: ToneTag('On', tone: Tone.success, icon: Ph.checkCircle),
          ),
          for (final (i, app) in state.apps.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_appName(i), style: text.body),
                        if (parseTime(app.createdAt) case final at?) Text('Added ${dayLabel(at)}', style: text.bodySm),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ActButton(
                    key: ValueKey(app.factorId),
                    label: state.apps.length == 1 ? 'Turn off' : 'Remove',
                    name: state.apps.length == 1 ? 'Turn off two-factor' : 'Remove ${_appName(i)}',
                    variant: state.apps.length == 1 ? SkButtonVariant.danger : SkButtonVariant.secondary,
                    confirm: state.apps.length == 1
                        ? (
                            title: 'Turn off two-factor?',
                            message: 'Signing in will need only your password again, and your backup codes will stop working.',
                            confirmLabel: 'Turn off',
                            destructive: true,
                          )
                        : (
                            title: 'Remove ${_appName(i)}?',
                            message: 'Codes from this app will stop working. Your other authenticators and backup codes keep working.',
                            confirmLabel: 'Remove',
                            destructive: true,
                          ),
                    done: state.apps.length == 1 ? 'Two-factor is off.' : 'Authenticator removed.',
                    run: (action) => _remove(app.factorId, action),
                  ),
                ],
              ),
            ),
          SkButton(label: 'Add another authenticator', variant: SkButtonVariant.secondary, loading: busy, onPressed: _start),
          const SizedBox(height: 16),
          Text('Backup codes: ${state.codesLeft} of 10 left', style: text.label),
          Text('If you lose your phone, sign in with one of these instead of an app code. Each works once.', style: text.bodySm),
          const SizedBox(height: 10),
          ActButton(
            label: 'Make new backup codes',
            confirm: (title: 'Make new backup codes?', message: 'Your current backup codes will stop working straight away.', confirmLabel: 'Make new codes', destructive: false),
            run: _newCodes,
          ),
        ],
      ],
    );
  }

  static String _appName(int i) => i == 0 ? 'Authenticator app' : 'Authenticator app ${i + 1}';

  Widget _enroll(BuildContext context, EnrollTotpResponse enrolling, {required bool first}) {
    final text = context.skText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('1. Add Skilient to your authenticator app', style: text.label.copyWith(fontSize: 15)),
        const SizedBox(height: 10),
        SkButton(
          label: 'Open my authenticator app',
          icon: Ph.arrowSquareOut,
          variant: SkButtonVariant.secondary,
          onPressed: () async {
            final opened = await ref.read(openAuthenticatorProvider)(Uri.parse(enrolling.otpauthUri));
            if (!opened && context.mounted) showSkToast(context, 'No authenticator app found on this phone. Install one, or copy the key.');
          },
        ),
        const SizedBox(height: 12),
        Text('Or enter this key in the app:', style: text.bodySm),
        Row(
          children: [
            Expanded(
              child: Text(enrolling.secret, style: text.mono.copyWith(fontSize: 15, color: context.sk.textPrimary)),
            ),
            SkIconButton(
              icon: Ph.copy,
              label: 'Copy the key',
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: enrolling.secret));
                if (context.mounted) showSkToast(context, 'Key copied.');
              },
            ),
          ],
        ),
        Text('Or, if the app is on another device, scan this:', style: text.bodySm),
        const SizedBox(height: 10),
        Center(
          child: Semantics(
            container: true,
            label: 'QR code for your authenticator app',
            excludeSemantics: true,
            image: true,
            child: Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(SkRadii.md)),
              child: QrImageView(data: enrolling.otpauthUri, size: 192, padding: const EdgeInsets.all(14)),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text('2. Enter the 6-digit code the app shows', style: text.label.copyWith(fontSize: 15)),
        const SizedBox(height: 10),
        CodeField(
          label: 'Code from the app',
          controller: _code,
          onComplete: () => _confirm(first: first),
          error: problem == null ? null : ApiFailure.from(problem!).message,
        ),
        const SizedBox(height: 14),
        ListenableBuilder(
          listenable: _code,
          builder: (context, _) => SkButton(
            label: 'Confirm',
            loading: busy,
            onPressed: _code.text.length == 6 ? () => _confirm(first: first) : null,
          ),
        ),
        const SizedBox(height: 4),
        SkButton(
          label: 'Cancel',
          variant: SkButtonVariant.ghost,
          onPressed: busy
              ? null
              : () => setState(() {
                  _enrolling = null;
                  problem = null;
                }),
        ),
      ],
    );
  }
}

/// Shown once, right after they are made.
class _BackupCodes extends StatefulWidget {
  const _BackupCodes(this.codes, {required this.onDone});

  final List<String> codes;
  final VoidCallback onDone;

  @override
  State<_BackupCodes> createState() => _BackupCodesState();
}

class _BackupCodesState extends State<_BackupCodes> {
  bool _saved = false;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const AuthAlert("Two-factor backup codes are ready. Save them somewhere safe now: we won't show them again.", tone: AlertTone.success),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: context.sk.bgSubtle, borderRadius: BorderRadius.circular(SkRadii.well)),
        child: Wrap(
          spacing: 24,
          runSpacing: 8,
          children: [for (final code in widget.codes) Text(code, style: context.skText.mono.copyWith(fontSize: 16, color: context.sk.textPrimary))],
        ),
      ),
      const SizedBox(height: 12),
      CopyAndShare(
        'Skilient two-factor backup codes\nEach code works once.\n\n${widget.codes.join('\n')}\n',
        copied: 'Codes copied.',
        onTaken: () => setState(() => _saved = true),
      ),
      TickRow(label: "I've saved these codes", value: _saved, onChanged: (on) => setState(() => _saved = on)),
      const SizedBox(height: 8),
      SkButton(label: 'Done', onPressed: _saved ? widget.onDone : null),
    ],
  );
}
