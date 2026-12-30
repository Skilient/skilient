import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/app.dart';
import 'package:skilient/core/fakes/fakes.dart';
import 'package:skilient/core/realtime/realtime_client.dart';
import 'package:skilient/providers.dart';
import 'package:skilient/router.dart';

void main() {
  testWidgets('a message for someone elsewhere in the app says so, and opens its chat', (tester) async {
    const thread = '00000000-0000-4000-8000-0000000000c1';
    final realtime = FakeRealtimeClient();
    final container = ProviderContainer(overrides: [sessionStoreProvider.overrideWithValue(FakeSessionStore(fakeSession())), realtimeClientProvider.overrideWithValue(realtime)]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const SkilientApp()));
    await tester.pumpAndSettle();
    realtime.emit(userTopic(fakeUserId), 'badge', {'key': 'chat', 'count': 1, 'thread_id': thread, 'muted': false, 'request': false});
    await tester.pumpAndSettle();
    expect(find.text('New message'), findsOneWidget);
    await tester.tap(find.widgetWithText(SnackBarAction, 'Open'));
    await tester.pumpAndSettle();
    expect('${container.read(routerProvider).state.uri}', '/chat/$thread');
  });
}
