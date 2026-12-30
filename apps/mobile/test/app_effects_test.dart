import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/app.dart';
import 'package:skilient/core/config/app_config.dart';
import 'package:skilient/core/config/app_env.dart';
import 'package:skilient/core/fakes/fakes.dart';
import 'package:skilient/core/realtime/realtime_client.dart';
import 'package:skilient/providers.dart';
import 'package:skilient/router.dart';

void main() {
  late FakeSessionStore store;
  late FakePushClient push;
  late FakeRealtimeClient realtime;
  late StreamController<Uri> links;
  late ProviderContainer container;

  Future<void> start(WidgetTester tester, {bool signedIn = true, int minBuild = 0}) async {
    store = FakeSessionStore(signedIn ? fakeSession() : null);
    push = FakePushClient();
    realtime = FakeRealtimeClient();
    links = StreamController<Uri>();
    container = ProviderContainer(
      overrides: [
        appEnvProvider.overrideWithValue(AppEnv(flavor: AppFlavor.preview, webUrl: Uri.parse('https://pr-1.skilient.com'))),
        sessionStoreProvider.overrideWithValue(store),
        pushClientProvider.overrideWithValue(push),
        realtimeClientProvider.overrideWithValue(realtime),
        incomingLinksProvider.overrideWithValue(links.stream),
        buildNumberProvider.overrideWithValue(7),
        configRepositoryProvider.overrideWithValue(FakeConfigRepository(AppConfig(realtimeUrl: Uri.parse('http://x'), mediaUrl: Uri.parse('http://y'), minBuild: minBuild))),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const SkilientApp()));
    await tester.pumpAndSettle();
    // Chat reads its list once more a moment after going live.
    await tester.pump(const Duration(seconds: 1));
  }

  String location() => '${container.read(routerProvider).state.uri}';

  testWidgets('a tapped notification opens its page over the tabs, and Back returns', (tester) async {
    await start(tester);
    push.openController.add('/chat/abc');
    await tester.pumpAndSettle();
    expect(location(), '/chat/abc');
    container.read(routerProvider).pop();
    await tester.pumpAndSettle();
    expect(location(), '/feed');
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('a link on our site opens its page, and any other address is ignored', (tester) async {
    await start(tester);
    links.add(Uri.parse('https://evil.test/post/1'));
    await tester.pumpAndSettle();
    expect(location(), '/feed');
    links.add(Uri.parse('https://pr-1.skilient.com/events/1'));
    await tester.pumpAndSettle();
    expect(location(), '/events/1');
  });

  testWidgets('a page asked for while signed out opens after signing in', (tester) async {
    await start(tester, signedIn: false);
    push.openController.add('/post/9');
    await tester.pumpAndSettle();
    expect(location(), startsWith('/welcome'));
    expect(realtime.status, RealtimeStatus.offline);
    await store.save(fakeSession());
    await tester.pumpAndSettle();
    expect(location(), '/post/9');
    expect(realtime.status, RealtimeStatus.online);
  });

  testWidgets('a build older than the oldest that works asks for an update', (tester) async {
    await start(tester, minBuild: 8);
    expect(find.text('Update Skilient'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('a build that still works opens as usual', (tester) async {
    await start(tester, minBuild: 7);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
