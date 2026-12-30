import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:fixnum/fixnum.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/core/fakes/fakes.dart';
import 'package:skilient/features/explore/explore_screen.dart';
import 'package:skilient/features/explore/leaderboard.dart';
import 'package:skilient/features/me/shared/phone_data.dart';
import 'package:skilient/gen/skilient/people/v1/people.connect.spec.dart' show PeopleService;
import 'package:skilient/gen/skilient/people/v1/people.pb.dart';
import 'package:skilient/gen/skilient/ranking/v1/ranking.connect.spec.dart' show RankingService;
import 'package:skilient/gen/skilient/ranking/v1/ranking.pb.dart';
import 'package:skilient/gen/skilient/work/v1/work.connect.spec.dart' show WorkService;
import 'package:skilient/gen/skilient/work/v1/work.pb.dart';

import '../me/support.dart';

/// 45 students, two ventures, and a board of 60.
class FakeExplore {
  FakeExplore({this.ranked = 60, this.optedOut = false});

  final int ranked;
  final bool optedOut;
  late final campus = FakeCampus(more: register);
  final searches = <String>[];

  void register(Api b) => b
    ..unary(PeopleService.listFriendRequests, (req, ctx) async => ListFriendRequestsResponse())
    ..unary(PeopleService.peopleYouMayKnow, (req, ctx) async => PeopleYouMayKnowResponse())
    ..unary(
      PeopleService.listUniversities,
      (req, ctx) async => ListUniversitiesResponse(
        universities: [University(id: id(80), name: 'National University of Technology', slug: 'nutech', live: true)],
      ),
    )
    ..unary(
      WorkService.skillCatalogue,
      (req, ctx) async => SkillCatalogueResponse(
        skills: [
          SkillCatalogueResponse_Skill(id: 'react', name: 'React'),
          SkillCatalogueResponse_Skill(id: 'python', name: 'Python'),
        ],
      ),
    )
    ..unary(PeopleService.searchPeople, (req, ctx) async {
      searches.add('${req.q} ${req.offset} ${req.batch} ${req.skill} ${req.university}');
      campus.fail('searchPeople');
      if (req.q == 'nobody') return SearchPeopleResponse();
      return SearchPeopleResponse(
        results: [
          for (var n = req.offset; n < 45 && n < req.offset + 20; n++)
            SearchPeopleResponse_Result(
              person: PersonCard(userId: id(100 + n), fullName: 'Ayesha ${n + 1}', username: 'ayesha${n + 1}', department: 'Computer Science', graduationYear: 2027),
              university: 'LUMS',
              skills: ['React', 'Python'],
              friendship: const ['none', 'friends', 'request_sent', 'request_received'][n % 4],
            ),
        ],
      );
    })
    ..unary(WorkService.searchVentures, (req, ctx) async {
      searches.add('${req.type} ${req.q} ${req.universityId}');
      return SearchVenturesResponse(
        ventures: [
          VentureSummary(
            id: id(90),
            type: req.type,
            title: 'Campus Timetable Planner',
            summary: 'Reads the timetable every department publishes and puts your classes in one calendar.',
            openSlots: 2,
            skillIds: ['react'],
          ),
        ],
      );
    })
    ..unary(
      RankingService.tiersFor,
      (req, ctx) async => TiersForResponse(
        tiers: [for (final (i, u) in req.userIds.indexed) UserTier(userId: u, tier: i == 0 ? 'flare' : '')],
      ),
    )
    ..unary(
      PeopleService.profileCards,
      (req, ctx) async => ProfileCardsResponse(
        users: [
          for (final u in req.userIds)
            ProfileCardsResponse_Entry(
              userId: u,
              fullName: 'Student ${int.parse(u.substring(24)) - 200}',
              username: 's${int.parse(u.substring(24)) - 200}',
              universityName: 'National University of Technology',
            ),
        ],
      ),
    )
    ..unary(PeopleService.departmentOptions, (req, ctx) async => DepartmentOptionsResponse())
    ..unary(
      RankingService.leaderboardFilters,
      (req, ctx) async =>
          LeaderboardFiltersResponse(departmentHashes: ['${sha256.convert(utf8.encode('Computer Science'))}', 'a department nobody can name'], batches: [2026, 2027]),
    )
    ..unary(
      RankingService.leaderboardMe,
      (req, ctx) async =>
          LeaderboardMeResponse(optedOut: optedOut, ranked: !optedOut, scored: true, total: 1284, tier: 'flare', rank: Int64(7), weeklyChange: Int64(3), size: Int64(ranked)),
    )
    ..unary(RankingService.leaderboard, (req, ctx) async {
      searches.add('board ${req.scope} ${req.department} ${req.after}');
      return LeaderboardResponse(
        rows: [
          for (var n = req.after + 1; n <= ranked && n <= req.after + 50; n++)
            BoardRow(
              place: Int64(n),
              rank: Int64(n),
              userId: id(200 + n),
              tier: n < 3 ? 'luminary' : 'shine',
              isMe: n == 7,
              weeklyChange: switch (n) {
                1 => Int64(0),
                2 => Int64(-1),
                3 => null,
                _ => Int64(2),
              },
            ),
        ],
      );
    });
}

void main() {
  Finder searchBox() => find.byType(TextField).first;

  Future<void> search(WidgetTester tester, String q) async {
    await tester.enterText(searchBox(), q);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
  }

  testWidgets('searches once the typing stops, and shows more a page at a time', (tester) async {
    final explore = FakeExplore();
    await pumpScreen(tester, const ExploreScreen(), overrides: explore.campus.overrides, size: const Size(390, 6000));
    await tester.pumpAndSettle();
    await tester.enterText(searchBox(), 'a');
    await tester.pump(const Duration(milliseconds: 100));
    await search(tester, 'ayesha');
    expect(explore.searches, ['ayesha 0 0  ']);
    expect(find.text('Ayesha 20'), findsOneWidget);
    expect(find.text('Ayesha 21'), findsNothing);

    explore.campus.failures['searchPeople'] = noConnection;
    await press(tester, 'Show more');
    expect(find.text("You're offline. Check your connection and try again."), findsOneWidget);
    expect(find.text('Ayesha 20'), findsOneWidget, reason: 'the first page stays');
    explore.campus.failures.clear();
    await press(tester, 'Show more');
    await press(tester, 'Show more');
    expect(explore.searches.last, 'ayesha 40 0  ');
    expect(find.text('Ayesha 45'), findsOneWidget);
    expect(find.text('Show more'), findsNothing);
  });

  testWidgets('filters by batch, skill and university, and each comes off on its own', (tester) async {
    final explore = FakeExplore();
    await pumpScreen(tester, const ExploreScreen(), overrides: explore.campus.overrides, size: const Size(390, 3000));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Filters'));
    await tester.pumpAndSettle();
    await press(tester, 'Any batch');
    await press(tester, 'Batch of ${DateTime.now().year}');
    await press(tester, 'Any skill');
    await press(tester, 'React');
    await press(tester, 'Any university');
    await press(tester, 'National University of Technology');
    await press(tester, 'Show results');
    expect(explore.searches.last, ' 0 ${DateTime.now().year} react nutech');
    await tester.tap(find.bySemanticsLabel('Remove the filter React'));
    await tester.pumpAndSettle();
    expect(explore.searches.last, ' 0 ${DateTime.now().year}  nutech');

    await press(tester, 'Projects');
    expect(explore.searches.last, 'project  ${id(80)}', reason: 'work takes the id');
  });

  testWidgets('a venture opens the website, and the search is remembered on the phone', (tester) async {
    final explore = FakeExplore();
    final app = explore.campus.app();
    await app.start(tester, at: '/explore');
    await search(tester, 'timetable');
    await press(tester, 'Startups');
    await press(tester, 'Campus Timetable Planner');
    expect(explore.campus.web.opened, ['/ventures/${id(90)}']);

    await tester.tap(find.byTooltip('Clear the search'));
    await tester.pumpAndSettle();
    await press(tester, 'People');
    expect(find.text('Recent searches'), findsOneWidget);
    await press(tester, 'timetable');
    expect(explore.searches.last, 'timetable 0 0  ');

    await tester.tap(find.byTooltip('Clear the search'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Forget timetable'));
    await tester.pumpAndSettle();
    expect(find.text('Recent searches'), findsNothing);
    expect((jsonDecode(explore.campus.store.values[PersonalData.searches]!) as Map)['value'], isEmpty);
  });

  testWidgets('searching too fast says so', (tester) async {
    final explore = FakeExplore();
    explore.campus.failures['searchPeople'] = fakeRefusal('people', 'search_rate_limited');
    await pumpScreen(tester, const ExploreScreen(), overrides: explore.campus.overrides);
    await tester.pumpAndSettle();
    await search(tester, 'ayesha');
    expect(find.text("You're searching very fast. Wait a moment and try again."), findsOneWidget);
  });

  testWidgets('the board pages from the last place, by department and globally', (tester) async {
    final explore = FakeExplore();
    await pumpScreen(tester, const LeaderboardScreen(), overrides: explore.campus.overrides, size: const Size(390, 9000));
    await tester.pumpAndSettle();
    expect(find.text('#7'), findsOneWidget);
    expect(find.text('Student 7 (you)'), findsOneWidget);
    await press(tester, 'Show more');
    expect(explore.searches.last, 'board university  50');
    expect(find.text('Student 60'), findsOneWidget);

    await press(tester, 'All departments');
    expect(find.text('Computer Science'), findsOneWidget);
    await press(tester, 'Computer Science');
    expect(explore.searches.last, 'board university Computer Science 0');
    await press(tester, 'Global');
    expect(explore.searches.last, 'board global  0');
    expect(find.text('All departments'), findsNothing);
  });

  testWidgets('a board of few shows no ranks', (tester) async {
    await pumpScreen(tester, const LeaderboardScreen(), overrides: FakeExplore(ranked: 3).campus.overrides);
    await tester.pumpAndSettle();
    expect(find.textContaining('3 of 5 ranked so far.'), findsOneWidget);
    expect(find.text('Student 1'), findsNothing);
  });

  pageTests(
    'explore before a search',
    'explore',
    () => const ExploreScreen(),
    campus: () => FakeExplore().campus
      ..store.values[PersonalData.searches] = jsonEncode({
        'owner': fakeUserId,
        'value': ['react lahore', 'bilal'],
      }),
  );
  pageTests('people found', 'explore_people', () => const ExploreScreen(initialQuery: 'ayesha'), campus: () => FakeExplore().campus);
  pageTests(
    'projects found',
    'explore_projects',
    () => const ExploreScreen(initialQuery: 'timetable'),
    campus: () => FakeExplore().campus,
    height: 480,
    then: (tester) => tester.tap(find.text('Projects')),
  );
  pageTests('nobody found', 'explore_none', () => const ExploreScreen(initialQuery: 'nobody'), campus: () => FakeExplore().campus);
  pageTests('the leaderboard', 'leaderboard', () => const LeaderboardScreen(), campus: () => FakeExplore().campus, height: 1100);
  pageTests('the leaderboard after leaving it', 'leaderboard_left', () => const LeaderboardScreen(), campus: () => FakeExplore(optedOut: true).campus);
}
