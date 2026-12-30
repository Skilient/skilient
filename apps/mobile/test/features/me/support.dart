import 'dart:convert';
import 'dart:io';

import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skilient/app.dart';
import 'package:skilient/core/fakes/fakes.dart';
import 'package:skilient/core/storage/key_value_store.dart';
import 'package:skilient/features/me/shared/json_doc.dart';
import 'package:skilient/features/me/shared/phone_data.dart';
import 'package:skilient/features/me/shared/share_links.dart' show shareTextProvider;
import 'package:skilient/features/settings/about.dart' show appVersionProvider;
import 'package:skilient/features/settings/two_factor.dart' show openAuthenticatorProvider;
import 'package:skilient/gen/skilient/community/v1/community.connect.spec.dart' show CommunityService;
import 'package:skilient/gen/skilient/community/v1/community.pb.dart' hide EventSession;
import 'package:skilient/gen/skilient/messaging/v1/messaging.connect.spec.dart' show MessagingService;
import 'package:skilient/gen/skilient/messaging/v1/messaging.pb.dart' show EventChatResponse, GetOrCreateDmResponse, UnreadChatCountResponse;
import 'package:skilient/gen/skilient/notify/v1/notify.connect.spec.dart' show NotifyService;
import 'package:skilient/gen/skilient/notify/v1/notify.pb.dart' show UnreadCountResponse;
import 'package:skilient/gen/skilient/people/v1/people.connect.spec.dart' show PeopleService;
import 'package:skilient/gen/skilient/people/v1/people.pb.dart';
import 'package:skilient/providers.dart';
import 'package:skilient/router.dart';

import '../../support/pump.dart';
import '../auth/support.dart';

export '../../support/pump.dart';
export '../auth/support.dart' show Api, field, press, settleImages;

String id(int n) => '00000000-0000-4000-8000-${'$n'.padLeft(12, '0')}';

/// Storage in memory. [broken] acts out a phone whose storage fails.
class MapStore implements KeyValueStore {
  final values = <String, String>{};
  bool broken = false;

  void _check() {
    if (broken) throw const FileSystemException('full');
  }

  @override
  Future<String?> read(String key) async {
    _check();
    return values[key];
  }

  @override
  Future<void> write(String key, String value) async {
    _check();
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    _check();
    values.remove(key);
  }
}

connect.ConnectException get noConnection => connect.ConnectException(connect.Code.unavailable, 'no connection', cause: const SocketException('no connection'));

/// The services behind these screens, kept in memory. Tests change the fields and read [calls].
class FakeCampus {
  FakeCampus({this.more});

  /// What a test adds or replaces.
  final void Function(Api b)? more;

  /// Every write, in order.
  final calls = <String>[];

  /// Thrown by the methods with these names until removed; `*` is every method.
  final failures = <String, connect.ConnectException>{};

  final store = MapStore(), settings = MapStore();
  final session = FakeSessionStore(fakeSession());
  final web = FakeWebOpener();
  final push = FakePushClient();
  final realtime = FakeRealtimeClient();
  final shared = <String>[];
  late final auth = FakeAuthRepository(session);
  DateTime now = DateTime.utc(2026, 12, 28, 9, 30);

  List<Json> events = [eventCard()];
  Json event = eventPage();
  Json ticketDoc = ticket();
  Json tickets = {
    'upcoming': [eventCard()..['registration_status'] = 'confirmed'],
    'past': <Json>[],
  };
  String registered = 'confirmed';

  void fail(String name) {
    if (failures[name] ?? failures['*'] case final f?) throw f;
  }

  void write(String name, [String detail = '']) {
    calls.add(detail.isEmpty ? name : '$name $detail');
    fail(name);
  }

  void register(Api b) {
    b
      ..unary(NotifyService.unreadCount, (req, ctx) async => UnreadCountResponse())
      ..unary(MessagingService.unreadChatCount, (req, ctx) async => UnreadChatCountResponse())
      ..unary(PeopleService.pendingFriendRequestCount, (req, ctx) async => PendingFriendRequestCountResponse(count: 2))
      ..unary(MessagingService.eventChat, (req, ctx) async => EventChatResponse(threadId: id(70)))
      ..unary(MessagingService.getOrCreateDm, (req, ctx) async {
        write('getOrCreateDm', req.username);
        return GetOrCreateDmResponse(threadId: id(71));
      })
      ..unary(PeopleService.getShell, (req, ctx) async {
        fail('getShell');
        return GetShellResponse(
          me: GetShellResponse_Me(
            userId: fakeUserId,
            fullName: 'Ayesha Khan',
            username: 'ayeshakhan',
            universityName: 'National University of Technology',
            role: 'student',
            status: 'active',
          ),
        );
      })
      ..unary(CommunityService.societyEvents, (req, ctx) async {
        fail('societyEvents');
        return SocietyEventsResponse(
          json: jsonEncode([
            for (final e in events)
              if (req.type.isEmpty || e['type'] == req.type) e,
          ]),
        );
      })
      ..unary(CommunityService.eventPage, (req, ctx) async {
        fail('eventPage');
        return EventPageResponse(json: jsonEncode(event));
      })
      ..unary(CommunityService.registerEvent, (req, ctx) async {
        write('registerEvent', '${req.ticketTypeId} ${req.answersJson} ${req.teamCreate}|${req.teamCode}');
        return RegisterEventResponse(status: registered, registrationId: id(20));
      })
      ..unary(CommunityService.cancelRegistration, (req, ctx) async {
        write('cancelRegistration');
        ticketDoc = {...ticketDoc, 'status': 'cancelled', 'payload': null, 'can_cancel': false};
        return CancelRegistrationResponse();
      })
      ..unary(CommunityService.myTickets, (req, ctx) async {
        fail('myTickets');
        return MyTicketsResponse(json: jsonEncode(tickets));
      })
      ..unary(CommunityService.eventTicket, (req, ctx) async {
        fail('eventTicket');
        return EventTicketResponse(json: jsonEncode({...ticketDoc, 'id': req.eventId}));
      })
      ..unary(CommunityService.submitEventFeedback, (req, ctx) async {
        write('submitEventFeedback', '${req.rating} ${req.comment}');
        return SubmitEventFeedbackResponse();
      });
    more?.call(b);
  }

  late final List<Override> overrides = [
    sessionStoreProvider.overrideWithValue(session),
    authRepositoryProvider.overrideWithValue(auth),
    apiClientProvider.overrideWithValue(FakeApiClient(register)),
    webOpenerProvider.overrideWithValue(web),
    pushClientProvider.overrideWithValue(push),
    realtimeClientProvider.overrideWithValue(realtime),
    personalStoreProvider.overrideWithValue(store),
    phoneSettingsProvider.overrideWithValue(settings),
    clockProvider.overrideWithValue(() => now),
    shareTextProvider.overrideWithValue((text) async => shared.add(text)),
    openAuthenticatorProvider.overrideWithValue((uri) async => false),
    appVersionProvider.overrideWith((ref) async => '0.1.0 (12)'),
  ];

  /// The app's own router over these, signed in.
  CampusApp app() => CampusApp(this);
}

class CampusApp {
  CampusApp(this.campus);

  final FakeCampus campus;
  late GoRouter router;

  /// The page on top, pushed ones included.
  String get location => router.state.uri.toString();

  Future<void> start(WidgetTester tester, {required String at}) async {
    SharedPreferences.setMockInitialValues({'welcome_seen': true});
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = phone;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    // A scope of its own even when a test starts a second app.
    await tester.pumpWidget(ProviderScope(key: UniqueKey(), retry: (_, _) => null, overrides: campus.overrides, child: const SkilientApp()));
    router = ProviderScope.containerOf(tester.element(find.byType(SkilientApp))).read(routerProvider);
    await tester.pumpAndSettle();
    router.go(at);
    await tester.pumpAndSettle();
  }
}

/// A page's state in light and dark, then for TalkBack and with text at 1.3: all of it, not just its first screenful.
void pageTests(
  String name,
  String golden,
  Widget Function() screen, {
  required FakeCampus Function() campus,
  double height = 844,
  Future<void> Function(WidgetTester tester)? then,
}) {
  final size = Size(phone.width, height);
  Future<void> ready(WidgetTester tester) async {
    await tester.pumpAndSettle();
    await then?.call(tester);
    await settleImages(tester);
  }

  goldenTest(name, golden, screen, overrides: () => campus().overrides, settle: ready, size: size);
  testWidgets('$name is accessible, and fits text at 1.3', (tester) async {
    await pumpScreen(tester, screen(), overrides: campus().overrides, size: size);
    await ready(tester);
    await expectAccessible(tester);
    await tester.pumpWidget(const SizedBox());
    await pumpScreen(tester, screen(), overrides: campus().overrides, size: Size(phone.width, height * 1.6), textScale: 1.3);
    await ready(tester);
    expect(tester.takeException(), isNull);
  });
}

/// An event well in the future, so that no test depends on today.
Json eventCard({int n = 1, String title = 'Spring Hackathon', String type = 'hackathon', Json? more}) => {
  'id': id(n),
  'title': title,
  'type': type,
  'status': 'published',
  'starts_at': '2031-03-14T04:00:00Z',
  'ends_at': '2031-03-14T13:00:00Z',
  'location': 'Main auditorium',
  'link': null,
  'cover_path': null,
  'society': {'id': id(50), 'name': 'CS Society', 'slug': 'cs-society', 'logo_path': null},
  'host': {'type': 'society'},
  'university': 'National University of Technology',
  'own_university': true,
  'seats_left': 24,
  'paid': false,
  'friends_going': 3,
  'my_status': null,
  ...?more,
};

Json eventPage({Json? more}) => {
  ...eventCard(),
  'description': 'Build something useful in a day.\n\nBring a laptop. Details: https://example.com/hack',
  'eligibility': {'scope': 'university'},
  'approval_mode': 'automatic',
  'registration_closes_at': '2031-03-12T19:00:00Z',
  'record_kinds': ['attended', 'result'],
  'volunteer_hours': false,
  'team': null,
  'refund_policy': 'none',
  'officer': false,
  'staff': false,
  'block_reason': null,
  'cohosts': <Json>[],
  'cohost_users': <Json>[],
  'my_cohost_invite': false,
  'cohost_invites': <Json>[],
  'sessions': [
    {'id': id(30), 'title': 'Opening', 'starts_at': '2031-03-14T04:00:00Z', 'ends_at': '2031-03-14T05:00:00Z'},
    {'id': id(31), 'title': 'Demos', 'starts_at': '2031-03-14T11:00:00Z', 'ends_at': '2031-03-14T13:00:00Z'},
  ],
  'ticket_types': [
    {'id': id(40), 'name': 'Student', 'capacity': 60, 'price_pkr': null, 'left': 24},
  ],
  'questions': <Json>[],
  'registration': null,
  'feedback_open': false,
  ...?more,
};

Json ticket({Json? more}) => {
  ...eventCard(),
  'registration_id': id(20),
  'status': 'confirmed',
  'event_status': 'published',
  'ticket_type': {'name': 'Student', 'price_pkr': null},
  'refund_policy': 'none',
  'can_cancel': true,
  'checked_in': <Json>[],
  'sessions': eventPage()['sessions'],
  'payload': 'ticket for the door',
  'code': 'DOORCODE',
  'name': 'Ayesha Khan',
  'team': null,
  ...?more,
};
