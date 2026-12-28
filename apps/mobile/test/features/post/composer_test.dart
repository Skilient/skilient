import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/fakes/fakes.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/post/composer.dart';

import '../auth/support.dart' show field;
import '../onboarding/support.dart' show orangePng;
import 'support.dart';

/// A gallery with as many pictures as are asked for.
Override gallery([List<int>? asked]) => pickPostImagesProvider.overrideWithValue((room) async {
  asked?.add(room);
  return [for (var i = 0; i < (room > 2 ? 2 : room); i++) Uint8List.fromList(orangePng)];
});

const draftPlace = 'post_draft_$fakeUserId';

void main() {
  screenStates('a new post', 'composer', () => Phone(api: FakePosts().register), '/post/new');
  screenStates(
    'a post with photos',
    'composer_photos',
    () => Phone(api: FakePosts().register, overrides: [gallery()]),
    '/post/new',
    then: (tester) async {
      await tester.enterText(field("What's on your mind?"), 'Demo day, all three rooms.');
      await tester.tap(find.text('Add photos'));
      await tester.pumpAndSettle();
    },
  );
  screenStates(
    'a poll',
    'composer_poll',
    () => Phone(api: FakePosts().register),
    '/post/new',
    then: (tester) async {
      await tester.tap(find.text('Poll'));
      await tester.pumpAndSettle();
      await tester.enterText(field('Question'), 'Where should the study group meet?');
      await tester.enterText(field('Option 1'), 'Main library');
      await tester.pumpAndSettle();
    },
  );

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  final postButton = find.widgetWithText(SkButton, 'Post');
  bool canPost(WidgetTester tester) => tester.widget<SkButton>(postButton).onPressed != null;

  testWidgets('a post whose answer was lost is made once, and is then at the top of its feed', (tester) async {
    final posts = FakePosts([card(1)]);
    final phone = Phone(api: posts.register);
    await phone.open(tester, '/feed');
    await tester.tap(find.byTooltip('Write a post'));
    await tester.pumpAndSettle();
    expect(canPost(tester), isFalse);
    expect(find.text('Write something or add a photo to post.'), findsOneWidget);
    await tester.enterText(field("What's on your mind?"), ' Shipped it. ');
    await tester.pumpAndSettle();
    posts.lost.add('createPost');
    await tap(tester, postButton);
    expect(find.textContaining('Your draft is still here.'), findsOneWidget);
    await tap(tester, postButton);
    expect(posts.named('createPost'), ['createPost general university Shipped it.']);
    expect(phone.location, '/feed');
    expect(find.text('Posted.'), findsOneWidget);
    expect(tester.getTopLeft(find.text('Shipped it.', findRichText: true)).dy, lessThan(tester.getTopLeft(find.text('Hira Malik')).dy));
    expect(phone.drafts.kept, isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('changed words are a new post, not a retry the service would refuse', (tester) async {
    final posts = FakePosts()..failures['createPost'] = FakePosts.offline;
    await Phone(api: posts.register).open(tester, '/post/new');
    await tester.enterText(field("What's on your mind?"), 'First');
    await tester.pumpAndSettle();
    await tap(tester, postButton);
    posts.failures.clear();
    await tester.enterText(field("What's on your mind?"), 'Second');
    await tester.pumpAndSettle();
    await tap(tester, postButton);
    expect(posts.named('createPost').last, 'createPost general university Second');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the draft is kept when the screen closes, and after the app does', (tester) async {
    final posts = FakePosts([card(1)]);
    final phone = Phone(api: posts.register);
    await phone.open(tester, '/feed');
    await tester.tap(find.byTooltip('Write a post'));
    await tester.pumpAndSettle();
    await tap(tester, find.text('Poll'));
    await tester.enterText(field('Question'), 'Where?');
    await tester.enterText(field('Option 1'), 'Library');
    await tap(tester, find.text('Global').last);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(jsonDecode(phone.drafts.kept[draftPlace]!), {
      'poll': true,
      'global': true,
      'body': 'Where?',
      'options': ['Library', ''],
      'days': 3,
    });
    // Another start of the app, with the same phone storage.
    final again = Phone(api: posts.register);
    again.drafts.kept.addAll(phone.drafts.kept);
    await again.open(tester, '/post/new');
    expect(find.text('Where?'), findsOneWidget);
    expect(find.text('Library'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('photos go up as they are chosen, and one that fails can be sent again', (tester) async {
    final posts = FakePosts();
    final asked = <int>[];
    final phone = Phone(api: posts.register, overrides: [gallery(asked)]);
    await phone.open(tester, '/post/new');
    phone.uploader.failure = const ApiFailure(kind: FailureKind.offline, message: ApiFailure.offlineMessage);
    await tap(tester, find.text('Add photos'));
    expect(find.text(ApiFailure.offlineMessage), findsNWidgets(2));
    expect(find.text("A photo didn't upload. Try it again or remove it."), findsOneWidget);
    expect(canPost(tester), isFalse);
    phone.uploader.failure = null;
    await tap(tester, find.byTooltip('Upload photo 1 again'));
    await tap(tester, find.byTooltip('Remove photo 2'));
    expect(canPost(tester), isTrue);
    await tap(tester, find.text('Add photos (1/4)'));
    await tap(tester, find.text('Add photos (3/4)'));
    expect(asked, [4, 3, 1]);
    expect(find.text('Max 4 photos'), findsOneWidget);
    await tap(tester, postButton);
    expect(posts.named('createPost').single.split('+'), hasLength(4));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a poll has two to four options and closes in one to seven days', (tester) async {
    final posts = FakePosts();
    await Phone(api: posts.register).open(tester, '/post/new');
    await tap(tester, find.text('Poll'));
    expect(find.text('Add a question and at least 2 options to post.'), findsOneWidget);
    await tester.enterText(field('Question'), 'Where?');
    await tester.enterText(field('Option 1'), 'Library');
    await tester.enterText(field('Option 2'), 'Gym');
    await tap(tester, find.text('Add an option'));
    await tester.enterText(field('Option 3'), 'Cafe');
    await tap(tester, find.text('Add an option'));
    expect(find.text('Add an option'), findsNothing);
    await tap(tester, find.byTooltip('Remove option 2'));
    expect(find.text('Cafe'), findsOneWidget);
    await tap(tester, postButton);
    expect(posts.named('createPost'), ['createPost poll university Where? Library|Cafe']);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a graduate posts to everyone, and other kinds open the website', (tester) async {
    final phone = Phone(api: FakePosts().register, gate: {...fakeGate(), 'status': 'graduate'});
    await phone.open(tester, '/post/new');
    expect(find.textContaining('Graduates post to the Global Feed'), findsOneWidget);
    await tap(tester, find.text('University'));
    expect(find.textContaining('Graduates post to the Global Feed'), findsOneWidget);
    await tap(tester, find.text('Host an event'));
    await tap(tester, find.text('Post as a society'));
    expect(phone.web.opened, ['/events/new', '/feed']);
    await tester.pumpWidget(const SizedBox());
  });
}
