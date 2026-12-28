import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/core/fakes/fakes.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/gen/skilient/content/v1/content.pb.dart';

import 'support.dart';

/// Every kind of card, on its own at the top of the feed.
void main() {
  /// The one post's card, seen long enough for its survey question to show.
  void cardStates(String name, String golden, PostCard post, {void Function(FakePosts posts)? also}) {
    Phone phone() {
      final posts = FakePosts([post]);
      also?.call(posts);
      return Phone(api: posts.register);
    }

    screenStates(name, golden, phone, '/feed', then: (tester) => tester.pump(const Duration(seconds: 2)));
  }

  const photo = [(1200, 800), (900, 1200), (1000, 1000), (1200, 700)];
  List<Media> photos(int n) => [for (var i = 0; i < n; i++) Media(path: 'user/$i.webp', width: photo[i].$1, height: photo[i].$2)];

  cardStates(
    'words with a link, a tier and a survey question',
    'card_text',
    card(1, body: 'We wrote up how the parser works: https://example.com/parser. Tell me what breaks.', comments: 3),
    also: (p) => p.surveys[id(1)] = question(1, informative: 4),
  );
  cardStates('an answered survey', 'card_answered', card(1), also: (p) => p.surveys[id(1)] = question(1, answer: 'yes', canChange: true, informative: 12));
  cardStates('one photo', 'card_photo', card(1, body: 'Demo day.', media: photos(1)));
  cardStates('three photos', 'card_photos_3', card(1, body: 'Demo day, all three rooms.', media: photos(3), global: true));
  cardStates('four photos', 'card_photos_4', card(1, body: '', media: photos(4)));
  cardStates('an open poll', 'card_poll', card(1, type: 'poll', body: 'Where should the study group meet?', poll: openPoll()));
  cardStates('a poll after voting', 'card_poll_voted', card(1, type: 'poll', body: 'Where should the study group meet?', poll: openPoll(myVote: 1)));
  cardStates(
    'an event',
    'card_event',
    card(
      1,
      type: 'event',
      body: 'Ideathon is back.',
      event: someEvent(mine: 'going'),
      society: const {'id': 's1', 'slug': 'ieee-nutech', 'name': 'IEEE NUTECH', 'logo_path': null},
    ),
  );
  cardStates('a venture invite', 'card_invite', card(1, type: 'invite', body: 'We need two more people before the semester starts.', venture: someInvite));
  cardStates('a shipped venture', 'card_shipped', card(1, type: 'shipped', body: '', venture: shippedVenture, global: true));
  cardStates(
    'a pinned announcement',
    'card_announcement',
    card(1, type: 'announcement', body: 'The library is open until 2 am during exams.', author: 'NUTECH', username: '', pinnedUntil: '2026-12-30T00:00:00Z'),
  );
  cardStates(
    'a link preview',
    'card_link',
    card(
      1,
      body: 'https://example.com/a',
      link: PostCard_Link(url: 'https://example.com/a', title: 'How timetables are made', description: 'A long read about rooms and hours.', siteName: 'example.com'),
    ),
  );
  cardStates('your own post', 'card_mine', card(1, mine: true, canEdit: true, editedAt: ago(Duration.zero)), also: (p) => p.surveys.remove(id(1)));

  Future<(FakePosts, Phone)> feed(WidgetTester tester, List<PostCard> cards, {Map<int, SurveyForPostsResponse_Entry> surveys = const {}}) async {
    final posts = FakePosts(cards)..surveys.addAll({for (final MapEntry(:key, :value) in surveys.entries) id(key): value});
    final phone = Phone(api: posts.register);
    await phone.open(tester, '/feed');
    return (posts, phone);
  }

  Future<void> menu(WidgetTester tester, String choice) async {
    await tester.tap(find.byTooltip('More for this post').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(choice));
    await tester.pumpAndSettle();
  }

  testWidgets('nothing on a card likes, reacts, saves, or counts views and shares', (tester) async {
    await feed(tester, [card(1, comments: 2)]);
    for (final word in ['like', 'react', 'save', 'views', 'shares']) {
      expect(find.textContaining(RegExp(word, caseSensitive: false)), findsNothing);
      expect(find.byTooltip(word), findsNothing);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a vote shows at once, and its results once it is in', (tester) async {
    final (posts, _) = await feed(tester, [card(1, type: 'poll', poll: openPoll())]);
    expect(find.textContaining('results after you vote'), findsOneWidget);
    await tester.tap(find.text('Main library'));
    await tester.pump();
    expect(find.textContaining('(your vote)', findRichText: true), findsOneWidget);
    expect(find.text('13 votes · Closes 30 Dec, 14:30'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(posts.named('votePoll'), ['votePoll 1']);
    expect(find.text('62%'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a vote that fails goes back, says why, and is counted once when it is tried again', (tester) async {
    final (posts, _) = await feed(tester, [card(1, type: 'poll', poll: openPoll())]);
    // Carried out, but the answer never came.
    posts.lost.add('votePoll');
    await tester.tap(find.text('Main library'));
    await tester.pumpAndSettle();
    expect(find.textContaining("You're offline."), findsOneWidget);
    expect(find.textContaining('(your vote)', findRichText: true), findsNothing);
    expect(find.text('12 votes · Closes 30 Dec, 14:30 · results after you vote'), findsOneWidget);
    await tester.tap(find.text('Main library'));
    await tester.pumpAndSettle();
    expect(posts.named('votePoll'), hasLength(1));
    expect(find.text('62%'), findsOneWidget);
    expect(find.textContaining("You're offline."), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('an RSVP moves the counts at once, clears when pressed again, and goes back when it fails', (tester) async {
    final (posts, _) = await feed(tester, [card(1, type: 'event', event: someEvent())]);
    await tester.tap(find.text('Going'));
    await tester.pump();
    expect(find.text('25 going · 9 interested'), findsOneWidget);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Interested'));
    await tester.pumpAndSettle();
    expect(find.text('24 going · 10 interested'), findsOneWidget);
    await tester.tap(find.text('Interested'));
    await tester.pumpAndSettle();
    expect(find.text('24 going · 9 interested'), findsOneWidget);
    expect(posts.named('rsvpEvent'), ['rsvpEvent going', 'rsvpEvent interested', 'rsvpEvent none']);

    posts.failures['rsvpEvent'] = fakeRefusal('content', 'event_over');
    await tester.tap(find.text('Going'));
    await tester.pumpAndSettle();
    expect(find.text('24 going · 9 interested'), findsOneWidget);
    expect(find.text('This event has already happened.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the survey appears after 1.5 seconds on screen, and an answer sends the view first', (tester) async {
    final (posts, _) = await feed(tester, [card(1)], surveys: {1: question(1)});
    double shown() => tester.widget<AnimatedOpacity>(find.ancestor(of: find.text('Did you learn something?'), matching: find.byType(AnimatedOpacity)).first).opacity;
    expect(shown(), 0);
    await tester.tap(find.byTooltip('Yes: Did you learn something?'), warnIfMissed: false);
    // Settling the first screen took some of the 1.5 seconds.
    await tester.pump(const Duration(milliseconds: 1000));
    expect(shown(), 0);
    expect(posts.named('answerSurvey'), isEmpty);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    expect(shown(), 1);

    await tester.tap(find.byTooltip('Yes: Did you learn something?'));
    await tester.pumpAndSettle();
    expect(posts.calls.where((c) => c.startsWith('recordViews') || c.startsWith('answerSurvey')), ['recordViews 1', 'answerSurvey true']);
    expect(find.text('You said Yes'), findsOneWidget);
    expect(find.text('Answers are final after 10 minutes'), findsOneWidget);

    await tester.tap(find.text('Change'));
    await tester.pumpAndSettle();
    posts.failures['answerSurvey'] = fakeRefusal('content', 'answer_final');
    await tester.tap(find.byTooltip('No: Did you learn something?'));
    await tester.pumpAndSettle();
    expect(find.text('Your answer is final.'), findsOneWidget);
    expect(find.text('You said Yes'), findsOneWidget);
    expect(find.text('Change'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a post counts as seen only while it is on screen and on top', (tester) async {
    final tall = 'One line of a long post.\n' * 12;
    final (posts, phone) = await feed(tester, [for (var i = 1; i <= 4; i++) card(i, body: tall)]);
    await tester.pump(const Duration(seconds: 2));
    // Another page covers the feed before the next post has been there for long enough.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -420));
    await tester.pump(const Duration(milliseconds: 200));
    phone.router.push('/me').ignore();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 12));
    expect(posts.named('recordViews'), ['recordViews 1']);
    phone.router.pop();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 12));
    expect(posts.named('recordViews'), hasLength(2));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('your own posts are never counted as seen', (tester) async {
    final (posts, _) = await feed(tester, [card(1, mine: true)]);
    await tester.pump(const Duration(seconds: 15));
    expect(posts.named('recordViews'), isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('hiding and muting fold the card, and Undo brings it back', (tester) async {
    final (posts, _) = await feed(tester, [card(1)]);
    await menu(tester, 'Not for me');
    expect(find.text("Hidden. You'll see fewer posts like this."), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Hira Malik'), findsOneWidget);
    await menu(tester, 'Mute Hira');
    expect(find.text("You muted Hira Malik. Their posts won't appear in your feeds."), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(posts.calls.where((c) => c.startsWith('hidePost') || c.startsWith('muteUser')), ['hidePost true', 'hidePost false', 'muteUser hira true', 'muteUser hira false']);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets("blocking asks first, then takes away all of that person's posts", (tester) async {
    final (posts, _) = await feed(tester, [card(1), card(2, author: 'Bilal Ahmed', username: 'bilal', body: 'Still here'), card(3)]);
    await menu(tester, 'Block Hira');
    expect(find.text('Block Hira Malik?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(posts.named('blockUser'), isEmpty);
    await menu(tester, 'Block Hira');
    await tester.tap(find.text('Block'));
    await tester.pumpAndSettle();
    expect(posts.named('blockUser'), ['blockUser hira']);
    expect(find.text('Hira Malik'), findsNothing);
    expect(find.text('Still here', findRichText: true), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('your own post can be edited and deleted', (tester) async {
    final (posts, _) = await feed(tester, [card(1, mine: true, canEdit: true, body: 'Teh first draft')]);
    await menu(tester, 'Edit');
    await tester.enterText(find.byType(TextField), 'The first draft');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(posts.named('editPost'), ['editPost The first draft']);
    expect(find.text('The first draft', findRichText: true), findsOneWidget);
    expect(find.textContaining('edited'), findsOneWidget);

    await menu(tester, 'Delete');
    posts.failures['deletePost'] = FakePosts.offline;
    await tester.tap(find.widgetWithText(SkButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.textContaining("You're offline."), findsOneWidget);
    posts.failures.clear();
    await tester.tap(find.widgetWithText(SkButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('The first draft', findRichText: true), findsNothing);
    expect(find.text('Post deleted.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a menu fits its post: no edit after 15 minutes, nothing to delete on a shipped one', (tester) async {
    await feed(tester, [card(1, mine: true), card(2, mine: true, type: 'shipped', venture: shippedVenture)]);
    await tester.tap(find.byTooltip('More for this post').first);
    await tester.pumpAndSettle();
    expect(find.text('Edit'), findsNothing);
    expect(find.text('Delete'), findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byTooltip('More for this post').last);
    await tester.tap(find.byTooltip('More for this post').last);
    await tester.pumpAndSettle();
    expect(find.text('Delete'), findsNothing);
    expect(find.text('Insights'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('insights show the breakdown, or what Student Pro adds', (tester) async {
    final (posts, _) = await feed(tester, [card(1, mine: true)]);
    await menu(tester, 'Insights');
    expect(find.text('Informative'), findsOneWidget);
    await tester.tapAt(const Offset(200, 20));
    await tester.pumpAndSettle();
    posts.failures['postInsights'] = fakeRefusal('content', 'insights_paid');
    await menu(tester, 'Insights');
    expect(find.text('Post insights come with Student Pro.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('ventures and societies open the website, people their profile', (tester) async {
    final (_, phone) = await feed(tester, [card(1, type: 'invite', body: '', venture: someInvite)]);
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(phone.web.opened, ['/ventures/v1']);
    await tester.tap(find.text('Hira Malik'));
    await tester.pumpAndSettle();
    expect(phone.location, '/profile/hira');
    await tester.pumpWidget(const SizedBox());
  });
}
