import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:skilient_mobile/core/auth/session_controller.dart';
import 'package:skilient_mobile/core/auth/token_store.dart';
import 'package:skilient_mobile/core/models/auth_models.dart';
import 'package:skilient_mobile/core/models/events_models.dart';
import 'package:skilient_mobile/core/models/shell_models.dart';
import 'package:skilient_mobile/core/network/api_config.dart';
import 'package:skilient_mobile/core/network/media_uploader.dart';
import 'package:skilient_mobile/core/network/realtime_socket.dart';
import 'package:skilient_mobile/core/network/skilient_rpc_client.dart';
import 'package:skilient_mobile/core/providers.dart';
import 'package:skilient_mobile/core/storage/offline_cache.dart';
import 'package:skilient_mobile/core/theme/skilient_theme.dart';
import 'package:skilient_mobile/core/widgets/widgets.dart';
import 'package:skilient_mobile/features/events/events_feature.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

// ---------------------------------------------------------------------------
// Test Harnesses
// ---------------------------------------------------------------------------

class _TestSessionController extends SessionController {
  _TestSessionController(this._initialState);

  final SessionState _initialState;

  @override
  SessionState build() => _initialState;
}

class _RecordedRpc {
  _RecordedRpc(this.service, this.method, this.body, this.headers);

  final String service;
  final String method;
  final Map<String, dynamic> body;
  final Map<String, String> headers;
}

class _FakeWebSocketChannel implements WebSocketChannel {
  final _incoming = StreamController<dynamic>.broadcast();
  final _outgoing = StreamController<dynamic>.broadcast();
  final List<Map<String, dynamic>> sentFrames = [];

  _FakeWebSocketChannel() {
    _outgoing.stream.listen((raw) {
      sentFrames
          .add(Map<String, dynamic>.from(jsonDecode(raw.toString()) as Map));
    });
  }

  void pushFromServer(Map<String, dynamic> frame) {
    _incoming.add(jsonEncode(frame));
  }

  @override
  int? get closeCode => null;

  @override
  String? get closeReason => null;

  @override
  String? get protocol => null;

  @override
  Future<void> get ready => Future.value();

  @override
  Stream<dynamic> get stream => _incoming.stream;

  @override
  WebSocketSink get sink => _FakeSink(_outgoing.sink, _incoming);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSink implements WebSocketSink {
  _FakeSink(this._out, this._in);

  final StreamSink<dynamic> _out;
  final StreamController<dynamic> _in;

  @override
  void add(dynamic data) => _out.add(data);

  @override
  void addError(Object error, [StackTrace? stackTrace]) =>
      _out.addError(error, stackTrace);

  @override
  Future<dynamic> addStream(Stream<dynamic> stream) => _out.addStream(stream);

  @override
  Future<dynamic> close([int? closeCode, String? closeReason]) async {
    await _out.close();
    if (!_in.isClosed) await _in.close();
  }

  @override
  Future<dynamic> get done => _out.done;
}

class _PassThroughEncoder implements ImageEncoder {
  @override
  Future<EncodedImage> encodeWebp(
    Uint8List input, {
    int maxDimension = 1920,
    int quality = 82,
  }) async {
    return EncodedImage(bytes: input, width: 1200, height: 630);
  }
}

SessionState _signedInSession({
  String userId = 'user-me',
  String fullName = 'Zainab Tariq',
  String username = 'zainab',
  String universityName = 'LUMS',
}) {
  return SessionState(
    status: SessionStatus.authenticated,
    tokens: SessionTokens(
      accessToken: 'test-access-token',
      refreshToken: 'test-refresh-token',
      expiresAt: DateTime.utc(2099, 1, 1),
      sessionId: 'sess-1',
      aal: 'aal1',
    ),
    shell: ShellData(
      me: ShellMe(
        userId: userId,
        fullName: fullName,
        username: username,
        avatarPath: '',
        universityId: 'uni-lums',
        universityName: universityName,
        role: 'student',
        status: 'active',
        onboardingComplete: true,
      ),
      badges: const ShellBadges(),
      tour: const TourProgress(completed: true),
    ),
  );
}

const _testConfig = ApiConfig(
  apiBaseUrl: 'https://api.skilient.test',
  realtimeUrl: 'wss://rt.skilient.test/realtime',
  mediaBaseUrl: 'https://media.skilient.test',
);

/// Minimal valid 1x1 transparent PNG bytes for testing cover image uploads.
final Uint8List _validPngBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
);

SkilientRpcClient _makeMockRpc(
  Future<http.Response> Function(
    String service,
    String method,
    Map<String, dynamic> body,
    Map<String, String> headers,
  ) handler,
  List<_RecordedRpc> calls,
) {
  final httpClient = MockClient((req) async {
    if (req.method == 'PUT') {
      return http.Response('', 201);
    }
    final segments = req.url.pathSegments;
    final rpcIndex = segments.indexOf('rpc');
    final service = rpcIndex >= 0 && rpcIndex + 1 < segments.length
        ? segments[rpcIndex + 1]
        : '';
    final method = rpcIndex >= 0 && rpcIndex + 2 < segments.length
        ? segments[rpcIndex + 2]
        : '';
    final body = req.body.isNotEmpty
        ? Map<String, dynamic>.from(jsonDecode(req.body) as Map)
        : <String, dynamic>{};
    calls.add(_RecordedRpc(service, method, body, req.headers));
    return handler(service, method, body, req.headers);
  });

  return SkilientRpcClient(
    config: _testConfig,
    tokenStore: MemoryTokenStore(
      SessionTokens(
        accessToken: 'test-access-token',
        refreshToken: 'test-refresh-token',
        expiresAt: DateTime.utc(2099, 1, 1),
        sessionId: 'sess-1',
        aal: 'aal1',
      ),
    ),
    httpClient: httpClient,
    clock: () => DateTime.utc(2026, 12, 23, 12, 0, 0),
  );
}

http.Response _jsonOk(Map<String, dynamic> body) =>
    http.Response(jsonEncode(body), 200);

void _setPhoneViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(430, 932);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

Widget _buildApp({
  required String initialLocation,
  required SkilientRpcClient rpc,
  MemoryOfflineCache? cache,
  RealtimeSocket? socket,
  MediaUploader? uploader,
  QrScannerBuilder? scannerBuilder,
}) {
  final router = GoRouter(
    initialLocation: initialLocation,
    routes: [
      ...eventsRoutes(),
      GoRoute(
        path: '/chat/:threadId',
        builder: (_, state) => Scaffold(
          body: Text('Chat ${state.pathParameters['threadId']}'),
        ),
      ),
    ],
  );

  return ProviderScope(
    overrides: [
      apiConfigProvider.overrideWithValue(_testConfig),
      rpcClientProvider.overrideWithValue(rpc),
      offlineCacheProvider.overrideWithValue(cache ?? MemoryOfflineCache()),
      sessionProvider.overrideWith(
        () => _TestSessionController(_signedInSession()),
      ),
      if (socket != null) realtimeSocketProvider.overrideWithValue(socket),
      if (uploader != null) mediaUploaderProvider.overrideWithValue(uploader),
      if (scannerBuilder != null)
        qrScannerBuilderProvider.overrideWithValue(scannerBuilder),
    ],
    child: MaterialApp.router(
      theme: SkilientTheme.light(),
      routerConfig: router,
    ),
  );
}

void main() {
  setUpAll(() {
    SkilientTypography.useSystemFallback = true;
  });

  // -------------------------------------------------------------------------
  // 1. Societies Directory, Detail & Induction Apply
  // -------------------------------------------------------------------------
  group('Societies directory, detail & induction apply', () {
    testWidgets(
      'lists societies with University/All filter, opens detail, joins, and applies to induction',
      (tester) async {
        final calls = <_RecordedRpc>[];
        var joined = false;
        var applied = false;

        final rpc = _makeMockRpc((service, method, body, headers) async {
          switch ('$service/$method') {
            case 'community/SocietiesDirectory':
              return _jsonOk({
                'json': jsonEncode({
                  'university': 'LUMS',
                  'items': [
                    {
                      'id': 'soc-1',
                      'slug': 'spades',
                      'name': 'SPADES',
                      'category': 'technology',
                      'about': 'Science and engineering society at LUMS.',
                      'status': 'verified',
                      'membership_mode': 'open',
                      'university': 'LUMS',
                      'university_id': 'uni-lums',
                      'members': 142,
                      'followers': 310,
                      'open_rounds': 1,
                      'following': false,
                      'member': false,
                    },
                    {
                      'id': 'soc-2',
                      'slug': 'nust-acm',
                      'name': 'NUST ACM',
                      'category': 'technology',
                      'about': 'Computing chapter at NUST.',
                      'status': 'verified',
                      'membership_mode': 'open',
                      'university': 'NUST',
                      'university_id': 'uni-nust',
                      'members': 210,
                      'followers': 400,
                      'open_rounds': 0,
                      'following': false,
                      'member': false,
                    },
                  ],
                  'mine': [],
                }),
              });
            case 'community/SocietyPage':
              return _jsonOk({
                'json': jsonEncode({
                  'id': 'soc-1',
                  'slug': 'spades',
                  'name': 'SPADES',
                  'category': 'technology',
                  'about': 'Science and engineering society at LUMS.',
                  'status': 'verified',
                  'membership_mode': 'open',
                  'university': 'LUMS',
                  'members': joined ? 143 : 142,
                  'followers': 310,
                  'open_rounds': 1,
                  'officer': true,
                  'president': true,
                  'my_role': joined ? 'member' : null,
                  'following': joined,
                  'join_requested': false,
                  'roll_call': [
                    {
                      'user_id': 'u-pres',
                      'name': 'Bilal Ahmed',
                      'username': 'bilal',
                      'avatar_path': '',
                      'role': 'president',
                      'title': 'President',
                    },
                  ],
                  'rounds': [
                    {
                      'id': 'round-1',
                      'title': 'Fall 2026 Core Induction',
                      'deadline': '2026-12-30T18:00:00Z',
                      'status': 'open',
                      'seats': 6,
                    },
                  ],
                }),
                'tiers': {'u-pres': 'radiant'},
              });
            case 'community/SocietyEventList':
              return _jsonOk({'json': jsonEncode([])});
            case 'messaging/SocietyChat':
              return _jsonOk({'threadId': 'thread-soc-1'});
            case 'community/JoinSociety':
              joined = true;
              return _jsonOk({'result': 'member'});
            case 'community/InductionRoundPage':
              return _jsonOk({
                'json': jsonEncode({
                  'id': 'round-1',
                  'title': 'Fall 2026 Core Induction',
                  'description': 'Join our technical workshops team.',
                  'deadline': '2026-12-30T18:00:00Z',
                  'status': 'open',
                  'closed': false,
                  'officer': true,
                  'roles': [
                    {
                      'id': 'role-1',
                      'title': 'Workshop Lead',
                      'seats': 4,
                      'filled': 1,
                      'skill_ids': ['systems'],
                    },
                  ],
                  'questions': ['What workshop would you run?'],
                  'mine': applied
                      ? {'id': 'app-1', 'status': 'pending', 'role_id': 'role-1'}
                      : null,
                  'applications': [],
                }),
              });
            case 'community/ApplyInduction':
              applied = true;
              return _jsonOk({'applicationId': 'app-1'});
            default:
              return _jsonOk({});
          }
        }, calls);

        await tester.pumpWidget(
          _buildApp(initialLocation: '/societies', rpc: rpc),
        );
        await tester.pumpAndSettle();

        // Default University scope shows LUMS society and hides NUST society
        expect(find.text('SPADES'), findsOneWidget);
        expect(find.text('142 members'), findsOneWidget);
        expect(find.text('Verified'), findsOneWidget);
        expect(find.text('NUST ACM'), findsNothing);

        // Switch to All scope -> both appear
        await tester.tap(find.byKey(const ValueKey('societies_scope_all')));
        await tester.pumpAndSettle();
        expect(find.text('NUST ACM'), findsOneWidget);

        // Open SPADES detail
        await tester.tap(find.text('SPADES'));
        await tester.pumpAndSettle();

        expect(find.text('Verified society'), findsOneWidget);
        expect(find.text('Bilal Ahmed'), findsOneWidget);
        expect(find.text('Fall 2026 Core Induction'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('society_chat_button')),
          findsOneWidget,
        );

        // Join society
        await tester.tap(find.byKey(const ValueKey('society_join_button')));
        await tester.pumpAndSettle();
        expect(
          calls.any((c) => '${c.service}/${c.method}' == 'community/JoinSociety'),
          isTrue,
        );
        expect(find.text('Joined SPADES.'), findsOneWidget);

        // Open Induction Apply sheet and submit
        await tester.tap(find.byKey(const ValueKey('apply_induction_round-1')));
        await tester.pumpAndSettle();

        expect(find.text('Workshop Lead (3 open)'), findsOneWidget);
        await tester.enterText(
          find.byKey(const ValueKey('induction_answer_0')),
          'Building distributed caches in Go.',
        );
        await tester.tap(find.text('Submit application'));
        await tester.pumpAndSettle();

        final applyCall = calls.firstWhere(
          (c) => '${c.service}/${c.method}' == 'community/ApplyInduction',
        );
        expect(applyCall.body['roundId'], 'round-1');
        expect(applyCall.body['roleId'], 'role-1');
        expect(
          applyCall.body['answers'],
          ['Building distributed caches in Go.'],
        );
      },
    );
  });

  // -------------------------------------------------------------------------
  // 2. Events Discovery, Detail, Offline Ticket Caching on Register & Create Event
  // -------------------------------------------------------------------------
  group('Events discovery, registration offline cache & create event', () {
    testWidgets(
      'discovers events, opens detail, registers and caches signed ticket offline',
      (tester) async {
        final calls = <_RecordedRpc>[];
        final cache = MemoryOfflineCache();
        var registered = false;

        final rpc = _makeMockRpc((service, method, body, headers) async {
          switch ('$service/$method') {
            case 'community/SocietyEvents':
              return _jsonOk({
                'json': jsonEncode([
                  {
                    'id': 'evt-1',
                    'title': 'Systems Architecture Night',
                    'type': 'workshop',
                    'status': 'published',
                    'starts_at': '2026-12-28T14:00:00Z',
                    'ends_at': '2026-12-28T16:00:00Z',
                    'location': 'SSE Auditorium',
                    'society': {
                      'id': 'soc-1',
                      'name': 'SPADES',
                      'slug': 'spades',
                      'logo_path': '',
                    },
                    'university': 'LUMS',
                    'own_university': true,
                    'seats_left': 25,
                    'paid': false,
                    'my_status': registered ? 'confirmed' : null,
                  },
                  {
                    'id': 'evt-2',
                    'title': 'National Robotics Gala',
                    'type': 'competition',
                    'status': 'published',
                    'starts_at': '2026-12-29T10:00:00Z',
                    'ends_at': '2026-12-29T18:00:00Z',
                    'location': 'NUST H-12',
                    'university': 'NUST',
                    'own_university': false,
                    'seats_left': 10,
                    'paid': true,
                  },
                ]),
              });
            case 'community/EventPage':
              return _jsonOk({
                'json': jsonEncode({
                  'id': 'evt-1',
                  'title': 'Systems Architecture Night',
                  'type': 'workshop',
                  'status': 'published',
                  'starts_at': '2026-12-28T14:00:00Z',
                  'ends_at': '2026-12-28T16:00:00Z',
                  'location': 'SSE Auditorium',
                  'description': 'Deep dive into distributed systems.',
                  'society': {
                    'id': 'soc-1',
                    'name': 'SPADES',
                    'slug': 'spades',
                    'logo_path': '',
                  },
                  'university': 'LUMS',
                  'own_university': true,
                  'seats_left': registered ? 24 : 25,
                  'paid': false,
                  'officer': true,
                  'staff': true,
                  'ticket_types': [
                    {
                      'id': 'tt-free',
                      'name': 'Student Pass',
                      'capacity': 50,
                      'price_pkr': null,
                      'left': registered ? 24 : 25,
                    },
                  ],
                  'questions': [],
                  'sessions': [
                    {
                      'id': 'sess-1',
                      'title': 'Main Session',
                      'starts_at': '2026-12-28T14:00:00Z',
                      'ends_at': '2026-12-28T16:00:00Z',
                    },
                  ],
                  'registration': registered
                      ? {
                          'id': 'reg-99',
                          'status': 'confirmed',
                          'ticket_type_id': 'tt-free',
                        }
                      : null,
                }),
              });
            case 'messaging/EventChat':
              return _jsonOk({'threadId': 'thread-evt-1'});
            case 'community/RegisterEvent':
              registered = true;
              return _jsonOk({
                'status': 'confirmed',
                'waitlistPosition': 0,
                'registrationId': 'reg-99',
              });
            case 'community/EventTicket':
              return _jsonOk({
                'json': jsonEncode({
                  'id': 'evt-1',
                  'registration_id': 'reg-99',
                  'title': 'Systems Architecture Night',
                  'status': 'confirmed',
                  'payload': 'skl:t1:reg-99:sig-hmac-valid',
                  'code': 'AB12CD34',
                  'name': 'Zainab Tariq',
                  'starts_at': '2026-12-28T14:00:00Z',
                  'location': 'SSE Auditorium',
                  'society': {'name': 'SPADES'},
                  'ticket_type': {'name': 'Student Pass', 'price_pkr': null},
                  'checked_in': [],
                }),
              });
            default:
              return _jsonOk({});
          }
        }, calls);

        await tester.pumpWidget(
          _buildApp(initialLocation: '/events', rpc: rpc, cache: cache),
        );
        await tester.pumpAndSettle();

        expect(find.text('Systems Architecture Night'), findsOneWidget);
        expect(find.text('National Robotics Gala'), findsOneWidget);

        // Filter by Free -> hides Paid gala
        await tester.tap(find.byKey(const ValueKey('events_filter_free')));
        await tester.pumpAndSettle();
        expect(find.text('Systems Architecture Night'), findsOneWidget);
        expect(find.text('National Robotics Gala'), findsNothing);

        // Open event detail
        await tester.tap(find.text('Systems Architecture Night'));
        await tester.pumpAndSettle();

        expect(find.text('SSE Auditorium'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('event_chat_button')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('event_host_checkin_button')),
          findsOneWidget,
        );

        // Register for event
        final regBtn = find.byKey(const ValueKey('event_register_button'));
        await tester.scrollUntilVisible(
          regBtn,
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(regBtn);
        await tester.pumpAndSettle();
        await tester.tap(regBtn);
        await tester.pumpAndSettle();

        // Confirm offlineCacheProvider.upsertTicket persisted the signed ticket!
        final cachedTickets = await cache.getTickets();
        expect(cachedTickets, hasLength(1));
        expect(cachedTickets.first.registrationId, 'reg-99');
        expect(cachedTickets.first.qrPayload, 'skl:t1:reg-99:sig-hmac-valid');
        expect(cachedTickets.first.eventTitle, 'Systems Architecture Night');
        expect(
          find.byKey(const ValueKey('event_view_ticket_button')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'CreateEventScreen toggles Simple/Advanced mode, uploads WebP cover, and submits with Idempotency-Key',
      (tester) async {
        _setPhoneViewport(tester);
        final calls = <_RecordedRpc>[];
        final rpc = _makeMockRpc((service, method, body, headers) async {
          switch ('$service/$method') {
            case 'community/MyOfficerSocieties':
              return _jsonOk({
                'json': jsonEncode([
                  {
                    'id': 'soc-1',
                    'name': 'SPADES',
                    'slug': 'spades',
                    'logo_path': '',
                  },
                ]),
              });
            case 'media/CreateUpload':
              return _jsonOk({
                'path': 'soc-1/cover-1.webp',
                'url': 'https://blob.skilient.test/society-media/soc-1/cover-1.webp',
                'headers': {'x-ms-blob-type': 'BlockBlob'},
              });
            case 'community/SaveSocietyEvent':
              return _jsonOk({'eventId': 'evt-new-1'});
            case 'community/PublishEvent':
              return _jsonOk({'postId': 'post-1'});
            case 'community/EventPage':
              return _jsonOk({
                'json': jsonEncode({
                  'id': 'evt-new-1',
                  'title': 'Compiler Design Sprint',
                  'status': 'published',
                  'starts_at': '2026-12-30T15:00:00Z',
                  'ends_at': '2026-12-30T17:00:00Z',
                  'location': 'CS Lab 2',
                  'ticket_types': [],
                  'questions': [],
                  'sessions': [],
                }),
              });
            case 'messaging/EventChat':
              return _jsonOk({'threadId': ''});
            case 'community/SocietyEvents':
              return _jsonOk({'json': jsonEncode([])});
            default:
              return _jsonOk({});
          }
        }, calls);

        final uploader = MediaUploader(
          rpcClient: rpc,
          encoder: _PassThroughEncoder(),
          httpClient: MockClient((_) async => http.Response('', 201)),
        );

        await tester.pumpWidget(
          _buildApp(
            initialLocation: '/events/new',
            rpc: rpc,
            uploader: uploader,
          ),
        );
        await tester.pumpAndSettle();

        // Switch to Advanced mode and select society host
        await tester.tap(
          find.byKey(const ValueKey('create_event_advanced_mode')),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('host_society_soc-1')));
        await tester.pumpAndSettle();

        // Exercise cover upload directly through controller
        final element = tester.element(find.byType(CreateEventScreen));
        final container = ProviderScope.containerOf(element);
        final uploaded = await container
            .read(createEventProvider.notifier)
            .uploadCoverBytes(_validPngBytes);
        expect(uploaded, isTrue);
        await tester.pumpAndSettle();

        final titleField = find.byKey(const ValueKey('create_event_title'));
        await tester.ensureVisible(titleField);
        await tester.enterText(titleField, 'Compiler Design Sprint');

        final venueField = find.byKey(const ValueKey('create_event_venue'));
        await tester.scrollUntilVisible(
          venueField,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(venueField);
        await tester.enterText(venueField, 'CS Lab 2');

        final addQBtn = find.byKey(const ValueKey('create_event_add_question'));
        await tester.scrollUntilVisible(
          addQBtn,
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.drag(find.byType(ListView).first, const Offset(0, -180));
        await tester.pumpAndSettle();
        await tester.tap(addQBtn);
        await tester.pumpAndSettle();

        final q0Field = find.byKey(const ValueKey('create_event_question_0'));
        await tester.ensureVisible(q0Field);
        await tester.enterText(q0Field, 'Preferred language?');

        final submitBtn = find.byKey(const ValueKey('create_event_submit'));
        await tester.scrollUntilVisible(
          submitBtn,
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(submitBtn);
        await tester.pumpAndSettle();
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        final saveCall = calls.firstWhere(
          (c) => '${c.service}/${c.method}' == 'community/SaveSocietyEvent',
        );
        expect(saveCall.body['title'], 'Compiler Design Sprint');
        expect(saveCall.body['societyId'], 'soc-1');
        expect(saveCall.body['asMe'], isFalse);
        expect(saveCall.body['coverPath'], 'soc-1/cover-1.webp');
        expect(saveCall.headers['Idempotency-Key'], isNotEmpty);

        expect(
          calls.any(
            (c) => '${c.service}/${c.method}' == 'community/PublishEvent',
          ),
          isTrue,
        );
      },
    );
  });

  // -------------------------------------------------------------------------
  // 3. Offline QR Tickets Rendering on SkilientNetworkException
  // -------------------------------------------------------------------------
  group('Offline QR Tickets (/tickets)', () {
    testWidgets(
      'renders cached QR tickets with Offline copy badge when MyTickets throws SkilientNetworkException',
      (tester) async {
        _setPhoneViewport(tester);
        final cache = MemoryOfflineCache();
        await cache.saveTickets([
          const EventTicket(
            registrationId: 'a1b2c3d4-0000-0000-0000-000000000001',
            eventId: 'evt-offline-1',
            eventTitle: 'Campus Gate Demo Day',
            status: 'confirmed',
            qrPayload: 'skl:t1:a1b2c3d4:signed-offline-payload',
            ticketType: 'Student Pass',
            holderName: 'Zainab Tariq',
            startsAt: '2026-12-28T14:00:00Z',
            place: 'Main Auditorium',
            hostName: 'SPADES',
          ),
        ]);

        // Network completely down -> throws SocketException -> SkilientNetworkException
        final offlineRpc = SkilientRpcClient(
          config: _testConfig,
          tokenStore: MemoryTokenStore(
            SessionTokens(
              accessToken: 'test-access-token',
              refreshToken: 'test-refresh-token',
              expiresAt: DateTime.utc(2099, 1, 1),
              sessionId: 'sess-1',
              aal: 'aal1',
            ),
          ),
          httpClient: MockClient((_) async {
            throw const SocketException('Airplane mode');
          }),
          clock: () => DateTime.utc(2026, 12, 23, 12, 0, 0),
        );

        await tester.pumpWidget(
          _buildApp(
            initialLocation: '/tickets',
            rpc: offlineRpc,
            cache: cache,
          ),
        );
        await tester.pumpAndSettle();

        // Cached ticket renders cleanly with QR card & Offline copy badge
        expect(find.text('Campus Gate Demo Day'), findsOneWidget);
        expect(find.byType(QrTicketCard), findsOneWidget);
        expect(
          find.byKey(const ValueKey('tickets_offline_badge')),
          findsOneWidget,
        );
        expect(find.text('Offline copy'), findsOneWidget);
        expect(find.text('A1B2-C3D4'), findsOneWidget);

        // Open Full-screen bright QR modal
        final fullQrBtn = find.byKey(
          const ValueKey(
            'ticket_fullscreen_qr_a1b2c3d4-0000-0000-0000-000000000001',
          ),
        );
        await tester.scrollUntilVisible(
          fullQrBtn,
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(fullQrBtn);
        await tester.pumpAndSettle();
        await tester.tap(fullQrBtn);
        await tester.pumpAndSettle();

        expect(find.byType(FullscreenQrModal), findsOneWidget);
        expect(find.text('Offline copy ready for gate scan'), findsOneWidget);
        await tester.tap(find.text('Done'));
        await tester.pumpAndSettle();
        expect(find.byType(FullscreenQrModal), findsNothing);
      },
    );
  });

  // -------------------------------------------------------------------------
  // 4. Live QR Event Check-in Console + Realtime `event:` Headcount WS
  // -------------------------------------------------------------------------
  group('Live QR Check-in Console (/events/:id/check-in)', () {
    testWidgets(
      'scans QR, submits manual duplicate/invalid codes, and updates headcount live via event: WS',
      (tester) async {
        _setPhoneViewport(tester);
        final calls = <_RecordedRpc>[];
        late _FakeWebSocketChannel fakeWs;
        var checkedInCount = 12;

        final socket = RealtimeSocket(
          url: 'wss://rt.skilient.test/realtime',
          tokenProvider: () async => 'test-access-token',
          channelFactory: (_) {
            fakeWs = _FakeWebSocketChannel();
            return fakeWs;
          },
        );
        await socket.connect();
        await tester.pump();
        fakeWs.pushFromServer({'type': 'ready'});
        await tester.pump();

        final rpc = _makeMockRpc((service, method, body, headers) async {
          switch ('$service/$method') {
            case 'community/EventHeadcount':
              return _jsonOk({
                'json': jsonEncode({
                  'session_id': 'sess-1',
                  'checked_in': checkedInCount,
                  'expected': 50,
                  'sessions': [
                    {
                      'id': 'sess-1',
                      'title': 'Opening Keynote',
                      'starts_at': '2026-12-28T14:00:00Z',
                    },
                  ],
                }),
              });
            case 'community/EventPage':
              return _jsonOk({
                'json': jsonEncode({
                  'id': 'evt-checkin-1',
                  'title': 'Systems Architecture Night',
                  'status': 'live',
                  'starts_at': '2026-12-28T14:00:00Z',
                  'ends_at': '2026-12-28T16:00:00Z',
                  'staff': true,
                }),
              });
            case 'community/CheckInScan':
              final payload = body['payload']?.toString() ?? '';
              if (payload == 'skl:t1:valid-qr') {
                checkedInCount = 13;
                return _jsonOk({
                  'json': jsonEncode({
                    'result': 'green',
                    'name': 'Hamza Malik',
                    'at': '2026-12-28T14:05:00Z',
                  }),
                });
              }
              if (payload == 'DUP12345') {
                return _jsonOk({
                  'json': jsonEncode({
                    'result': 'amber',
                    'name': 'Hamza Malik',
                    'first_at': '2026-12-28T14:05:00Z',
                  }),
                });
              }
              return _jsonOk({
                'json': jsonEncode({
                  'result': 'red',
                  'message': 'Not registered for this event.',
                }),
              });
            default:
              return _jsonOk({});
          }
        }, calls);

        QrBarcodeCallback? capturedScannerCallback;

        await tester.pumpWidget(
          _buildApp(
            initialLocation: '/events/evt-checkin-1/check-in',
            rpc: rpc,
            socket: socket,
            scannerBuilder: (context, {required active, required onDetect}) {
              capturedScannerCallback = onDetect;
              return Container(
                key: const ValueKey('stub_qr_scanner'),
                height: 80,
                alignment: Alignment.center,
                child: Text(active ? 'Stub camera active' : 'Stub camera off'),
              );
            },
          ),
        );
        await tester.pumpAndSettle();

        // Verify initial headcount & Realtime subscription to event:evt-checkin-1
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('checkin_headcount_banner')),
            matching: find.text('12'),
          ),
          findsOneWidget,
        );
        expect(
          socket.subscribedTopics.contains('event:evt-checkin-1'),
          isTrue,
        );

        // 1. Trigger camera QR scan callback -> green verified check-in
        expect(capturedScannerCallback, isNotNull);
        capturedScannerCallback!('skl:t1:valid-qr');
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('checkin_result_green')),
          findsOneWidget,
        );
        expect(find.text('Verified check-in'), findsOneWidget);
        expect(find.text('Hamza Malik'), findsWidgets);

        // 2. Manual entry duplicate scan -> amber warning feedback
        final manualInput = find.byKey(
          const ValueKey('checkin_manual_code_input'),
        );
        final manualBtn = find.byKey(
          const ValueKey('checkin_manual_submit_btn'),
        );
        await tester.enterText(manualInput, 'DUP12345');
        await tester.tap(manualBtn);
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('checkin_result_amber')),
          findsOneWidget,
        );
        expect(find.text('Already checked in'), findsOneWidget);

        // 3. Manual entry invalid code -> red refusal feedback
        await tester.enterText(manualInput, 'INVALID0');
        await tester.tap(manualBtn);
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('checkin_result_red')),
          findsOneWidget,
        );
        expect(find.text('Ticket refused'), findsOneWidget);
        expect(find.text('Not registered for this event.'), findsWidgets);

        // 4. Push live Realtime WS headcount update on event:evt-checkin-1
        fakeWs.pushFromServer({
          'type': 'message',
          'topic': 'event:evt-checkin-1',
          'event': 'headcount',
          'payload': {'session_id': 'sess-1', 'checked_in': 42},
          'id': 'rt-msg-42',
        });
        await tester.pumpAndSettle();

        expect(
          find.descendant(
            of: find.byKey(const ValueKey('checkin_headcount_banner')),
            matching: find.text('42'),
          ),
          findsOneWidget,
        );

        // 5. Unmount screen -> unsubscribes from event:evt-checkin-1
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        expect(
          socket.subscribedTopics.contains('event:evt-checkin-1'),
          isFalse,
        );

        await tester.runAsync(socket.dispose);
      },
    );
  });

  // -------------------------------------------------------------------------
  // 5. Online Tickets Sync & Society Officer Manage Sheet
  // -------------------------------------------------------------------------
  group('Online tickets refresh & society officer management', () {
    testWidgets(
      'MyTickets hydrates signed payload from EventTicket and saves to offlineCacheProvider',
      (tester) async {
        final calls = <_RecordedRpc>[];
        final cache = MemoryOfflineCache();

        final rpc = _makeMockRpc((service, method, body, headers) async {
          switch ('$service/$method') {
            case 'community/MyTickets':
              return _jsonOk({
                'json': jsonEncode({
                  'upcoming': [
                    {
                      'id': 'evt-sync-1',
                      'title': 'Robotics Demo Showcase',
                      'starts_at': '2026-12-30T15:00:00Z',
                      'location': 'Robotics Arena',
                      'society': {'name': 'SPADES'},
                      'registration_status': 'confirmed',
                    },
                  ],
                  'past': [],
                }),
              });
            case 'community/EventTicket':
              return _jsonOk({
                'json': jsonEncode({
                  'id': 'evt-sync-1',
                  'registration_id': 'reg-sync-1',
                  'title': 'Robotics Demo Showcase',
                  'status': 'confirmed',
                  'payload': 'skl:t1:reg-sync-1:signed-fresh',
                  'code': 'ZX98CV76',
                  'name': 'Zainab Tariq',
                  'starts_at': '2026-12-30T15:00:00Z',
                  'location': 'Robotics Arena',
                  'society': {'name': 'SPADES'},
                  'ticket_type': {'name': 'General Pass', 'price_pkr': null},
                  'checked_in': [
                    {'session_id': 's-1', 'at': '2026-12-30T15:10:00Z'},
                  ],
                }),
              });
            default:
              return _jsonOk({});
          }
        }, calls);

        await tester.pumpWidget(
          _buildApp(initialLocation: '/tickets', rpc: rpc, cache: cache),
        );
        await tester.pumpAndSettle();

        expect(find.text('Robotics Demo Showcase'), findsOneWidget);
        expect(find.text('ZX98CV76'), findsOneWidget);
        expect(find.text('Checked in'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('tickets_offline_badge')),
          findsNothing,
        );

        final saved = await cache.getTickets();
        expect(saved, hasLength(1));
        expect(saved.first.qrPayload, 'skl:t1:reg-sync-1:signed-fresh');
      },
    );

    testWidgets(
      'SocietyManageSheet approves join request and decides induction application',
      (tester) async {
        final calls = <_RecordedRpc>[];
        var joinDecided = false;
        var appDecided = false;

        final rpc = _makeMockRpc((service, method, body, headers) async {
          switch ('$service/$method') {
            case 'community/SocietyPage':
              return _jsonOk({
                'json': jsonEncode({
                  'id': 'soc-1',
                  'slug': 'spades',
                  'name': 'SPADES',
                  'category': 'technology',
                  'status': 'verified',
                  'membership_mode': 'request',
                  'university': 'LUMS',
                  'members': 40,
                  'officer': true,
                  'president': true,
                  'my_role': 'president',
                  'roll_call': [],
                  'rounds': [
                    {
                      'id': 'round-1',
                      'title': 'Fall Core Round',
                      'deadline': '2026-12-30T18:00:00Z',
                      'status': 'open',
                      'seats': 4,
                    },
                  ],
                }),
                'tiers': {},
              });
            case 'community/SocietyEventList':
              return _jsonOk({'json': jsonEncode([])});
            case 'messaging/SocietyChat':
              return _jsonOk({'threadId': ''});
            case 'community/SocietyManage':
              return _jsonOk({
                'json': jsonEncode({
                  'id': 'soc-1',
                  'slug': 'spades',
                  'name': 'SPADES',
                  'membership_mode': 'request',
                  'president': true,
                  'members': [
                    {
                      'user_id': 'u-pres',
                      'name': 'Zainab Tariq',
                      'username': 'zainab',
                      'role': 'president',
                      'title': 'President',
                    },
                  ],
                  'join_requests': joinDecided
                      ? []
                      : [
                          {
                            'user_id': 'u-req-1',
                            'name': 'Omar Farooq',
                            'username': 'omar',
                            'created_at': '2026-12-22T10:00:00Z',
                          },
                        ],
                }),
                'tiers': {},
              });
            case 'community/InductionRoundPage':
              return _jsonOk({
                'json': jsonEncode({
                  'id': 'round-1',
                  'title': 'Fall Core Round',
                  'status': 'open',
                  'closed': false,
                  'officer': true,
                  'roles': [
                    {'id': 'role-1', 'title': 'Ops Lead', 'seats': 2, 'filled': 0},
                  ],
                  'questions': ['Why join?'],
                  'applications': [
                    {
                      'id': 'app-77',
                      'name': 'Hina Shah',
                      'username': 'hina',
                      'role_id': 'role-1',
                      'answers': ['Love running campus workshops.'],
                      'status': appDecided ? 'accepted' : 'pending',
                    },
                  ],
                }),
              });
            case 'community/DecideJoinRequest':
              joinDecided = true;
              return _jsonOk({});
            case 'community/DecideInductionApplication':
              appDecided = true;
              return _jsonOk({});
            default:
              return _jsonOk({});
          }
        }, calls);

        await tester.pumpWidget(
          _buildApp(initialLocation: '/societies/spades', rpc: rpc),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('society_manage_button')));
        await tester.pumpAndSettle();

        // Approve pending join request
        expect(find.text('Omar Farooq'), findsOneWidget);
        await tester.tap(find.text('Accept'));
        await tester.pumpAndSettle();

        expect(
          calls.any(
            (c) => '${c.service}/${c.method}' == 'community/DecideJoinRequest',
          ),
          isTrue,
        );

        // Switch to Inductions tab and accept application
        await tester.tap(find.text('Inductions'));
        await tester.pumpAndSettle();
        expect(find.text('Hina Shah'), findsOneWidget);
        await tester.tap(find.text('Accept'));
        await tester.pumpAndSettle();

        final decideApp = calls.firstWhere(
          (c) =>
              '${c.service}/${c.method}' ==
              'community/DecideInductionApplication',
        );
        expect(decideApp.body['applicationId'], 'app-77');
        expect(decideApp.body['action'], 'accept');
      },
    );
  });
}
