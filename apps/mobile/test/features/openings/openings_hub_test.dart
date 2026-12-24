import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient_mobile/features/openings/openings_feature.dart';

import 'openings_test_harness.dart';

void main() {
  group('Openings Hub (OpeningsTabScreen)', () {
    testWidgets(
      'renders This Week banner, 4 Bento cards, quick pills, and live openings feed',
      (tester) async {
        final backend = FakeOpeningsBackend(
          handler: (service, method, body, _) async {
            if (service == 'market' && method == 'OpeningsOverview') {
              return jsonOk({
                'json': jsonEncode({
                  'university': 'LUMS',
                  'cards': [
                    {
                      'category': 'this_week',
                      'count': 5,
                      'new': true,
                      'latest': {
                        'title': 'Demo Day registrations open',
                        'href': '/events/ev-1',
                      },
                    },
                    {
                      'category': 'venture_roles',
                      'count': 4,
                      'new': true,
                      'latest': {
                        'title': 'Flutter Engineer at CampusCart',
                        'href': '/ventures/v-101',
                      },
                    },
                    {
                      'category': 'ideas',
                      'count': 12,
                      'new': false,
                      'latest': {
                        'title': 'Offline Urdu Medical Flashcards',
                        'href': '/ideas/idea-1',
                      },
                    },
                    {
                      'category': 'inductions',
                      'count': 3,
                      'new': false,
                      'latest': {
                        'title': 'SPADES Fall Inductions',
                        'href': '/societies/spades',
                      },
                    },
                    {
                      'category': 'events',
                      'count': 6,
                      'new': true,
                      'latest': {
                        'title': 'Builders Night 2026',
                        'href': '/events/ev-2',
                      },
                    },
                  ],
                }),
              });
            }

            if (service == 'market' && method == 'OpeningsThisWeek') {
              return jsonOk({
                'json': jsonEncode({
                  'built_at': '2026-12-23T02:00:00Z',
                  'posts': [],
                  'events': [
                    {
                      'id': 'ev-2',
                      'title': 'Builders Night 2026',
                      'host': 'LUMS CS Society',
                      'starts_at': '2026-12-26T14:00:00Z',
                      'href': '/events/ev-2',
                    },
                  ],
                  'inductions': [],
                  'ventures': [
                    {
                      'id': 'v-101',
                      'title': 'CampusCart',
                      'type': 'startup',
                      'href': '/ventures/v-101',
                    },
                  ],
                }),
              });
            }

            if (service == 'market' && method == 'Openings') {
              final category = body['category'] as String? ?? 'venture_roles';
              if (category == 'events') {
                return jsonOk({
                  'json': jsonEncode({
                    'total': 1,
                    'items': [
                      {
                        'id': 'ev-2',
                        'kind': 'events',
                        'title': 'Builders Night 2026',
                        'host': 'LUMS CS Society',
                        'detail': 'Pitch your build on Friday evening.',
                        'href': '/events/ev-2',
                        'deadline': '2026-12-26T14:00:00Z',
                        'created_at': '2026-12-20T09:00:00Z',
                        'matched': false,
                      },
                    ],
                    'next': null,
                  }),
                });
              }
              return jsonOk({
                'json': jsonEncode({
                  'total': 1,
                  'items': [
                    {
                      'id': 'v-101',
                      'kind': 'venture_roles',
                      'title': 'Flutter Engineer at CampusCart',
                      'host': 'CampusCart',
                      'detail': 'Build offline-first student marketplace.',
                      'href': '/ventures/v-101',
                      'deadline': '2026-12-30T18:00:00Z',
                      'created_at': '2026-12-22T10:00:00Z',
                      'matched': true,
                    },
                  ],
                  'next': null,
                }),
              });
            }

            if (service == 'market' && method == 'MarkOpeningsSeen') {
              return jsonOk({});
            }

            return jsonOk({});
          },
        );

        final navigated = <String>[];
        await tester.pumpWidget(
          buildOpeningsTestApp(
            backend: backend,
            initialLocation: '/openings',
            navigatedRoutes: navigated,
          ),
        );
        await tester.pumpAndSettle();

        // Bento banner + 4 category cards + quick pills
        expect(find.text('THIS WEEK'), findsOneWidget);
        expect(find.text('Campus pulse at LUMS'), findsOneWidget);
        expect(find.text('Venture roles'), findsWidgets);
        expect(find.text('Project ideas'), findsWidgets);
        expect(find.text('Society inductions'), findsOneWidget);
        expect(find.text('Campus events'), findsOneWidget);
        expect(find.text('Explore'), findsOneWidget);
        expect(find.text('People you may know'), findsOneWidget);

        // Scroll down to live feed item + skill match chip
        await tester.scrollUntilVisible(
          find.text('Skill match'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(find.text('Flutter Engineer at CampusCart'), findsWidgets);
        expect(find.text('Skill match'), findsOneWidget);

        // Scroll back to top and open This Week bottom sheet
        await tester.scrollUntilVisible(
          find.text('Campus pulse at LUMS'),
          -250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        // Open This Week bottom sheet
        await tester.tap(find.text('Campus pulse at LUMS'));
        await tester.pumpAndSettle();
        expect(find.text('This week at LUMS'), findsOneWidget);
        final sheetEventFinder = find.descendant(
          of: find.byType(ThisWeekSheet),
          matching: find.text('Builders Night 2026'),
        );
        expect(sheetEventFinder, findsOneWidget);
        await tester.tap(sheetEventFinder);
        await tester.pumpAndSettle();
        expect(find.text('ROUTE:/events/ev-2'), findsOneWidget);
      },
    );

    test('mapOpeningHrefToMobileRoute maps web paths cleanly to mobile routes',
        () {
      expect(
        mapOpeningHrefToMobileRoute('/profile/bilal'),
        '/u/bilal',
      );
      expect(
        mapOpeningHrefToMobileRoute('/ventures/v-9'),
        '/ventures/v-9',
      );
      expect(
        mapOpeningHrefToMobileRoute('/ideas/i-7'),
        '/ideas/i-7',
      );
      expect(
        mapOpeningHrefToMobileRoute('', category: 'events', id: 'e-4'),
        '/events/e-4',
      );
    });
  });
}
