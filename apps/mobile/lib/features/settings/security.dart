import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/auth/auth_rules.dart' show newPasswordError, passwordMin;
import 'package:skilient/features/auth/widgets/auth_fields.dart' show PasswordField, Submits;
import 'package:skilient/features/auth/widgets/auth_frame.dart' show AlertTone, AuthAlert;
import 'package:skilient/features/me/shared/parts.dart';
import 'package:skilient/features/me/shared/phone_data.dart';
import 'package:skilient/features/settings/account.dart' show accountProvider;
import 'package:skilient/features/settings/security_data.dart';
import 'package:skilient/features/settings/two_factor.dart';
import 'package:skilient/gen/skilient/identity/v1/identity.pb.dart' show ChangePasswordRequest, LogSecurityEventRequest, SignOutRequest, SignOutScope;
import 'package:skilient/providers.dart';
import 'package:skilient/shared/time.dart';

/// /settings/security: the password, two-factor, signed-in devices and recent activity.
class SecurityScreen extends ConsumerWidget {
  const SecurityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListPage(
    title: 'Security',
    onRefresh: () {
      ref
        ..invalidate(accountProvider)
        ..invalidate(twoFactorProvider)
        ..invalidate(sessionsProvider)
        ..invalidate(securityEventsProvider);
      return settled(ref.read(sessionsProvider.future));
    },
    children: const [
      Heading('Two-factor sign-in', top: 0),
      SkCard(child: TwoFactorSection()),
      Heading('Password'),
      SkCard(child: _Password()),
      Heading('Signed-in devices'),
      _Devices(),
      Heading('Recent activity'),
      _Activity(),
    ],
  );
}

class _Password extends ConsumerWidget {
  const _Password();

  @override
  Widget build(BuildContext context, WidgetRef ref) => SkAsync(
    value: ref.watch(accountProvider),
    onRetry: () => ref.invalidate(accountProvider),
    loading: (_) => const BlocksLoading([110]),
    builder: (context, account) => account.hasPassword
        ? const _ChangePassword()
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('You sign in with Google and have no password. To set one, use the link we email you.', style: context.skText.bodySm),
              const SizedBox(height: 12),
              ActButton(label: 'Email me a link', done: 'Link sent to ${account.email}.', run: (_) => ref.read(authRepositoryProvider).requestPasswordReset(account.email)),
            ],
          ),
  );
}

class _ChangePassword extends ConsumerStatefulWidget {
  const _ChangePassword();

  @override
  ConsumerState<_ChangePassword> createState() => _ChangePasswordState();
}

class _ChangePasswordState extends ConsumerState<_ChangePassword> with Submits {
  final _current = TextEditingController(), _next = TextEditingController(), _again = TextEditingController();
  String? _currentWrong, _nextWrong, _againWrong;
  bool _open = false, _done = false;

  @override
  void dispose() {
    for (final text in [_current, _next, _again]) {
      text.dispose();
    }
    super.dispose();
  }

  Future<void> _change() async {
    setState(() {
      _currentWrong = _current.text.isEmpty ? 'Enter your current password.' : null;
      _nextWrong = newPasswordError(_next.text) ?? (_next.text == _current.text ? "Choose a password you haven't used here before." : null);
      _againWrong = _again.text == _next.text ? null : "The two passwords don't match.";
    });
    if ((_currentWrong ?? _nextWrong ?? _againWrong) != null) return;
    final identity = ref.read(apiClientProvider).identity;
    final store = ref.read(sessionStoreProvider);
    final changed = await submit(() async {
      final reply = await identity.changePassword(
        ChangePasswordRequest(currentPassword: _current.text, newPassword: _next.text),
        headers: UserAction().headers,
      );
      await keepSession(store, reply.session);
    });
    if (!mounted) return;
    if (!changed) return setState(_place);
    for (final text in [_current, _next, _again]) {
      text.clear();
    }
    ref
      ..invalidate(sessionsProvider)
      ..invalidate(securityEventsProvider);
    setState(() {
      _open = false;
      _done = true;
    });
  }

  /// Puts a refusal beside the field it is about, in web's words.
  void _place() {
    switch (ApiFailure.from(problem!).reason) {
      case 'wrong_password' || 'invalid_credentials':
        _currentWrong = "That isn't your current password.";
      case 'breached_password':
        _nextWrong = 'This password has appeared in a data breach. Choose a different one.';
      case 'same_password':
        _nextWrong = "Choose a password you haven't used here before.";
      case 'rate_limited' || 'too_many_attempts':
        problem = const ApiFailure(kind: FailureKind.refused, reason: 'too_many_attempts', message: 'Too many tries. Wait 15 minutes and try again.');
        return;
      default:
        return;
    }
    problem = null;
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('At least $passwordMin characters, and not one that has appeared in a data breach. Changing it signs out every other device.', style: context.skText.bodySm),
      const SizedBox(height: 12),
      if (_done) ...[const AuthAlert('Password changed. Every other device has been signed out.', tone: AlertTone.success), const SizedBox(height: 12)],
      if (!_open)
        SkButton(
          label: 'Change password',
          variant: SkButtonVariant.secondary,
          onPressed: () => setState(() {
            _open = true;
            _done = false;
          }),
        )
      else ...[
        PasswordField(label: 'Current password', controller: _current, error: _currentWrong, textInputAction: TextInputAction.next),
        const SizedBox(height: 12),
        PasswordField(label: 'New password', controller: _next, isNew: true, meter: true, error: _nextWrong, textInputAction: TextInputAction.next),
        const SizedBox(height: 12),
        PasswordField(label: 'Type it again', controller: _again, isNew: true, error: _againWrong, textInputAction: TextInputAction.done, onSubmitted: _change),
        const SizedBox(height: 14),
        if (problem != null) ...[AuthAlert.failure(ApiFailure.from(problem!)), const SizedBox(height: 12)],
        SkButton(label: 'Change password', loading: busy, onPressed: _change),
      ],
    ],
  );
}

class _Devices extends ConsumerWidget {
  const _Devices();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final identity = ref.read(apiClientProvider).identity;
    final text = context.skText;
    return SkAsync(
      value: ref.watch(sessionsProvider),
      onRetry: () => ref.invalidate(sessionsProvider),
      loading: (_) => const BlocksLoading([120]),
      builder: (context, sessions) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text("We email you whenever a new device signs in. If you don't recognise one, sign out other devices and change your password.", style: text.bodySm),
          const SizedBox(height: 10),
          RowsCard(
            children: [
              for (final s in sessions)
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(deviceLabel(s.userAgent), style: text.body.copyWith(fontWeight: FontWeight.w600)),
                            if (parseTime(s.lastSeenAt) case final at?) Text('Last active ${dayAndTime(at)}', style: text.bodySm),
                          ],
                        ),
                      ),
                      if (s.current) const ToneTag('This device', tone: Tone.success),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (sessions.any((s) => !s.current)) ...[
            ActButton(
              label: 'Sign out other devices',
              expand: true,
              confirm: (
                title: 'Sign out other devices?',
                message: 'Every other signed-in browser or phone will be signed out. This device stays signed in.',
                confirmLabel: 'Sign out other devices',
                destructive: true,
              ),
              done: 'Signed out of all other devices.',
              run: (action) async {
                final auth = ref.read(authRepositoryProvider);
                await identity.signOut(SignOutRequest(scope: SignOutScope.SIGN_OUT_SCOPE_OTHERS), headers: action.headers);
                // That ends every access token, this phone's too: get its next one now.
                await settled(auth.accessToken(forceRefresh: true));
                ref.invalidate(sessionsProvider);
              },
            ),
            const SizedBox(height: 10),
          ],
          ActButton(
            label: 'Sign out of all devices',
            variant: SkButtonVariant.danger,
            expand: true,
            confirm: (
              title: 'Sign out everywhere?',
              message: 'Every device, including this one, will need to sign in again.',
              confirmLabel: 'Sign out everywhere',
              destructive: true,
            ),
            run: (action) async {
              final auth = ref.read(authRepositoryProvider);
              final kept = ref.read(personalDataProvider);
              await identity.logSecurityEvent(LogSecurityEventRequest(kind: 'signed_out_everywhere'), headers: UserAction().headers);
              await identity.signOut(SignOutRequest(scope: SignOutScope.SIGN_OUT_SCOPE_GLOBAL), headers: action.headers);
              await kept.forget();
              await auth.signOut();
            },
          ),
        ],
      ),
    );
  }
}

class _Activity extends ConsumerWidget {
  const _Activity();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.skText;
    return SkAsync(
      value: ref.watch(securityEventsProvider),
      onRetry: () => ref.invalidate(securityEventsProvider),
      loading: (_) => const BlocksLoading([160]),
      builder: (context, events) => events.isEmpty
          ? Text('No account activity yet.', style: text.bodySm)
          : RowsCard(
              children: [
                for (final e in events)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(eventLabel(e.kind), style: text.body),
                        Text([if (parseTime(e.at) case final at?) dayAndTime(at), if (e.userAgent.isNotEmpty) deviceLabel(e.userAgent)].join(' · '), style: text.bodySm),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}
