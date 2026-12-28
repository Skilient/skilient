import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/core/fakes/fakes.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/gen/skilient/messaging/v1/messaging.pb.dart';

import '../../support/pump.dart';
import '../auth/support.dart' show field;
import 'support.dart';

void main() {
  Future<(FakePosts, Phone)> open(WidgetTester tester, {FakePosts? posts}) async {
    posts ??= FakePosts([card(1)]);
    final phone = Phone(api: posts.register);
    await phone.open(tester, '/feed');
    await tester.tap(find.text('Share'));
    await tester.pumpAndSettle();
    return (posts, phone);
  }

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  screenStates(
    'the share sheet',
    'share',
    () => Phone(api: FakePosts([card(1)]).register),
    '/feed',
    then: (tester) async {
      await tester.tap(find.text('Share'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Campus Rides'));
      await tester.pumpAndSettle();
    },
  );

  testWidgets('goes to the chats picked with a note, and can be taken back for 15 seconds', (tester) async {
    final (posts, _) = await open(tester);
    expect(tester.widget<SkButton>(find.widgetWithText(SkButton, 'Send')).onPressed, isNull);
    await tap(tester, find.text('Hira Malik').last);
    await tap(tester, find.text('Campus Rides'));
    expect(find.text('2/5 picked'), findsOneWidget);
    await tester.enterText(field('Add a note (optional)'), ' For Friday ');
    await tap(tester, find.text('Send'));
    expect(posts.named('sharePost'), ['sharePost t1+t2 For Friday']);
    expect(find.text('Sent to Hira Malik and Campus Rides'), findsOneWidget);
    await tester.pump(const Duration(seconds: 13));
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(posts.named('undoShare'), ['undoShare message-t1+message-t2']);
    expect(find.text('Share taken back.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Undo goes away once it no longer works', (tester) async {
    await open(tester);
    await tap(tester, find.text('Campus Rides'));
    await tap(tester, find.text('Send'));
    await tester.pump(const Duration(seconds: 16));
    await tester.pumpAndSettle();
    expect(find.text('Undo'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a share whose answer was lost is sent once', (tester) async {
    final (posts, _) = await open(tester);
    posts.lost.add('sharePost');
    await tap(tester, find.text('Campus Rides'));
    await tap(tester, find.text('Send'));
    expect(find.textContaining("You're offline."), findsOneWidget);
    await tap(tester, find.text('Send'));
    expect(posts.named('sharePost'), hasLength(1));
    expect(find.text('Sent to Campus Rides'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('takes five chats and no more, and searches them', (tester) async {
    final posts = FakePosts([card(1)])..chats = [for (var i = 1; i <= 7; i++) ShareTargetsResponse_Target(id: 't$i', type: 'dm', title: 'Friend $i')];
    await open(tester, posts: posts);
    for (var i = 1; i <= 5; i++) {
      await tap(tester, find.text('Friend $i'));
    }
    expect(find.text('5/5 picked'), findsOneWidget);
    await tap(tester, find.text('Friend 6'));
    expect(find.text('5/5 picked'), findsOneWidget);
    await tester.enterText(field('Search your chats'), 'friend 7');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('Friend 7'), findsOneWidget);
    expect(find.text('Friend 2'), findsNothing);
    expect(posts.named('shareTargets').last, 'shareTargets friend 7');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets("copies the link, and hands it to Android's own sheet", (tester) async {
    final copied = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied.add((call.arguments as Map<Object?, Object?>)['text']);
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    final (_, phone) = await open(tester);
    await tap(tester, find.text('Share outside Skilient'));
    expect(phone.sharedOutside, [Uri.parse('$webHost/post/${id(1)}')]);
    await tap(tester, find.text('Copy link'));
    expect(copied, ['$webHost/post/${id(1)}']);
    expect(find.text('Link copied'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('says why the chats are missing, and why a share was refused', (tester) async {
    final posts = FakePosts([card(1)])..failures['shareTargets'] = FakePosts.offline;
    await open(tester, posts: posts);
    expect(find.text("Couldn't load your chats"), findsOneWidget);
    posts.failures.clear();
    await tap(tester, find.text('Try again'));
    posts.failures['sharePost'] = fakeRefusal('messaging', 'share_unavailable');
    await tap(tester, find.text('Campus Rides'));
    await tap(tester, find.text('Send'));
    expect(find.text('Share to a chat'), findsOneWidget);
    expect(find.text('Sent to Campus Rides'), findsNothing);
    await expectAccessible(tester);
    await tester.pumpWidget(const SizedBox());
  });
}
