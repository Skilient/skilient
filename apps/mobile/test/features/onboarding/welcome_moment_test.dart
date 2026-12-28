import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/fakes/fakes.dart';
import 'package:skilient/core/theme/theme.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/onboarding/welcome_moment.dart';

import '../../support/pump.dart';
import '../auth/support.dart';
import 'support.dart';

FakeOnboarding finished({int waiting = 0}) => FakeOnboarding(step: 6, filled: true)
  ..account.gate['onboarding_complete'] = true
  ..waiting = waiting;

void main() {
  /// The welcome with its film running.
  Future<void> play(WidgetTester tester, FakeOnboarding o) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = phone;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: o.overrides(),
        child: MaterialApp(debugShowCheckedModeBanner: false, theme: skTheme(Brightness.light), home: const WelcomeMoment()),
      ),
    );
    await tester.pump();
  }

  double shown(WidgetTester tester, String text) => tester.widget<Opacity>(find.ancestor(of: find.text(text), matching: find.byType(Opacity)).first).opacity;

  testWidgets('plays, then rests with the way in', (tester) async {
    await play(tester, finished());
    await tester.pump(const Duration(seconds: 3));
    expect(shown(tester, 'Welcome to'), inExclusiveRange(0, 1));
    expect(shown(tester, 'Go to Home'), 0);
    expect(find.text('Skip intro'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(shown(tester, 'Go to Home'), 1);
    expect(find.text('Skip intro'), findsNothing);
  });

  testWidgets('the clouds part and the mark assembles on the way', (tester) async {
    for (final (name, at) in const [('covered', 300), ('parting', 1500), ('assembling', 2700)]) {
      await tester.pumpWidget(const SizedBox());
      await play(tester, finished());
      await tester.pump(Duration(milliseconds: at));
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/film_$name.png'));
    }
  });

  testWidgets('a tap goes to the end, and presses nothing that was not showing yet', (tester) async {
    await play(tester, finished());
    await tester.pump(const Duration(seconds: 1));
    await tester.tapAt(tester.getCenter(find.text('Go to Home')));
    await tester.pumpAndSettle();
    expect(shown(tester, 'Go to Home'), 1);
    expect(tester.takeException(), isNull, reason: 'the button would have looked for a router');
  });

  testWidgets('starts at its end with less motion', (tester) async {
    await pumpScreen(tester, const WelcomeMoment(), overrides: finished().overrides());
    await tester.pump();
    expect(shown(tester, 'Go to Home'), 1);
    expect(find.text('Skip intro'), findsNothing);
  });

  testWidgets('TalkBack reads the title with the name', (tester) async {
    await pumpScreen(tester, const WelcomeMoment(), overrides: finished().overrides());
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Welcome to Skilient, Ayesha'), findsOneWidget);
  });

  testWidgets('claims the certificates that were waiting, after a first try that fails', (tester) async {
    final o = finished(waiting: 2);
    await pumpScreen(tester, const WelcomeMoment(), overrides: o.overrides());
    await tester.pumpAndSettle();
    expect(find.text('You have 2 certificates waiting'), findsOneWidget);
    o.failures['claimRecordEntries'] = FakeOnboarding.down;
    await press(tester, 'Claim');
    expect(find.text(ApiFailure.unavailableMessage), findsOneWidget);
    o.failures.clear();
    await press(tester, 'Claim');
    expect(find.text('2 certificates added to your Record'), findsOneWidget);
    expect(find.text('Claim'), findsNothing);
  });

  testWidgets('takes `gate` as not yet, when reading and when claiming', (tester) async {
    final o = finished(waiting: 1)
      ..gatedReads = 2
      ..failures['claimRecordEntries'] = fakeRefusal('app', 'gate');
    await pumpScreen(tester, const WelcomeMoment(), overrides: o.overrides());
    await tester.pumpAndSettle();
    expect(find.byType(SkCard), findsNothing);
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pumpAndSettle();
    expect(find.text('You have 1 certificate waiting'), findsOneWidget);
    await press(tester, 'Claim');
    expect(find.text('Your Record is still being set up. Try again in a moment.'), findsOneWidget);
    o.failures.clear();
    await press(tester, 'Claim');
    expect(find.text('1 certificate added to your Record'), findsOneWidget);
  });

  testWidgets('has no card when nothing is waiting', (tester) async {
    await pumpScreen(tester, const WelcomeMoment(), overrides: finished().overrides());
    await tester.pumpAndSettle();
    expect(find.byType(SkCard), findsNothing);
  });

  testWidgets('replays for a finished student', (tester) async {
    final o = finished();
    final app = TestApp(store: FakeSessionStore(fakeSession()), account: o.account, api: o.register);
    await app.start(tester, at: '/onboarding/done?replay=1');
    expect(app.location, '/onboarding/done?replay=1');
    await press(tester, 'Go to Home');
    expect(app.location, '/feed');
  });

  screenTests('the welcome', 'done', () => const WelcomeMoment(), overrides: () => finished().overrides());
  screenTests('the welcome with certificates to claim', 'done_claim', () => const WelcomeMoment(), overrides: () => finished(waiting: 1).overrides());
}
