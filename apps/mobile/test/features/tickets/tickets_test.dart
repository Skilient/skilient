import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/core/fakes/fakes.dart';
import 'package:skilient/core/push/push_client.dart';
import 'package:skilient/features/me/shared/phone_data.dart';
import 'package:skilient/features/tickets/saved_tickets.dart';
import 'package:skilient/features/tickets/ticket_screen.dart';
import 'package:skilient/features/tickets/tickets_data.dart';
import 'package:skilient/features/tickets/tickets_screen.dart';

import '../me/support.dart';

void main() {
  group('kept on the phone', () {
    late MapStore store;
    late FakeSessionStore session;
    late PersonalData data;
    late SavedTickets saved;
    setUp(() {
      store = MapStore();
      session = FakeSessionStore(fakeSession());
      data = PersonalData(store, session);
      saved = SavedTickets(data);
    });
    tearDown(() => data.dispose());

    Future<List<String>> kept() async => [for (final t in await saved.all()) t.eventId];
    final at = DateTime.utc(2026, 12, 28);

    test('the last ten opened; the eleventh pushes out the one opened longest ago', () async {
      for (var n = 1; n <= 10; n++) {
        await saved.keep(id(n), ticket(), at);
      }
      // Opening the first again makes it the latest.
      await saved.keep(id(1), ticket(), at);
      await saved.keep(id(11), ticket(), at);
      expect(await kept(), [
        for (final n in [11, 1, 10, 9, 8, 7, 6, 5, 4, 3]) id(n),
      ]);
    });

    test('everything goes at sign-out, and a copy still being saved goes with it', () async {
      await saved.keep(id(1), ticket(), at);
      expect(store.values, isNotEmpty);
      final late = saved.keep(id(2), ticket(), at);
      await session.clear();
      await late;
      await pumpEventQueue();
      expect(store.values, isEmpty);
      await saved.keep(id(3), ticket(), at);
      expect(store.values, isEmpty, reason: 'nobody is signed in');
    });

    test('a new token for the same person keeps them', () async {
      await saved.keep(id(1), ticket(), at);
      await session.save(fakeSession());
      await pumpEventQueue();
      expect(await kept(), [id(1)]);
    });

    test("someone else's are never shown, and are deleted when found", () async {
      store.values[PersonalData.tickets] = jsonEncode({
        'owner': id(99),
        'value': [
          {'event': id(1), 'at': '2026-12-28T00:00:00Z', 'doc': ticket()},
        ],
      });
      expect(await saved.all(), isEmpty);
      expect(store.values, isEmpty);
    });

    test('storage that fails costs only the copy', () async {
      store.broken = true;
      await saved.keep(id(1), ticket(), at);
      expect(await saved.all(), isEmpty);
    });
  });

  test("words for cancelling follow web's", () {
    String warning(Map<String, Object?>? team) => Ticket(ticket(more: {'team': team})).cancelWarning;
    expect(warning(null), 'Cancelling frees your seat for the next person on the waitlist.');
    expect(warning({'name': 'Null', 'code': 'x', 'is_captain': false, 'other_members': 2}), startsWith("You'll leave Team Null"));
    expect(warning({'name': 'Null', 'code': 'x', 'is_captain': true, 'other_members': 1}), startsWith('Your teammate stays registered on Team Null'));
    expect(warning({'name': 'Null', 'code': 'x', 'is_captain': true, 'other_members': 0}), startsWith("You're the only member"));
  });

  testWidgets('a ticket opened once opens again with no connection, marked as a saved copy', (tester) async {
    final campus = FakeCampus();
    final app = campus.app();
    await app.start(tester, at: '/events/${id(1)}/ticket');
    expect(find.bySemanticsLabel('Ticket code DOORCODE'), findsOneWidget);
    expect(find.text('Saved copy'), findsNothing);

    // The phone starts again later, underground.
    campus
      ..now = DateTime.utc(2027, 1, 3)
      ..failures['*'] = noConnection;
    await campus.app().start(tester, at: '/me/tickets');
    expect(find.text('Saved on this phone'), findsOneWidget);
    expect(find.textContaining('Last updated 28 Dec, 14:30'), findsOneWidget);
    await press(tester, 'Spring Hackathon');
    expect(find.bySemanticsLabel('Ticket code DOORCODE'), findsOneWidget);
    expect(find.text('Saved copy'), findsOneWidget);
    expect(find.text("Last updated 28 Dec, 14:30. You're offline, so a new time or place may be missing."), findsOneWidget);
  });

  testWidgets('signing out deletes them', (tester) async {
    final campus = FakeCampus();
    final app = campus.app();
    await app.start(tester, at: '/events/${id(1)}/ticket');
    expect(campus.store.values, contains(PersonalData.tickets));
    app.router.go('/me');
    await tester.pumpAndSettle();
    await tester.dragUntilVisible(find.text('Sign out'), find.text('Tickets'), const Offset(0, -300));
    await press(tester, 'Sign out');
    expect(campus.auth.calls, ['signOut']);
    expect(campus.store.values, isEmpty);
    expect(app.location, startsWith('/welcome'));
  });

  testWidgets('a ticket that no longer exists is forgotten', (tester) async {
    final campus = FakeCampus();
    await campus.app().start(tester, at: '/events/${id(1)}/ticket');
    campus.failures['eventTicket'] = fakeRefusal('community', 'ticket_not_found');
    await campus.app().start(tester, at: '/events/${id(1)}/ticket');
    expect(find.text("You don't have a ticket"), findsOneWidget);
    expect((jsonDecode(campus.store.values[PersonalData.tickets]!) as Map)['value'], isEmpty);
  });

  testWidgets('cancelling asks first, then shows the ticket cancelled', (tester) async {
    final campus = FakeCampus();
    await pumpScreen(tester, TicketScreen(id(1)), overrides: campus.overrides, size: const Size(390, 1600));
    await tester.pumpAndSettle();
    await press(tester, 'Cancel registration');
    await press(tester, 'Cancel');
    expect(campus.calls, isEmpty);
    await press(tester, 'Cancel registration');
    await press(tester, 'Cancel registration');
    expect(campus.calls, ['cancelRegistration']);
    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.text('Registration cancelled.'), findsOneWidget);
    expect(find.bySemanticsLabel('Ticket code DOORCODE'), findsNothing);
  });

  testWidgets('offers reminders until they are on', (tester) async {
    final campus = FakeCampus();
    await pumpScreen(tester, TicketScreen(id(1)), overrides: campus.overrides, size: const Size(390, 1600));
    await tester.pumpAndSettle();
    await press(tester, 'Turn on notifications');
    expect(campus.push.current, PushPermission.granted);
    expect(find.text('Get reminded on this phone?'), findsNothing);
  });

  testWidgets('a held seat is paid for on the website', (tester) async {
    final campus = FakeCampus()
      ..ticketDoc = ticket(
        more: {
          'status': 'held',
          'payload': null,
          'hold_expires_at': '2031-03-01T10:00:00Z',
          'ticket_type': {'name': 'Student', 'price_pkr': 500},
        },
      );
    await pumpScreen(tester, TicketScreen(id(1)), overrides: campus.overrides, size: const Size(390, 1600));
    await tester.pumpAndSettle();
    expect(find.textContaining('Your seat is held until 1 Mar, 15:00.'), findsOneWidget);
    await press(tester, 'Pay on the website');
    expect(campus.web.opened, ['/events/${id(1)}/ticket']);
  });

  pageTests('a ticket', 'ticket', () => TicketScreen(id(1)), campus: FakeCampus.new, height: 1180);
  pageTests(
    'a ticket already used',
    'ticket_checked_in',
    () => TicketScreen(id(1)),
    campus: () => FakeCampus()
      ..push.current = PushPermission.granted
      ..ticketDoc = ticket(
        more: {
          'can_cancel': false,
          'checked_in': [
            {'session_id': id(30), 'at': '2031-03-14T04:05:00Z'},
          ],
        },
      ),
    height: 1000,
  );
  pageTests(
    'a ticket waiting for approval',
    'ticket_pending',
    () => TicketScreen(id(1)),
    campus: () => FakeCampus()..ticketDoc = ticket(more: {'status': 'pending', 'payload': null}),
  );
  pageTests(
    'the tickets',
    'tickets',
    () => const TicketsScreen(),
    campus: () => FakeCampus()
      ..tickets = {
        'upcoming': [
          eventCard(more: {'registration_status': 'waitlisted', 'waitlist_position': 4}),
        ],
        'past': [
          eventCard(n: 2, title: 'Chai and code', type: 'social', more: {'status': 'ended', 'registration_status': 'confirmed'}),
        ],
      },
  );
  pageTests('no tickets', 'tickets_empty', () => const TicketsScreen(), campus: () => FakeCampus()..tickets = {'upcoming': <Object>[], 'past': <Object>[]});
  pageTests(
    'the saved copy with no connection',
    'ticket_offline',
    () => TicketScreen(id(1)),
    campus: () => FakeCampus()
      ..failures['*'] = noConnection
      ..store.values[PersonalData.tickets] = jsonEncode({
        'owner': fakeUserId,
        'value': [
          {'event': id(1), 'at': '2026-12-28T09:30:00Z', 'doc': ticket()},
        ],
      }),
    height: 1180,
  );
}
