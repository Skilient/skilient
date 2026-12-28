import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/core/fakes/fakes.dart';
import 'package:skilient/gen/skilient/content/v1/content.pb.dart' show Media;

import 'support.dart';

void main() {
  FakePosts withComments({bool mine = false}) => FakePosts([card(1, mine: mine, comments: 3)])
    ..comments = [
      comment(11, 'The PDF from Civil has two columns, does it cope?', author: 'Sana Tariq', username: 'sana', pinned: true),
      comment(12, 'It does now. Two of us sat with it on Friday.', parent: 11, author: 'Hira Malik', username: 'hira'),
      comment(13, 'Sending this to my batch', mine: true),
      comment(14, 'gone', deleted: true),
    ];
  final address = '/post/${id(1)}';

  screenStates('a post with its comments', 'post', () => Phone(api: withComments().register), address);
  screenStates(
    'replying',
    'post_reply',
    () => Phone(api: withComments().register),
    address,
    then: (tester) async {
      await tester.ensureVisible(find.text('Reply').first);
      await tester.tap(find.text('Reply').first);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Thanks @s');
      await tester.pumpAndSettle();
    },
  );
  screenStates('a post that is not there', 'post_gone', () => Phone(api: FakePosts().register), address);
  screenStates('a post that did not load', 'post_error', () => Phone(api: (FakePosts([card(1)])..failures['postCards'] = FakePosts.offline).register), address);

  Finder box() => find.byType(TextField);

  testWidgets('a comment is sent once, though its first answer was lost', (tester) async {
    final posts = FakePosts([card(1)]);
    await Phone(api: posts.register).open(tester, address);
    expect(find.text('No comments yet. Start the conversation.'), findsOneWidget);
    posts.lost.add('addComment');
    await tester.enterText(box(), '  Well done  ');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Comment'));
    await tester.pumpAndSettle();
    expect(find.textContaining("You're offline."), findsOneWidget);
    expect(find.text('  Well done  '), findsOneWidget, reason: 'the words are still there to send again');
    await tester.tap(find.byTooltip('Comment'));
    await tester.pumpAndSettle();
    expect(posts.named('addComment'), ['addComment Well done']);
    expect(find.text('1 comment'), findsOneWidget);
    expect(find.text('Comment added.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('replies go one level deep, with friends and the people in the thread to mention', (tester) async {
    final posts = withComments();
    await Phone(api: posts.register).open(tester, address);
    // The reply under the first comment has no Reply of its own.
    expect(find.text('Reply'), findsNWidgets(2));
    await tester.ensureVisible(find.text('Reply').first);
    await tester.tap(find.text('Reply').first);
    await tester.pumpAndSettle();
    expect(find.text('Replying to Sana Tariq'), findsOneWidget);
    await tester.enterText(box(), 'Ask @hi');
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('@hira'));
    await tester.pumpAndSettle();
    expect(find.text('Ask @hira '), findsOneWidget);
    await tester.tap(find.byTooltip('Reply'));
    await tester.pumpAndSettle();
    expect(posts.named('addComment'), ['addComment Ask @hira under 11']);
    expect(find.textContaining('Replying to'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets("the post's author pins, and comments are deleted after asking", (tester) async {
    final posts = withComments(mine: true);
    await Phone(api: posts.register).open(tester, address);
    await tester.ensureVisible(find.text('Unpin'));
    await tester.tap(find.text('Unpin'));
    await tester.pumpAndSettle();
    expect(posts.named('pinComment'), ['pinComment false']);
    await tester.ensureVisible(find.text('Delete').last);
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete comment'));
    await tester.pumpAndSettle();
    expect(posts.named('deleteComment'), hasLength(1));
    expect(find.text('Comment deleted'), findsWidgets);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a refused comment says why', (tester) async {
    final posts = FakePosts([card(1)])..failures['addComment'] = fakeRefusal('content', 'comment_rate_limited');
    await Phone(api: posts.register).open(tester, address);
    await tester.enterText(box(), 'Again');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Comment'));
    await tester.pumpAndSettle();
    expect(find.text('Wait 10 seconds between comments.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the comment box stays above the keyboard', (tester) async {
    await Phone(api: withComments().register).open(tester, address);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();
    expect(tester.getBottomLeft(box()).dy, lessThanOrEqualTo(844 - 300));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a post opened for its comments starts there', (tester) async {
    final posts = FakePosts([card(1, body: 'A long story.\n' * 60)])..comments = [for (var i = 0; i < 12; i++) comment(20 + i, 'Comment number $i')];
    await Phone(api: posts.register).open(tester, '$address#comments');
    expect(tester.getTopLeft(find.text('12 comments')).dy, lessThan(200));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('deleting your post goes back', (tester) async {
    final posts = FakePosts([card(1, mine: true)]);
    final phone = Phone(api: posts.register);
    await phone.open(tester, '/feed');
    phone.router.push(address).ignore();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('More for this post').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(phone.location, '/feed');
    expect(find.text('Post deleted.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  group('photos', () {
    FakePosts photos() => FakePosts([
      card(
        1,
        comments: 2,
        media: [
          Media(path: 'user/a.webp', width: 1200, height: 800),
          Media(path: 'user/b.webp', width: 900, height: 1200),
        ],
      ),
    ]);

    screenStates('a photo', 'photo', () => Phone(api: photos().register), '$address/photo/1');

    testWidgets('are swiped between, each with its own description', (tester) async {
      final phone = Phone(api: photos().register);
      await phone.open(tester, '$address/photo/1');
      await settlePictures(tester);
      expect(find.bySemanticsLabel("Photo from Hira Malik's post, photo 1 of 2"), findsOneWidget);
      await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
      await tester.pumpAndSettle();
      expect(find.text('2 / 2'), findsOneWidget);
      expect(find.bySemanticsLabel("Photo from Hira Malik's post, photo 2 of 2"), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('zoom on a double tap, and are not swiped away while zoomed', (tester) async {
      await Phone(api: photos().register).open(tester, '$address/photo/1');
      await settlePictures(tester);
      final viewer = find.byType(InteractiveViewer);
      double zoom() => tester.widget<InteractiveViewer>(viewer).transformationController!.value.getMaxScaleOnAxis();
      Future<void> doubleTap() async {
        await tester.tap(viewer);
        await tester.pump(const Duration(milliseconds: 60));
        await tester.tap(viewer);
        await tester.pumpAndSettle();
      }

      await doubleTap();
      expect(zoom(), 2.5);
      await tester.fling(viewer, const Offset(-200, 0), 1000);
      await tester.pumpAndSettle();
      expect(find.text('1 / 2'), findsOneWidget);
      await doubleTap();
      expect(zoom(), 1);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('zoom with a pinch', (tester) async {
      await Phone(api: photos().register).open(tester, '$address/photo/1');
      await settlePictures(tester);
      final viewer = find.byType(InteractiveViewer);
      final one = await tester.startGesture(tester.getCenter(viewer) - const Offset(20, 0));
      final two = await tester.startGesture(tester.getCenter(viewer) + const Offset(20, 0));
      await tester.pump();
      for (var i = 0; i < 5; i++) {
        await one.moveBy(const Offset(-12, 0));
        await two.moveBy(const Offset(12, 0));
        await tester.pump();
      }
      await one.up();
      await two.up();
      await tester.pumpAndSettle();
      expect(tester.widget<InteractiveViewer>(viewer).transformationController!.value.getMaxScaleOnAxis(), greaterThan(1.5));
      expect(find.text('1 / 2'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('close when dragged down far enough, and settle back when not', (tester) async {
      final phone = Phone(api: photos().register);
      await phone.open(tester, '/feed');
      phone.router.push('$address/photo/2').ignore();
      await tester.pumpAndSettle();
      await tester.timedDrag(find.byType(PageView), const Offset(0, 60), const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      expect(phone.location, '$address/photo/2');
      await tester.timedDrag(find.byType(PageView), const Offset(0, 200), const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      expect(phone.location, '/feed');
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('lead to the comments, and back to the post they came from', (tester) async {
      final phone = Phone(api: photos().register);
      await phone.open(tester, '/feed');
      phone.router.push('$address/photo/1').ignore();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Comments (2)'));
      await tester.pumpAndSettle();
      expect(phone.location, '$address#comments');
      phone.router.pop();
      await tester.pumpAndSettle();
      expect(phone.location, '/feed');
      await tester.pumpWidget(const SizedBox());
    });
  });
}
