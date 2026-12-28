import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skilient/core/realtime/realtime_client.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/chat/chat_list_screen.dart';
import 'package:skilient/gen/skilient/messaging/v1/messaging.pb.dart' as pb;
import 'package:skilient/gen/skilient/people/v1/people.pb.dart' show PersonCard;

import '../../support/pump.dart';
import 'support.dart';

/// Long ago, so that every label is a date that never changes.
final _long = DateTime.utc(2025, 3, 4, 9, 30);

/// One of everything the list can show.
FakeChat _busy({DateTime? now}) {
  final chat = FakeChat(now: now ?? _long)..addRoom();
  chat
    ..put(dm, ali, 'Did you see the notice?')
    ..put(dm, me, 'Yes, on my way')
    ..addThread(pb.Thread(id: eventChat, type: 'event', title: 'Robotics night', eventId: uid(500), muted: true), {sara: 'Sara Malik'})
    ..put(eventChat, sara, 'Doors open at six. Bring your student card and a laptop if you have one.')
    ..addThread(pb.Thread(id: uid(105), type: 'dm', title: 'Sara Malik', username: 'sara', otherId: sara, requestState: 'accepted'), {sara: 'Sara Malik'})
    ..put(uid(105), sara, 'Can you review my part?')
    ..put(uid(105), sara, 'No rush')
    ..addThread(pb.Thread(id: request, type: 'dm', title: 'Usman Tariq', username: 'usman', otherId: usman, requestState: 'pending', requestIncoming: true), {usman: 'Usman Tariq'})
    ..put(request, usman, 'Hello, are you in the solar team?')
    ..addThread(pb.Thread(id: uid(106), type: 'society', title: 'Old society', archivedAt: '2025-01-01T00:00:00Z'), const {})
    ..put(uid(106), sara, 'See you next year')
    ..put(room, usman, 'The panel arrived');
  chat.threads[room]!.pinnedAt = _long.toIso8601String();
  chat.threads[dm]!.otherReadAt = chat.now.add(const Duration(minutes: 1)).toIso8601String();
  return chat;
}

Future<void> _choose(WidgetTester tester, String filter) async {
  final chip = find.widgetWithText(SkChoice, filter);
  await tester.ensureVisible(chip);
  await tester.tap(chip);
  await settle(tester);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('chats show in order, and a request waits in its own list with accept and decline', (tester) async {
    final chat = _busy();
    await pumpChat(tester, chat);
    double at(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(at('Solar Dryer') < at('Sara Malik') && at('Sara Malik') < at('Robotics night') && at('Robotics night') < at('Ali Raza'), isTrue);
    expect(find.text('Usman Tariq'), findsNothing);
    expect(find.text('Old society'), findsNothing);
    expect(find.text('You: Yes, on my way'), findsOneWidget);
    await expectAccessible(tester);

    await _choose(tester, 'Requests (1)');
    await expectAccessible(tester);
    await tester.tap(find.text('Decline'));
    await settle(tester);
    expect(chat.named('respondDmRequest').single, 'respondDmRequest false');
    expect(find.text('No message requests.'), findsOneWidget);
    await _choose(tester, 'Archived (1)');
    expect(find.text('Old society'), findsOneWidget);
  });

  testWidgets('accepting a request opens the chat', (tester) async {
    final chat = _busy();
    await pumpChat(tester, chat);
    await _choose(tester, 'Requests (1)');
    await tester.tap(find.text('Accept'));
    await settle(tester);
    expect(find.text('Write a message'), findsOneWidget);
    expect(find.text('Hello, are you in the solar team?'), findsOneWidget);
  });

  testWidgets('a new message moves its chat up at once, and typing shows on its row', (tester) async {
    final chat = _busy();
    await pumpChat(tester, chat);
    chat.realtime.emit(threadTopic(dm), 'typing', {'user_id': ali});
    chat.realtime.emit(threadTopic(room), 'typing', {'user_id': usman});
    await tester.pump();
    await tester.pump();
    expect(find.text('typing…'), findsOneWidget);
    expect(find.text('Someone is typing…'), findsOneWidget);
    chat.calls.clear();
    chat.publish(dm, chat.put(dm, ali, 'Great, see you there'));
    await tester.pump();
    await tester.pump();
    expect(chat.named('myThreads'), isEmpty);
    expect(find.text('Great, see you there'), findsOneWidget);
    expect(find.text('typing…'), findsNothing);
    expect(tester.getTopLeft(find.text('Ali Raza')).dy, lessThan(tester.getTopLeft(find.text('Sara Malik')).dy));
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('Someone is typing…'), findsNothing);
  });

  testWidgets('only the rows on screen are listened to, and none from another tab', (tester) async {
    final chat = FakeChat();
    for (var i = 0; i < 60; i++) {
      chat
        ..addThread(pb.Thread(id: uid(200 + i), type: 'society', title: 'Society $i'), const {})
        ..put(uid(200 + i), ali, 'Hello $i');
    }
    final router = await pumpChat(tester, chat);
    Set<String> listening() => {for (final t in chat.realtime.topics) if (t.startsWith('thread:')) t};
    final first = listening();
    expect(first, contains(threadTopic(uid(259))));
    expect(first.length, lessThan(20));
    await tester.drag(find.text('Society 55'), const Offset(0, -2500));
    await settle(tester);
    expect(listening(), isNot(contains(threadTopic(uid(259)))));
    expect(listening().length, lessThan(25));
    router.go('/me');
    await settle(tester);
    expect(listening(), isEmpty);
    router.go('/chat');
    await settle(tester);
    // The list kept its place.
    expect(listening(), isNot(contains(threadTopic(uid(259)))));
    expect(listening(), isNotEmpty);
  });

  testWidgets('pin, mute and archive from the row, with a fourth pin refused in words', (tester) async {
    final chat = _busy();
    await pumpChat(tester, chat);
    Future<void> menu(String row, String action) async {
      await tester.longPress(find.text(row));
      await settle(tester);
      await tester.tap(find.text(action));
      await settle(tester);
    }

    await menu('Ali Raza', 'Pin to the top');
    expect(chat.named('pinThread').single, 'pinThread true');
    await menu('Sara Malik', 'Pin to the top');
    await menu('Robotics night', 'Pin to the top');
    expect(find.text('You can pin up to 3 chats; unpin one first.'), findsOneWidget);
    await menu('Sara Malik', 'Mute');
    await tester.tap(find.text('For 8 hours'));
    await settle(tester);
    expect(chat.named('muteThread').single, 'muteThread 8');
    await menu('Sara Malik', 'Archive');
    expect(find.text('Sara Malik'), findsNothing);
  });

  testWidgets('search finds chats, friends and messages, and opens a message where it is', (tester) async {
    final chat = _busy()..friends.add(PersonCard(userId: uid(7), username: 'solara', fullName: 'Solara Ahmed'));
    final router = await pumpChat(tester, chat);
    await tester.enterText(find.byType(TextField), 'sol');
    await settle(tester);
    expect(find.text('Solara Ahmed'), findsOneWidget);
    expect(find.text('Usman Tariq: Hello, are you in the solar team?'), findsOneWidget);
    await expectAccessible(tester);
    await tester.tap(find.text('Usman Tariq: Hello, are you in the solar team?'));
    await settle(tester);
    expect(router.state.uri.path, '/chat/$request');
    expect(router.state.uri.queryParameters['message'], isNotEmpty);
    router.pop();
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'nothing like this');
    await settle(tester);
    expect(find.text('No people or messages match'), findsOneWidget);
    await tester.tap(find.byTooltip('Clear search'));
    await settle(tester);
    expect(find.text('Solar Dryer'), findsOneWidget);
  });

  testWidgets('a new message starts with a friend', (tester) async {
    final chat = _busy()..friends.addAll([PersonCard(userId: ali, username: 'ali', fullName: 'Ali Raza'), PersonCard(userId: uid(8), username: 'hina', fullName: 'Hina Shah')]);
    await pumpChat(tester, chat);
    await tester.tap(find.byTooltip('New message'));
    await settle(tester);
    await expectAccessible(tester);
    await tester.enterText(find.byType(TextField).last, 'hin');
    await settle(tester);
    expect(find.widgetWithText(ListTile, 'Ali Raza'), findsNothing);
    chat.failures['getOrCreateDm'] = FakeChat.offline;
    await tester.tap(find.widgetWithText(ListTile, 'Hina Shah'));
    await settle(tester);
    expect(find.text('Something went wrong on our side. Try again.'), findsOneWidget);
    chat.failures.clear();
    await tester.tap(find.widgetWithText(ListTile, 'Hina Shah'));
    await settle(tester);
    expect(chat.named('getOrCreateDm').last, 'getOrCreateDm hina');
    expect(find.text('Write a message'), findsOneWidget);
  });

  testWidgets('an empty list, a list that fails, and one that works again', (tester) async {
    final chat = FakeChat()..failures['myThreads'] = FakeChat.offline;
    await pumpChat(tester, chat);
    expect(find.text('Something went wrong'), findsOneWidget);
    chat.failures.clear();
    await tester.tap(find.text('Try again'));
    await settle(tester);
    expect(find.text("You don't have any chats yet."), findsOneWidget);
    await expectAccessible(tester);
  });

  testWidgets("a first message to someone new that couldn't be sent is still findable", (tester) async {
    final chat = FakeChat()..failures['sendMessage'] = FakeChat.offline;
    final router = await pumpChat(tester, chat);
    unawaited(router.push('/chat/$dm'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'Salaam');
    await tester.pump();
    await tester.tap(find.byTooltip('Send'));
    await tester.pump(const Duration(seconds: 5));
    router.pop();
    await settle(tester);
    expect(find.text('Message not sent'), findsOneWidget);
    await tester.tap(find.text('Salaam'));
    await settle(tester);
    expect(router.state.uri.path, '/chat/$dm');
  });

  testWidgets('says when the connection is lost, and only if it stays so', (tester) async {
    final chat = _busy();
    await pumpChat(tester, chat);
    chat.realtime.drop();
    await tester.pump(const Duration(seconds: 3));
    expect(find.textContaining('Reconnecting'), findsNothing);
    await tester.pump(const Duration(seconds: 2));
    expect(find.textContaining('Reconnecting'), findsOneWidget);
    chat.realtime.reconnect();
    await settle(tester);
    expect(find.textContaining('Reconnecting'), findsNothing);
  });

  testWidgets('fits at the largest text size', (tester) async {
    await pumpChat(tester, _busy(), textScale: 1.3);
    await _choose(tester, 'Requests (1)');
    expect(tester.takeException(), isNull);
    await expectAccessible(tester);
  });

  late FakeChat chat;
  goldenTest(
    'the list',
    'chat_list',
    () => const ChatListScreen(),
    overrides: () {
      chat = _busy();
      chat.realtime.connect().ignore();
      return chat.overrides;
    },
    settle: (tester) async {
      await settle(tester);
      chat.realtime
        ..emitPresence({sara: const Presence(online: true)})
        ..emit(threadTopic(eventChat), 'typing', {'user_id': sara});
      await tester.pump();
      await tester.pump();
    },
  );

  goldenTest(
    'message requests',
    'chat_requests',
    () => const ChatListScreen(),
    overrides: () {
      chat = _busy();
      chat.realtime.connect().ignore();
      return chat.overrides;
    },
    settle: (tester) async {
      await settle(tester);
      await _choose(tester, 'Requests (1)');
    },
  );
}
