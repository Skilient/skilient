import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/core/config/app_env.dart';
import 'package:skilient/core/fakes/fakes.dart';
import 'package:skilient/core/realtime/realtime_client.dart';
import 'package:skilient/gen/skilient/messaging/v1/messaging.connect.spec.dart';
import 'package:skilient/gen/skilient/messaging/v1/messaging.pb.dart';
import 'package:skilient/gen/skilient/people/v1/people.connect.spec.dart';
import 'package:skilient/gen/skilient/people/v1/people.pb.dart';
import 'package:skilient/gen/skilient/trust/v1/trust.connect.spec.dart';
import 'package:skilient/gen/skilient/trust/v1/trust.pb.dart';
import 'package:skilient/providers.dart';
import 'package:skilient/shared/badges.dart';
import 'package:skilient/shared/linked_text.dart';
import 'package:skilient/shared/people_cards.dart';
import 'package:skilient/shared/report_sheet.dart';
import 'package:skilient/shared/time.dart';

import '../support/pump.dart';

void main() {
  test('times are in Pakistan time, worded as on the web', () {
    final now = DateTime.utc(2026, 9, 12, 20);
    expect(shortTime(DateTime.utc(2026, 9, 12, 19, 59, 30), now: now), 'just now');
    expect(shortTime(DateTime.utc(2026, 9, 12, 19, 5), now: now), '55m');
    expect(shortTime(DateTime.utc(2026, 9, 12, 9), now: now), '11h');
    expect(shortTime(DateTime.utc(2026, 9, 10, 9, 30), now: now), '10 Sept, 14:30');
    expect(shortTime(DateTime.utc(2025, 1, 2), now: now), '2 Jan 2025');
    expect(eventTime(DateTime.utc(2026, 9, 12, 19, 30)), 'Sun 13 Sept, 00:30 (PKT)');
    // 20:00 UTC is already the 13th in Pakistan.
    expect(dayHeading(DateTime.utc(2026, 9, 12, 19, 30), now: now), 'Today');
    expect(dayHeading(DateTime.utc(2026, 9, 12, 18), now: now), 'Yesterday');
    expect(dayHeading(DateTime.utc(2026, 9, 9, 9), now: now), 'Wednesday');
    expect(dayHeading(DateTime.utc(2026, 8, 1), now: now), '1 Aug');
  });

  test('cards are asked for once, all together, and again after forget', () async {
    final asked = <List<String>>[];
    final container = ProviderContainer(
      overrides: [
        apiClientProvider.overrideWithValue(
          FakeApiClient(
            (b) => b.unary(PeopleService.profileCards, (request, _) {
              asked.add([...request.userIds]);
              return ProfileCardsResponse(users: [for (final id in request.userIds) if (id != 'gone') ProfileCardsResponse_Entry(userId: id, fullName: 'Name $id', avatarPath: '$id/a.webp')]);
            }),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    final people = container.read(peopleCardsProvider);
    final first = await people.cards(['a', 'b', 'a', '', 'gone']);
    expect(first.keys, ['a', 'b']);
    expect(first['a']!.avatarUrl, 'http://localhost:8083/avatars/a/a.webp');
    await people.cards(['b', 'gone']);
    people.forget('b');
    await people.cards(['a', 'b']);
    expect(asked, [
      ['a', 'b', 'gone'],
      ['b'],
    ]);
  });

  test('badges follow the live counts, and are read again after a reconnect', () async {
    var chat = 2;
    final realtime = FakeRealtimeClient();
    final container = ProviderContainer(
      overrides: [
        sessionStoreProvider.overrideWithValue(FakeSessionStore(fakeSession())),
        realtimeClientProvider.overrideWithValue(realtime),
        apiClientProvider.overrideWithValue(FakeApiClient((b) => b.unary(MessagingService.unreadChatCount, (_, _) => UnreadChatCountResponse(count: chat)))),
      ],
    );
    addTearDown(container.dispose);
    container.listen(navBadgesProvider, (_, _) {});
    await pumpEventQueue();
    expect(container.read(navBadgesProvider).chat, 2);
    realtime.emit(userTopic(fakeUserId), 'badge', {'key': 'chat', 'count': 5});
    await pumpEventQueue();
    expect(container.read(navBadgesProvider).chat, 5);
    chat = 1;
    realtime.reconnect();
    await pumpEventQueue();
    expect(container.read(navBadgesProvider).chat, 1);
  });

  testWidgets('addresses in text open, without the full stop after them', (tester) async {
    final web = FakeWebOpener();
    await pumpScreen(
      tester,
      const Scaffold(body: LinkedText('See https://example.com/a?b=1. Thanks')),
      overrides: [webOpenerProvider.overrideWithValue(web), appEnvProvider.overrideWithValue(AppEnv(flavor: AppFlavor.preview, webUrl: Uri.parse('https://pr-1.skilient.com')))],
    );
    await tester.tapOnText(find.textRange.ofSubstring('example.com'));
    expect(web.opened, ['https://example.com/a?b=1']);
  });

  testWidgets('a report needs a reason, and sends the ticked messages', (tester) async {
    final sent = <SubmitReportRequest>[];
    await pumpScreen(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showReportSheet(context, target: ReportTarget.message, id: 'm3', earlier: const [(id: 'm1', sender: 'Ali', excerpt: 'Hello'), (id: 'm2', sender: 'Ali', excerpt: 'There')]),
            child: const Text('open'),
          ),
        ),
      ),
      overrides: [
        apiClientProvider.overrideWithValue(
          FakeApiClient(
            (b) => b.unary(TrustService.submitReport, (request, _) {
              sent.add(request);
              return SubmitReportResponse(caseId: 'c');
            }),
          ),
        ),
      ],
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await expectAccessible(tester);
    Future<void> press(String label) async {
      await tester.ensureVisible(find.text(label));
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    await press('Send report');
    expect(find.text('Choose a reason.'), findsOneWidget);
    await press('Spam');
    await press('Ali: There');
    await press('Send report');
    expect((sent.single.targetType, sent.single.targetId, sent.single.reason), ('message', 'm3', 'spam'));
    expect(sent.single.messageIds, ['m2']);
    expect(find.textContaining('Thanks.'), findsOneWidget);
  });
}
