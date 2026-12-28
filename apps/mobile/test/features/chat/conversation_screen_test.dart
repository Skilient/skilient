import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skilient/core/fakes/fakes.dart';
import 'package:skilient/core/push/push_client.dart';
import 'package:skilient/core/realtime/realtime_client.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/chat/conversation_screen.dart';
import 'package:skilient/features/chat/widgets/message_bubble.dart';
import 'package:skilient/features/chat/widgets/photo_screen.dart';
import 'package:skilient/gen/skilient/content/v1/content.pb.dart' show PostCard;
import 'package:skilient/gen/skilient/messaging/v1/messaging.pb.dart' as pb;

import '../../support/pump.dart';
import 'support.dart';

final _long = DateTime.utc(2025, 3, 4, 9, 30);

/// The message that says this, and not one that quotes it.
Finder _bubble(String text) => find.byWidgetPredicate((w) => w is MessageBubble && w.row.message.body.contains(text));

Future<void> _write(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.pump();
}

Future<void> _send(WidgetTester tester, String text) async {
  await _write(tester, text);
  await tester.tap(find.byTooltip('Send'));
  await tester.pump();
}

Future<void> _menu(WidgetTester tester, String message, String action) async {
  await tester.longPress(_bubble(message));
  await settle(tester);
  await tester.ensureVisible(find.text(action));
  await tester.tap(find.text(action));
  await settle(tester);
}

/// A room with one of everything a message can be.
FakeChat _room() {
  final chat = FakeChat(now: _long)..addRoom();
  final first = chat.put(room, ali, 'The panel arrived this morning');
  chat
    ..put(room, ali, 'Two corners are scratched, but it works', change: (m) => m.reactions.addAll([pb.Reaction(emoji: '👍', count: 2, mine: true), pb.Reaction(emoji: '🎉', count: 1)]))
    ..put(room, me, 'Great news. I can pick up the frame tomorrow', at: _long.add(const Duration(days: 1)), change: (m) => m
      ..replyToId = first.id
      ..replySenderId = ali
      ..replyExcerpt = first.body
      ..editedAt = _long.toIso8601String())
    ..put(room, sara, '', change: (m) => m.media = pb.Media(path: '$room/photo.webp', width: 1200, height: 800))
    ..put(room, sara, 'See https://example.com/dryer for the drawings', change: (m) => m.link = pb.Message_Link(url: 'https://example.com/dryer', title: 'A solar dryer for apricots', description: 'Plans and a parts list', siteName: 'Example'))
    ..put(room, usman, '', change: (m) => m
      ..shared = true
      ..sharedPostId = uid(700))
    ..put(room, usman, '', change: (m) => m.deleted = true)
    ..put(room, me, 'I will bring the tools');
  chat.pins[room] = [pb.ThreadPinsResponse_Pin(messageId: first.id, senderId: ali, excerpt: first.body)];
  chat.posts.add(PostCard(id: uid(700), body: 'We are testing our solar dryer on Friday. Come and see it work.', authorName: 'Usman Tariq', createdAt: _long.toIso8601String()));
  return chat;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('sending', () {
    testWidgets('a message shows as sending, then sent, delivered and seen', (tester) async {
      final chat = FakeChat()..put(dm, ali, 'Hi');
      await pumpChat(tester, chat, at: '/chat/$dm');
      final gate = chat.holds['sendMessage'] = Completer<void>();
      await _send(tester, 'Hello');
      expect(find.text('Hello'), findsOneWidget);
      expect(find.text('Sending…'), findsOneWidget);
      // Ready for the next one at once.
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, isEmpty);
      gate.complete();
      await settle(tester);
      expect(find.textContaining('· Sent', findRichText: true), findsOneWidget);
      final later = chat.now.add(const Duration(minutes: 1)).toIso8601String();
      chat.realtime.emit(threadTopic(dm), 'delivered', {'user_id': ali, 'at': later});
      await settle(tester);
      expect(find.textContaining('· Delivered', findRichText: true), findsOneWidget);
      chat.threads[dm]!.otherReadAt = later;
      chat.realtime.emit(threadTopic(dm), 'read');
      await settle(tester);
      expect(find.textContaining('· Seen', findRichText: true), findsOneWidget);
      expect(find.text('Hello'), findsOneWidget);
    });

    testWidgets('one that fails says so, a tap sends it, and the menu can delete it', (tester) async {
      final chat = FakeChat()..failures['sendMessage'] = FakeChat.offline;
      await pumpChat(tester, chat, at: '/chat/$dm');
      await _send(tester, 'Hello');
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Sending…'), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
      expect(find.text('Not sent. Tap to try again.'), findsOneWidget);
      await expectAccessible(tester);
      await _menu(tester, 'Hello', 'Delete');
      expect(find.text('Hello'), findsNothing);
      await _send(tester, 'Again');
      await tester.pump(const Duration(seconds: 5));
      chat.failures.clear();
      await tester.tap(find.text('Again'));
      await settle(tester);
      expect(chat.sends.single.body, 'Again');
      expect(find.textContaining('· Sent', findRichText: true), findsOneWidget);
    });

    testWidgets('a photo goes with its words, shows its progress, and opens over the screen', (tester) async {
      drawPhotos();
      final chat = FakeChat()..photo = (bytes: Uint8List(8), width: 1200, height: 800);
      await pumpChat(tester, chat, at: '/chat/$dm');
      await tester.tap(find.byTooltip('Add a photo'));
      await settle(tester);
      expect(find.byTooltip('Remove photo'), findsOneWidget);
      final gate = chat.holds['sendMessage'] = Completer<void>();
      await _send(tester, 'The panel');
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      gate.complete();
      await settle(tester);
      expect(chat.sends.single.media.path, isNotEmpty);
      expect(chat.sends.single.body, 'The panel');
      // This phone's own copy is shown: nothing is downloaded.
      expect(chat.named('imageLinks'), isEmpty);
      await tester.tap(find.byType(SkPhoto));
      await settle(tester);
      expect(find.byType(PhotoScreen), findsOneWidget);
      await expectAccessible(tester);
      await tester.tap(find.byTooltip('Close'));
      await settle(tester);
      expect(find.byType(PhotoScreen), findsNothing);
    });

    testWidgets('notifications are offered after the first sent message, once, with a "Not now" that lasts', (tester) async {
      final chat = FakeChat();
      final router = await pumpChat(tester, chat, at: '/chat');
      unawaited(router.push('/chat/$dm'));
      await settle(tester);
      expect(find.text('Get new messages on your phone?'), findsNothing);
      await _send(tester, 'Hello');
      await settle(tester);
      expect(find.text('Get new messages on your phone?'), findsOneWidget);
      await expectAccessible(tester);
      await tester.tap(find.text('Not now'));
      await settle(tester);
      expect(find.text('Get new messages on your phone?'), findsNothing);
      router.pop();
      await settle(tester);
      unawaited(router.push('/chat/$dm'));
      await settle(tester);
      await _send(tester, 'Hello again');
      await settle(tester);
      expect(find.text('Get new messages on your phone?'), findsNothing);
      expect(chat.push.current, PushPermission.notAsked);
    });

    testWidgets('"Turn on" asks the phone', (tester) async {
      final chat = FakeChat();
      await pumpChat(tester, chat, at: '/chat/$dm');
      await _send(tester, 'Hello');
      await settle(tester);
      await tester.tap(find.text('Turn on'));
      await settle(tester);
      expect(chat.push.current, PushPermission.granted);
      expect(find.text('Get new messages on your phone?'), findsNothing);
    });
  });

  group('the composer', () {
    testWidgets('typing is told to the others, and a draft is there when the chat opens again', (tester) async {
      final chat = FakeChat()..put(dm, ali, 'Hi');
      final router = await pumpChat(tester, chat);
      unawaited(router.push('/chat/$dm'));
      await settle(tester);
      await _write(tester, 'Half a th');
      await _write(tester, 'Half a thought');
      expect(chat.realtime.typed, [dm]);
      router.pop();
      await settle(tester);
      expect(find.text('Draft: Half a thought'), findsOneWidget);
      unawaited(router.push('/chat/$dm'));
      await settle(tester);
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, 'Half a thought');
      await tester.tap(find.byTooltip('Send'));
      await settle(tester);
      expect(chat.disk.states['drafts']!['drafts'], isEmpty);
    });

    testWidgets('a swipe replies, and the quote goes to what it answers', (tester) async {
      final chat = FakeChat();
      for (var i = 0; i < 40; i++) {
        chat.put(dm, ali, 'Message number $i');
      }
      final felt = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'HapticFeedback.vibrate') felt.add(call.arguments);
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
      await pumpChat(tester, chat, at: '/chat/$dm');
      await tester.drag(_bubble('Message number 39'), const Offset(30, 0));
      await settle(tester);
      expect(find.text('Replying to Ali Raza'), findsNothing);
      await tester.drag(_bubble('Message number 39'), const Offset(110, 0));
      await settle(tester);
      expect(find.text('Replying to Ali Raza'), findsOneWidget);
      expect(felt, isNotEmpty);
      await expectAccessible(tester);
      await tester.tap(find.byTooltip('Cancel reply'));
      await tester.pump();
      await tester.drag(_bubble('Message number 39'), const Offset(110, 0));
      await settle(tester);
      await _send(tester, 'Agreed');
      await settle(tester);
      expect(chat.sends.single.replyToId, chat.messages[dm]![39].id);
    });

    testWidgets('an edit takes the place of what was being written, and gives it back', (tester) async {
      final chat = FakeChat()..put(dm, me, 'Helo');
      await pumpChat(tester, chat, at: '/chat/$dm');
      await _write(tester, 'Something else');
      await _menu(tester, 'Helo', 'Edit');
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, 'Helo');
      await _write(tester, 'Hello');
      await tester.tap(find.byTooltip('Save changes'));
      await settle(tester);
      expect(chat.named('editMessage').single, 'editMessage Hello');
      expect(find.text('Hello'), findsOneWidget);
      expect(find.textContaining('· edited', findRichText: true), findsOneWidget);
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, 'Something else');
    });

    testWidgets('it stays above the keyboard and grows to a few lines', (tester) async {
      final chat = FakeChat()..put(dm, ali, 'Hi');
      await pumpChat(tester, chat, at: '/chat/$dm');
      final one = tester.getSize(find.byType(TextField)).height;
      await _write(tester, 'a\nb\nc');
      final three = tester.getSize(find.byType(TextField)).height;
      await _write(tester, List.filled(30, 'x').join('\n'));
      final most = tester.getSize(find.byType(TextField)).height;
      expect(one < three && three < most && most < 200, isTrue);
    });
  });

  group('messages', () {
    testWidgets('a double tap gives a heart, and the menu any other emoji', (tester) async {
      final chat = FakeChat()..put(dm, ali, 'Done');
      await pumpChat(tester, chat, at: '/chat/$dm');
      await tester.tap(_bubble('Done'));
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tap(_bubble('Done'));
      await settle(tester);
      expect(chat.named('toggleReaction').single, 'toggleReaction ❤️');
      expect(find.text('❤️ 1'), findsOneWidget);
      await tester.longPress(_bubble('Done'));
      await settle(tester);
      await expectAccessible(tester);
      await tester.tap(find.byTooltip('More reactions'));
      await settle(tester);
      await expectAccessible(tester);
      await tester.enterText(find.byType(TextField).last, 'ab');
      await tester.pump();
      expect(find.text('Enter a single emoji.'), findsOneWidget);
      await tester.enterText(find.byType(TextField).last, '🥭');
      await settle(tester);
      expect(chat.named('toggleReaction').last, 'toggleReaction 🥭');
      expect(find.text('🥭 1'), findsOneWidget);
      expect(find.text('❤️ 1'), findsNothing);
    });

    testWidgets('copy, report with what came before, and delete after asking', (tester) async {
      final chat = FakeChat()
        ..put(dm, ali, 'First')
        ..put(dm, ali, 'Rude')
        ..put(dm, me, 'Mine');
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') copied = (call.arguments as Map<Object?, Object?>)['text'] as String?;
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
      await pumpChat(tester, chat, at: '/chat/$dm');
      await _menu(tester, 'Rude', 'Copy text');
      expect(copied, 'Rude');
      await _menu(tester, 'Rude', 'Report');
      expect(find.text('Report this message'), findsOneWidget);
      expect(find.text('Ali Raza: First'), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await settle(tester);
      await _menu(tester, 'Mine', 'Delete');
      expect(find.text('Delete this message?'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Delete'));
      await settle(tester);
      expect(find.text('Mine'), findsNothing);
      expect(find.text('Message deleted'), findsOneWidget);
    });

    testWidgets('only what fits a message is offered', (tester) async {
      final chat = FakeChat()..put(dm, ali, 'Theirs');
      await pumpChat(tester, chat, at: '/chat/$dm');
      await tester.longPress(_bubble('Theirs'));
      await settle(tester);
      for (final (label, shown) in [('Reply', true), ('Copy text', true), ('Report', true), ('Edit', false), ('Delete', false), ('Pin for everyone', false)]) {
        expect(find.text(label), shown ? findsOneWidget : findsNothing, reason: label);
      }
    });

    testWidgets("a shared post opens, and one the reader can't see says so; links and photos open", (tester) async {
      drawPhotos();
      final chat = _room()..put(room, sara, '', change: (m) => m
        ..shared = true
        ..sharedPostId = uid(701));
      final router = await pumpChat(tester, chat, at: '/chat/$room');
      expect(find.text("This post isn't available"), findsOneWidget);
      // Both posts were asked for together.
      expect(chat.named('postCards').single, 'postCards 2');
      await tester.tap(find.textContaining('We are testing our solar dryer'));
      await settle(tester);
      expect(router.state.uri.path, '/post/${uid(700)}');
      router.pop();
      await settle(tester);
      await tester.ensureVisible(find.text('A solar dryer for apricots'));
      await tester.pump();
      await tester.tap(find.text('A solar dryer for apricots'));
      await settle(tester);
      expect(chat.web.opened, ['https://example.com/dryer']);
    });
  });

  group('moving', () {
    testWidgets('a long chat builds only what is near the screen, and older messages come as one scrolls', (tester) async {
      final chat = FakeChat();
      for (var i = 0; i < 3000; i++) {
        chat.put(dm, i.isEven ? ali : me, 'Message number $i');
      }
      await pumpChat(tester, chat, at: '/chat/$dm');
      expect(find.text('Message number 2999'), findsOneWidget);
      expect(find.byType(MessageBubble).evaluate().length, lessThan(60));
      for (var i = 0; i < 12; i++) {
        await tester.drag(find.byType(CustomScrollView), const Offset(0, 700));
        await settle(tester);
      }
      expect(find.text('Message number 2999'), findsNothing);
      expect(find.byType(MessageBubble).evaluate().length, lessThan(80));
      expect(chat.named('threadMessages').length, greaterThan(2));
      // Nothing that arrives moves what is being read; it is counted instead.
      final reading = find.byType(MessageBubble).evaluate().map((e) => (e.widget as MessageBubble).row.message.body).firstWhere((body) => find.text(body).hitTestable().evaluate().isNotEmpty);
      final place = tester.getTopLeft(find.text(reading));
      chat
        ..receive(dm, ali, 'News')
        ..receive(dm, ali, 'More news');
      await settle(tester);
      expect(tester.getTopLeft(find.text(reading)), place);
      expect(find.byTooltip('Go to the newest message, 2 new'), findsOneWidget);
      await expectAccessible(tester);
      await tester.tap(find.byTooltip('Go to the newest message, 2 new'));
      await settle(tester);
      expect(find.text('More news').hitTestable(), findsOneWidget);
      expect(find.byTooltip('Go to the newest message'), findsNothing);
    });

    testWidgets('at the newest message, new ones come into view by themselves; so does my own from anywhere', (tester) async {
      final chat = FakeChat();
      for (var i = 0; i < 40; i++) {
        chat.put(dm, ali, 'Message number $i');
      }
      await pumpChat(tester, chat, at: '/chat/$dm');
      for (var i = 0; i < 5; i++) {
        chat.receive(dm, ali, 'New $i');
        await settle(tester);
        expect(find.text('New $i').hitTestable(), findsOneWidget);
      }
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 900));
      await settle(tester);
      expect(find.text('New 4').hitTestable(), findsNothing);
      await _send(tester, 'My answer');
      await settle(tester);
      expect(find.text('My answer').hitTestable(), findsOneWidget);
    });

    testWidgets('what was new is marked, and one press goes to the first of it', (tester) async {
      final chat = FakeChat();
      for (var i = 0; i < 100; i++) {
        chat.put(dm, me, 'Mine $i');
      }
      for (var i = 0; i < 70; i++) {
        chat.put(dm, ali, 'New $i');
      }
      await pumpChat(tester, chat, at: '/chat/$dm');
      expect(find.text('New 69').hitTestable(), findsOneWidget);
      await tester.tap(find.widgetWithText(SkButton, '70 new messages'));
      await settle(tester);
      expect(find.widgetWithText(SkButton, '70 new messages'), findsNothing);
      expect(find.text('New 0').hitTestable(), findsOneWidget);
      expect(find.text('70 new messages').hitTestable(), findsOneWidget);
      expect(tester.getTopLeft(find.text('70 new messages')).dy, lessThan(tester.getTopLeft(find.text('New 0')).dy));
    });

    testWidgets('there is nothing to jump to when the first new message is already in view', (tester) async {
      final chat = FakeChat()..put(dm, ali, 'Hi');
      await pumpChat(tester, chat, at: '/chat/$dm');
      expect(find.text('1 new message'), findsOneWidget);
      expect(find.widgetWithText(SkButton, '1 new message'), findsNothing);
    });

    testWidgets('a search result opens the chat there, and what follows it is read on the way down', (tester) async {
      final chat = FakeChat();
      final all = [for (var i = 0; i < 600; i++) chat.put(dm, ali, 'Message number $i')];
      final hit = all[100];
      await pumpChat(tester, chat, at: Uri(path: '/chat/$dm', queryParameters: {'message': hit.id, 'at': hit.createdAt}).toString());
      await settle(tester);
      expect(find.text('Message number 100').hitTestable(), findsOneWidget);
      for (var i = 0; i < 6; i++) {
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
        await settle(tester);
      }
      final shown = [for (final e in find.byType(MessageBubble).evaluate()) int.parse((e.widget as MessageBubble).row.message.body.split(' ').last)]..sort();
      expect(shown.last, greaterThan(130));
      // In one piece: nothing was skipped over.
      expect(shown, [for (var n = shown.first; n <= shown.last; n++) n]);
    });

    testWidgets('searching inside the chat goes to the message', (tester) async {
      final chat = FakeChat();
      for (var i = 0; i < 80; i++) {
        chat.put(dm, ali, i == 10 ? 'The mango one' : 'Message number $i');
      }
      await pumpChat(tester, chat, at: '/chat/$dm');
      await tester.tap(find.byTooltip('More about this chat'));
      await settle(tester);
      await tester.tap(find.text('Search this chat'));
      await settle(tester);
      await tester.enterText(find.byType(TextField).last, 'mango');
      await settle(tester);
      await expectAccessible(tester);
      await tester.tap(find.widgetWithText(ListTile, 'The mango one'));
      await settle(tester);
      expect(find.text('The mango one').hitTestable(), findsOneWidget);
    });
  });

  group('states', () {
    testWidgets('a pin leads to its message, and a mute lasts as long as was chosen', (tester) async {
      drawPhotos();
      final chat = _room();
      await pumpChat(tester, chat, at: '/chat/$room');
      expect(find.text('4 members'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Pinned message. Ali Raza: The panel arrived this morning'));
      await settle(tester);
      expect(_bubble('The panel arrived this morning').hitTestable(), findsOneWidget);
      await tester.tap(find.byTooltip('More about this chat'));
      await settle(tester);
      await tester.tap(find.text('Mute'));
      await settle(tester);
      await tester.tap(find.text('Until I turn it back on'));
      await settle(tester);
      expect(chat.named('muteThread').single, 'muteThread 8760');
    });

    testWidgets('an outgoing request takes one text message, then waits', (tester) async {
      final chat = FakeChat();
      chat.threads[dm]!.requestState = 'pending';
      await pumpChat(tester, chat, at: '/chat/$dm');
      expect(find.byTooltip('Add a photo'), findsNothing);
      expect(find.text('You can send Ali Raza one text message until they accept.'), findsOneWidget);
      await _send(tester, 'Hello');
      await settle(tester);
      expect(find.byType(TextField), findsNothing);
      expect(find.text('Your message request was sent. You can write again once Ali Raza accepts it.'), findsOneWidget);
      chat.threads[dm]!.requestState = 'accepted';
      chat.realtime.emit(threadTopic(dm), 'request.accepted', {'user_id': ali});
      await settle(tester);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.byTooltip('Add a photo'), findsOneWidget);
    });

    testWidgets('an incoming request is answered before anything is written', (tester) async {
      final chat = FakeChat();
      chat.threads[dm]!
        ..requestState = 'pending'
        ..requestIncoming = true;
      chat.put(dm, ali, 'Hello');
      await pumpChat(tester, chat, at: '/chat/$dm');
      expect(find.byType(TextField), findsNothing);
      expect(chat.named('markThreadRead'), isEmpty);
      await expectAccessible(tester);
      await tester.tap(find.text('Accept'));
      await settle(tester);
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('a deleted partner and a finished event chat can only be read', (tester) async {
      final chat = FakeChat()..put(dm, ali, 'Bye');
      chat.people[dm]!.remove(ali);
      chat.threads[dm]!
        ..title = 'Deleted account'
        ..username = ''
        ..otherId = '';
      final router = await pumpChat(tester, chat, at: '/chat/$dm');
      expect(find.textContaining('This account was deleted.'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      chat
        ..addThread(pb.Thread(id: eventChat, type: 'event', title: 'Robotics night', eventId: uid(500), readOnlyAfter: '2025-01-01T00:00:00Z'), {sara: 'Sara Malik'})
        ..put(eventChat, sara, 'Thanks for coming');
      unawaited(router.push('/chat/$eventChat'));
      await settle(tester);
      expect(find.textContaining('became read-only 7 days after'), findsOneWidget);
      expect(find.text('Thanks for coming'), findsOneWidget);
      await tester.longPress(_bubble('Thanks for coming'));
      await settle(tester);
      expect(find.text('Reply'), findsNothing);
    });

    testWidgets('an event chat can be left after asking, and the registration stays', (tester) async {
      final chat = FakeChat()..addThread(pb.Thread(id: eventChat, type: 'event', title: 'Robotics night', eventId: uid(500)), {sara: 'Sara Malik'});
      final router = await pumpChat(tester, chat);
      unawaited(router.push('/chat/$eventChat'));
      await settle(tester);
      await tester.tap(find.byTooltip('More about this chat'));
      await settle(tester);
      await tester.tap(find.text('Leave this chat'));
      await settle(tester);
      await tester.tap(find.widgetWithText(TextButton, 'Leave'));
      await settle(tester);
      expect(chat.named('leaveThread'), hasLength(1));
      expect(router.state.uri.path, '/chat');
      expect(find.text('You left the chat. Your registration stays active.'), findsOneWidget);
    });

    testWidgets("a chat that isn't theirs, one closed while writing, and one that can't load", (tester) async {
      final chat = FakeChat()..put(dm, ali, 'Hi');
      final router = await pumpChat(tester, chat, at: '/chat/${uid(999)}');
      expect(find.text("This chat isn't available"), findsOneWidget);
      await tester.tap(find.text('Back to your chats'));
      await settle(tester);
      expect(router.state.uri.path, '/chat');
      unawaited(router.push('/chat/$dm'));
      await settle(tester);
      // Blocked, as the server puts it.
      chat.failures['sendMessage'] = fakeRefusal('messaging', 'conversation_closed');
      chat.threads.remove(dm);
      await _send(tester, 'Hello?');
      await settle(tester);
      expect(find.text("This chat isn't available"), findsOneWidget);
    });

    testWidgets('a first read that fails can be tried again', (tester) async {
      final chat = FakeChat()
        ..put(dm, ali, 'Hi')
        ..failures['getThread'] = FakeChat.offline;
      await pumpChat(tester, chat, at: '/chat/$dm');
      expect(find.text('Something went wrong'), findsOneWidget);
      chat.failures.clear();
      await tester.tap(find.text('Try again'));
      await settle(tester);
      expect(find.text('Hi'), findsOneWidget);
    });

    testWidgets('the chat on screen gets no push; one under another page, or behind the app, does', (tester) async {
      final chat = FakeChat()
        ..addRoom()
        ..put(dm, ali, 'Hi')
        ..put(room, ali, 'Hello all');
      final router = await pumpChat(tester, chat);
      unawaited(router.push('/chat/$dm'));
      await settle(tester);
      expect((chat.push.visibleThread, chat.push.cleared.last), (dm, dm));
      unawaited(router.push('/chat/$room'));
      await settle(tester);
      expect(chat.push.visibleThread, room);
      router.pop();
      await settle(tester);
      expect(chat.push.visibleThread, dm);
      unawaited(router.push('/post/x'));
      await settle(tester);
      expect(chat.push.visibleThread, isNull);
      router.pop();
      await settle(tester);
      for (final state in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      expect(chat.push.visibleThread, isNull);
      for (final state in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      expect(chat.push.visibleThread, dm);
      router.pop();
      await settle(tester);
      expect(chat.push.visibleThread, isNull);
    });

    testWidgets('typing and presence show under the name', (tester) async {
      final chat = FakeChat()..put(dm, ali, 'Hi');
      await pumpChat(tester, chat, at: '/chat/$dm');
      chat.realtime.emitPresence({ali: const Presence(online: true)});
      await tester.pump();
      await tester.pump();
      expect(find.text('Online'), findsOneWidget);
      chat.realtime.emit(threadTopic(dm), 'typing', {'user_id': ali});
      await tester.pump();
      await tester.pump();
      expect(find.text('typing…'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pump();
      expect(find.text('Online'), findsOneWidget);
    });

    testWidgets('every kind of message fits at the largest text size and can be reached by TalkBack', (tester) async {
      drawPhotos();
      final chat = _room();
      await pumpChat(tester, chat, at: '/chat/$room', textScale: 1.3);
      expect(tester.takeException(), isNull);
      await expectAccessible(tester);
      final handle = tester.ensureSemantics();
      expect(find.bySemanticsLabel(RegExp(r'^You\. I will bring the tools\. .*Sent$')), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp(r'^Usman Tariq\. Message deleted')), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp(r'^Sara Malik\. Photo\.')), findsOneWidget);
      handle.dispose();
    });
  });

  late FakeChat chat;
  void golden(String description, String name, String thread, FakeChat Function() make, {Future<void> Function(WidgetTester tester)? then}) => goldenTest(
    description,
    name,
    () => ConversationScreen(threadId: thread),
    overrides: () {
      drawPhotos();
      chat = make();
      chat.realtime.connect().ignore();
      return chat.overrides;
    },
    settle: (tester) async {
      await settle(tester);
      await then?.call(tester);
    },
  );

  golden('a room, with every kind of message', 'conversation_room', room, _room);

  golden(
    'a DM: new messages, a failed one, and a reply being written',
    'conversation_dm',
    dm,
    () {
      final chat = FakeChat(now: _long)
        ..put(dm, me, 'Are you coming to the workshop?')
        ..put(dm, ali, 'Yes! After class', change: (m) => m.reactions.add(pb.Reaction(emoji: '👍', count: 1, mine: true)))
        ..put(dm, ali, 'Shall I bring the laptop?')
        ..failures['sendMessage'] = FakeChat.offline;
      return chat;
    },
    then: (tester) async {
      chat.realtime.emitPresence({ali: const Presence(online: true)});
      await tester.drag(_bubble('Shall I bring'), const Offset(110, 0));
      await settle(tester);
      await _send(tester, 'Please do');
      await tester.pump(const Duration(seconds: 5));
      await tester.drag(_bubble('Shall I bring'), const Offset(110, 0));
      await settle(tester);
      await _write(tester, 'And the charger');
      tester.testTextInput.hide();
      FocusManager.instance.primaryFocus?.unfocus();
      await settle(tester);
    },
  );

  golden('a request to answer', 'conversation_request', dm, () {
    final chat = FakeChat(now: _long);
    chat.threads[dm]!
      ..requestState = 'pending'
      ..requestIncoming = true;
    return chat..put(dm, ali, 'Hello, I saw your solar dryer. Can I join the team?');
  });

  golden('the menu', 'conversation_menu', dm, () => FakeChat(now: _long)..put(dm, me, 'Are you coming to the workshop?'), then: (tester) async {
    await tester.longPress(_bubble('Are you coming'));
    await settle(tester);
  });
}
