import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/app.dart';
import 'package:skilient/core/fakes/fakes.dart';
import 'package:skilient/providers.dart';

import 'support/pump.dart';

void main() {
  testWidgets('signing in opens the four tabs, and signing out goes back to the welcome', (tester) async {
    final store = FakeSessionStore();
    await tester.pumpWidget(ProviderScope(overrides: [sessionStoreProvider.overrideWithValue(store)], child: const SkilientApp()));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsNothing);

    await store.save(fakeSession());
    await tester.pumpAndSettle();
    for (final tab in ['Events', 'Chat', 'Me', 'Home']) {
      await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(tab)));
      await tester.pumpAndSettle();
    }
    await expectAccessible(tester);
    // A page over the tabs moves every hero under it: two with one tag would throw.
    await tester.tap(find.byTooltip('Notifications').first);
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsNothing);

    await store.clear();
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('a link the app has no page for opens the website', (tester) async {
    final web = FakeWebOpener();
    final container = ProviderContainer(
      overrides: [sessionStoreProvider.overrideWithValue(FakeSessionStore(fakeSession())), gateProvider.overrideWithValue(FakeGate()), webOpenerProvider.overrideWithValue(web)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const SkilientApp()));
    await tester.pumpAndSettle();
    // Chat reads its list once more a moment after going live.
    await tester.pump(const Duration(seconds: 1));
    await tester.binding.handlePushRoute('/ventures/abc');
    await tester.pumpAndSettle();
    expect(web.opened, ['/ventures/abc']);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
