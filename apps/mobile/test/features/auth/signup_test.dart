import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/features/auth/auth_state.dart';
import 'package:skilient/features/auth/signup_screen.dart';
import 'package:skilient/features/auth/verify_email_screen.dart';
import 'package:skilient/features/auth/widgets/auth_fields.dart';
import 'package:skilient/gen/skilient/people/v1/people.connect.spec.dart' show PeopleService;

import 'support.dart';

const email = 'ayesha@nutech.edu.pk';

Finder get codeField => find.descendant(of: find.byType(CodeField), matching: find.byType(TextField));

void main() {
  Future<void> fill(WidgetTester tester, {String address = email, bool agree = true}) async {
    await tester.enterText(field('Full name'), 'Ayesha Khan');
    await tester.enterText(field('University email'), address);
    await tester.enterText(field('Password'), 'correct horse battery');
    await tester.pumpAndSettle();
    if (agree) await press(tester, 'I agree to the Skilient User Agreement and Privacy Notice.');
  }

  testWidgets('signs up, confirms the address and starts onboarding', (tester) async {
    final app = TestApp();
    await app.start(tester, at: '/signup');
    await fill(tester);
    expect(find.textContaining('Signing up as a student of National University of Technology', findRichText: true), findsOneWidget);
    await press(tester, 'Create account');
    expect(app.auth.calls, ['signUp $email', 'signUp university ']);
    expect(app.location, '/signup/verify');
    expect(find.textContaining(email, findRichText: true), findsOneWidget);
    expect(find.text('Send a new code in 60s'), findsOneWidget);
    await tester.enterText(codeField, '123456');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(app.auth.calls.last, 'verifyEmail $email');
    expect(app.location, '/onboarding/university');
    // The first step waits up to 4 seconds for people to have made the profile.
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('checks every field before asking', (tester) async {
    final app = TestApp();
    await app.start(tester, at: '/signup');
    await tester.enterText(field('Password'), 'short');
    await press(tester, 'Create account');
    for (final message in [
      'Enter your name (2 to 60 characters).',
      'Enter a valid email address.',
      'Use at least 10 characters.',
      'Accept the User Agreement and Privacy Notice to continue.',
    ]) {
      expect(find.text(message), findsOneWidget, reason: message);
    }
    expect(app.auth.calls, isEmpty);
  });

  testWidgets('says at once when an address can not be used, and what was probably meant', (tester) async {
    final app = TestApp();
    await app.start(tester, at: '/signup');
    await tester.enterText(field('University email'), 'ayesha@gmail.com');
    await tester.pumpAndSettle();
    expect(find.text('Use your university email.'), findsOneWidget);

    await tester.enterText(field('University email'), 'ayesha@lums.edu.pk');
    await tester.pumpAndSettle();
    expect(find.text("LUMS isn't on Skilient yet."), findsOneWidget);
    await press(tester, 'Request your university');
    expect(app.web.opened, ['/request-university?email=ayesha%40lums.edu.pk']);

    await tester.enterText(field('University email'), 'ayesha@nutceh.edu.pk');
    await tester.pumpAndSettle();
    await press(tester, 'Did you mean @nutech.edu.pk?');
    expect(tester.widget<TextField>(field('University email')).controller!.text, email);
    expect(find.text("Your university isn't on Skilient yet."), findsNothing);
  });

  group('a domain several universities share', () {
    testWidgets('asks which one, from the directory', (tester) async {
      final app = TestApp();
      await app.start(tester, at: '/signup');
      await fill(tester, address: 'ayesha@nu.edu.pk');
      expect(find.text('More than one university uses this email domain.'), findsOneWidget);
      await press(tester, 'Choose your university');
      await press(tester, 'FAST-NUCES Karachi');
      await press(tester, 'Create account');
      expect(app.auth.calls.last, 'signUp university u-fast-khi');
    });

    testWidgets('asks when the server does, without the directory', (tester) async {
      final app = TestApp(api: (b) => b.unary(PeopleService.domainDirectory, (req, ctx) async => throw connect.ConnectException(connect.Code.unavailable, 'down')));
      await app.start(tester, at: '/signup');
      app.auth.failures['signUp'] = refusal('choose_university', 'Choose your university.');
      await fill(tester, address: 'ayesha@nu.edu.pk');
      await press(tester, 'Create account');
      expect(find.text('More than one university uses this email domain.'), findsNothing, reason: 'the error takes its place');
      await press(tester, 'Choose your university');
      expect(find.text('LUMS'), findsNothing, reason: 'not live');
      await press(tester, 'FAST-NUCES');
      app.auth.failures.clear();
      await press(tester, 'Create account');
      expect(app.auth.calls.last, 'signUp university u-fast');
    });
  });

  testWidgets('each refusal lands where it can be put right', (tester) async {
    final app = TestApp();
    await app.start(tester, at: '/signup');
    await fill(tester);

    app.auth.failures['signUp'] = refusal('breached_password', 'This password has appeared in a data breach. Choose a different one.');
    await press(tester, 'Create account');
    expect(find.descendant(of: find.byType(PasswordField), matching: find.textContaining('data breach')), findsOneWidget);

    app.auth.failures['signUp'] = refusal('rate_limited', 'Too many attempts. Wait a few minutes and try again.');
    await press(tester, 'Create account');
    expect(find.text('Too many attempts. Wait a few minutes and try again.'), findsOneWidget);

    app.auth.failures['signUp'] = refusal('captcha_required', "Complete the check that you're human, then try again.");
    await press(tester, 'Create account');
    expect(find.text("Complete the check that you're human, then try again."), findsOneWidget);
    expect(find.text('Open skilient.com'), findsOneWidget);

    app.auth.failures['signUp'] = refusal('invalid_input', 'Check the highlighted fields.', values: ['full_name']);
    await press(tester, 'Create account');
    expect(find.text('Check this.'), findsOneWidget);
    expect(find.text('Check the highlighted fields.'), findsOneWidget);

    app.auth.failures['signUp'] = refusal('already_registered', 'This email already has an account.');
    await press(tester, 'Create account');
    expect(find.text('This email already has an account.'), findsOneWidget);
    await press(tester, 'Sign in with this email');
    expect(app.location, '/signin');
    expect(tester.widget<TextField>(field('University email')).controller!.text, email);
  });

  testWidgets('Google needs the agreement first', (tester) async {
    final app = TestApp();
    await app.start(tester, at: '/signup');
    await press(tester, 'Continue with Google');
    expect(find.text('Accept the User Agreement to continue.'), findsOneWidget);
    expect(app.auth.calls, isEmpty);
    await press(tester, 'I agree to the Skilient User Agreement and Privacy Notice.');
    await press(tester, 'Continue with Google');
    expect(app.auth.calls, ['signInWithGoogle true']);
  });

  testWidgets('the agreement can be read in the app', (tester) async {
    final app = TestApp();
    await app.start(tester, at: '/signup');
    await press(tester, 'Read the agreement');
    expect(find.text('Version 3'), findsOneWidget);
    expect(find.text('1. Who can join'), findsOneWidget);
    expect(find.textContaining('open to students only'), findsOneWidget);
  });

  testWidgets('a wrong confirmation code says so, and a new one can be sent', (tester) async {
    final app = TestApp();
    await app.start(tester, at: '/signup');
    await fill(tester);
    await press(tester, 'Create account');
    await tester.enterText(codeField, '000000');
    await tester.pumpAndSettle();
    expect(find.text("That code isn't right. Check the email and try again."), findsOneWidget);
    app.auth.failures['verifyEmail'] = refusal('too_many_attempts', 'Too many attempts. Send a new code or wait 15 minutes.');
    await press(tester, 'Confirm email');
    expect(find.text('Too many attempts. Send a new code or wait 15 minutes.'), findsOneWidget);
    expect(tester.widget<TextField>(codeField).controller!.text, isEmpty);
    await tester.pump(const Duration(seconds: 60));
    await press(tester, 'Send a new code');
    expect(app.auth.calls.last, 'resendVerification $email');
    expect(find.text('We sent a new code. Older codes stop working.'), findsOneWidget);
  });

  screenTests('sign-up', 'signup', () => const SignupScreen(), overrides: signedOut);
  screenTests(
    'sign-up with mistakes',
    'signup_errors',
    () => const SignupScreen(),
    overrides: signedOut,
    settle: (tester) async {
      await tester.enterText(field('University email'), 'ayesha@nutceh.edu.pk');
      await tester.enterText(field('Password'), 'short');
      await press(tester, 'Create account');
      await tester.drag(find.byType(SingleChildScrollView).first, const Offset(0, 1000));
    },
  );
  screenTests(
    'sign-up on a shared domain',
    'signup_shared',
    () => const SignupScreen(),
    overrides: signedOut,
    settle: (tester) async {
      await tester.enterText(field('Full name'), 'Ayesha Khan');
      await tester.enterText(field('University email'), 'ayesha@nu.edu.pk');
      await tester.enterText(field('Password'), 'Correct horse battery 1');
    },
  );
  screenTests('the agreement sheet', 'signup_agreement', () => const SignupScreen(), overrides: signedOut, settle: (tester) => press(tester, 'Read the agreement'));
  screenTests('nothing to confirm', 'verify_none', () => const VerifyEmailScreen(), overrides: signedOut);
  screenTests(
    'confirming an address after signing in',
    'verify',
    () => const VerifyEmailScreen(),
    overrides: () => [...signedOut(), pendingEmailProvider.overrideWithBuild((ref, notifier) => (email: email, notice: 'Confirm your email first.'))],
  );
  screenTests(
    'a wrong confirmation code',
    'verify_wrong',
    () => const VerifyEmailScreen(),
    overrides: () => [...signedOut(), pendingEmailProvider.overrideWithBuild((ref, notifier) => (email: email, notice: null))],
    settle: (tester) async {
      await tester.pumpAndSettle();
      await tester.enterText(codeField, '000000');
    },
  );
}
