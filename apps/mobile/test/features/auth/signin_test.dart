import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/core/fakes/fakes.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/auth/signin_code_screen.dart';
import 'package:skilient/features/auth/signin_screen.dart';
import 'package:skilient/features/auth/widgets/auth_fields.dart';

import 'support.dart';

const email = 'ayesha@nutech.edu.pk';

Finder get codeField => find.descendant(of: find.byType(CodeField), matching: find.byType(TextField));

void main() {
  Future<void> signIn(WidgetTester tester, {String password = 'correct horse battery'}) async {
    await tester.enterText(field('University email'), email);
    await tester.enterText(field('Password'), password);
    await press(tester, 'Sign in');
  }

  testWidgets('a password signs in and goes where the person was going', (tester) async {
    final app = TestApp();
    await app.start(tester, at: '/signin?next=%2Fchat%2F1');
    await signIn(tester);
    expect(app.auth.calls, ['signInWithPassword $email']);
    expect(app.location, '/chat/1');
  });

  testWidgets('keeps where the person was going when sign-in is opened from the welcome', (tester) async {
    final app = TestApp();
    await app.start(tester, at: '/chat/1');
    expect(app.location, '/welcome?next=%2Fchat%2F1');
    await press(tester, 'I have an account');
    await signIn(tester);
    expect(app.location, '/chat/1');
  });

  testWidgets('checks both fields before asking', (tester) async {
    final app = TestApp();
    await app.start(tester, at: '/signin');
    await tester.enterText(field('University email'), 'ayesha');
    await press(tester, 'Sign in');
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
    expect(app.auth.calls, isEmpty);
  });

  testWidgets('a wrong password says so and keeps the address', (tester) async {
    final app = TestApp();
    await app.start(tester, at: '/signin');
    await signIn(tester, password: 'wrong');
    expect(find.text("That email and password don't match."), findsOneWidget);
    expect(tester.widget<TextField>(field('University email')).controller!.text, email);
    expect(tester.widget<TextField>(field('Password')).controller!.text, isEmpty);
  });

  testWidgets('slow_down counts down, and a code still works', (tester) async {
    final app = TestApp();
    await app.start(tester, at: '/signin');
    app.auth.failures['signInWithPassword'] = refusal('slow_down', 'Too many wrong passwords. Wait 3 seconds and try again, or sign in with an emailed code.', retryAfter: const Duration(seconds: 3));
    await signIn(tester);
    expect(find.text('Try again in 3s'), findsOneWidget);
    expect(tester.widget<SkButton>(find.widgetWithText(SkButton, 'Try again in 3s')).onPressed, isNull);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Try again in 2s'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Sign in'), findsOneWidget);

    await press(tester, 'Email me a code');
    expect(app.location, '/signin/code');
    expect(tester.widget<TextField>(field('University email')).controller!.text, email, reason: 'the address comes along');
  });

  testWidgets('email_not_confirmed opens the code screen, with its reason', (tester) async {
    final app = TestApp();
    await app.start(tester, at: '/signin');
    app.auth.failures['signInWithPassword'] = refusal('email_not_confirmed', 'Confirm your email first.');
    await signIn(tester);
    expect(app.location, '/signup/verify');
    expect(find.text('Confirm your email first.'), findsOneWidget);
    expect(find.text('Send a new code in 60s'), findsOneWidget);
  });

  testWidgets('account_banned explains, captcha_required offers the website', (tester) async {
    final app = TestApp();
    await app.start(tester, at: '/signin');
    const banned = 'This account is suspended. Check your email for the reason and how to appeal.';
    app.auth.failures['signInWithPassword'] = refusal('account_banned', banned);
    await signIn(tester);
    expect(find.text(banned), findsOneWidget);

    app.auth.failures['signInWithPassword'] = refusal('captcha_required', "Complete the check that you're human, then sign in.");
    await signIn(tester);
    expect(find.text("Complete the check that you're human, then sign in."), findsOneWidget);
    await press(tester, 'Open skilient.com');
    expect(app.web.opened, ['/signin']);
  });

  testWidgets('an outage gives its reference', (tester) async {
    final app = TestApp();
    await app.start(tester, at: '/signin');
    app.auth.failures['signInWithPassword'] = outage;
    await signIn(tester);
    expect(find.text('Ref: 12345678'), findsOneWidget);
  });

  group('Google', () {
    testWidgets('signs in, without an agreement to accept here', (tester) async {
      final app = TestApp();
      await app.start(tester, at: '/signin');
      await press(tester, 'Continue with Google');
      expect(app.auth.calls, ['signInWithGoogle false']);
      expect(app.location, '/feed');
    });

    testWidgets('closing the picker changes nothing; a personal account and an outage say why', (tester) async {
      final app = TestApp();
      await app.start(tester, at: '/signin');
      app.auth.googlePicked = false;
      await press(tester, 'Continue with Google');
      expect(app.location, '/signin');
      expect(find.byIcon(Ph.warningCircle), findsNothing);

      app.auth.failures['signInWithGoogle'] = refusal('google_domain', 'Use your university Google account.');
      await press(tester, 'Continue with Google');
      expect(find.text('Use your university Google account.'), findsOneWidget);

      app.auth.failures['signInWithGoogle'] = refusal('google_unavailable', "Google sign-in isn't available right now. Use your email and password.");
      await press(tester, 'Continue with Google');
      expect(find.textContaining("isn't available right now"), findsOneWidget);
    });

    testWidgets('is not offered by a build without it', (tester) async {
      final app = TestApp(google: false);
      await app.start(tester, at: '/signin');
      expect(find.text('Continue with Google'), findsNothing);
      expect(find.text('Sign in'), findsOneWidget);
    });
  });

  testWidgets('a session whose email domain left the list ends, and says why', (tester) async {
    final app = TestApp(store: FakeSessionStore(fakeSession(gate: {...fakeGate(), 'email_allowed': false})));
    await app.start(tester);
    expect(app.location, startsWith('/welcome'));
    expect(app.auth.calls, ['signOut']);
    expect(find.textContaining("no longer on Skilient's university list"), findsOneWidget);
  });

  group('a code by email', () {
    Future<TestApp> sent(WidgetTester tester) async {
      final app = TestApp();
      await app.start(tester, at: '/signin/code');
      await tester.enterText(field('University email'), ' Ayesha@nutech.edu.pk ');
      await press(tester, 'Email me a code');
      return app;
    }

    testWidgets('is asked for, typed and signs in by itself at the sixth digit', (tester) async {
      final app = await sent(tester);
      expect(app.auth.calls, ['requestSignInCode $email']);
      expect(find.textContaining('a****a@nutech.edu.pk', findRichText: true), findsOneWidget);
      await tester.enterText(codeField, '12345');
      await tester.pumpAndSettle();
      expect(app.auth.calls, hasLength(1));
      await tester.enterText(codeField, '123456');
      await tester.pumpAndSettle();
      expect(app.auth.calls.last, 'signInWithCode $email');
      expect(app.location, '/feed');
    });

    testWidgets('can be pasted with whatever is around it', (tester) async {
      final app = await sent(tester);
      await tester.enterText(codeField, 'Your code is 123 456.');
      await tester.pumpAndSettle();
      expect(app.auth.calls.last, 'signInWithCode $email');
    });

    testWidgets('that is wrong can be changed; too many asks for a new one', (tester) async {
      final app = await sent(tester);
      await tester.enterText(codeField, '000000');
      await tester.pumpAndSettle();
      expect(find.byIcon(Ph.warningCircle), findsOneWidget);
      expect(tester.widget<TextField>(codeField).controller!.text, '000000');

      app.auth.failures['signInWithCode'] = refusal('too_many_attempts', 'Too many wrong codes. Ask for a new code.');
      await press(tester, 'Sign in');
      expect(find.text('Too many wrong codes. Ask for a new code.'), findsOneWidget);
      expect(tester.widget<TextField>(codeField).controller!.text, isEmpty);
    });

    testWidgets('can be sent again after 60 seconds, and leaving the screen does not restart the wait', (tester) async {
      final app = await sent(tester);
      expect(find.text('Send a new code in 60s'), findsOneWidget);
      await tester.pump(const Duration(seconds: 10));
      expect(find.text('Send a new code in 50s'), findsOneWidget);
      app.router.go('/signin');
      await tester.pumpAndSettle();
      app.router.go('/signin/code');
      await tester.pumpAndSettle();
      expect(find.text('Send a new code in 50s'), findsOneWidget);
      await tester.pump(const Duration(seconds: 50));
      await press(tester, 'Send a new code');
      expect(app.auth.calls, ['requestSignInCode $email', 'requestSignInCode $email']);
      expect(find.text('We sent a new code. Older codes stop working.'), findsOneWidget);
      expect(find.text('Send a new code in 60s'), findsOneWidget);
    });

    testWidgets('can go to another address', (tester) async {
      await sent(tester);
      await press(tester, 'Use a different email');
      expect(find.text('Sign in with a code'), findsOneWidget);
    });
  });

  screenTests('sign-in', 'signin', () => const SigninScreen(), overrides: signedOut);
  screenTests(
    'sign-in after a wrong password',
    'signin_wrong',
    () => const SigninScreen(),
    overrides: signedOut,
    settle: (tester) => signIn(tester, password: 'wrong'),
  );
  screenTests('asking for a code', 'signin_code_request', () => const SigninCodeScreen(), overrides: signedOut);
  screenTests(
    'typing a sign-in code',
    'signin_code',
    () => const SigninCodeScreen(),
    overrides: signedOut,
    settle: (tester) async {
      await tester.enterText(field('University email'), email);
      await press(tester, 'Email me a code');
      await tester.enterText(codeField, '123');
      await tester.pump();
    },
  );
}
