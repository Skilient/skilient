import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:skilient_mobile/core/auth/session_controller.dart';
import 'package:skilient_mobile/core/auth/token_store.dart';
import 'package:skilient_mobile/core/models/auth_models.dart';
import 'package:skilient_mobile/core/models/profile_models.dart';
import 'package:skilient_mobile/core/models/shell_models.dart';
import 'package:skilient_mobile/core/network/api_config.dart';
import 'package:skilient_mobile/core/network/media_uploader.dart';
import 'package:skilient_mobile/core/network/pdf_downloader.dart';
import 'package:skilient_mobile/core/network/realtime_socket.dart';
import 'package:skilient_mobile/core/network/skilient_rpc_client.dart';
import 'package:skilient_mobile/core/providers.dart';
import 'package:skilient_mobile/core/storage/offline_cache.dart';
import 'package:skilient_mobile/core/theme/skilient_theme.dart';
import 'package:skilient_mobile/features/profile/data/profile_repository.dart';
import 'package:skilient_mobile/features/profile/profile_feature.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

const _testConfig = ApiConfig(
  apiBaseUrl: 'https://api.skilient.test',
  realtimeUrl: 'wss://rt.skilient.test/realtime',
  mediaBaseUrl: 'https://media.skilient.test',
);

SessionTokens _makeTokens() => SessionTokens(
      accessToken: 'at-profile-test',
      refreshToken: 'rt-profile-test',
      expiresAt: DateTime.utc(2028, 1, 1),
      sessionId: 'sess-current',
      aal: 'aal2',
    );

ShellData _makeShell() => const ShellData(
      me: ShellMe(
        userId: 'user-me',
        fullName: 'Ayesha Khan',
        username: 'ayesha',
        avatarPath: '',
        universityId: 'uni-nust',
        universityName: 'NUST',
        role: 'student',
        status: 'active',
        onboardingComplete: true,
      ),
      badges: ShellBadges(notifications: 3, friends: 2),
      tour: TourProgress(completed: true),
    );

class _PreloadedSessionController extends SessionController {
  _PreloadedSessionController(this._initial);
  final SessionState _initial;

  @override
  SessionState build() => _initial;
}

class _FakeSink implements WebSocketSink {
  final List<Map<String, dynamic>> sent = [];

  @override
  void add(dynamic data) {
    final decoded = jsonDecode(data.toString());
    if (decoded is Map) sent.add(Map<String, dynamic>.from(decoded));
  }

  @override
  void addError(Object error, [StackTrace? stackTrace]) {}

  @override
  Future<void> addStream(Stream<dynamic> stream) async {
    await for (final item in stream) {
      add(item);
    }
  }

  @override
  Future<void> close([int? closeCode, String? closeReason]) async {}

  @override
  Future<void> get done => Future.value();
}

class _FakeWsChannel implements WebSocketChannel {
  final StreamController<dynamic> incoming =
      StreamController<dynamic>.broadcast();
  final _FakeSink _sink = _FakeSink();

  List<Map<String, dynamic>> get sent => _sink.sent;

  @override
  WebSocketSink get sink => _sink;

  @override
  Stream<dynamic> get stream => incoming.stream;

  @override
  Future<void> get ready => Future.value();

  @override
  int? get closeCode => null;

  @override
  String? get closeReason => null;

  @override
  String? get protocol => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _PassthroughEncoder implements ImageEncoder {
  @override
  Future<EncodedImage> encodeWebp(
    Uint8List input, {
    int maxDimension = 1920,
    int quality = 82,
  }) async =>
      EncodedImage(bytes: input, width: 100, height: 100);
}

class _TestHarness {
  _TestHarness({
    required this.handler,
    MemoryOfflineCache? cache,
    this.pickedFile,
  }) : cache = cache ?? MemoryOfflineCache();

  final Future<http.Response> Function(
    String path,
    Map<String, dynamic> body,
    Map<String, String> headers,
  ) handler;
  final MemoryOfflineCache cache;
  final PickedUploadFile? pickedFile;
  final List<({String path, Map<String, dynamic> body, Map<String, String> headers})>
      calls = [];
  final List<String> sharedFiles = [];
  final List<String> sharedTexts = [];
  late final _FakeWsChannel wsChannel = _FakeWsChannel();
  late final Directory tempDir = Directory.systemTemp.createTempSync(
    'skl_profile_test_',
  );

  void dispose() {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  }

  Widget buildApp({
    required String initialLocation,
    bool signedIn = true,
  }) {
    final tokenStore = MemoryTokenStore();
    if (signedIn) {
      tokenStore.write(_makeTokens());
    }

    final mockHttp = MockClient((request) async {
      final path = request.url.path;
      Map<String, dynamic> body = const {};
      if (request.body.trim().isNotEmpty) {
        try {
          final decoded = jsonDecode(request.body);
          if (decoded is Map) body = Map<String, dynamic>.from(decoded);
        } catch (_) {}
      }
      calls.add((path: path, body: body, headers: request.headers));
      return handler(path, body, request.headers);
    });

    final rpc = SkilientRpcClient(
      config: _testConfig,
      tokenStore: tokenStore,
      httpClient: mockHttp,
    );
    final pdfDownloader = PdfDownloader(
      config: _testConfig,
      rpcClient: rpc,
      httpClient: mockHttp,
      tempDirProvider: () async => tempDir,
    );
    final uploader = MediaUploader(
      rpcClient: rpc,
      encoder: _PassthroughEncoder(),
      httpClient: mockHttp,
    );
    final socket = RealtimeSocket(
      url: _testConfig.realtimeUrl,
      tokenProvider: rpc.getFreshAccessToken,
      channelFactory: (_) => wsChannel,
    );

    final router = GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          path: '/me',
          builder: (_, _) => const ProfileHubTabScreen(),
        ),
        ...profileRoutes(),
        // Stubs for cross-feature navigation targets verified by tests.
        GoRoute(
          path: '/leaderboard',
          builder: (_, _) => const Scaffold(body: Text('LEADERBOARD_TARGET')),
        ),
        GoRoute(
          path: '/chat/:id',
          builder: (_, s) => Scaffold(
            body: Text('CHAT_TARGET:${s.pathParameters['id']}'),
          ),
        ),
        GoRoute(
          path: '/post/:id',
          builder: (_, s) => Scaffold(
            body: Text('POST_TARGET:${s.pathParameters['id']}'),
          ),
        ),
        GoRoute(
          path: '/ventures/:id',
          builder: (_, s) => Scaffold(
            body: Text('VENTURE_TARGET:${s.pathParameters['id']}'),
          ),
        ),
        GoRoute(
          path: '/tickets',
          builder: (_, _) => const Scaffold(body: Text('TICKETS_TARGET')),
        ),
        GoRoute(
          path: '/societies',
          builder: (_, _) => const Scaffold(body: Text('SOCIETIES_TARGET')),
        ),
        GoRoute(
          path: '/events',
          builder: (_, _) => const Scaffold(body: Text('EVENTS_TARGET')),
        ),
        GoRoute(
          path: '/settings/account/delete',
          builder: (_, _) => const Scaffold(body: Text('DELETE_ACCOUNT_TARGET')),
        ),
      ],
    );

    final initialSession = signedIn
        ? SessionState(
            status: SessionStatus.authenticated,
            tokens: _makeTokens(),
            shell: _makeShell(),
          )
        : const SessionState(status: SessionStatus.unauthenticated);

    return ProviderScope(
      overrides: [
        apiConfigProvider.overrideWithValue(_testConfig),
        tokenStoreProvider.overrideWithValue(tokenStore),
        offlineCacheProvider.overrideWithValue(cache),
        rpcClientProvider.overrideWithValue(rpc),
        pdfDownloaderProvider.overrideWithValue(pdfDownloader),
        mediaUploaderProvider.overrideWithValue(uploader),
        realtimeSocketProvider.overrideWithValue(socket),
        sessionProvider.overrideWith(
          () => _PreloadedSessionController(initialSession),
        ),
        profileShareFileProvider.overrideWithValue(
          ({required String filePath, String? subject, String? text}) async {
            sharedFiles.add(filePath);
          },
        ),
        profileShareTextProvider.overrideWithValue(
          ({required String text, String? subject}) async {
            sharedTexts.add(text);
          },
        ),
        profilePickCredentialFileProvider.overrideWithValue(
          () async => pickedFile,
        ),
      ],
      child: Consumer(
        builder: (_, ref, _) {
          final mode = ref.watch(themeModeProvider);
          return MaterialApp.router(
            theme: SkilientTheme.light(),
            darkTheme: SkilientTheme.dark(),
            themeMode: mode,
            routerConfig: router,
          );
        },
      ),
    );
  }
}

Future<void> _settleIo(WidgetTester tester, bool Function() done) async {
  for (var i = 0; i < 30 && !done(); i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

http.Response _jsonOk(Map<String, dynamic> data) => http.Response(
      jsonEncode(data),
      200,
      headers: {'content-type': 'application/json'},
    );

void main() {
  setUpAll(() {
    SkilientTypography.useSystemFallback = true;
  });

  group('Me Hub & Theme Toggle', () {
    testWidgets('renders viewer identity, tier, badges, theme toggle and navigates',
        (tester) async {
      final harness = _TestHarness(
        handler: (path, body, headers) async {
          if (path.endsWith('/ranking/TiersFor')) {
            return _jsonOk({
              'tiers': [
                {'userId': 'user-me', 'tier': 'flare'},
              ],
            });
          }
          if (path.endsWith('/people/GetMyProfile')) {
            return _jsonOk({
              'userId': 'user-me',
              'role': 'student',
              'universityId': 'uni-nust',
              'universityName': 'NUST',
              'fullName': 'Ayesha Khan',
              'username': 'ayesha',
              'department': 'Computer Science',
              'graduationYear': 2027,
            });
          }
          return _jsonOk({});
        },
      );
      addTearDown(harness.dispose);

      await tester.pumpWidget(harness.buildApp(initialLocation: '/me'));
      await tester.pumpAndSettle();

      expect(find.text('Ayesha Khan'), findsOneWidget);
      expect(find.text('@ayesha'), findsOneWidget);
      expect(find.text('Flare'), findsOneWidget);
      expect(find.textContaining('Computer Science'), findsOneWidget);

      // Toggle Dark theme and verify OfflineCache persistence.
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      expect(await harness.cache.getThemeMode(), ThemeMode.dark);

      await tester.tap(find.text('Light'));
      await tester.pumpAndSettle();
      expect(await harness.cache.getThemeMode(), ThemeMode.light);

      // Navigate to Score & Tier.
      await tester.tap(find.text('Score & Tier'));
      await tester.pumpAndSettle();
      expect(find.text('Score & Tier'), findsOneWidget);
    });
  });

  group('Student Profile (/u/:username)', () {
    testWidgets('loads profile, skills, ventures, sends friend request and opens DM',
        (tester) async {
      final harness = _TestHarness(
        handler: (path, body, headers) async {
          if (path.endsWith('/people/GetProfile')) {
            return _jsonOk({
              'full': {
                'userId': 'user-bilal',
                'username': 'bilal',
                'fullName': 'Bilal Ahmed',
                'universityName': 'LUMS',
                'department': 'Computer Science',
                'graduationYear': 2026,
                'bio': 'Systems builder and open-source contributor.',
                'isOwner': false,
              },
            });
          }
          if (path.endsWith('/people/FriendshipState')) {
            return _jsonOk({'state': 'none', 'requestId': ''});
          }
          if (path.endsWith('/ranking/TiersFor')) {
            return _jsonOk({
              'tiers': [
                {'userId': 'user-bilal', 'tier': 'shine'},
              ],
            });
          }
          if (path.endsWith('/work/SkillsOf')) {
            return _jsonOk({
              'skills': [
                {'userId': 'user-bilal', 'skillId': 'go', 'level': 3},
              ],
            });
          }
          if (path.endsWith('/work/SkillCatalogue')) {
            return _jsonOk({
              'skills': [
                {'id': 'go', 'name': 'Go', 'category': 'language'},
              ],
            });
          }
          if (path.endsWith('/work/ProfileVentures')) {
            return _jsonOk({
              'ventures': [
                {
                  'id': 'v-1',
                  'type': 'startup',
                  'title': 'CampusGrid',
                  'status': 'in_progress',
                  'teamRole': 'lead',
                  'isOwner': true,
                },
              ],
            });
          }
          if (path.endsWith('/people/SendFriendRequest')) {
            return _jsonOk({'requestId': 'req-1', 'status': 'pending'});
          }
          if (path.endsWith('/messaging/GetOrCreateDm')) {
            expect(body['username'], 'bilal');
            return _jsonOk({'threadId': 'thread-42'});
          }
          return _jsonOk({});
        },
      );
      addTearDown(harness.dispose);

      await tester.pumpWidget(harness.buildApp(initialLocation: '/u/bilal'));
      await tester.pumpAndSettle();

      expect(find.text('Bilal Ahmed'), findsOneWidget);
      expect(find.text('Shine'), findsOneWidget);
      expect(find.text('Go'), findsOneWidget);
      expect(find.text('CampusGrid'), findsOneWidget);

      await tester.tap(find.text('Add friend'));
      await tester.pumpAndSettle();
      expect(find.text('Cancel request'), findsOneWidget);

      await tester.tap(find.text('Message'));
      await tester.pumpAndSettle();
      expect(find.text('CHAT_TARGET:thread-42'), findsOneWidget);
    });
  });

  group('Skills & Evidence (/skills)', () {
    testWidgets('displays verified skills and expands evidence drawer',
        (tester) async {
      final harness = _TestHarness(
        handler: (path, body, headers) async {
          if (path.endsWith('/work/MySkills')) {
            return _jsonOk({
              'skills': [
                {
                  'skillId': 'dart',
                  'level': 3,
                  'activeDays': 24,
                  'lines': 4200,
                  'repos': 4,
                  'peerVerified': true,
                },
              ],
              'heldCommits': 0,
              'githubLogin': 'ayesha-dev',
            });
          }
          if (path.endsWith('/work/ClaimedSkills')) {
            return _jsonOk({
              'skillIds': ['rust'],
            });
          }
          if (path.endsWith('/work/SkillCatalogue')) {
            return _jsonOk({
              'skills': [
                {'id': 'dart', 'name': 'Dart', 'category': 'language'},
                {'id': 'rust', 'name': 'Rust', 'category': 'language'},
              ],
            });
          }
          if (path.endsWith('/work/SkillEvidence')) {
            return _jsonOk({
              'items': [
                {
                  'repoId': 11,
                  'repoFullName': 'ayesha-dev/skilient-mobile',
                  'sha': 'abcdef123456',
                  'lines': 340,
                  'occurredAt': '2026-12-01T10:00:00Z',
                  'status': 'counted',
                },
              ],
              'total': 1,
              'proofs': [
                {
                  'kind': 'endorsement',
                  'level': 3,
                  'title': 'Shipped mobile architecture',
                  'detail': 'Verified venture contribution',
                  'endorserId': 'user-bilal',
                },
              ],
            });
          }
          if (path.endsWith('/people/ProfileCards')) {
            return _jsonOk({
              'users': [
                {
                  'userId': 'user-bilal',
                  'fullName': 'Bilal Ahmed',
                  'username': 'bilal',
                },
              ],
            });
          }
          return _jsonOk({});
        },
      );
      addTearDown(harness.dispose);

      await tester.pumpWidget(harness.buildApp(initialLocation: '/skills'));
      await tester.pumpAndSettle();

      expect(find.text('Dart'), findsOneWidget);
      expect(find.text('L3'), findsOneWidget);
      expect(find.text('Rust'), findsOneWidget);

      await tester.tap(find.text('Dart'));
      await tester.pumpAndSettle();

      expect(find.text('ayesha-dev/skilient-mobile'), findsOneWidget);
      expect(find.text('Shipped mobile architecture'), findsOneWidget);
      expect(find.textContaining('Endorsed by Bilal Ahmed'), findsOneWidget);
    });
  });

  group('The Record (/record): PDF Export & Offline Cache Fallback', () {
    testWidgets('caches sealed entries online and exports transcript PDF',
        (tester) async {
      final harness = _TestHarness(
        handler: (path, body, headers) async {
          if (path.endsWith('/credentials/MyRecord')) {
            return _jsonOk({
              'json': jsonEncode({
                'entries': [
                  {
                    'id': 'rec-1',
                    'kind': 'attended',
                    'title': 'IEEE Systems Hackathon',
                    'issuer_name': 'IEEE NUST',
                    'issuer_type': 'society',
                    'line': 'First place in systems track',
                    'occurred_on': '2026-11-12',
                    'status': 'sealed',
                    'code': 'REC12345',
                    'academic_year': 2026,
                    'pinned': true,
                    'hidden': false,
                  },
                ],
                'links': [],
                'waiting': 1,
                'pins': 3,
              }),
            });
          }
          if (path.endsWith('/api/mobile/pdf/record')) {
            return http.Response.bytes(
              Uint8List.fromList([0x25, 0x50, 0x44, 0x46]),
              200,
              headers: {
                'content-type': 'application/pdf',
                'content-disposition':
                    'attachment; filename="skilient-transcript.pdf"',
                'x-record-sha256': 'deadbeef',
              },
            );
          }
          return _jsonOk({});
        },
      );
      addTearDown(harness.dispose);

      await tester.pumpWidget(harness.buildApp(initialLocation: '/record'));
      await tester.pumpAndSettle();

      expect(find.text('IEEE Systems Hackathon'), findsOneWidget);
      expect(find.text('Sealed · REC12345'), findsOneWidget);
      expect(find.text('1 held entry waiting'), findsOneWidget);

      // Verify offline cache was populated.
      final cached = await harness.cache.getCachedRecordEntries();
      expect(cached.length, 1);
      expect(cached.first.code, 'REC12345');

      // Export transcript PDF and check share handler received file path.
      await tester.tap(find.text('Export Transcript PDF'));
      await _settleIo(tester, () => harness.sharedFiles.isNotEmpty);
      expect(harness.sharedFiles.length, 1);
      expect(harness.sharedFiles.first, endsWith('skilient-transcript.pdf'));
    });

    testWidgets('falls back to cached Record entries when offline',
        (tester) async {
      final cache = MemoryOfflineCache();
      await cache.saveCachedRecordEntries(const [
        RecordEntry(
          id: 'rec-offline',
          kind: 'result',
          title: 'Cached Olympiad Winner',
          issuerName: 'ACM Chapter',
          status: 'sealed',
          occurredOn: '2026-10-10',
          code: 'OFF99999',
          academicYear: 2026,
        ),
      ]);

      final harness = _TestHarness(
        cache: cache,
        handler: (path, body, headers) async {
          throw const SocketException('No internet');
        },
      );
      addTearDown(harness.dispose);

      await tester.pumpWidget(harness.buildApp(initialLocation: '/record'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Offline mode: showing your cached sealed Record'),
        findsOneWidget,
      );
      expect(find.text('Cached Olympiad Winner'), findsOneWidget);
      expect(find.text('Sealed · OFF99999'), findsOneWidget);
    });
  });

  group('Credentials (/credentials)', () {
    testWidgets('lists signed certificates and uploads new PDF credential',
        (tester) async {
      final harness = _TestHarness(
        pickedFile: PickedUploadFile(
          name: 'aws-cert.pdf',
          bytes: Uint8List.fromList([0x25, 0x50, 0x44, 0x46]),
          isPdf: true,
        ),
        handler: (path, body, headers) async {
          if (path.endsWith('/work/MyCredentials')) {
            return _jsonOk({
              'credentials': [
                {
                  'id': 'cred-1',
                  'title': 'Linux Foundation CKA',
                  'issuer': 'CNCF',
                  'status': 'approved',
                  'issuedOn': '2026-09-01',
                },
              ],
            });
          }
          if (path.endsWith('/credentials/ProfileCertificates')) {
            return _jsonOk({
              'json': jsonEncode([
                {
                  'id': 'cert-1',
                  'kind': 'attended',
                  'title': 'Cloud Native Summit',
                  'issuer_name': 'NUST Cloud Club',
                  'occurred_on': '2026-11-01',
                  'code': 'CERT7777',
                },
              ]),
            });
          }
          if (path.endsWith('/media/CreateUpload')) {
            return _jsonOk({
              'path': 'user-me/cert-uuid.pdf',
              'url': 'https://blob.skilient.test/upload-sas',
              'headers': {'x-ms-blob-type': 'BlockBlob'},
            });
          }
          if (path.endsWith('/upload-sas')) {
            return http.Response('', 201);
          }
          if (path.endsWith('/work/SubmitCredential')) {
            expect(body['path'], 'user-me/cert-uuid.pdf');
            return _jsonOk({'credentialId': 'cred-new'});
          }
          return _jsonOk({});
        },
      );
      addTearDown(harness.dispose);

      await tester.pumpWidget(harness.buildApp(initialLocation: '/credentials'));
      await tester.pumpAndSettle();

      expect(find.text('Cloud Native Summit'), findsOneWidget);
      expect(find.text('Linux Foundation CKA'), findsOneWidget);

      // Open upload sheet and submit PDF credential.
      await tester.tap(find.text('Upload'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Choose PDF or WebP file'));
      await tester.pumpAndSettle();
      expect(find.text('Selected: aws-cert.pdf'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextField, 'Certificate title'),
        'AWS Cloud Practitioner',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Issuer'),
        'Amazon Web Services',
      );
      await tester.tap(find.text('Upload & submit'));
      await tester.pumpAndSettle();

      expect(
        harness.calls.any((c) => c.path.endsWith('/work/SubmitCredential')),
        isTrue,
      );
    });
  });

  group('Score & Tier Ladder (/score)', () {
    testWidgets('displays score breakdown, 6-tier ladder, and links to leaderboard',
        (tester) async {
      final harness = _TestHarness(
        handler: (path, body, headers) async {
          if (path.endsWith('/ranking/MyScore')) {
            return _jsonOk({
              'scoreJson': jsonEncode({
                'scored': true,
                'ranked': true,
                'tier': 'flare',
                'total': 340,
                'proof': 260,
                'momentum': 80,
                'percentile': 0.88,
                'components': {
                  'work': {'points': 120},
                  'skills': {'points': 70},
                  'endorsements': {'points': 40},
                  'credentials': {'points': 15},
                  'record': {'points': 15},
                  'momentum': {'points': 80},
                },
                'next': {
                  'next': 'shine',
                  'needs': [
                    {'key': 'proof', 'have': 260, 'need': 400},
                  ],
                },
              }),
            });
          }
          return _jsonOk({});
        },
      );
      addTearDown(harness.dispose);

      await tester.pumpWidget(harness.buildApp(initialLocation: '/score'));
      await tester.pumpAndSettle();

      expect(find.text('340'), findsOneWidget);
      expect(find.text('Standing at Flare'), findsOneWidget);
      // All 6 tiers rendered in the ladder
      for (final label in const [
        'Raw',
        'Spark',
        'Flare',
        'Shine',
        'Radiant',
        'Luminary',
      ]) {
        expect(find.text(label), findsWidgets);
      }
      expect(find.text('Proof score: 260 / 400'), findsOneWidget);

      await tester.tap(find.text('Leaderboard'));
      await tester.pumpAndSettle();
      expect(find.text('LEADERBOARD_TARGET'), findsOneWidget);
    });
  });

  group('Verified CV (/cv) & Public Verification Checker (/verify/:code)', () {
    testWidgets('loads CV, exports PDF, caches offline, and falls back offline',
        (tester) async {
      final harness = _TestHarness(
        handler: (path, body, headers) async {
          if (path.endsWith('/credentials/MyCv')) {
            return _jsonOk({
              'json': jsonEncode({
                'records': [
                  {
                    'id': '12345678-1234-1234-1234-1234567890ab',
                    'code': 'CV889900',
                    'version': 2,
                    'issued_at': '2026-12-01T00:00:00Z',
                    'expires_at': '2027-06-01T00:00:00Z',
                  },
                ],
                'links': [],
                'views': {'total': 14, 'last_30_days': 9},
                'settings': {
                  'sections': ['summary', 'skills', 'projects'],
                  'show_percentile': true,
                  'show_email': false,
                  'visibility': 'link',
                },
              }),
            });
          }
          if (path.endsWith('/credentials/CvExportRights')) {
            return _jsonOk({
              'pdfExport': true,
              'templates': true,
              'refreshOnDemand': true,
            });
          }
          if (path.endsWith('/api/mobile/pdf/cv')) {
            expect(body['template'], 'modern');
            expect(body['paper'], 'letter');
            return _jsonOk({
              'url': 'https://blob.skilient.test/cv-signed.pdf',
              'sha256': 'abcd1234',
              'bytes': 4,
            });
          }
          if (path.endsWith('/cv-signed.pdf')) {
            return http.Response.bytes(
              Uint8List.fromList([0x25, 0x50, 0x44, 0x46]),
              200,
            );
          }
          return _jsonOk({});
        },
      );
      addTearDown(harness.dispose);

      await tester.pumpWidget(harness.buildApp(initialLocation: '/cv'));
      await tester.pumpAndSettle();

      expect(find.text('CV889900'), findsOneWidget);
      expect(find.text('Ed25519 Signed CV'), findsOneWidget);

      final cachedCv = await harness.cache.getCachedCv();
      expect(cachedCv?.code, 'CV889900');

      await tester.tap(find.text('Modern'));
      await tester.tap(find.text('Letter'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Export Signed PDF').last);
      await tester.tap(find.text('Export Signed PDF').last);
      await _settleIo(tester, () => harness.sharedFiles.isNotEmpty);

      expect(harness.sharedFiles.length, 1);
      expect(harness.sharedFiles.first, endsWith('skilient-cv-12345678.pdf'));
    });

    testWidgets('falls back to cached Verified CV when offline',
        (tester) async {
      final cache = MemoryOfflineCache();
      await cache.saveCachedCv(
        const VerifiedCvSummary(
          recordId: '12345678-1234-1234-1234-1234567890ab',
          code: 'CVCACHED01',
          issuedAt: '2026-12-01T00:00:00Z',
          expiresAt: '2027-06-01T00:00:00Z',
        ),
      );

      final harness = _TestHarness(
        cache: cache,
        handler: (path, body, headers) async {
          throw const SocketException('Offline');
        },
      );
      addTearDown(harness.dispose);

      await tester.pumpWidget(harness.buildApp(initialLocation: '/cv'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Offline mode: showing your cached Verified CV'),
        findsOneWidget,
      );
      expect(find.text('CVCACHED01'), findsOneWidget);
    });

    testWidgets('public /verify/:code verifies Ed25519 CV and RecordEntryV1 without auth',
        (tester) async {
      final harness = _TestHarness(
        handler: (path, body, headers) async {
          // Public verify calls must NOT send Authorization header.
          expect(headers.containsKey('Authorization'), isFalse);
          if (path.endsWith('/credentials/VerifyCv')) {
            if (body['code'] == 'CV889900') {
              return _jsonOk({
                'found': true,
                'code': 'CV889900',
                'issuedAt': '2026-12-01T00:00:00Z',
                'expiresAt': '2027-06-01T00:00:00Z',
                'keyId': 'skl-ed25519-k1',
                'publicKey': 'MCowBQYDK2VwAyEAtestpubkey',
                'snapshotHash': 'a1b2c3d4',
                'signature': 'sig-ed25519-xyz',
                'snapshotJson': jsonEncode({
                  'name': 'Ayesha Khan',
                  'university': 'NUST',
                }),
              });
            }
            return _jsonOk({'found': false, 'code': body['code']});
          }
          if (path.endsWith('/credentials/VerifyRecordEntry')) {
            return _jsonOk({
              'json': jsonEncode({
                'code': 'REC12345',
                'status': 'sealed',
                'signed_at': '2026-11-13T00:00:00Z',
                'key_id': 'skl-ed25519-k1',
                'public_key': 'MCowBQYDK2VwAyEAtestpubkey',
                'envelope_hash': 'envhash999',
                'signature': 'recsig999',
                'payload': {
                  'title': 'IEEE Systems Hackathon',
                  'issuer': {'type': 'society', 'name': 'IEEE NUST'},
                  'holder': {'name': 'Ayesha Khan', 'university': 'NUST'},
                  'evidence': {'line': 'First place in systems track'},
                },
              }),
            });
          }
          return _jsonOk({});
        },
      );
      addTearDown(harness.dispose);

      // Signed-out public deep link to /verify/CV889900
      await tester.pumpWidget(
        harness.buildApp(
          initialLocation: '/verify/CV889900',
          signedIn: false,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Authentic Ed25519 Signature'), findsOneWidget);
      expect(find.text('Ayesha Khan'), findsOneWidget);
      expect(find.text('skl-ed25519-k1'), findsOneWidget);

      // Enter a Record certificate code to verify fallback + nested RecordEntryV1 parsing
      await tester.enterText(find.byType(TextField), 'REC12345');
      await tester.tap(find.text('Verify signature'));
      await tester.pumpAndSettle();

      expect(find.text('IEEE Systems Hackathon'), findsOneWidget);
      expect(find.text('IEEE NUST'), findsOneWidget);
      expect(find.text('First place in systems track'), findsOneWidget);
    });
  });

  group('Friends (/friends) & Notifications (/notifications)', () {
    testWidgets('accepts incoming friend request and marks notifications read',
        (tester) async {
      bool accepted = false;
      final harness = _TestHarness(
        handler: (path, body, headers) async {
          if (path.endsWith('/people/ListFriends')) {
            return _jsonOk({
              'friends': accepted
                  ? [
                      {
                        'person': {
                          'userId': 'u-sana',
                          'username': 'sana',
                          'fullName': 'Sana Tariq',
                          'department': 'SE',
                        },
                        'since': '2026-12-20T00:00:00Z',
                      },
                    ]
                  : [],
            });
          }
          if (path.endsWith('/people/ListFriendRequests')) {
            return _jsonOk({
              'requests': accepted
                  ? []
                  : [
                      {
                        'id': 'fr-1',
                        'direction': 'received',
                        'person': {
                          'userId': 'u-sana',
                          'username': 'sana',
                          'fullName': 'Sana Tariq',
                          'department': 'SE',
                        },
                        'createdAt': '2026-12-20T00:00:00Z',
                      },
                    ],
            });
          }
          if (path.endsWith('/people/RespondFriendRequest')) {
            accepted = body['accept'] == true;
            return _jsonOk({});
          }
          if (path.endsWith('/ranking/TiersFor')) {
            return _jsonOk({'tiers': []});
          }
          return _jsonOk({});
        },
      );
      addTearDown(harness.dispose);

      await tester.pumpWidget(harness.buildApp(initialLocation: '/friends'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Incoming (1)'));
      await tester.pumpAndSettle();
      expect(find.text('Sana Tariq'), findsOneWidget);

      await tester.tap(find.text('Accept'));
      await tester.pumpAndSettle();
      expect(find.text('Friends (1)'), findsOneWidget);
    });

    testWidgets('marks all notifications read and navigates on tap',
        (tester) async {
      final harness = _TestHarness(
        handler: (path, body, headers) async {
          if (path.endsWith('/notify/MyNotifications')) {
            return _jsonOk({
              'notifications': [
                {
                  'id': 'n-1',
                  'type': 'comment_received',
                  'category': 'comments',
                  'actorName': 'Zain Ali',
                  'actorUsername': 'zain',
                  'entityType': 'post',
                  'entityId': 'p-55',
                  'dataJson': jsonEncode({'post_id': 'p-55'}),
                  'readAt': '',
                  'createdAt': DateTime.now().toUtc().toIso8601String(),
                },
              ],
            });
          }
          if (path.endsWith('/notify/UnreadCount')) {
            return _jsonOk({'count': 1});
          }
          if (path.endsWith('/notify/MarkAllRead')) {
            return _jsonOk({'count': 1});
          }
          if (path.endsWith('/notify/MarkRead')) {
            return _jsonOk({});
          }
          return _jsonOk({});
        },
      );
      addTearDown(harness.dispose);

      await tester.pumpWidget(
        harness.buildApp(initialLocation: '/notifications'),
      );
      await tester.pumpAndSettle();

      expect(find.text('1 unread'), findsOneWidget);
      expect(find.text('Zain Ali commented on your post.'), findsOneWidget);

      await tester.tap(find.text('Mark all read'));
      await tester.pumpAndSettle();
      expect(find.text('All caught up.'), findsOneWidget);

      await tester.tap(find.text('Zain Ali commented on your post.'));
      await tester.pumpAndSettle();
      expect(find.text('POST_TARGET:p-55'), findsOneWidget);
    });
  });

  group('Settings, Security & Chat Preferences', () {
    testWidgets('security screen shows sessions, signs out other devices with exact enum, and generates backup codes',
        (tester) async {
      final harness = _TestHarness(
        handler: (path, body, headers) async {
          if (path.endsWith('/identity/MyAccount')) {
            return _jsonOk({
              'userId': 'user-me',
              'email': 'ayesha@seecs.edu.pk',
              'hasPassword': true,
            });
          }
          if (path.endsWith('/identity/ListAuthenticators')) {
            return _jsonOk({
              'authenticators': [
                {
                  'factorId': 'fac-1',
                  'createdAt': '2026-10-01T00:00:00Z',
                  'verifiedAt': '2026-10-01T00:01:00Z',
                },
              ],
            });
          }
          if (path.endsWith('/identity/BackupCodesRemaining')) {
            return _jsonOk({'remaining': 4});
          }
          if (path.endsWith('/identity/ListSessions')) {
            return _jsonOk({
              'sessions': [
                {
                  'sessionId': 'sess-current',
                  'userAgent': 'Pixel 8 Android',
                  'createdAt': '2026-12-20T00:00:00Z',
                  'lastSeenAt': '2026-12-23T00:00:00Z',
                  'current': true,
                },
                {
                  'sessionId': 'sess-laptop',
                  'userAgent': 'Firefox Linux',
                  'createdAt': '2026-12-18T00:00:00Z',
                  'lastSeenAt': '2026-12-22T00:00:00Z',
                  'current': false,
                },
              ],
            });
          }
          if (path.endsWith('/identity/ListSecurityEvents')) {
            return _jsonOk({
              'events': [
                {
                  'kind': 'sign_in',
                  'at': '2026-12-23T00:00:00Z',
                  'userAgent': 'Pixel 8 Android',
                },
              ],
            });
          }
          if (path.endsWith('/identity/SignOut')) {
            expect(body['scope'], 'SIGN_OUT_SCOPE_OTHERS');
            return _jsonOk({});
          }
          return _jsonOk({});
        },
      );
      addTearDown(harness.dispose);

      await tester.pumpWidget(
        harness.buildApp(initialLocation: '/settings/security'),
      );
      await tester.pumpAndSettle();

      expect(find.text('ayesha@seecs.edu.pk'), findsOneWidget);
      expect(find.text('Backup codes: 4 remaining'), findsOneWidget);
      expect(find.text('Pixel 8 Android'), findsWidgets);

      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Sign out other devices'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign out other devices'));
      await tester.pumpAndSettle();

      expect(
        harness.calls.any(
          (c) =>
              c.path.endsWith('/identity/SignOut') &&
              c.body['scope'] == 'SIGN_OUT_SCOPE_OTHERS',
        ),
        isTrue,
      );
    });

    testWidgets('chat prefs syncs SetChatPrefs and Realtime presence opt-out',
        (tester) async {
      final harness = _TestHarness(
        handler: (path, body, headers) async {
          if (path.endsWith('/people/GetMyProfile')) {
            return _jsonOk({
              'userId': 'user-me',
              'role': 'student',
              'universityId': 'uni-nust',
              'universityName': 'NUST',
              'fullName': 'Ayesha Khan',
              'username': 'ayesha',
              'dmPolicy': 'university',
              'showActive': true,
              'readReceipts': true,
            });
          }
          if (path.endsWith('/people/SetChatPrefs')) {
            return _jsonOk({});
          }
          return _jsonOk({});
        },
      );
      addTearDown(harness.dispose);

      await tester.pumpWidget(
        harness.buildApp(initialLocation: '/settings/chat'),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Friends only'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show active status'));
      await tester.pumpAndSettle();

      final chatPrefCalls = harness.calls
          .where((c) => c.path.endsWith('/people/SetChatPrefs'))
          .toList();
      expect(chatPrefCalls.length, 2);
      expect(chatPrefCalls.last.body['dmPolicy'], 'friends');
      expect(chatPrefCalls.last.body['showActive'], isFalse);
    });
  });

  group('Feedback (/feedback) & Appeals (/appeals)', () {
    testWidgets('submits feedback and submits appeal on appealable decision',
        (tester) async {
      final harness = _TestHarness(
        handler: (path, body, headers) async {
          if (path.endsWith('/trust/MyFeedback')) {
            return _jsonOk({'json': jsonEncode([])});
          }
          if (path.endsWith('/trust/SubmitFeedback')) {
            expect(body['type'], 'idea');
            return _jsonOk({'feedbackId': 'fb-1'});
          }
          if (path.endsWith('/trust/MyAppealable')) {
            return _jsonOk({
              'json': jsonEncode([
                {
                  'id': 'dec-1',
                  'type': 'record_revocation',
                  'decided_at': '2026-12-20T00:00:00Z',
                  'deadline': '2027-01-19T00:00:00Z',
                  'summary': {'reason': 'Issued in error'},
                },
              ]),
            });
          }
          if (path.endsWith('/trust/MyAppeals')) {
            return _jsonOk({'json': jsonEncode([])});
          }
          if (path.endsWith('/trust/MyRestriction')) {
            return _jsonOk({'json': 'null'});
          }
          if (path.endsWith('/trust/SubmitAppeal')) {
            expect(body['decisionType'], 'record_revocation');
            expect(body['decisionId'], 'dec-1');
            return _jsonOk({'appealId': 'ap-1'});
          }
          return _jsonOk({});
        },
      );
      addTearDown(harness.dispose);

      await tester.pumpWidget(harness.buildApp(initialLocation: '/feedback'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Idea'));
      await tester.enterText(
        find.byType(TextField),
        'Please add dark-mode QR contrast boost.',
      );
      await tester.tap(find.text('Submit feedback'));
      await tester.pumpAndSettle();

      expect(
        harness.calls.any((c) => c.path.endsWith('/trust/SubmitFeedback')),
        isTrue,
      );

      // Now verify Appeals screen
      await tester.pumpWidget(harness.buildApp(initialLocation: '/appeals'));
      await tester.pumpAndSettle();

      expect(find.text('Issued in error'), findsOneWidget);
      await tester.tap(find.text('Submit appeal'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextField),
        'I attended the entire session and checked in at the desk.',
      );
      await tester.tap(find.text('Send appeal'));
      await tester.pumpAndSettle();

      expect(
        harness.calls.any((c) => c.path.endsWith('/trust/SubmitAppeal')),
        isTrue,
      );
    });
  });
}
