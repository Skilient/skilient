import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient_mobile/features/openings/openings_feature.dart';

import 'openings_test_harness.dart';

void main() {
  group('Project Ideas flow (/ideas, /ideas/new, /ideas/:id)', () {
    testWidgets(
      'lists ideas, applies optimistic upvote/downvote, and rolls back on refusal',
      (tester) async {
        var shouldRefuseVote = false;
        final backend = FakeOpeningsBackend(
          handler: (service, method, body, _) async {
            if (service == 'work' && method == 'ListIdeas') {
              return jsonOk({
                'ideas': [
                  {
                    'id': 'idea-1',
                    'authorId': 'u-author',
                    'universityId': 'uni-1',
                    'title': 'Offline Urdu Medical Flashcards',
                    'problem':
                        'Medical students need spaced-repetition flashcards that work on 4G and offline.',
                    'skillIds': ['flutter', 'dart'],
                    'teamSize': 3,
                    'status': 'open',
                    'score': 5,
                    'myVote': 0,
                    'teamsCount': 1,
                    'commentsCount': 2,
                    'createdAt': '2026-12-22T12:00:00Z',
                  },
                ],
              });
            }
            if (service == 'people' && method == 'ProfileCards') {
              return jsonOk({
                'users': [
                  {
                    'userId': 'u-author',
                    'username': 'ayesha',
                    'fullName': 'Ayesha Khan',
                    'avatarPath': '',
                    'universityId': 'uni-1',
                    'universityName': 'NUST',
                  },
                ],
              });
            }
            if (service == 'people' && method == 'ListUniversities') {
              return jsonOk({
                'universities': [
                  {'id': 'uni-1', 'name': 'NUST', 'slug': 'nust', 'live': true},
                ],
              });
            }
            if (service == 'work' && method == 'SkillCatalogue') {
              return jsonOk({
                'skills': [
                  {'id': 'flutter', 'name': 'Flutter', 'category': 'framework'},
                  {'id': 'dart', 'name': 'Dart', 'category': 'language'},
                ],
              });
            }
            if (service == 'work' && method == 'VoteIdea') {
              if (shouldRefuseVote) {
                return jsonRefusal(
                  statusCode: 403,
                  code: 'forbidden',
                  reason: 'cannot_vote_own_idea',
                  message: 'You cannot vote on your own idea.',
                );
              }
              final val = body['value'] as int? ?? 0;
              return jsonOk({'score': 5 + val, 'myVote': val});
            }
            return jsonOk({});
          },
        );

        await tester.pumpWidget(
          buildOpeningsTestApp(backend: backend, initialLocation: '/ideas'),
        );
        await tester.pumpAndSettle();

        expect(find.text('Offline Urdu Medical Flashcards'), findsOneWidget);
        expect(find.textContaining('Ayesha Khan · NUST'), findsOneWidget);
        expect(find.text('5'), findsOneWidget);

        // Upvote -> 6
        await tester.tap(find.byTooltip('Upvote idea'));
        await tester.pumpAndSettle();
        expect(find.text('6'), findsOneWidget);

        // Refused downvote -> rolls back to 6 and displays refusal banner
        shouldRefuseVote = true;
        await tester.tap(find.byTooltip('Downvote idea'));
        await tester.pumpAndSettle();
        expect(find.text('6'), findsOneWidget);
        expect(find.text('You cannot vote on your own idea.'), findsOneWidget);
      },
    );

    testWidgets(
      'creates a new idea via work/CreateIdea and navigates to /ideas/:id',
      (tester) async {
        Map<String, dynamic>? capturedCreatePayload;
        final backend = FakeOpeningsBackend(
          handler: (service, method, body, _) async {
            if (service == 'work' && method == 'SkillCatalogue') {
              return jsonOk({
                'skills': [
                  {'id': 'flutter', 'name': 'Flutter', 'category': 'framework'},
                  {'id': 'postgres', 'name': 'PostgreSQL', 'category': 'tool'},
                ],
              });
            }
            if (service == 'work' && method == 'CreateIdea') {
              capturedCreatePayload = body;
              return jsonOk({'ideaId': 'idea-new-42'});
            }
            if (service == 'work' && method == 'GetIdea') {
              return jsonOk({
                'idea': {
                  'id': 'idea-new-42',
                  'authorId': 'u-me',
                  'universityId': 'uni-1',
                  'title': 'Campus Shuttle Live Tracker',
                  'problem':
                      'Students wait at shuttle stops without live ETA across campus routes.',
                  'skillIds': ['flutter'],
                  'teamSize': 4,
                  'status': 'open',
                  'score': 0,
                  'myVote': 0,
                  'teamsCount': 0,
                  'commentsCount': 0,
                  'createdAt': '2026-12-23T11:55:00Z',
                },
                'comments': [],
                'teams': [],
              });
            }
            return jsonOk({});
          },
        );

        await tester.pumpWidget(
          buildOpeningsTestApp(backend: backend, initialLocation: '/ideas/new'),
        );
        await tester.pumpAndSettle();

        final textFields = find.byType(TextField);
        await tester.enterText(textFields.at(0), 'Campus Shuttle Live Tracker');
        await tester.enterText(
          textFields.at(1),
          'Students wait at shuttle stops without live ETA across campus routes.',
        );

        // Scroll to skill picker and select Flutter skill
        await tester.scrollUntilVisible(
          find.text('Flutter'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Flutter'));
        await tester.pumpAndSettle();

        // Scroll to Publish button and submit
        await tester.scrollUntilVisible(
          find.text('Publish idea'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Publish idea'));
        await tester.pumpAndSettle();

        expect(capturedCreatePayload, isNotNull);
        expect(capturedCreatePayload!['title'], 'Campus Shuttle Live Tracker');
        expect(capturedCreatePayload!['skillIds'], ['flutter']);
        expect(capturedCreatePayload!['teamSize'], 4);

        // Navigated to IdeaDetailScreen
        expect(find.text('Campus Shuttle Live Tracker'), findsOneWidget);
        expect(find.text('Start a venture from this idea'), findsOneWidget);
      },
    );

    testWidgets(
      'IdeaDetailScreen submits a comment and starts a venture from idea',
      (tester) async {
        final comments = <Map<String, dynamic>>[
          {
            'id': 'c-1',
            'ideaId': 'idea-9',
            'authorId': 'u-2',
            'parentId': '',
            'body': 'Would you use local SQLite for offline decks?',
            'createdAt': '2026-12-23T10:00:00Z',
          },
        ];

        final backend = FakeOpeningsBackend(
          handler: (service, method, body, _) async {
            if (service == 'work' && method == 'GetIdea') {
              return jsonOk({
                'idea': {
                  'id': 'idea-9',
                  'authorId': 'u-author',
                  'universityId': 'uni-1',
                  'title': 'Offline Urdu Medical Flashcards',
                  'problem':
                      'Spaced repetition flashcards built for low-bandwidth hostels.',
                  'skillIds': ['flutter'],
                  'teamSize': 3,
                  'status': 'open',
                  'score': 9,
                  'myVote': 0,
                  'teamsCount': 1,
                  'commentsCount': comments.length,
                  'createdAt': '2026-12-22T10:00:00Z',
                },
                'comments': comments,
                'teams': [
                  {
                    'ventureId': 'v-77',
                    'title': 'MedDeck PK',
                    'status': 'recruiting',
                  },
                ],
              });
            }
            if (service == 'work' && method == 'AddIdeaComment') {
              comments.add({
                'id': 'c-2',
                'ideaId': 'idea-9',
                'authorId': 'u-3',
                'parentId': body['parentId'] ?? '',
                'body': body['body'] ?? '',
                'createdAt': '2026-12-23T11:59:00Z',
              });
              return jsonOk({'commentId': 'c-2'});
            }
            if (service == 'people' && method == 'ProfileCards') {
              return jsonOk({
                'users': [
                  {
                    'userId': 'u-author',
                    'username': 'ayesha',
                    'fullName': 'Ayesha Khan',
                  },
                  {
                    'userId': 'u-2',
                    'username': 'bilal',
                    'fullName': 'Bilal Ahmed',
                  },
                  {
                    'userId': 'u-3',
                    'username': 'hamza',
                    'fullName': 'Hamza Tariq',
                  },
                ],
              });
            }
            if (service == 'work' && method == 'SkillCatalogue') {
              return jsonOk({
                'skills': [
                  {'id': 'flutter', 'name': 'Flutter', 'category': 'framework'},
                ],
              });
            }
            return jsonOk({});
          },
        );

        await tester.pumpWidget(
          buildOpeningsTestApp(backend: backend, initialLocation: '/ideas/idea-9'),
        );
        await tester.pumpAndSettle();

        expect(find.text('Offline Urdu Medical Flashcards'), findsOneWidget);

        // Scroll down to teams and comments
        await tester.scrollUntilVisible(
          find.text('Would you use local SQLite for offline decks?'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(
          find.text('Would you use local SQLite for offline decks?'),
          findsOneWidget,
        );

        // Submit comment
        await tester.scrollUntilVisible(
          find.text('Post comment'),
          -200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byType(TextField).first,
          'Yes, Drift or sqflite works well offline.',
        );
        await tester.tap(find.text('Post comment'));
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(
          find.text('Yes, Drift or sqflite works well offline.'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(
          find.text('Yes, Drift or sqflite works well offline.'),
          findsOneWidget,
        );

        // Scroll back up and tap "Start a venture from this idea"
        await tester.scrollUntilVisible(
          find.text('Start a venture from this idea'),
          -250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Start a venture from this idea'));
        await tester.pumpAndSettle();

        expect(
          find.text('ROUTE:/ventures/new?ideaId=idea-9&idea=idea-9'),
          findsOneWidget,
        );
      },
    );

    test(
      'OpeningsRepository.getIdea deduplicates ProfileCards across idea and comment authors',
      () async {
        final backend = FakeOpeningsBackend(
          handler: (service, method, body, _) async {
            if (service == 'work' && method == 'GetIdea') {
              return jsonOk({
                'idea': {
                  'id': 'idea-9',
                  'authorId': 'u-author',
                  'universityId': 'uni-1',
                  'title': 'Offline Urdu Medical Flashcards',
                  'problem': 'Flashcards for hostels.',
                  'skillIds': ['flutter'],
                  'teamSize': 3,
                  'status': 'open',
                  'score': 9,
                  'myVote': 0,
                  'teamsCount': 0,
                  'commentsCount': 2,
                  'createdAt': '2026-12-22T10:00:00Z',
                },
                'comments': [
                  {
                    'id': 'c-1',
                    'ideaId': 'idea-9',
                    'authorId': 'u-2',
                    'parentId': '',
                    'body': 'Local SQLite?',
                    'createdAt': '2026-12-23T10:00:00Z',
                  },
                  {
                    'id': 'c-2',
                    'ideaId': 'idea-9',
                    'authorId': 'u-author',
                    'parentId': 'c-1',
                    'body': 'Yes, Drift!',
                    'createdAt': '2026-12-23T10:05:00Z',
                  },
                ],
                'teams': [],
              });
            }
            if (service == 'people' && method == 'ProfileCards') {
              return jsonOk({
                'users': [
                  {
                    'userId': 'u-author',
                    'username': 'ayesha',
                    'fullName': 'Ayesha Khan',
                    'universityName': 'NUST',
                  },
                  {
                    'userId': 'u-2',
                    'username': 'bilal',
                    'fullName': 'Bilal Ahmed',
                    'universityName': 'LUMS',
                  },
                ],
              });
            }
            if (service == 'people' && method == 'ListUniversities') {
              return jsonOk({
                'universities': [
                  {'id': 'uni-1', 'name': 'NUST', 'slug': 'nust', 'live': true},
                ],
              });
            }
            if (service == 'work' && method == 'SkillCatalogue') {
              return jsonOk({
                'skills': [
                  {'id': 'flutter', 'name': 'Flutter', 'category': 'framework'},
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

        final detail = await repo.getIdea('idea-9');
        expect(detail, isNotNull);
        expect(detail!.idea.authorName, 'Ayesha Khan');
        expect(detail.idea.authorUsername, 'ayesha');
        expect(detail.comments, hasLength(2));
        expect(detail.comments[0].authorName, 'Bilal Ahmed');
        expect(detail.comments[0].authorUsername, 'bilal');
        expect(detail.comments[1].authorName, 'Ayesha Khan');
        expect(detail.comments[1].authorUsername, 'ayesha');

        final profileCardsCalls = backend.calls
            .where((c) => c.service == 'people' && c.method == 'ProfileCards')
            .toList();
        expect(profileCardsCalls, hasLength(1));
        expect(
          profileCardsCalls.single.body['userIds'],
          unorderedEquals(['u-author', 'u-2']),
        );
      },
    );
  });
}
