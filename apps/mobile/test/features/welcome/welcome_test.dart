import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/welcome/welcome_screen.dart';

import '../auth/support.dart';

void main() {
  testWidgets('shows the pitch from the start on a first visit, and remembers that it did', (tester) async {
    final app = TestApp();
    await app.start(tester, seen: false);
    expect(app.location, '/welcome');
    for (final headline in ["Skills you've proven, not skills you've typed.", 'A CV anyone can check.', 'Your society work is signed too.', 'Your campus, in one place.']) {
      expect(find.text(headline), findsOneWidget);
      await press(tester, 'Next');
    }
    expect(find.text("Prove it.\nDon't claim it."), findsOneWidget);
    expect(find.text('Next'), findsNothing);
    expect((await SharedPreferences.getInstance()).getBool('welcome_seen'), isTrue);
  });

  testWidgets('Skip goes to the ways in', (tester) async {
    final app = TestApp();
    await app.start(tester, seen: false);
    await press(tester, 'Skip');
    expect(find.text('I have an account'), findsOneWidget);
    expect(find.text('Skip'), findsNothing);
  });

  testWidgets('starts at the ways in after that, and can be swiped back', (tester) async {
    final app = TestApp();
    await app.start(tester);
    expect(find.text('I have an account'), findsOneWidget);
    await tester.fling(find.text("Prove it.\nDon't claim it."), const Offset(300, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Your campus, in one place.'), findsOneWidget);
  });

  testWidgets('each way in opens, and Back returns', (tester) async {
    final app = TestApp();
    await app.start(tester);
    await press(tester, 'Sign up with your university email');
    expect(app.location, '/signup');
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await press(tester, 'I have an account');
    expect(app.location, '/signin');
  });

  testWidgets('Google passes the tick along, and works without it', (tester) async {
    final app = TestApp();
    await app.start(tester);
    app.auth.failures['signInWithGoogle'] = refusal('google_domain', 'Use your university Google account.');
    await press(tester, 'Continue with Google');
    expect(find.text('Use your university Google account.'), findsOneWidget);
    app.auth.failures.clear();
    await press(tester, 'New here? I agree to the Skilient User Agreement and Privacy Notice.');
    await press(tester, 'Continue with Google');
    expect(app.auth.calls, ['signInWithGoogle refused', 'signInWithGoogle true']);
    expect(app.location, '/feed');
  });

  for (final size in const [Size(320, 640), Size(360, 640), Size(360, 740)]) {
    testWidgets('every way in shows without scrolling at ${size.width.toInt()} by ${size.height.toInt()}', (tester) async {
      final app = TestApp();
      await app.start(tester);
      tester.view.physicalSize = size;
      await tester.pumpAndSettle();
      final dots = tester.getRect(find.bySemanticsLabel('Page 5 of 5'));
      for (final way in ['Continue with Google', 'Sign up with your university email', 'I have an account']) {
        expect(tester.getRect(find.text(way)).bottom, lessThan(dots.top), reason: way);
      }
    });
  }

  testWidgets('a build without Google has no tick either', (tester) async {
    final app = TestApp(google: false);
    await app.start(tester);
    expect(find.text('Continue with Google'), findsNothing);
    expect(find.text('Read the agreement'), findsNothing);
  });

  for (final (i, name) in const ['skills', 'cv', 'record', 'campus', 'start'].indexed) {
    screenTests(
      'the $name page',
      'welcome_${i + 1}_$name',
      () => const WelcomeScreen(),
      overrides: () {
        SharedPreferences.setMockInitialValues({'welcome_seen': false});
        return signedOut();
      },
      settle: (tester) async {
        await tester.pumpAndSettle();
        for (var page = 0; page < i; page++) {
          await tester.tap(find.widgetWithText(SkButton, 'Next'));
          await tester.pumpAndSettle();
        }
      },
    );
  }
}
