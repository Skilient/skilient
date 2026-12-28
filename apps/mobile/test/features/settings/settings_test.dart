import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/core/fakes/fakes.dart';
import 'package:skilient/core/push/push_client.dart';
import 'package:skilient/features/settings/about.dart';
import 'package:skilient/features/settings/account.dart';
import 'package:skilient/features/settings/appearance.dart';
import 'package:skilient/features/settings/chat_settings.dart';
import 'package:skilient/features/settings/notification_settings.dart';
import 'package:skilient/features/settings/privacy.dart';
import 'package:skilient/features/settings/security.dart';
import 'package:skilient/features/settings/security_data.dart';
import 'package:skilient/features/settings/settings_screen.dart';
import 'package:skilient/gen/skilient/identity/v1/identity.connect.spec.dart' show IdentityService;
import 'package:skilient/gen/skilient/identity/v1/identity.pb.dart';
import 'package:skilient/gen/skilient/notify/v1/notify.connect.spec.dart' show NotifyService;
import 'package:skilient/gen/skilient/notify/v1/notify.pb.dart';
import 'package:skilient/gen/skilient/people/v1/people.connect.spec.dart' show PeopleService;
import 'package:skilient/gen/skilient/people/v1/people.pb.dart';

import '../me/support.dart';

/// Identity, people and notify for the settings pages.
class FakeSettings {
  late final campus = FakeCampus(more: register);

  var profile = GetMyProfileResponse(username: 'ayeshakhan', visibility: 'university', dmPolicy: 'university', showActive: true, readReceipts: true);
  bool hasPassword = true;
  List<String> authenticators = [];
  int codesLeft = 0;
  bool otherDevice = true;
  var channel = EmailChannel.EMAIL_CHANNEL_DIGEST;
  bool pushed = true;

  static const right = '123456';
  static final codes = [for (var n = 1; n <= 10; n++) 'backup-code-$n'];

  Session get _next => Session(
    accessToken: fakeSession(aal: 'aal2').accessToken,
    refreshToken: 'next',
    expiresInSeconds: 600,
  );

  void register(Api b) => b
    ..unary(PeopleService.getMyProfile, (req, ctx) async => profile)
    ..unary(
      PeopleService.listBlocks,
      (req, ctx) async => ListBlocksResponse(
        blocked: [ListBlocksResponse_Blocked(fullName: 'Omar Farooq', username: 'omar')],
      ),
    )
    ..unary(PeopleService.listMutes, (req, ctx) async => ListMutesResponse())
    ..unary(PeopleService.updateProfile, (req, ctx) async {
      campus.write('updateProfile', req.toProto3Json().toString());
      profile = profile.deepCopy()..visibility = req.visibility;
      return UpdateProfileResponse();
    })
    ..unary(PeopleService.setLeaderboardOptOut, (req, ctx) async {
      campus.write('setLeaderboardOptOut', '${req.out}');
      profile = profile.deepCopy()..leaderboardOptOut = req.out;
      return SetLeaderboardOptOutResponse(out: req.out);
    })
    ..unary(PeopleService.setChatPrefs, (req, ctx) async {
      campus.write('setChatPrefs', '${req.dmPolicy} ${req.hasShowActive() ? req.showActive : ''}');
      profile = profile.deepCopy();
      if (req.dmPolicy.isNotEmpty) profile.dmPolicy = req.dmPolicy;
      if (req.hasShowActive()) profile.showActive = req.showActive;
      return SetChatPrefsResponse();
    })
    ..unary(PeopleService.setReadReceipts, (req, ctx) async {
      campus.write('setReadReceipts', '${req.on}');
      profile = profile.deepCopy()..readReceipts = req.on;
      return SetReadReceiptsResponse();
    })
    ..unary(
      NotifyService.mySettings,
      (req, ctx) async => MySettingsResponse(
        categories: [
          MySettingsResponse_Category(category: 'messages', label: 'Messages', description: 'New chat messages.', channel: channel, allowInstant: true),
          MySettingsResponse_Category(category: 'comments', label: 'Comments', description: 'Replies on your posts.', channel: EmailChannel.EMAIL_CHANNEL_OFF),
          MySettingsResponse_Category(category: 'recruiting', label: 'Recruiting', description: 'From recruiters.', channel: EmailChannel.EMAIL_CHANNEL_DIGEST),
          MySettingsResponse_Category(category: 'billing', label: 'Billing', description: 'Always emailed at once.', channel: EmailChannel.EMAIL_CHANNEL_INSTANT_EMAIL),
        ],
      ),
    )
    ..unary(NotifyService.setPref, (req, ctx) async {
      campus.write('setPref', '${req.category} ${req.channel.name}');
      channel = req.channel;
      return SetPrefResponse();
    })
    ..unary(
      NotifyService.myPushSettings,
      (req, ctx) async => MyPushSettingsResponse(
        devices: 1,
        categories: [MyPushSettingsResponse_Category(category: 'messages', label: 'Messages', push: pushed)],
      ),
    )
    ..unary(NotifyService.setPushPref, (req, ctx) async {
      campus.write('setPushPref', '${req.category} ${req.on}');
      pushed = req.on;
      return SetPushPrefResponse();
    })
    ..unary(IdentityService.myAccount, (req, ctx) async => MyAccountResponse(userId: fakeUserId, email: 'ayesha@nutech.edu.pk', hasPassword: hasPassword))
    ..unary(IdentityService.requestAccountDeletion, (req, ctx) async {
      campus.write('requestAccountDeletion');
      return RequestAccountDeletionResponse(deleteAfter: '2027-01-11T09:30:00Z');
    })
    ..unary(IdentityService.changePassword, (req, ctx) async {
      campus.write('changePassword');
      return ChangePasswordResponse(session: _next);
    })
    ..unary(
      IdentityService.listAuthenticators,
      (req, ctx) async => ListAuthenticatorsResponse(
        authenticators: [for (final a in authenticators) ListAuthenticatorsResponse_Authenticator(factorId: a, createdAt: '2026-12-01T00:00:00Z')],
      ),
    )
    ..unary(IdentityService.backupCodesRemaining, (req, ctx) async => BackupCodesRemainingResponse(remaining: codesLeft))
    ..unary(IdentityService.enrollTotp, (req, ctx) async {
      campus.write('enrollTotp');
      return EnrollTotpResponse(factorId: id(authenticators.length + 1), secret: 'KEY FOR THE APP', otpauthUri: 'otpauth://totp/Skilient:ayesha');
    })
    ..unary(IdentityService.verifyTotp, (req, ctx) async {
      campus.write('verifyTotp', req.factorId);
      if (req.code != right) throw fakeRefusal('identity', 'invalid_code');
      authenticators = [...authenticators, req.factorId];
      return VerifyTotpResponse(session: _next);
    })
    ..unary(IdentityService.logSecurityEvent, (req, ctx) async {
      campus.write('logSecurityEvent', req.kind);
      return LogSecurityEventResponse();
    })
    ..unary(IdentityService.createBackupCodes, (req, ctx) async {
      campus.write('createBackupCodes');
      codesLeft = 10;
      return CreateBackupCodesResponse(codes: codes);
    })
    ..unary(IdentityService.removeTotp, (req, ctx) async {
      campus.write('removeTotp', req.factorId);
      authenticators = [
        for (final a in authenticators)
          if (a != req.factorId) a,
      ];
      return RemoveTotpResponse();
    })
    ..unary(
      IdentityService.listSessions,
      (req, ctx) async => ListSessionsResponse(
        sessions: [
          if (otherDevice)
            ListSessionsResponse_ActiveSession(sessionId: id(2), userAgent: 'Mozilla/5.0 (Windows NT 10.0) Chrome/140.0 Safari/537', lastSeenAt: '2026-12-27T08:00:00Z'),
          ListSessionsResponse_ActiveSession(sessionId: id(1), userAgent: 'Skilient Android 0.1.0 (Samsung SM-A546E)', lastSeenAt: '2026-12-28T09:00:00Z', current: true),
        ],
      ),
    )
    ..unary(IdentityService.signOut, (req, ctx) async {
      campus.write('signOut', req.scope.name);
      otherDevice = false;
      return SignOutResponse();
    })
    ..unary(
      IdentityService.listSecurityEvents,
      (req, ctx) async => ListSecurityEventsResponse(
        events: [ListSecurityEventsResponse_Event(kind: 'new_device', at: '2026-12-28T09:00:00Z', userAgent: 'Skilient Android 0.1.0 (Samsung SM-A546E)')],
      ),
    );
}

void main() {
  Future<FakeSettings> open(WidgetTester tester, Widget screen, {FakeSettings? as}) async {
    final settings = as ?? FakeSettings();
    await pumpScreen(tester, screen, overrides: settings.campus.overrides, size: const Size(390, 3200));
    await tester.pumpAndSettle();
    return settings;
  }

  Finder row(String title) => find.widgetWithText(SwitchListTile, title);
  bool isOn(WidgetTester tester, String title) => tester.widget<SwitchListTile>(row(title)).value;

  test("names devices as web does, and this app's by its phone", () {
    expect(deviceLabel('Skilient Android 0.1.0 (Samsung SM-A546E)'), 'Skilient on Samsung SM-A546E');
    expect(deviceLabel('Mozilla/5.0 (Windows NT 10.0) Chrome/140.0 Safari/537 Edg/140.0'), 'Edge on Windows');
    expect(deviceLabel('Mozilla/5.0 (Linux; Android 15) Chrome/140.0 Mobile Safari/537'), 'Chrome on Android');
    expect(deviceLabel(''), 'A browser');
  });

  testWidgets('a section the app has no page for opens the website', (tester) async {
    final settings = FakeSettings();
    final app = settings.campus.app();
    await app.start(tester, at: '/settings');
    app.router.push('/settings/billing').ignore();
    await tester.pumpAndSettle();
    expect(settings.campus.web.opened, ['/settings/billing']);
    await press(tester, 'Security');
    expect(app.location, '/settings/security');
  });

  // Each switch: goes back when saving fails, then stays when it works.
  final switches = <(String page, Widget Function() screen, String title, String method, String saved)>[
    ('privacy', PrivacyScreen.new, 'Show me on leaderboards', 'setLeaderboardOptOut', 'setLeaderboardOptOut true'),
    ('chat', ChatSettingsScreen.new, "Show when I'm active", 'setChatPrefs', 'setChatPrefs  false'),
    ('chat', ChatSettingsScreen.new, 'Read receipts', 'setReadReceipts', 'setReadReceipts false'),
    ('notifications', NotificationSettingsScreen.new, 'Messages', 'setPushPref', 'setPushPref messages false'),
  ];
  for (final (page, screen, title, method, saved) in switches) {
    testWidgets('$page: "$title" goes back when saving fails', (tester) async {
      final settings = await open(tester, screen());
      settings.campus.failures[method] = noConnection;
      await tester.tap(row(title));
      await tester.pumpAndSettle();
      expect(isOn(tester, title), isTrue);
      expect(find.text("You're offline. Check your connection and try again."), findsOneWidget);

      settings.campus.failures.clear();
      await press(tester, 'Try again');
      expect(settings.campus.calls.last, saved);
      expect(isOn(tester, title), isFalse);
    });
  }

  // Each choice of several, the same way.
  final choices = <(String page, Widget Function() screen, String before, String pick, String method, String saved)>[
    ('privacy', PrivacyScreen.new, 'My university', 'Friends only', 'updateProfile', 'updateProfile {visibility: friends}'),
    ('chat', ChatSettingsScreen.new, 'My university', 'Everyone on Skilient', 'setChatPrefs', 'setChatPrefs everyone '),
  ];
  for (final (page, screen, before, pick, method, saved) in choices) {
    testWidgets('$page: "$pick" goes back when saving fails', (tester) async {
      final settings = await open(tester, screen());
      String? chosen() => tester.widget<RadioGroup<String>>(find.byType(RadioGroup<String>)).groupValue;
      final first = chosen();
      expect(find.text(before), findsOneWidget);
      settings.campus.failures[method] = noConnection;
      await press(tester, pick);
      expect(chosen(), first);
      settings.campus.failures.clear();
      await press(tester, pick);
      expect(chosen(), isNot(first));
      expect(settings.campus.calls.last, saved);
    });
  }

  testWidgets('hiding activity also tells the open connection', (tester) async {
    final settings = await open(tester, const ChatSettingsScreen());
    await tester.tap(row("Show when I'm active"));
    await tester.pumpAndSettle();
    expect(settings.campus.realtime.presenceHidden, isTrue);
  });

  testWidgets('an email choice goes back when saving fails', (tester) async {
    final settings = await open(tester, const NotificationSettingsScreen());
    bool chosen(String option) => tester.getSemantics(find.bySemanticsLabel('Messages: $option')).flagsCollection.isSelected.toBoolOrNull() ?? false;
    expect(find.text('Recruiting'), findsNothing, reason: 'its portal is closed');
    expect(find.bySemanticsLabel('Comments: Instant email'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('^Billing: ')), findsNothing);
    settings.campus.failures['setPref'] = noConnection;
    await tester.tap(find.bySemanticsLabel('Messages: Instant email'));
    await tester.pumpAndSettle();
    expect(chosen('Daily digest'), isTrue);
    settings.campus.failures.clear();
    await tester.tap(find.bySemanticsLabel('Messages: Instant email'));
    await tester.pumpAndSettle();
    expect(settings.campus.calls.last, 'setPref messages EMAIL_CHANNEL_INSTANT_EMAIL');
    expect(chosen('Instant email'), isTrue);
  });

  testWidgets("this phone's notifications turn on and off", (tester) async {
    final settings = await open(tester, const NotificationSettingsScreen());
    expect(isOn(tester, 'Notifications on this phone'), isFalse);
    await tester.tap(row('Notifications on this phone'));
    await tester.pumpAndSettle();
    expect(settings.campus.push.current, PushPermission.granted);
    expect(isOn(tester, 'Notifications on this phone'), isTrue);
    await tester.tap(row('Notifications on this phone'));
    await tester.pumpAndSettle();
    expect(settings.campus.push.current, PushPermission.notAsked);

    // Refused in Android's own dialog, then allowed in its settings while the app waits behind.
    settings.campus.push.current = PushPermission.denied;
    await tester.tap(row('Notifications on this phone'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Notifications are blocked for Skilient on this phone.'), findsOneWidget);
    settings.campus.push.current = PushPermission.granted;
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(isOn(tester, 'Notifications on this phone'), isTrue);
  });

  testWidgets('the theme is kept on the phone, and one that cannot be kept goes back', (tester) async {
    final settings = await open(tester, const AppearanceScreen());
    ThemeMode? chosen() => tester.widget<RadioGroup<ThemeMode>>(find.byType(RadioGroup<ThemeMode>)).groupValue;
    settings.campus.settings.broken = true;
    await press(tester, 'Dark');
    expect(chosen(), ThemeMode.system);
    settings.campus.settings.broken = false;
    await press(tester, 'Dark');
    expect(settings.campus.settings.values, {'theme_mode': 'dark'});

    await tester.pumpWidget(const SizedBox());
    await open(tester, const AppearanceScreen(), as: settings);
    expect(chosen(), ThemeMode.dark);
  });

  testWidgets('deleting the account needs its username, then moves the gate', (tester) async {
    final settings = await open(tester, const DeleteAccountScreen());
    await tester.enterText(field('Type your username, ayeshakhan, to confirm'), 'ayesha');
    await press(tester, 'Start the 14-day countdown');
    expect(settings.campus.calls, isEmpty);
    await tester.enterText(field('Type your username, ayeshakhan, to confirm'), ' AyeshaKhan ');
    await tester.pumpAndSettle();
    await press(tester, 'Start the 14-day countdown');
    expect(settings.campus.calls, ['requestAccountDeletion']);
    expect(settings.campus.auth.calls, ['refreshGate']);
  });

  group('security', () {
    testWidgets('changing the password keeps this phone signed in', (tester) async {
      final settings = await open(tester, const SecurityScreen());
      await press(tester, 'Change password');
      await tester.enterText(field('Current password'), 'the old password');
      await tester.enterText(field('New password'), 'short');
      await tester.enterText(field('Type it again'), 'other');
      await press(tester, 'Change password');
      expect(find.text('Use at least 10 characters.'), findsOneWidget);
      expect(find.text("The two passwords don't match."), findsOneWidget);
      expect(settings.campus.calls, isEmpty);

      await tester.enterText(field('New password'), 'a much better password');
      await tester.enterText(field('Type it again'), 'a much better password');
      settings.campus.failures['changePassword'] = fakeRefusal('identity', 'wrong_password');
      await press(tester, 'Change password');
      expect(find.text("That isn't your current password."), findsOneWidget);
      settings.campus.failures.clear();
      await press(tester, 'Change password');
      expect(find.text('Password changed. Every other device has been signed out.'), findsOneWidget);
      expect(settings.campus.session.current?.refreshToken, 'next');
    });

    testWidgets('an account made with Google sets one by email', (tester) async {
      final settings = await open(tester, const SecurityScreen(), as: FakeSettings()..hasPassword = false);
      await press(tester, 'Email me a link');
      expect(settings.campus.auth.calls, ['requestPasswordReset ayesha@nutech.edu.pk']);
    });

    testWidgets('turning two-factor on shows the backup codes once', (tester) async {
      final settings = await open(tester, const SecurityScreen());
      await press(tester, 'Set up two-factor');
      expect(find.text('KEY FOR THE APP'), findsOneWidget);
      await press(tester, 'Open my authenticator app');
      expect(find.textContaining('No authenticator app found on this phone.'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '654321');
      await tester.pumpAndSettle();
      expect(find.text("That code didn't work. Check your app's clock and try the newest code."), findsOneWidget);
      await tester.enterText(find.byType(TextField), FakeSettings.right);
      await tester.pumpAndSettle();
      expect(settings.campus.calls, ['enrollTotp', 'verifyTotp ${id(1)}', 'verifyTotp ${id(1)}', 'logSecurityEvent mfa_enrolled', 'createBackupCodes']);
      expect(settings.campus.session.current?.claims?.aal, 'aal2');
      expect(settings.campus.auth.calls, ['refreshGate']);
      expect(find.text(FakeSettings.codes.last), findsOneWidget);

      await press(tester, 'Done');
      expect(find.text(FakeSettings.codes.last), findsOneWidget, reason: 'not until they are saved');
      await press(tester, 'Share');
      expect(settings.campus.shared.single, contains(FakeSettings.codes.first));
      await press(tester, 'Done');
      expect(find.text(FakeSettings.codes.last), findsNothing);
      expect(find.text('Backup codes: 10 of 10 left'), findsOneWidget);
    });

    testWidgets('two-factor is on even when the codes could not be made', (tester) async {
      final settings = await open(tester, const SecurityScreen());
      settings.campus.failures
        ..['createBackupCodes'] = noConnection
        ..['logSecurityEvent'] = noConnection;
      await press(tester, 'Set up two-factor');
      await tester.enterText(find.byType(TextField), FakeSettings.right);
      await tester.pumpAndSettle();
      expect(find.text("Two-factor is on, but backup codes couldn't be made. Make them below."), findsOneWidget);
      expect(find.text('Backup codes: 0 of 10 left'), findsOneWidget);
    });

    testWidgets('a second authenticator makes no new codes', (tester) async {
      final settings = await open(tester, const SecurityScreen(), as: FakeSettings()..authenticators = [id(1)]);
      await press(tester, 'Add another authenticator');
      await tester.enterText(find.byType(TextField), FakeSettings.right);
      await tester.pumpAndSettle();
      expect(settings.campus.calls, isNot(contains('createBackupCodes')));
      expect(find.text('Authenticator app 2'), findsOneWidget);
    });

    testWidgets('turning it off asks first, and moves the gate', (tester) async {
      final settings = await open(tester, const SecurityScreen(), as: FakeSettings()..authenticators = [id(1)]);
      await press(tester, 'Turn off');
      expect(find.text('Turn off two-factor?'), findsOneWidget);
      await press(tester, 'Turn off');
      // Identity records this one itself, so web doesn't either.
      expect(settings.campus.calls, ['removeTotp ${id(1)}']);
      expect(settings.campus.auth.calls, ['refreshGate']);
      expect(find.text('Set up two-factor'), findsOneWidget);
    });

    testWidgets('other devices are signed out, or all of them', (tester) async {
      final settings = await open(tester, const SecurityScreen());
      expect(find.text('Chrome on Windows'), findsOneWidget);
      await press(tester, 'Sign out other devices');
      await press(tester, 'Sign out other devices');
      expect(settings.campus.calls, ['signOut SIGN_OUT_SCOPE_OTHERS']);
      expect(find.text('Chrome on Windows'), findsNothing);
      expect(find.text('Sign out other devices'), findsNothing);

      await press(tester, 'Sign out of all devices');
      await press(tester, 'Sign out everywhere');
      expect(settings.campus.calls.skip(1), ['logSecurityEvent signed_out_everywhere', 'signOut SIGN_OUT_SCOPE_GLOBAL']);
      expect(settings.campus.auth.calls, ['signOut']);
    });
  });

  pageTests('settings', 'settings', () => const SettingsScreen(), campus: () => FakeSettings().campus, height: 1100);
  pageTests('the account', 'account', () => const AccountScreen(), campus: () => FakeSettings().campus, height: 560);
  pageTests('deleting the account', 'delete_account', () => const DeleteAccountScreen(), campus: () => FakeSettings().campus);
  pageTests('security', 'security', () => const SecurityScreen(), campus: () => FakeSettings().campus, height: 1450);
  pageTests(
    'security with two-factor on',
    'security_on',
    () => const SecurityScreen(),
    campus: () =>
        (FakeSettings()
              ..authenticators = [id(1), id(2)]
              ..codesLeft = 8)
            .campus,
  );
  pageTests(
    'setting up two-factor',
    'two_factor',
    () => const SecurityScreen(),
    campus: () => FakeSettings().campus,
    height: 1000,
    then: (tester) => tester.tap(find.text('Set up two-factor')),
  );
  pageTests('privacy', 'privacy', () => const PrivacyScreen(), campus: () => FakeSettings().campus, height: 1100);
  pageTests('chat settings', 'chat', () => const ChatSettingsScreen(), campus: () => FakeSettings().campus, height: 900);
  pageTests('notification settings', 'notifications', () => const NotificationSettingsScreen(), campus: () => FakeSettings().campus, height: 1100);
  pageTests('appearance', 'appearance', () => const AppearanceScreen(), campus: () => FakeSettings().campus, height: 420);
  pageTests('about', 'about', () => const AboutScreen(), campus: () => FakeSettings().campus, height: 620);
}
