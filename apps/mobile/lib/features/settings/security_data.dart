import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/session/session.dart' as phone;
import 'package:skilient/gen/skilient/identity/v1/identity.pb.dart';
import 'package:skilient/providers.dart';

typedef TwoFactor = ({List<ListAuthenticatorsResponse_Authenticator> apps, int codesLeft});

final twoFactorProvider = FutureProvider.autoDispose<TwoFactor>((ref) async {
  final identity = ref.watch(apiClientProvider).identity;
  final (apps, codes) = await (identity.listAuthenticators(ListAuthenticatorsRequest()), identity.backupCodesRemaining(BackupCodesRemainingRequest())).wait;
  return (apps: apps.authenticators, codesLeft: codes.remaining);
});

/// This device first.
final sessionsProvider = FutureProvider.autoDispose<List<ListSessionsResponse_ActiveSession>>((ref) async {
  final sessions = (await ref.watch(apiClientProvider).identity.listSessions(ListSessionsRequest())).sessions;
  return [...sessions.where((s) => s.current), ...sessions.where((s) => !s.current)];
});

final securityEventsProvider = FutureProvider.autoDispose<List<ListSecurityEventsResponse_Event>>(
  (ref) async => (await ref.watch(apiClientProvider).identity.listSecurityEvents(ListSecurityEventsRequest())).events.take(10).toList(),
);

/// Web's names for them (apps/web/app/(app)/settings/security/page.tsx).
const _events = {
  'signup': 'Account created',
  'sign_in': 'Signed in',
  'sign_in_failed': 'Failed sign-in attempt',
  'account_locked': 'Sign-in locked for 15 minutes',
  'sign_in_alert': 'Many wrong passwords: we emailed you',
  'mfa_backup_codes_created': 'New two-factor backup codes made',
  'mfa_backup_code_used': 'Signed in with a backup code (two-factor turned off)',
  'new_device': 'Signed in from a new device',
  'not_me': 'Signed out everywhere ("This wasn\'t me")',
  'password_changed': 'Password changed',
  'mfa_enrolled': 'Two-factor turned on',
  'mfa_unenrolled': 'Two-factor turned off',
  'signed_out_everywhere': 'Signed out of all devices',
  'github_connected': 'GitHub connected',
  'github_disconnected': 'GitHub disconnected',
};

String eventLabel(String kind) => _events[kind] ?? kind.replaceAll('_', ' ');

/// "Chrome on Windows", as web says it; this app names its phone ("Skilient on Samsung SM-A546E").
String deviceLabel(String userAgent) {
  if (RegExp(r'^Skilient Android \S+ \((.+)\)$').firstMatch(userAgent)?.group(1) case final model?) return 'Skilient on $model';
  String? first(Map<String, String> marks) => marks.entries.where((m) => RegExp(m.key).hasMatch(userAgent)).firstOrNull?.value;
  final browser =
      first(const {'Edg/': 'Edge', 'OPR/|Opera': 'Opera', 'SamsungBrowser': 'Samsung Internet', 'Firefox/': 'Firefox', 'Chrome/': 'Chrome', 'Safari/': 'Safari'}) ?? 'A browser';
  final system = first(const {'Android': 'Android', 'iPhone|iPad|iPod': 'iOS', 'Windows': 'Windows', 'Mac OS X|Macintosh': 'macOS', 'CrOS': 'ChromeOS', 'Linux': 'Linux'});
  return system == null ? browser : '$browser on $system';
}

/// Changing the password and passing two-factor both answer with a new session, which takes this phone's place. The
/// store is read before the call: the old session may be over, so this has to happen even if the page is gone by then.
Future<void> keepSession(phone.SessionStore store, Session session) => store.save(
  phone.Session(
    accessToken: session.accessToken,
    refreshToken: session.refreshToken,
    expiresAt: DateTime.now().add(Duration(seconds: session.expiresInSeconds)),
  ),
);

/// A refusal in web's words for that page; anything else as it is.
Never refuseAs(Object error, String Function(String reason) words) {
  final failure = ApiFailure.from(error);
  if (failure.kind != FailureKind.refused) throw failure;
  throw ApiFailure(kind: FailureKind.refused, service: failure.service, reason: failure.reason, message: words(failure.reason), requestId: failure.requestId);
}
