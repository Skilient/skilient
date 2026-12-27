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
    final navigator = tester.element(find.byType(NavigationBar));
    Navigator.of(navigator); // the shell is mounted
    await tester.binding.handlePushRoute('/ventures/abc');
    await tester.pumpAndSettle();
    expect(web.opened, ['/ventures/abc']);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
