import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/core/fakes/fakes.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/auth/mfa_screen.dart';
import 'package:skilient/features/auth/password_reset_screens.dart';
import 'package:skilient/features/auth/widgets/auth_fields.dart';

import 'support.dart';

const token = 'abcdefghijklmnop0123';

Finder get codeField => find.descendant(of: find.byType(CodeField), matching: find.byType(TextField));

void main() {
  group('two-factor', () {
    final gate = {...fakeGate(), 'has_factor': true};
    TestApp app() => TestApp(store: FakeSessionStore(fakeSession(gate: gate)));

    testWidgets('holds the person until the code is right', (tester) async {
      final a = app();
      await a.start(tester);
      expect(a.location, '/signin/mfa');
      await tester.enterText(codeField, '000000');
      await tester.pumpAndSettle();
      expect(find.text("That code didn't work. Try the newest code in your app."), findsOneWidget);
      expect(tester.widget<TextField>(codeField).controller!.text, isEmpty);
      await tester.enterText(codeField, '123456');
      await tester.pumpAndSettle();
      expect(a.location, '/feed');
    });

    testWidgets('takes a backup code, however it is typed', (tester) async {
      final a = app();
      await a.start(tester);
      await press(tester, 'Use a backup code instead');
      expect(find.textContaining('turns two-factor off'), findsOneWidget);
      a.auth.failures['useBackupCode'] = refusal('invalid_code', 'No.');
      await tester.enterText(field('Backup code'), 'ABCDE 12345');
      await press(tester, 'Continue');
      expect(find.text("That backup code isn't right, or it was already used."), findsOneWidget);
      a.auth.failures.clear();
      await press(tester, 'Continue');
      expect(a.auth.calls.last, 'useBackupCode');
      expect(a.location, '/feed');
    });

    testWidgets('says when there were too many tries, and lets them use another account', (tester) async {
      final a = app();
      await a.start(tester);
      await press(tester, 'Use a backup code instead');
      a.auth.failures['useBackupCode'] = refusal('too_many_attempts', 'Too many attempts. Wait 15 minutes and try again.');
      await tester.enterText(field('Backup code'), 'abcde12345');
      await press(tester, 'Continue');
      expect(find.text('Too many attempts. Wait 15 minutes and try again.'), findsOneWidget);
      await press(tester, 'Use a different account');
      expect(a.location, startsWith('/welcome'));
    });

    screenTests('two-factor', 'mfa', () => const MfaScreen(), overrides: () => signedIn(gate));
    screenTests(
      'two-factor with a backup code',
      'mfa_backup',
      () => const MfaScreen(),
      overrides: () => signedIn(gate),
      settle: (tester) async {
        await tester.pumpAndSettle();
        await press(tester, 'Use a backup code instead');
      },
    );
  });

  group('a forgotten password', () {
    testWidgets('sends the link to the address typed at sign-in, and never says whether it has an account', (tester) async {
      final app = TestApp();
      await app.start(tester, at: '/signin');
      await tester.enterText(field('University email'), 'ayesha@nutech.edu.pk');
      await press(tester, 'Forgot password?');
      await press(tester, 'Send reset link');
      expect(app.auth.calls, ['requestPasswordReset ayesha@nutech.edu.pk']);
      expect(find.textContaining('If an account exists for ayesha@nutech.edu.pk'), findsOneWidget);
    });

    testWidgets('the link in the email chooses a new one and signs in', (tester) async {
      final app = TestApp();
      await app.start(tester, at: '/reset-password?token=$token');
      await tester.enterText(field('New password'), 'correct horse battery');
      await tester.enterText(field('Type it again'), 'correct horse');
      await press(tester, 'Save password');
      expect(find.text("The two passwords don't match."), findsOneWidget);
      expect(app.auth.calls, isEmpty);

      await tester.enterText(field('Type it again'), 'correct horse battery');
      app.auth.failures['resetPassword'] = refusal('same_password', "Choose a password you haven't used here before.");
      await press(tester, 'Save password');
      expect(find.text("Choose a password you haven't used here before."), findsOneWidget);

      app.auth.failures.clear();
      await press(tester, 'Save password');
      expect(app.auth.calls.last, 'resetPassword');
      expect(app.location, '/feed');
    });

    testWidgets('an old or broken link asks for a new one', (tester) async {
      final app = TestApp();
      await app.start(tester, at: '/reset-password?token=bad');
      expect(find.text('This link has expired'), findsOneWidget);

      app.router.go('/reset-password?token=$token');
      await tester.pumpAndSettle();
      app.auth.failures['resetPassword'] = refusal('reset_link_expired', 'This reset link has expired. Ask for a new one.');
      await tester.enterText(field('New password'), 'correct horse battery');
      await tester.enterText(field('Type it again'), 'correct horse battery');
      await press(tester, 'Save password');
      await press(tester, 'Send a new link');
      expect(app.location, '/forgot-password');
    });

    screenTests('asking for a reset link', 'forgot', () => const ForgotPasswordScreen(), overrides: signedOut);
    screenTests(
      'a reset link on its way',
      'forgot_sent',
      () => const ForgotPasswordScreen(),
      overrides: signedOut,
      settle: (tester) async {
        await tester.enterText(field('University email'), 'ayesha@nutech.edu.pk');
        await press(tester, 'Send reset link');
      },
    );
    screenTests('choosing a new password', 'reset', () => const ResetPasswordScreen(token: token), overrides: signedOut);
    screenTests('an expired reset link', 'reset_expired', () => const ResetPasswordScreen(token: null), overrides: signedOut);
  });
}
