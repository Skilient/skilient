import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient_mobile/core/storage/offline_cache.dart';
import 'package:skilient_mobile/features/chat/chat_feature.dart';

import 'chat_test_harness.dart';

Map<String, dynamic> _dmThreadJson({
  bool requestIncoming = false,
  String requestState = 'accepted',
}) =>
    {
      'id': 't-conv-1',
      'type': 'dm',
      'title': 'Sara Ahmed',
      'username': 'sara_a',
      'requestState': requestState,
      'requestIncoming': requestIncoming,
      'otherId': 'u-sara',
      'otherDeliveredAt': '2026-12-23T10:05:00Z',
      'otherReadAt': '',
    };

List<Map<String, dynamic>> _dmPeopleJson() => [
      {
        'userId': 'u-me',
        'name': 'Ali Raza',
        'username': 'ali_r',
        'isMe': true,
      },
      {
        'userId': 'u-sara',
        'name': 'Sara Ahmed',
        'username': 'sara_a',
        'isMe': false,
      },
    ];

List<Map<String, dynamic>> _initialMessagesJson() => [
      {
        'id': 'm-2',
        'senderId': 'u-me',
        'body': 'Sounds good!',
        'createdAt': '2026-12-23T10:02:00Z',
        'reactions': [],
      },
      {
        'id': 'm-1',
        'senderId': 'u-sara',
        'body': 'Want to review the slides?',
        'createdAt': '2026-12-23T10:00:00Z',
        'reactions': [],
      },
    ];

void main() {
  testWidgets(
      'Conversation sends message with Idempotency-Key, supports reply quote, and persists/clears offline draft',
      (tester) async {
    final cache = MemoryOfflineCache();
    await cache.saveChatDraft('t-conv-1', 'Unsent draft note');

    final harness = ChatTestHarness(
      cache: cache,
      onRpc: (service, method, body, req) async {
        if (service == 'messaging' && method == 'GetThread') {
          return jsonOk({'thread': _dmThreadJson(), 'canPin': false});
        }
        if (service == 'messaging' && method == 'ThreadPeople') {
          return jsonOk({'people': _dmPeopleJson()});
        }
        if (service == 'messaging' && method == 'ThreadMessages') {
          return jsonOk({'messages': _initialMessagesJson()});
        }
        if (service == 'messaging' && method == 'DmReceipt') {
          return jsonOk({'readAt': '2026-12-23T10:03:00Z'});
        }
        if (service == 'messaging' && method == 'SendMessage') {
          return jsonOk({'messageId': 'm-sent-99'});
        }
        if (service == 'messaging' && method == 'MyThreads') {
          return jsonOk({'threads': [_dmThreadJson()]});
        }
        return jsonOk({});
      },
    );

    await harness.socket.connect();
    await tester.pumpWidget(
      harness.buildApp(initialLocation: '/chat/t-conv-1'),
    );
    await tester.pumpAndSettle();

    // Persisted offline draft hydrated into composer.
    final composerField = tester.widget<TextField>(
      find.byKey(const Key('composer_text_input')),
    );
    expect(composerField.controller?.text, 'Unsent draft note');

    // Read receipt "Seen" shown for my latest message (readAt >= createdAt).
    expect(find.text('Seen'), findsOneWidget);

    // Long-press Sara's message and tap Reply to activate reply quote bar.
    await tester.longPress(find.text('Want to review the slides?'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('action_reply')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('composer_reply_bar')), findsOneWidget);
    expect(find.textContaining('Replying to Sara Ahmed'), findsOneWidget);

    // Edit draft text and verify offline draft updates.
    await tester.enterText(
      find.byKey(const Key('composer_text_input')),
      'Yes, let us meet at 4pm',
    );
    await tester.pump();
    expect(await cache.getChatDraft('t-conv-1'), 'Yes, let us meet at 4pm');

    // Send message and verify Idempotency-Key + replyToId + draft cleared.
    await tester.tap(find.byKey(const Key('composer_send_btn')));
    await tester.pumpAndSettle();

    final sendCall = harness.recorded.firstWhere(
      (r) => r.service == 'messaging' && r.method == 'SendMessage',
    );
    expect(sendCall.body['threadId'], 't-conv-1');
    expect(sendCall.body['body'], 'Yes, let us meet at 4pm');
    expect(sendCall.body['replyToId'], 'm-1');
    expect(sendCall.headers['Idempotency-Key'], isNotNull);
    expect(sendCall.headers['Idempotency-Key'], isNotEmpty);

    expect(await cache.getChatDraft('t-conv-1'), isNull);
    expect(find.text('Yes, let us meet at 4pm'), findsOneWidget);
  });

  testWidgets(
      'Conversation receives live Realtime incoming message, typing indicator, and unsubscribes on dispose',
      (tester) async {
    final harness = ChatTestHarness(
      onRpc: (service, method, body, req) async {
        if (service == 'messaging' && method == 'GetThread') {
          return jsonOk({'thread': _dmThreadJson(), 'canPin': false});
        }
        if (service == 'messaging' && method == 'ThreadPeople') {
          return jsonOk({'people': _dmPeopleJson()});
        }
        if (service == 'messaging' && method == 'ThreadMessages') {
          return jsonOk({'messages': _initialMessagesJson()});
        }
        if (service == 'messaging' && method == 'DmReceipt') {
          return jsonOk({'readAt': ''});
        }
        return jsonOk({});
      },
    );

    await harness.socket.connect();
    await tester.pumpWidget(
      harness.buildApp(initialLocation: '/chat/t-conv-1'),
    );
    await tester.pumpAndSettle();

    expect(
      harness.socket.subscribedTopics.contains('thread:t-conv-1'),
      isTrue,
    );

    // Push typing signal from Sara.
    harness.wsChannel.pushFrame({
      'type': 'message',
      'topic': 'thread:t-conv-1',
      'event': 'typing',
      'id': 'sig-1',
      'payload': {'user_id': 'u-sara'},
    });
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump();
    expect(find.byKey(const Key('typing_indicator_strip')), findsOneWidget);
    expect(find.text('Sara is typing...'), findsOneWidget);

    // Push live incoming message from Sara; clears typing and appends bubble.
    harness.wsChannel.pushFrame({
      'type': 'message',
      'topic': 'thread:t-conv-1',
      'event': 'message.sent',
      'id': 'evt-msg-3',
      'payload': {
        'id': 'm-live-3',
        'thread_id': 't-conv-1',
        'sender_id': 'u-sara',
        'body': 'Just arrived in real time!',
        'created_at': '2026-12-23T10:10:00Z',
      },
    });
    await tester.pumpAndSettle();

    expect(find.text('Just arrived in real time!'), findsOneWidget);
    expect(find.byKey(const Key('typing_indicator_strip')), findsNothing);

    // Disposing the screen unsubscribes from thread:t-conv-1.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    expect(
      harness.socket.subscribedTopics.contains('thread:t-conv-1'),
      isFalse,
    );
  });

  testWidgets('Emoji reaction toggle works via long-press picker and reaction chip',
      (tester) async {
    var toggledOn = false;
    final harness = ChatTestHarness(
      onRpc: (service, method, body, req) async {
        if (service == 'messaging' && method == 'GetThread') {
          return jsonOk({'thread': _dmThreadJson(), 'canPin': false});
        }
        if (service == 'messaging' && method == 'ThreadPeople') {
          return jsonOk({'people': _dmPeopleJson()});
        }
        if (service == 'messaging' && method == 'ThreadMessages') {
          return jsonOk({'messages': _initialMessagesJson()});
        }
        if (service == 'messaging' && method == 'ToggleReaction') {
          toggledOn = !toggledOn;
          return jsonOk({'on': toggledOn});
        }
        if (service == 'messaging' && method == 'ReactionSummary') {
          return jsonOk({
            'messages': [
              {
                'messageId': 'm-1',
                'reactions': toggledOn
                    ? [
                        {'emoji': '\u{1F44D}', 'count': 1, 'mine': true},
                      ]
                    : [],
              },
            ],
          });
        }
        return jsonOk({});
      },
    );

    await tester.pumpWidget(
      harness.buildApp(initialLocation: '/chat/t-conv-1'),
    );
    await tester.pumpAndSettle();

    await tester.longPress(find.text('Want to review the slides?'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('quick_react_\u{1F44D}')));
    await tester.pumpAndSettle();

    expect(
      harness.recorded.any(
        (r) =>
            r.service == 'messaging' &&
            r.method == 'ToggleReaction' &&
            r.body['messageId'] == 'm-1' &&
            r.body['emoji'] == '\u{1F44D}',
      ),
      isTrue,
    );
    expect(find.byKey(const Key('reaction_m-1_\u{1F44D}')), findsOneWidget);

    // Tap the reaction chip to toggle it back off.
    await tester.tap(find.byKey(const Key('reaction_m-1_\u{1F44D}')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('reaction_m-1_\u{1F44D}')), findsNothing);
  });

  testWidgets('Message request banner Accept and Decline flows', (tester) async {
    final harness = ChatTestHarness(
      onRpc: (service, method, body, req) async {
        if (service == 'messaging' && method == 'GetThread') {
          return jsonOk({
            'thread': _dmThreadJson(
              requestIncoming: true,
              requestState: 'pending',
            ),
            'canPin': false,
          });
        }
        if (service == 'messaging' && method == 'ThreadPeople') {
          return jsonOk({'people': _dmPeopleJson()});
        }
        if (service == 'messaging' && method == 'ThreadMessages') {
          return jsonOk({'messages': _initialMessagesJson()});
        }
        if (service == 'messaging' && method == 'MyThreads') {
          return jsonOk({'threads': []});
        }
        return jsonOk({});
      },
    );

    await tester.pumpWidget(
      harness.buildApp(initialLocation: '/chat/t-conv-1'),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('dm_request_banner')), findsOneWidget);

    // Accept the message request.
    await tester.tap(find.byKey(const Key('dm_request_accept_btn')));
    await tester.pumpAndSettle();

    expect(
      harness.recorded.any(
        (r) =>
            r.service == 'messaging' &&
            r.method == 'RespondDmRequest' &&
            r.body['threadId'] == 't-conv-1' &&
            r.body['accept'] == true,
      ),
      isTrue,
    );
    expect(find.byKey(const Key('dm_request_banner')), findsNothing);
  });

  test('Message request Decline calls RespondDmRequest(accept: false) and 1-image upload attaches media',
      () async {
    final harness = ChatTestHarness(
      onRpc: (service, method, body, req) async {
        if (service == 'messaging' && method == 'GetThread') {
          return jsonOk({
            'thread': _dmThreadJson(
              requestIncoming: true,
              requestState: 'pending',
            ),
            'canPin': false,
          });
        }
        if (service == 'messaging' && method == 'ThreadPeople') {
          return jsonOk({'people': _dmPeopleJson()});
        }
        if (service == 'messaging' && method == 'ThreadMessages') {
          return jsonOk({'messages': _initialMessagesJson()});
        }
        if (service == 'media' && method == 'CreateUpload') {
          return jsonOk({
            'path': 't-conv-1/img-1.webp',
            'url': 'https://blob.skilient.test/chat-media/t-conv-1/img-1.webp?sig=1',
            'headers': {'x-ms-blob-type': 'BlockBlob'},
          });
        }
        if (service == 'messaging' && method == 'SendMessage') {
          return jsonOk({'messageId': 'm-img-1'});
        }
        if (service == 'messaging' && method == 'ImageLinks') {
          return jsonOk({
            'links': [
              {
                'path': 't-conv-1/img-1.webp',
                'url': 'https://blob.skilient.test/signed/img-1.webp',
              },
            ],
          });
        }
        return jsonOk({});
      },
    );

    final container = ProviderContainer(overrides: harness.overrides.cast());
    addTearDown(container.dispose);

    final controller =
        container.read(chatConversationProvider('t-conv-1').notifier);
    await controller.load();

    // Send 1 image via mediaUploaderProvider + messaging/SendMessage.
    final ok = await controller.sendMessage(
      textOverride: 'Whiteboard notes',
      imageOverride: Uint8List.fromList([1, 2, 3, 4]),
    );
    expect(ok, isTrue);
    expect(harness.uploadedPutCount, 1);

    final uploadRpc = harness.recorded.firstWhere(
      (r) => r.service == 'media' && r.method == 'CreateUpload',
    );
    expect(uploadRpc.body['bucket'], 'chat-media');
    expect(uploadRpc.body['folder'], 't-conv-1');

    final sendRpc = harness.recorded.firstWhere(
      (r) => r.service == 'messaging' && r.method == 'SendMessage',
    );
    expect((sendRpc.body['media'] as Map)['path'], 't-conv-1/img-1.webp');

    // Decline request.
    final declined = await controller.declineMessageRequest();
    expect(declined, isTrue);
    expect(
      harness.recorded.any(
        (r) =>
            r.service == 'messaging' &&
            r.method == 'RespondDmRequest' &&
            r.body['accept'] == false,
      ),
      isTrue,
    );
  });

  testWidgets('Server refusal on SendMessage shows RefusalBanner and failed retry UI',
      (tester) async {
    final harness = ChatTestHarness(
      onRpc: (service, method, body, req) async {
        if (service == 'messaging' && method == 'GetThread') {
          return jsonOk({'thread': _dmThreadJson(), 'canPin': false});
        }
        if (service == 'messaging' && method == 'ThreadPeople') {
          return jsonOk({'people': _dmPeopleJson()});
        }
        if (service == 'messaging' && method == 'ThreadMessages') {
          return jsonOk({'messages': _initialMessagesJson()});
        }
        if (service == 'messaging' && method == 'SendMessage') {
          return jsonRefusal(
            429,
            'rate_limited',
            'chat_rate_limited',
            'You are sending messages too fast. Wait a moment.',
          );
        }
        return jsonOk({});
      },
    );

    await tester.pumpWidget(
      harness.buildApp(initialLocation: '/chat/t-conv-1'),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('composer_text_input')),
      'Too fast message',
    );
    await tester.tap(find.byKey(const Key('composer_send_btn')));
    await tester.pumpAndSettle();

    expect(
      find.text('You are sending messages too fast. Wait a moment.'),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsOneWidget);
  });

  test(
      'Cursor pagination loads older messages and venture room supports Pin/Unpin + Delete own message',
      () async {
    final page1 = List.generate(
      40,
      (i) => {
        'id': 'm-new-$i',
        'senderId': i == 0 ? 'u-me' : 'u-sara',
        'body': 'Message number $i',
        'createdAt':
            DateTime.utc(2026, 12, 23, 12, 0, 0).subtract(Duration(minutes: i)).toIso8601String(),
        'reactions': [],
      },
    );
    final page2 = [
      {
        'id': 'm-old-1',
        'senderId': 'u-sara',
        'body': 'Older archived message from earlier',
        'createdAt': '2026-12-23T08:00:00Z',
        'reactions': [],
      },
    ];
    var pinned = false;

    final harness = ChatTestHarness(
      onRpc: (service, method, body, req) async {
        if (service == 'messaging' && method == 'GetThread') {
          return jsonOk({
            'thread': {
              'id': 't-ven-room',
              'type': 'group',
              'title': 'CampusPay Core',
              'ventureId': 'v-1',
            },
            'canPin': true,
          });
        }
        if (service == 'messaging' && method == 'ThreadPeople') {
          return jsonOk({'people': _dmPeopleJson()});
        }
        if (service == 'messaging' && method == 'ThreadMessages') {
          final before = body['before']?.toString() ?? '';
          if (before.isNotEmpty) {
            return jsonOk({'messages': page2});
          }
          return jsonOk({'messages': page1});
        }
        if (service == 'messaging' && method == 'ThreadPins') {
          return jsonOk({
            'pins': pinned
                ? [
                    {
                      'messageId': 'm-new-0',
                      'senderId': 'u-me',
                      'excerpt': 'Message number 0',
                      'pinnedAt': '2026-12-23T12:05:00Z',
                    },
                  ]
                : [],
          });
        }
        if (service == 'messaging' && method == 'PinMessage') {
          pinned = body['pin'] == true;
          return jsonOk({});
        }
        if (service == 'messaging' && method == 'DeleteMessage') {
          return jsonOk({'mediaPath': ''});
        }
        return jsonOk({});
      },
    );

    final container = ProviderContainer(overrides: harness.overrides.cast());
    addTearDown(container.dispose);

    final controller =
        container.read(chatConversationProvider('t-ven-room').notifier);
    await controller.load();
    expect(container.read(chatConversationProvider('t-ven-room')).hasOlder, isTrue);

    // Cursor pagination fetches older page using oldest message's createdAt.
    await controller.loadOlderMessages();
    final afterPage = container.read(chatConversationProvider('t-ven-room'));
    expect(afterPage.items.first.message.id, 'm-old-1');
    expect(afterPage.hasOlder, isFalse);
    expect(
      harness.recorded.any(
        (r) =>
            r.service == 'messaging' &&
            r.method == 'ThreadMessages' &&
            (r.body['before']?.toString().isNotEmpty ?? false),
      ),
      isTrue,
    );

    // Pin message in venture room.
    final latestMsg = afterPage.items.last.message;
    await controller.togglePinMessage(latestMsg);
    expect(container.read(chatConversationProvider('t-ven-room')).pins.length, 1);

    // Delete own message blanks it.
    await controller.deleteMessage(latestMsg.id);
    final deletedMsg = container
        .read(chatConversationProvider('t-ven-room'))
        .items
        .firstWhere((it) => it.message.id == latestMsg.id)
        .message;
    expect(deletedMsg.deleted, isTrue);
  });
}
