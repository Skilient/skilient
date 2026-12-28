import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/core/fakes/fakes.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/gen/skilient/content/v1/content.pb.dart' show FeedPageResponse, FeedPageResponse_Item;
import 'package:skilient/gen/skilient/people/v1/people.connect.spec.dart' show PeopleService;
import 'package:skilient/gen/skilient/people/v1/people.pb.dart';
import 'package:skilient/gen/skilient/ranking/v1/ranking.connect.spec.dart' show RankingService;
import 'package:skilient/gen/skilient/ranking/v1/ranking.pb.dart' show MyScoreResponse;
import 'package:skilient/gen/skilient/work/v1/work.connect.spec.dart' show WorkService;
import 'package:skilient/gen/skilient/work/v1/work.pb.dart' show FollowedVentureUpdatesResponse, VentureUpdate;

import '../auth/support.dart' show Api;
import '../post/support.dart';

/// The next step and the getting-started list, as people sends them.
void progressApi(Api b, {Map<String, String> ui = const {}, List<String>? saved}) => b
  ..unary(
    PeopleService.nextBestAction,
    (req, ctx) async => NextBestActionResponse(key: 'join_venture', title: 'Join or start a venture', body: 'Verified work starts with a team project.', href: '/ventures'),
  )
  ..unary(PeopleService.todoCounts, (req, ctx) async => TodoCountsResponse(total: 3, requests: 1, applications: 2))
  ..unary(
    PeopleService.gettingStarted,
    (req, ctx) async => GettingStartedResponse(
      done: 1,
      total: 3,
      items: [
        GettingStartedResponse_Item(key: 'profile', label: 'Finish your profile', href: '/settings/profile', done: true),
        GettingStartedResponse_Item(key: 'github', label: 'Connect GitHub', href: '/settings/github'),
        GettingStartedResponse_Item(key: 'venture', label: 'Join or start a venture', href: '/ventures', points: 150, hasPoints_5: true, note: 'when it completes'),
      ],
    ),
  )
  ..unary(
    PeopleService.learnState,
    (req, ctx) async => LearnStateResponse(
      ui: [for (final MapEntry(:key, :value) in ui.entries) LearnStateResponse_UiValue(key: key, valueJson: value)],
    ),
  )
  ..unary(PeopleService.setUiState, (req, ctx) async {
    saved?.add('${req.key} ${req.valueJson}');
    return SetUiStateResponse();
  })
  ..unary(RankingService.myScore, (req, ctx) async => MyScoreResponse(scoreJson: '{"scored": true, "tier": "spark", "total": 1240.4}'));

void main() {
  FakePosts some() => FakePosts([
    card(1, comments: 2),
    card(2, author: 'Bilal Ahmed', username: 'bilal', type: 'poll', body: 'Where should the study group meet?', poll: openPoll(), age: const Duration(hours: 5)),
  ]);

  screenStates(
    'Home',
    'feed',
    () => Phone(
      api: (b) {
        some().register(b);
        progressApi(b);
      },
    ),
    '/feed',
  );
  screenStates('an empty filter', 'feed_empty', () => Phone(api: FakePosts().register), '/feed?tab=global&filter=events');
  screenStates('Home without a connection', 'feed_error', () => Phone(api: (some()..failures['feedPage'] = FakePosts.offline).register), '/feed');
  screenStates(
    'the whole progress card',
    'progress',
    () => Phone(
      api: (b) {
        some().register(b);
        progressApi(b);
      },
    ),
    '/feed',
    then: (tester) async {
      await tester.tap(find.text('Next step · 3 to do'));
      await tester.pumpAndSettle();
    },
  );

  final list = find.byType(CustomScrollView);
  Finder post(int n) => find.text('Post number $n', findRichText: true);

  testWidgets('asks for tiers and surveys once for a whole page', (tester) async {
    final posts = FakePosts([for (var i = 1; i <= 8; i++) card(i)]);
    await Phone(api: posts.register).open(tester, '/feed');
    expect(posts.named('feedPage'), ['feedPage university all']);
    expect(posts.named('tiersFor'), hasLength(1));
    expect(posts.named('surveyForPosts'), ['surveyForPosts 8']);
    expect(posts.named('postCards'), isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('loads the next page near the end, shows no post twice, and stops at the end', (tester) async {
    final posts = FakePosts([for (var i = 1; i <= 9; i++) card(i, body: 'Post number $i', username: 'u$i')])..pageSize = 4;
    // Ranking moved: the fourth post comes again on the second page.
    posts.ranked = [
      for (final n in [1, 2, 3, 4, 4, 5, 6, 7, 8, 9]) id(n),
    ];
    await Phone(api: posts.register).open(tester, '/feed');
    await tester.scrollUntilVisible(
      find.text("You're all caught up."),
      300,
      scrollable: find.descendant(of: list, matching: find.byType(Scrollable)).first,
    );
    await tester.pumpAndSettle();
    expect(posts.named('feedPage'), ['feedPage university all', 'feedPage university all 4', 'feedPage university all 8']);
    await tester.scrollUntilVisible(
      post(4),
      -200,
      scrollable: find.descendant(of: list, matching: find.byType(Scrollable)).first,
    );
    expect(post(4), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a next page that fails says so and is asked for again', (tester) async {
    final posts = FakePosts([for (var i = 1; i <= 6; i++) card(i, body: 'Post number $i')])..pageSize = 4;
    await Phone(api: posts.register).open(tester, '/feed', settle: false);
    await tester.pump();
    posts.failures['feedPage'] = FakePosts.offline;
    await tester.pumpAndSettle();
    await tester.drag(list, const Offset(0, -2000));
    await tester.pumpAndSettle();
    if (find.text('Try again').evaluate().isNotEmpty) {
      posts.failures.clear();
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
    }
    await tester.drag(list, const Offset(0, -3000));
    await tester.pumpAndSettle();
    expect(post(6), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a pull reads the feed again, and a failed one keeps what was there', (tester) async {
    final posts = FakePosts([card(1, body: 'Post number 1')]);
    await Phone(api: posts.register).open(tester, '/feed');
    posts
      ..posts[id(2)] = card(2, body: 'Post number 2')
      ..ranked = [id(2), id(1)];
    await tester.fling(list, const Offset(0, 400), 1200);
    await tester.pumpAndSettle();
    expect(post(2), findsOneWidget);
    posts.failures['feedPage'] = FakePosts.offline;
    await tester.fling(list, const Offset(0, 400), 1200);
    await tester.pumpAndSettle();
    expect(post(2), findsOneWidget);
    expect(find.textContaining("You're offline."), findsOneWidget);
    posts.failures.clear();
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.textContaining("You're offline."), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('opens on the posts of the last visit, and replaces them when the new ones come', (tester) async {
    final posts = FakePosts([card(2, body: 'Post number 2')])..failures['feedPage'] = FakePosts.offline;
    final phone = Phone(api: posts.register);
    phone.feed.kept[fakeUserId] = FeedPageResponse(
      items: [FeedPageResponse_Item(postId: id(1), rank: 1)],
      cards: [card(1, body: 'Post number 1')],
    );
    await phone.open(tester, '/feed');
    expect(post(1), findsOneWidget);
    expect(find.textContaining("You're offline."), findsOneWidget);
    posts.failures.clear();
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(post(1), findsNothing);
    expect(post(2), findsOneWidget);
    expect(phone.feed.kept[fakeUserId]!.cards.single.id, id(2));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('new posts wait behind a pill, for each feed on its own', (tester) async {
    final posts = FakePosts([card(1, body: 'Post number 1')]);
    final phone = Phone(api: posts.register);
    await phone.open(tester, '/feed');
    const university = 'feed:00000000-0000-4000-8000-000000000001', everyone = 'feed:00000000-0000-0000-0000-000000000000';
    expect(phone.realtime.topics, contains(university));
    phone.realtime
      ..emit(university, 'post.created', {'post_id': id(2), 'author_id': 'user-hira'})
      ..emit(university, 'post.created', {'post_id': id(3), 'author_id': fakeUserId});
    await tester.pumpAndSettle();
    expect(find.text('1 new post'), findsOneWidget, reason: 'your own post is not news');
    posts
      ..posts[id(2)] = card(2, body: 'Post number 2')
      ..ranked = [id(2), id(1)];
    expect(post(2), findsNothing);
    await tester.tap(find.text('1 new post'));
    await tester.pumpAndSettle();
    expect(post(2), findsOneWidget);
    expect(find.text('1 new post'), findsNothing);

    await tester.tap(find.text('Global'));
    await tester.pumpAndSettle();
    expect(posts.named('feedPage').last, 'feedPage global all');
    phone.realtime
      ..emit(everyone, 'post.created', {'post_id': id(4), 'author_id': 'user-hira'})
      ..emit(everyone, 'post.created', {'post_id': id(5), 'author_id': 'user-hira'});
    await tester.pumpAndSettle();
    expect(find.text('2 new posts'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('keeps its place while another filter is open', (tester) async {
    final posts = FakePosts([for (var i = 1; i <= 12; i++) card(i, body: 'Post number $i')]);
    await Phone(api: posts.register).open(tester, '/feed');
    await tester.drag(list, const Offset(0, -900));
    await tester.pumpAndSettle();
    double place() => tester.state<ScrollableState>(find.descendant(of: list, matching: find.byType(Scrollable)).first).position.pixels;
    final before = place();
    expect(before, greaterThan(500));
    await tester.tap(find.text('Global'));
    await tester.pumpAndSettle();
    expect(place(), 0);
    await tester.tap(find.text('University'));
    await tester.pumpAndSettle();
    expect(place(), before);
    expect(posts.named('feedPage'), hasLength(2), reason: 'it is shown as it was, not read again');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('pins stand above the feed, once', (tester) async {
    final posts = FakePosts([card(1, body: 'Post number 1'), card(2, type: 'announcement', body: 'Post number 2', pinnedUntil: '2026-12-30T00:00:00Z')])
      ..pinnedByUniversity = id(2);
    await Phone(api: posts.register).open(tester, '/feed');
    expect(post(2), findsOneWidget);
    expect(tester.getTopLeft(post(2)).dy, lessThan(tester.getTopLeft(post(1)).dy));
    expect(find.text('Pinned'), findsOneWidget);
    await tester.tap(find.text('Events'));
    await tester.pumpAndSettle();
    expect(find.text('Pinned'), findsOneWidget, reason: 'there it is only an ordinary post of the list');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('followed ventures come after the end, with their authors', (tester) async {
    final posts = FakePosts([card(1)]);
    final phone = Phone(
      api: (b) {
        posts.register(b);
        b
          ..unary(
            WorkService.followedVentureUpdates,
            (req, ctx) async => FollowedVentureUpdatesResponse(
              updates: [VentureUpdate(id: 'u1', ventureId: 'v1', ventureTitle: 'Campus Rides', authorId: 'user-sana', body: 'Drivers can sign up.')],
            ),
          )
          ..unary(
            PeopleService.profileCards,
            (req, ctx) async => ProfileCardsResponse(
              users: [for (final userId in req.userIds) ProfileCardsResponse_Entry(userId: userId, fullName: 'Sana Tariq')],
            ),
          );
      },
    );
    await phone.open(tester, '/feed');
    await tester.drag(list, const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.text('From ventures you follow'), findsOneWidget);
    expect(find.text('Update by Sana Tariq'), findsOneWidget);
    await tester.tap(find.text('Campus Rides'));
    await tester.pumpAndSettle();
    expect(phone.web.opened, ['/ventures/v1/updates']);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the next step opens what it asks for, and is hidden until tomorrow', (tester) async {
    final saved = <String>[];
    final phone = Phone(
      api: (b) {
        some().register(b);
        progressApi(b, saved: saved);
      },
    );
    await phone.open(tester, '/feed');
    Future<void> open() async {
      await tester.tap(find.text('Next step · 3 to do'));
      await tester.pumpAndSettle();
    }

    await open();
    expect(find.text('1,240 points, only you see this'), findsOneWidget);
    expect(find.textContaining('2 join requests, 1 friend request', findRichText: true), findsOneWidget);
    await tester.tap(find.text('Take this step'));
    await tester.pumpAndSettle();
    expect(phone.web.opened, ['/ventures']);
    await open();
    await tester.ensureVisible(find.text('Hide until tomorrow'));
    await tester.tap(find.text('Hide until tomorrow'));
    await tester.pumpAndSettle();
    expect(saved, ['progress_card_dismissed_on "2026-12-28"']);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a card hidden today stays hidden', (tester) async {
    await Phone(
      api: (b) {
        some().register(b);
        progressApi(b, ui: {'progress_card_dismissed_on': '"2026-12-28"'});
      },
    ).open(tester, '/feed');
    expect(find.textContaining('Next step'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('an address can ask for a feed and a filter, and an empty one leads on', (tester) async {
    final phone = Phone(api: FakePosts().register);
    await phone.open(tester, '/feed?tab=global&filter=announcements');
    expect(find.text('No announcements yet'), findsOneWidget);
    await tester.tap(find.widgetWithText(SkButton, 'Back to all posts'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing in the Global Feed yet'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
