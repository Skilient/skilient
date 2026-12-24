import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient_mobile/core/providers.dart';
import 'package:skilient_mobile/core/storage/offline_cache.dart';
import 'package:skilient_mobile/features/chat/chat_feature.dart';

import 'chat_test_harness.dart';

List<Map<String, dynamic>> _sampleThreads() => [
      {
        'id': 't-dm-1',
        'type': 'dm',
        'title': 'Amina Tariq',
        'username': 'amina_t',
        'lastMessage': 'See you at the lab!',
        'lastMessageAt': '2026-12-23T10:00:00Z',
        'unread': 2,
        'otherId': 'u-amina',
      },
      {
        'id': 't-req-1',
        'type': 'dm',
        'title': 'Bilal Khan',
        'username': 'bilal_k',
        'lastMessage': 'Hey, can we collaborate on the hackathon?',
        'lastMessageAt': '2026-12-23T09:30:00Z',
        'unread': 1,
        'requestState': 'pending',
        'requestIncoming': true,
        'otherId': 'u-bilal',
      },
      {
        'id': 't-ven-1',
        'type': 'group',
        'title': 'CampusPay Core',
        'ventureId': 'v-1',
        'lastMessage': 'Pushed the checkout PR',
        'lastMessageAt': '2026-12-23T09:00:00Z',
        'unread': 0,
      },
      {
        'id': 't-evt-1',
        'type': 'event',
        'title': 'NUST AI Summit',
        'eventId': 'e-1',
        'lastMessage': 'Doors open at 9am',
        'lastMessageAt': '2026-12-23T08:30:00Z',
        'unread': 0,
      },
      {
        'id': 't-soc-1',
        'type': 'society',
        'title': 'ACM Student Chapter',
        'societyId': 's-1',
        'lastMessage': 'Inductions open Friday',
        'lastMessageAt': '2026-12-23T08:00:00Z',
        'unread': 0,
      },
      {
        'id': 't-arch-1',
        'type': 'dm',
        'title': 'Old Study Group',
        'username': 'old_pal',
        'lastMessage': 'Done with finals',
        'lastMessageAt': '2026-12-20T08:00:00Z',
        'archivedAt': '2026-12-21T08:00:00Z',
        'unread': 0,
        'otherId': 'u-old',
      },
    ];

void main() {
  testWidgets(
      'Inbox filters (All/Unread/Requests/Ventures/Events/Societies/Archived), draft preview & presence dot',
      (tester) async {
    final cache = MemoryOfflineCache();
    await cache.saveChatDraft('t-ven-1', 'Drafting release checklist');

    final harness = ChatTestHarness(
      cache: cache,
      onRpc: (service, method, body, req) async {
        if (service == 'messaging' && method == 'MyThreads') {
          return jsonOk({'threads': _sampleThreads()});
        }
        return jsonOk({});
      },
    );

    await harness.socket.connect();
    await tester.pumpWidget(harness.buildApp());
    await tester.pumpAndSettle();

    // Emit live online presence for Amina.
    harness.wsChannel.pushFrame({
      'type': 'presence',
      'users': {
        'u-amina': {'online': true},
      },
    });
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump();

    // All tab excludes archived and incoming requests.
    expect(find.text('Amina Tariq'), findsOneWidget);
    expect(find.text('CampusPay Core'), findsOneWidget);
    expect(find.text('NUST AI Summit'), findsOneWidget);
    expect(find.text('ACM Student Chapter'), findsOneWidget);
    expect(find.text('Bilal Khan'), findsNothing);
    expect(find.text('Old Study Group'), findsNothing);

    // Presence dot & draft preview rendered.
    expect(find.byKey(const Key('presence_dot_t-dm-1')), findsOneWidget);
    expect(find.textContaining('Draft: Drafting release checklist'), findsOneWidget);

    // Unread filter.
    await tester.tap(find.byKey(const Key('chat_filter_unread')));
    await tester.pumpAndSettle();
    expect(find.text('Amina Tariq'), findsOneWidget);
    expect(find.text('CampusPay Core'), findsNothing);

    // Requests filter.
    await tester.tap(find.byKey(const Key('chat_filter_requests')));
    await tester.pumpAndSettle();
    expect(find.text('Bilal Khan'), findsOneWidget);
    expect(find.text('Amina Tariq'), findsNothing);

    // Ventures filter.
    await tester.tap(find.byKey(const Key('chat_filter_ventures')));
    await tester.pumpAndSettle();
    expect(find.text('CampusPay Core'), findsOneWidget);
    expect(find.text('NUST AI Summit'), findsNothing);

    // Events filter.
    await tester.tap(find.byKey(const Key('chat_filter_events')));
    await tester.pumpAndSettle();
    expect(find.text('NUST AI Summit'), findsOneWidget);
    expect(find.text('ACM Student Chapter'), findsNothing);

    // Societies filter.
    await tester.tap(find.byKey(const Key('chat_filter_societies')));
    await tester.pumpAndSettle();
    expect(find.text('ACM Student Chapter'), findsOneWidget);
    expect(find.text('NUST AI Summit'), findsNothing);

    // Archived toggle.
    await tester.tap(find.byKey(const Key('chat_archive_toggle')));
    await tester.pumpAndSettle();
    expect(find.text('Old Study Group'), findsOneWidget);
    expect(find.text('Amina Tariq'), findsNothing);
  });

  testWidgets('Inbox long-press Pin (max 3 enforced), Archive & Mark Read',
      (tester) async {
    final threads = [
      {
        'id': 't-1',
        'type': 'dm',
        'title': 'Pin One',
        'lastMessage': 'hi',
        'lastMessageAt': '2026-12-23T10:00:00Z',
        'pinnedAt': '2026-12-23T09:00:00Z',
        'unread': 0,
      },
      {
        'id': 't-2',
        'type': 'dm',
        'title': 'Pin Two',
        'lastMessage': 'hi',
        'lastMessageAt': '2026-12-23T09:50:00Z',
        'pinnedAt': '2026-12-23T08:50:00Z',
        'unread': 0,
      },
      {
        'id': 't-3',
        'type': 'dm',
        'title': 'Pin Three',
        'lastMessage': 'hi',
        'lastMessageAt': '2026-12-23T09:40:00Z',
        'pinnedAt': '2026-12-23T08:40:00Z',
        'unread': 0,
      },
      {
        'id': 't-4',
        'type': 'dm',
        'title': 'Fourth Chat',
        'lastMessage': 'unread msg',
        'lastMessageAt': '2026-12-23T09:30:00Z',
        'unread': 3,
      },
    ];

    final harness = ChatTestHarness(
      onRpc: (service, method, body, req) async {
        if (service == 'messaging' && method == 'MyThreads') {
          return jsonOk({'threads': threads});
        }
        return jsonOk({});
      },
    );

    await tester.pumpWidget(harness.buildApp());
    await tester.pumpAndSettle();

    // Trying to pin 4th thread triggers max-3 refusal banner locally.
    await tester.longPress(find.byKey(const Key('thread_row_t-4')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pin chat'));
    await tester.pumpAndSettle();
    expect(find.textContaining('You can pin up to 3 chats'), findsOneWidget);

    // Mark as read on t-4 calls messaging/MarkThreadRead and clears badge.
    await tester.longPress(find.byKey(const Key('thread_row_t-4')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark as read'));
    await tester.pumpAndSettle();

    expect(
      harness.recorded.any(
        (r) =>
            r.service == 'messaging' &&
            r.method == 'MarkThreadRead' &&
            r.body['threadId'] == 't-4',
      ),
      isTrue,
    );
    expect(find.byKey(const Key('thread_unread_t-4')), findsNothing);

    // Archive t-4 moves it out of All into Archived.
    await tester.longPress(find.byKey(const Key('thread_row_t-4')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Archive chat'));
    await tester.pumpAndSettle();

    expect(
      harness.recorded.any(
        (r) =>
            r.service == 'messaging' &&
            r.method == 'ArchiveThread' &&
            r.body['threadId'] == 't-4' &&
            r.body['archive'] == true,
      ),
      isTrue,
    );
    expect(find.text('Fourth Chat'), findsNothing);
  });

  testWidgets('Unified search calls messaging/SearchChats and displays hits',
      (tester) async {
    final harness = ChatTestHarness(
      onRpc: (service, method, body, req) async {
        if (service == 'messaging' && method == 'MyThreads') {
          return jsonOk({'threads': _sampleThreads()});
        }
        if (service == 'messaging' && method == 'SearchChats') {
          return jsonOk({
            'hits': [
              {
                'messageId': 'm-hit-1',
                'threadId': 't-ven-1',
                'threadTitle': 'CampusPay Core',
                'senderName': 'Zain',
                'excerpt': 'checkout PR is ready for review',
                'createdAt': '2026-12-23T09:00:00Z',
              },
            ],
          });
        }
        return jsonOk({});
      },
    );

    await tester.pumpWidget(harness.buildApp());
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('chat_inbox_search_input')),
      'checkout',
    );
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(
      harness.recorded.any(
        (r) =>
            r.service == 'messaging' &&
            r.method == 'SearchChats' &&
            r.body['q'] == 'checkout',
      ),
      isTrue,
    );
    expect(find.byKey(const Key('search_hit_m-hit-1')), findsOneWidget);
    expect(find.textContaining('checkout PR is ready'), findsOneWidget);
  });

  test('Live user: Realtime badge updates thread order and shellCountsProvider',
      () async {
    var callCount = 0;
    final harness = ChatTestHarness(
      onRpc: (service, method, body, req) async {
        if (service == 'messaging' && method == 'MyThreads') {
          callCount++;
          if (callCount == 1) {
            return jsonOk({
              'threads': [
                {
                  'id': 't-older',
                  'type': 'dm',
                  'title': 'Older Thread',
                  'lastMessage': 'First',
                  'lastMessageAt': '2026-12-23T08:00:00Z',
                  'unread': 0,
                },
                {
                  'id': 't-newer',
                  'type': 'dm',
                  'title': 'Newer Thread',
                  'lastMessage': 'Second',
                  'lastMessageAt': '2026-12-23T09:00:00Z',
                  'unread': 0,
                },
              ],
            });
          }
          return jsonOk({
            'threads': [
              {
                'id': 't-older',
                'type': 'dm',
                'title': 'Older Thread',
                'lastMessage': 'Just arrived!',
                'lastMessageAt': '2026-12-23T11:00:00Z',
                'unread': 1,
              },
              {
                'id': 't-newer',
                'type': 'dm',
                'title': 'Newer Thread',
                'lastMessage': 'Second',
                'lastMessageAt': '2026-12-23T09:00:00Z',
                'unread': 0,
              },
            ],
          });
        }
        return jsonOk({});
      },
    );

    final container = ProviderContainer(overrides: harness.overrides.cast());
    addTearDown(container.dispose);

    await harness.socket.connect();
    await container.read(chatInboxProvider.notifier).load();

    expect(container.read(chatInboxProvider).visibleThreads.first.id, 't-newer');

    harness.wsChannel.pushFrame({
      'type': 'message',
      'topic': 'user:u-me',
      'event': 'badge',
      'id': 'evt-1',
      'payload': {
        'key': 'chat',
        'count': 4,
        'thread_id': 't-older',
        'muted': false,
      },
    });
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(container.read(chatInboxProvider).visibleThreads.first.id, 't-older');
    expect(container.read(shellCountsProvider).chat, greaterThanOrEqualTo(1));
  });

  testWidgets('Start New DM sheet calls messaging/GetOrCreateDm',
      (tester) async {
    final harness = ChatTestHarness(
      onRpc: (service, method, body, req) async {
        if (service == 'messaging' && method == 'MyThreads') {
          return jsonOk({'threads': []});
        }
        if (service == 'people' && method == 'ListFriends') {
          return jsonOk({
            'friends': [
              {
                'person': {
                  'userId': 'u-sana',
                  'username': 'sana_dev',
                  'fullName': 'Sana Malik',
                  'department': 'Computer Science',
                },
                'since': '2026-01-01T00:00:00Z',
              },
            ],
          });
        }
        if (service == 'people' && method == 'Classmates') {
          return jsonOk({'people': []});
        }
        if (service == 'messaging' && method == 'GetOrCreateDm') {
          return jsonOk({'threadId': 't-new-dm'});
        }
        if (service == 'messaging' && method == 'GetThread') {
          return jsonOk({
            'thread': {
              'id': 't-new-dm',
              'type': 'dm',
              'title': 'Sana Malik',
              'username': 'sana_dev',
            },
            'canPin': false,
          });
        }
        if (service == 'messaging' && method == 'ThreadPeople') {
          return jsonOk({'people': []});
        }
        if (service == 'messaging' && method == 'ThreadMessages') {
          return jsonOk({'messages': []});
        }
        return jsonOk({});
      },
    );

    await tester.pumpWidget(harness.buildApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('chat_new_dm_button')));
    await tester.pumpAndSettle();

    expect(find.text('Sana Malik'), findsOneWidget);
    await tester.tap(find.text('Sana Malik'));
    await tester.pumpAndSettle();

    expect(
      harness.recorded.any(
        (r) =>
            r.service == 'messaging' &&
            r.method == 'GetOrCreateDm' &&
            r.body['username'] == 'sana_dev',
      ),
      isTrue,
    );
  });
}
