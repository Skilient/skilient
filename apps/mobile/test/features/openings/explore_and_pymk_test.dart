import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient_mobile/core/widgets/widgets.dart';
import 'package:skilient_mobile/features/openings/openings_feature.dart';

import 'openings_test_harness.dart';

void main() {
  group('Explore (/explore) & PYMK (/pymk)', () {
    testWidgets(
      'Explore searches across People, Ventures, Ideas, and Skills tabs',
      (tester) async {
        final backend = FakeOpeningsBackend(
          handler: (service, method, body, _) async {
            if (service == 'people' && method == 'SearchPeople') {
              return jsonOk({
                'results': [
                  {
                    'person': {
                      'userId': 'u-10',
                      'username': 'zainab',
                      'fullName': 'Zainab Tariq',
                      'avatarPath': '',
                      'department': 'Computer Science',
                      'graduationYear': 2027,
                    },
                    'university': 'LUMS',
                    'skills': ['Flutter', 'Dart'],
                    'friendship': 'none',
                  },
                ],
              });
            }
            if (service == 'ranking' && method == 'TiersFor') {
              return jsonOk({
                'tiers': [
                  {'userId': 'u-10', 'tier': 'flare'},
                ],
              });
            }
            if (service == 'work' && method == 'SearchVentures') {
              return jsonOk({
                'ventures': [
                  {
                    'id': 'v-55',
                    'type': 'startup',
                    'title': 'HostelBites',
                    'summary': 'Late-night student canteen ordering.',
                    'status': 'recruiting',
                    'skillIds': ['flutter'],
                    'universityId': 'uni-1',
                    'members': 2,
                    'teamSize': 4,
                    'openSlots': 2,
                  },
                ],
              });
            }
            if (service == 'work' && method == 'ListIdeas') {
              return jsonOk({
                'ideas': [
                  {
                    'id': 'idea-55',
                    'authorId': 'u-10',
                    'universityId': 'uni-1',
                    'title': 'Peer Lab Equipment Booking',
                    'problem': 'Track shared oscilloscope reservations.',
                    'skillIds': ['flutter'],
                    'teamSize': 3,
                    'status': 'open',
                    'score': 4,
                    'myVote': 0,
                    'teamsCount': 0,
                    'commentsCount': 1,
                    'createdAt': '2026-12-23T08:00:00Z',
                  },
                ],
              });
            }
            if (service == 'work' && method == 'SkillCatalogue') {
              return jsonOk({
                'skills': [
                  {'id': 'flutter', 'name': 'Flutter', 'category': 'framework'},
                  {'id': 'rust', 'name': 'Rust', 'category': 'language'},
                ],
              });
            }
            if (service == 'people' && method == 'ListUniversities') {
              return jsonOk({
                'universities': [
                  {'id': 'uni-1', 'name': 'LUMS', 'slug': 'lums', 'live': true},
                ],
              });
            }
            if (service == 'people' && method == 'ProfileCards') {
              return jsonOk({
                'users': [
                  {
                    'userId': 'u-10',
                    'username': 'zainab',
                    'fullName': 'Zainab Tariq',
                  },
                ],
              });
            }
            return jsonOk({});
          },
        );

        await tester.pumpWidget(
          buildOpeningsTestApp(backend: backend, initialLocation: '/explore'),
        );
        await tester.pumpAndSettle();

        // 1. People tab search
        await tester.enterText(find.byType(TextField), 'Zainab');
        await tester.testTextInput.receiveAction(TextInputAction.search);
        await tester.pumpAndSettle();

        expect(find.text('Zainab Tariq'), findsOneWidget);
        expect(find.text('Flare'), findsOneWidget);

        // 2. Ventures tab
        await tester.tap(find.text('Ventures'));
        await tester.pumpAndSettle();
        expect(find.text('HostelBites'), findsOneWidget);
        expect(find.text('2 open roles'), findsOneWidget);

        // 3. Ideas tab
        await tester.tap(find.text('Ideas'));
        await tester.pumpAndSettle();
        expect(find.text('Peer Lab Equipment Booking'), findsOneWidget);

        // 4. Skills tab -> tap "Find people" on Flutter -> filters People by skill
        await tester.tap(find.text('Skills'));
        await tester.pumpAndSettle();
        // Clear text so both Flutter and Rust show
        await tester.tap(find.byTooltip('Clear search'));
        await tester.pumpAndSettle();
        expect(find.text('Flutter'), findsOneWidget);
        expect(find.text('Rust'), findsOneWidget);

        await tester.tap(find.text('Find people').first);
        await tester.pumpAndSettle();
        expect(find.text('Skill: Flutter'), findsOneWidget);
        expect(find.text('Zainab Tariq'), findsOneWidget);
      },
    );

    testWidgets(
      'PYMK renders suggestions, connects via SendFriendRequest, and dismisses',
      (tester) async {
        final sentRequests = <String>[];
        final dismissed = <String>[];

        final backend = FakeOpeningsBackend(
          handler: (service, method, body, _) async {
            if (service == 'people' && method == 'PeopleYouMayKnow') {
              return jsonOk({
                'suggestions': [
                  {
                    'username': 'bilal',
                    'fullName': 'Bilal Ahmed',
                    'avatarPath': '',
                    'department': 'Computer Science',
                    'graduationYear': 2027,
                    'reason': 'Same batch · 3 mutual friends',
                  },
                  {
                    'username': 'sana',
                    'fullName': 'Sana Raza',
                    'avatarPath': '',
                    'department': 'Electrical Engineering',
                    'graduationYear': 2026,
                    'reason': '2 mutual friends',
                  },
                ],
              });
            }
            if (service == 'people' && method == 'SendFriendRequest') {
              sentRequests.add(body['username'] as String? ?? '');
              return jsonOk({'requestId': 'req-1', 'status': 'pending'});
            }
            if (service == 'people' && method == 'DismissSuggestion') {
              dismissed.add(body['username'] as String? ?? '');
              return jsonOk({});
            }
            return jsonOk({});
          },
        );

        await tester.pumpWidget(
          buildOpeningsTestApp(backend: backend, initialLocation: '/pymk'),
        );
        await tester.pumpAndSettle();

        expect(find.text('Bilal Ahmed'), findsOneWidget);
        expect(find.text('Same batch · 3 mutual friends'), findsOneWidget);
        expect(find.text('Sana Raza'), findsOneWidget);

        // Tap Connect on Bilal
        await tester.tap(find.text('Connect').first);
        await tester.pumpAndSettle();
        expect(sentRequests, ['bilal']);
        expect(find.text('Request sent'), findsOneWidget);

        // Tap Dismiss on Sana
        await tester.tap(find.byTooltip('Dismiss suggestion').last);
        await tester.pumpAndSettle();
        expect(dismissed, ['sana']);
        expect(find.text('Sana Raza'), findsNothing);
      },
    );

    test(
      'OpeningsRepository.searchPeople parses proto3 JSON tiers array',
      () async {
        final backend = FakeOpeningsBackend(
          handler: (service, method, body, _) async {
            if (service == 'people' && method == 'SearchPeople') {
              return jsonOk({
                'results': [
                  {
                    'person': {
                      'userId': 'u-1',
                      'username': 'hamza',
                      'fullName': 'Hamza Tariq',
                    },
                    'university': 'LUMS',
                    'skills': ['Dart'],
                    'friendship': 'none',
                  },
                  {
                    'person': {
                      'userId': 'u-2',
                      'username': 'sara',
                      'fullName': 'Sara Ali',
                    },
                    'university': 'NUST',
                    'skills': ['Flutter'],
                    'friendship': 'friends',
                  },
                ],
              });
            }
            if (service == 'ranking' && method == 'TiersFor') {
              return jsonOk({
                'tiers': [
                  {'userId': 'u-1', 'tier': 'spark'},
                ],
              });
            }
            return jsonOk({});
          },
        );

        final repo = OpeningsRepository(
          rpc: backend.createRpcClient(),
          config: FakeOpeningsBackend.testConfig,
        );

        final people = await repo.searchPeople(query: 'ha');
        expect(people, hasLength(2));
        expect(people[0].userId, 'u-1');
        expect(people[0].tier, 'spark');
        expect(people[1].userId, 'u-2');
        expect(people[1].tier, '');

        final tiersCalls = backend.calls
            .where((c) => c.service == 'ranking' && c.method == 'TiersFor')
            .toList();
        expect(tiersCalls, hasLength(1));
        expect(tiersCalls.single.body['userIds'], ['u-1', 'u-2']);
      },
    );

    testWidgets(
      'Explore -> People hydrates TierBadge from proto3 TiersFor list response',
      (tester) async {
        final backend = FakeOpeningsBackend(
          handler: (service, method, body, _) async {
            if (service == 'people' && method == 'SearchPeople') {
              return jsonOk({
                'results': [
                  {
                    'person': {
                      'userId': 'u-42',
                      'username': 'usman',
                      'fullName': 'Usman Raza',
                      'avatarPath': '',
                      'department': 'Computer Science',
                      'graduationYear': 2027,
                    },
                    'university': 'FAST',
                    'skills': ['Flutter'],
                    'friendship': 'none',
                  },
                ],
              });
            }
            if (service == 'ranking' && method == 'TiersFor') {
              return jsonOk({
                'tiers': [
                  {'userId': 'u-42', 'tier': 'spark'},
                ],
              });
            }
            return jsonOk({});
          },
        );

        await tester.pumpWidget(
          buildOpeningsTestApp(backend: backend, initialLocation: '/explore'),
        );
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField), 'Usman');
        await tester.testTextInput.receiveAction(TextInputAction.search);
        await tester.pumpAndSettle();

        expect(find.text('Usman Raza'), findsOneWidget);
        expect(find.byType(TierBadge), findsOneWidget);
        expect(find.text('Spark'), findsOneWidget);
      },
    );
  });
}
