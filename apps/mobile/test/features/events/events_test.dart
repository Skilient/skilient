import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/core/fakes/fakes.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/events/event_models.dart';
import 'package:skilient/features/events/event_screen.dart';
import 'package:skilient/features/events/events_screen.dart';
import 'package:skilient/features/me/shared/json_doc.dart';

import '../me/support.dart';

void main() {
  Json registration(String status, {int? place, Json? team}) => {'id': id(20), 'status': status, 'waitlist_position': place, 'ticket_type_id': id(40), 'team': team};

  test('says why there are no seats to talk about, as web does', () {
    final now = DateTime.utc(2026, 12, 28);
    ({StatusTag? tag, bool showSeats}) of(Json more) => EventCard(eventCard(more: more)).availability(now);
    expect(of(const {}), (tag: null, showSeats: true));
    expect(of({'block_reason': 'Registration has closed.'}).tag?.label, 'Registration closed');
    expect(of({'registration_closes_at': '2026-12-27T00:00:00Z'}).tag?.label, 'Registration closed');
    expect(of({'block_reason': 'Registration opens Fri 7 Mar, 10:00.'}).tag?.label, 'Registration opens Fri 7 Mar, 10:00');
    expect(of({'block_reason': 'For Computer Science only.'}).tag?.label, 'For Computer Science only');
    expect(of({'status': 'cancelled'}), (tag: null, showSeats: false));
  });

  test('says who can come', () {
    String rules(Json more) => EventPage(eventPage(more: more)).rules;
    expect(rules(const {}), 'For students at National University of Technology. Registration closes Thu 13 Mar, 00:00 (PKT).');
    expect(
      rules({
        'eligibility': {
          'scope': 'groups',
          'departments': ['Computer Science'],
          'batches': [2027],
        },
        'approval_mode': 'manual',
        'team': {'min': 2, 'max': 4},
        'registration_closes_at': null,
      }),
      'For Computer Science, 2027 at National University of Technology. An officer approves each registration. Register as a team of 2–4.',
    );
  });

  testWidgets('the list filters by type and opens an event', (tester) async {
    final campus = FakeCampus()..events = [eventCard(), eventCard(n: 2, title: 'Chai and code', type: 'social')];
    final app = campus.app();
    await app.start(tester, at: '/events');
    expect(find.text('Spring Hackathon'), findsOneWidget);
    expect(find.text('24 seats left · Free'), findsNWidgets(2));

    await tester.tap(find.text('Hackathon'));
    await tester.pumpAndSettle();
    expect(find.text('Chai and code'), findsNothing);
    await press(tester, 'Spring Hackathon');
    expect(app.location, '/events/${id(1)}');
  });

  testWidgets('a page of the website is not taken for an event', (tester) async {
    final campus = FakeCampus();
    final app = campus.app();
    await app.start(tester, at: '/events');
    app.router.push('/events/new').ignore();
    await tester.pumpAndSettle();
    expect(campus.web.opened, ['/events/new']);
    expect(app.location, '/events');
  });

  // Confirmed, waiting, and to be approved: each lands on the ticket, which says which.
  for (final (status, word) in [('confirmed', 'Valid'), ('waitlisted', 'Waitlisted'), ('pending', 'Waiting for approval')]) {
    testWidgets('registering ends $status', (tester) async {
      final campus = FakeCampus()
        ..registered = status
        ..ticketDoc = ticket(more: {'status': status, 'waitlist_position': status == 'waitlisted' ? 4 : null, if (status != 'confirmed') 'payload': null});
      final app = campus.app();
      await app.start(tester, at: '/events/${id(1)}');
      await press(tester, 'Register');
      await press(tester, 'Register');
      expect(campus.calls, ['registerEvent ${id(40)} [] |']);
      expect(app.location, '/events/${id(1)}/ticket');
      expect(find.text(word), findsOneWidget);
      if (status == 'waitlisted') expect(find.textContaining('Number 4 on the waitlist'), findsOneWidget);
    });
  }

  testWidgets('a full event offers its waitlist', (tester) async {
    final campus = FakeCampus()
      ..event = eventPage(
        more: {
          'ticket_types': [
            {'id': id(40), 'name': 'Student', 'price_pkr': null, 'left': 0},
          ],
        },
      );
    await campus.app().start(tester, at: '/events/${id(1)}');
    expect(find.text('Student · Free · full, waitlist open'), findsOneWidget);
    await press(tester, 'Register');
    expect(find.text('Join the waitlist'), findsOneWidget);
  });

  testWidgets('a closed event says so in place of the button', (tester) async {
    final campus = FakeCampus()..event = eventPage(more: {'block_reason': 'Registration has closed.'});
    await campus.app().start(tester, at: '/events/${id(1)}');
    expect(find.text('Registration has closed.'), findsOneWidget);
    expect(find.text('Register'), findsNothing);
  });

  testWidgets('a refusal while registering stays on the form', (tester) async {
    final campus = FakeCampus()..failures['registerEvent'] = fakeRefusal('community', 'block_closed');
    final app = campus.app();
    await app.start(tester, at: '/events/${id(1)}');
    await press(tester, 'Register');
    await press(tester, 'Register');
    expect(find.text('Registration has closed.'), findsOneWidget);
    expect(app.location, '/events/${id(1)}');
  });

  testWidgets("sends the host's questions and a team as web does", (tester) async {
    final campus = FakeCampus()
      ..event = eventPage(
        more: {
          'team': {'min': 2, 'max': 4},
          'questions': [
            {'position': 1, 'label': 'Why this event?', 'kind': 'short', 'options': <String>[], 'required': true},
            {
              'position': 2,
              'label': 'T-shirt',
              'kind': 'single',
              'options': ['Small', 'Large'],
              'required': false,
            },
            {
              'position': 3,
              'label': 'Tracks',
              'kind': 'multi',
              'options': ['Web', 'Mobile', 'Data'],
              'required': false,
            },
          ],
        },
      );
    await campus.app().start(tester, at: '/events/${id(1)}');
    await press(tester, 'Register');
    await press(tester, 'Register');
    expect(campus.calls, isEmpty);
    expect(find.text('Answer this question.'), findsOneWidget);
    expect(find.text('Name your team.'), findsOneWidget);

    await tester.enterText(field('Why this event? (required)'), ' To learn ');
    await press(tester, 'Large');
    await press(tester, 'Data');
    await press(tester, 'Web');
    await press(tester, 'Join a team with its code');
    await tester.enterText(field('Team code'), 'abc234');
    await press(tester, 'Register');
    // Several choices are a list inside their own string, in the host's order.
    expect(campus.calls.single, r'registerEvent 00000000-0000-4000-8000-000000000040 ["To learn","Large","[\"Web\",\"Data\"]"] |ABC234');
  });

  testWidgets('a paid ticket, managing and check-in are the website’s', (tester) async {
    final campus = FakeCampus()
      ..event = eventPage(
        more: {
          'paid': true,
          'officer': true,
          'staff': true,
          'ticket_types': [
            {'id': id(41), 'name': 'Outside student', 'price_pkr': 1500, 'left': 9},
          ],
        },
      );
    await campus.app().start(tester, at: '/events/${id(1)}');
    await press(tester, 'Manage on the website');
    await press(tester, 'Check people in on the website');
    await press(tester, 'Register');
    expect(find.textContaining('You pay CS Society directly (PKR 1,500), on the website.'), findsOneWidget);
    await press(tester, 'Get this ticket on the website');
    expect(campus.web.opened, ['/events/${id(1)}/manage', '/events/${id(1)}/check-in', '/events/${id(1)}']);
    expect(campus.calls, isEmpty);
  });

  testWidgets('someone registered opens their ticket and the chat', (tester) async {
    final campus = FakeCampus()
      ..event = eventPage(
        more: {
          'registration': registration('waitlisted', place: 2, team: {'name': 'Null Pointers', 'code': 'TEAMCODE', 'members': 2}),
        },
      );
    final app = campus.app();
    await app.start(tester, at: '/events/${id(1)}');
    expect(find.text('Number 2 on the waitlist'), findsOneWidget);
    expect(find.text('Team Null Pointers'), findsOneWidget);
    await press(tester, 'Event chat');
    expect(app.location, '/chat/${id(70)}');
  });

  testWidgets('feedback needs a rating, and is sent once', (tester) async {
    final campus = FakeCampus()..event = eventPage(more: {'status': 'ended', 'feedback_open': true, 'registration': registration('confirmed')});
    await pumpScreen(tester, EventScreen(id(1)), overrides: campus.overrides, size: const Size(390, 2400));
    await tester.pumpAndSettle();
    await press(tester, 'Send feedback');
    expect(find.text('Pick a rating.'), findsOneWidget);
    await tester.tap(find.text('4'));
    await tester.enterText(field('Anything to add (optional)'), 'Great mentors');
    campus.failures['submitEventFeedback'] = fakeRefusal('community', 'feedback_given');
    await press(tester, 'Send feedback');
    expect(campus.calls, ['submitEventFeedback 4 Great mentors']);
    expect(find.text('Thanks: the society sees the totals.'), findsOneWidget, reason: 'given already is as good as sent');
  });

  testWidgets('an event that is gone says so', (tester) async {
    final campus = FakeCampus()..failures['eventPage'] = fakeRefusal('community', 'event_not_found');
    final app = campus.app();
    await app.start(tester, at: '/events/${id(9)}');
    expect(find.text("We couldn't find this event"), findsOneWidget);
    await press(tester, 'See other events');
    expect(app.location, '/events');
  });

  pageTests(
    'the Events tab',
    'events',
    () => const EventsScreen(),
    campus: () => FakeCampus()
      ..events = [
        eventCard(more: {'my_status': 'confirmed'}),
        eventCard(
          n: 2,
          title: 'Chai and code',
          type: 'social',
          more: {
            'society': null,
            'host': {'type': 'user', 'name': 'Bilal Ahmed', 'username': 'bilal'},
            'seats_left': 0,
            'friends_going': 0,
          },
        ),
        eventCard(n: 3, title: 'Intro to Rust', type: 'workshop', more: {'own_university': false, 'university': 'LUMS', 'block_reason': 'For students at LUMS only.'}),
      ],
    height: 1100,
  );
  pageTests('no events', 'events_empty', () => const EventsScreen(), campus: () => FakeCampus()..events = []);
  pageTests('events that fail to load', 'events_error', () => const EventsScreen(), campus: () => FakeCampus()..failures['societyEvents'] = noConnection);
  pageTests('an event', 'event', () => EventScreen(id(1)), campus: FakeCampus.new, height: 1150);
  pageTests(
    'a cancelled event',
    'event_cancelled',
    () => EventScreen(id(1)),
    campus: () => FakeCampus()..event = eventPage(more: {'status': 'cancelled', 'cancel_reason': 'The auditorium flooded', 'block_reason': 'This event was cancelled.'}),
    height: 1150,
  );
  pageTests(
    'the registration form',
    'register',
    () => EventScreen(id(1)),
    campus: () => FakeCampus()
      ..event = eventPage(
        more: {
          'team': {'min': 2, 'max': 4},
          'questions': [
            {'position': 1, 'label': 'Why this event?', 'kind': 'long', 'options': <String>[], 'required': true},
          ],
        },
      ),
    height: 1000,
    then: (tester) => tester.tap(find.widgetWithText(SkButton, 'Register')),
  );
}
