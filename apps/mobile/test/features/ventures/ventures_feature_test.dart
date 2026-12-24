import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:skilient_mobile/core/auth/session_controller.dart';
import 'package:skilient_mobile/core/auth/token_store.dart';
import 'package:skilient_mobile/core/models/auth_models.dart';
import 'package:skilient_mobile/core/models/shell_models.dart';
import 'package:skilient_mobile/core/network/api_config.dart';
import 'package:skilient_mobile/core/network/skilient_rpc_client.dart';
import 'package:skilient_mobile/core/providers.dart';
import 'package:skilient_mobile/core/theme/skilient_theme.dart';
import 'package:skilient_mobile/core/widgets/widgets.dart';
import 'package:skilient_mobile/features/ventures/presentation/controllers/ventures_controllers.dart';
import 'package:skilient_mobile/features/ventures/presentation/screens/create_venture_screen.dart';
import 'package:skilient_mobile/features/ventures/presentation/screens/requests_inbox_screen.dart';
import 'package:skilient_mobile/features/ventures/presentation/screens/venture_detail_screen.dart';
import 'package:skilient_mobile/features/ventures/ventures_feature.dart';

class _TestSessionController extends SessionController {
  _TestSessionController(this._initialState);

  final SessionState _initialState;

  @override
  SessionState build() => _initialState;
}

class _RecordedRpc {
  _RecordedRpc(this.service, this.method, this.body);

  final String service;
  final String method;
  final Map<String, dynamic> body;
}

SessionState _makeSignedInSession({
  String userId = 'user-me',
  String fullName = 'Ayesha Khan',
  String username = 'ayesha',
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
        universityName: 'LUMS',
        role: 'student',
        status: 'active',
        onboardingComplete: true,
      ),
      badges: const ShellBadges(ventures: 2),
      tour: const TourProgress(completed: true),
    ),
  );
}

SkilientRpcClient _makeMockRpcClient(
  Future<http.Response> Function(
    String service,
    String method,
    Map<String, dynamic> body,
  ) handler,
  List<_RecordedRpc> recorded,
) {
  const config = ApiConfig(
    apiBaseUrl: 'https://api.skilient.test',
    realtimeUrl: 'wss://rt.skilient.test/realtime',
    mediaBaseUrl: 'https://media.skilient.test',
  );
  final client = MockClient((req) async {
    final segments = req.url.pathSegments;
    final rpcIndex = segments.indexOf('rpc');
    final service = rpcIndex >= 0 && rpcIndex + 1 < segments.length
        ? segments[rpcIndex + 1]
        : '';
    final method = rpcIndex >= 0 && rpcIndex + 2 < segments.length
        ? segments[rpcIndex + 2]
        : '';
    final decoded = req.body.isNotEmpty
        ? Map<String, dynamic>.from(jsonDecode(req.body) as Map)
        : <String, dynamic>{};
    recorded.add(_RecordedRpc(service, method, decoded));
    return handler(service, method, decoded);
  });

  return SkilientRpcClient(
    config: config,
    tokenStore: MemoryTokenStore(
      SessionTokens(
        accessToken: 'test-access-token',
        refreshToken: 'test-refresh-token',
        expiresAt: DateTime.utc(2099, 1, 1),
        sessionId: 'sess-1',
        aal: 'aal1',
      ),
    ),
    httpClient: client,
    clock: () => DateTime.utc(2026, 12, 23, 12, 0, 0),
  );
}

http.Response _jsonOk(Map<String, dynamic> body) =>
    http.Response(jsonEncode(body), 200);

http.Response _refusal(
  int status,
  String code,
  String reason,
  String message,
) =>
    http.Response(
      jsonEncode({
        'error': {
          'code': code,
          'reason': reason,
          'message': message,
        },
      }),
      status,
    );

void main() {
  setUpAll(() {
    SkilientTypography.useSystemFallback = true;
  });

  group('VenturesTabScreen (My Ventures & Discover)', () {
    testWidgets('renders My Ventures with proof chip and filters Discover',
        (tester) async {
      final calls = <_RecordedRpc>[];
      final rpc = _makeMockRpcClient((service, method, body) async {
        switch ('$service/$method') {
          case 'work/ProfileVentures':
            return _jsonOk({
              'ventures': [
                {
                  'id': 'v-1',
                  'type': 'project',
                  'title': 'Campus Bus Live',
                  'status': 'in_progress',
                  'teamRole': 'lead',
                  'isOwner': true,
                  'joinedAt': '2026-12-01T10:00:00Z',
                },
              ],
            });
          case 'work/ContributionSummary':
            return _jsonOk({
              'ventures': [
                {'ventureId': 'v-1', 'entries': 5, 'verified': 3},
              ],
            });
          case 'work/VentureCards':
            return _jsonOk({
              'cards': [
                {
                  'id': 'v-1',
                  'title': 'Campus Bus Live',
                  'type': 'project',
                  'status': 'in_progress',
                  'visibility': 'public',
                  'members': 2,
                  'teamSize': 4,
                  'isMember': true,
                  'roles': [
                    {'title': 'Flutter dev', 'open': 1},
                  ],
                  'team': [
                    {'userId': 'user-me', 'profileVisible': true},
                    {'userId': 'user-2', 'profileVisible': true},
                  ],
                },
              ],
            });
          case 'work/BrowseVentures':
            return _jsonOk({
              'ventures': [
                {
                  'id': 'v-2',
                  'type': 'startup',
                  'title': 'AgriSense Telemetry',
                  'summary': 'Low-cost soil moisture telemetry for Punjab farms.',
                  'status': 'recruiting',
                  'visibility': 'public',
                  'stage': 'prototype',
                  'skillIds': ['flutter'],
                  'universityId': 'uni-lums',
                  'ownerId': 'user-2',
                  'members': 2,
                  'teamSize': 5,
                  'openSlots': 2,
                  'createdAt': '2026-12-20T10:00:00Z',
                },
              ],
            });
          case 'work/MyRequests':
            return _jsonOk({
              'applications': [
                {
                  'id': 'app-1',
                  'ventureId': 'v-1',
                  'ventureTitle': 'Campus Bus Live',
                  'ventureType': 'project',
                  'candidateId': 'user-3',
                  'ownerId': 'user-me',
                  'status': 'pending',
                  'message': 'Can help with maps.',
                  'createdAt': '2026-12-22T09:00:00Z',
                  'sent': false,
                  'messages': [],
                },
              ],
              'invites': [],
            });
          case 'people/ProfileCards':
            return _jsonOk({
              'users': [
                {
                  'userId': 'user-me',
                  'username': 'ayesha',
                  'fullName': 'Ayesha Khan',
                  'avatarPath': '',
                },
                {
                  'userId': 'user-2',
                  'username': 'bilal',
                  'fullName': 'Bilal Ahmed',
                  'avatarPath': '',
                },
              ],
            });
          case 'work/SkillCatalogue':
            return _jsonOk({
              'skills': [
                {'id': 'flutter', 'name': 'Flutter', 'category': 'framework'},
              ],
            });
          case 'people/ListUniversities':
            return _jsonOk({
              'universities': [
                {'id': 'uni-lums', 'name': 'LUMS'},
              ],
            });
          default:
            return _jsonOk({});
        }
      }, calls);

      final router = GoRouter(
        initialLocation: '/ventures',
        routes: [
          GoRoute(
            path: '/ventures',
            builder: (_, _) => const VenturesTabScreen(),
          ),
          ...venturesRoutes(),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            rpcClientProvider.overrideWithValue(rpc),
            sessionProvider.overrideWith(
              () => _TestSessionController(_makeSignedInSession()),
            ),
          ],
          child: MaterialApp.router(
            theme: SkilientTheme.light(),
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Campus Bus Live'), findsOneWidget);
      expect(find.text('3 proof'), findsOneWidget);
      expect(find.text('1 open role'), findsOneWidget);
      expect(find.text('Requests'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);

      // Switch to Discover and apply filters
      await tester.tap(find.text('Discover'));
      await tester.pumpAndSettle();

      expect(find.text('AgriSense Telemetry'), findsOneWidget);
      expect(find.text('2 open roles'), findsOneWidget);

      await tester.tap(find.text('Open roles'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('My university'));
      await tester.pumpAndSettle();

      final browseCalls =
          calls.where((c) => c.method == 'BrowseVentures').toList();
      expect(browseCalls.last.body['openRoles'], isTrue);
      expect(browseCalls.last.body['myUniversity'], isTrue);
    });
  });

  group('CreateVentureScreen', () {
    testWidgets(
        'pre-populates from Project Idea, adds open role, submits and navigates',
        (tester) async {
      final calls = <_RecordedRpc>[];
      final rpc = _makeMockRpcClient((service, method, body) async {
        switch ('$service/$method') {
          case 'work/SkillCatalogue':
            return _jsonOk({
              'skills': [
                {'id': 'flutter', 'name': 'Flutter', 'category': 'framework'},
                {'id': 'postgres', 'name': 'PostgreSQL', 'category': 'tool'},
              ],
            });
          case 'work/OwnerRepos':
            return _jsonOk({'repos': []});
          case 'work/GetIdea':
            return _jsonOk({
              'idea': {
                'id': 'idea-42',
                'authorId': 'user-9',
                'title': 'Campus Solar Monitor',
                'problem': 'Track rooftop solar output across campus blocks.',
                'skillIds': ['flutter'],
                'teamSize': 4,
                'status': 'open',
              },
            });
          case 'people/ProfileCards':
            return _jsonOk({
              'users': [
                {
                  'userId': 'user-9',
                  'username': 'zainab',
                  'fullName': 'Zainab Tariq',
                },
              ],
            });
          case 'work/CreateVenture':
            return _jsonOk({'ventureId': 'v-new-99'});
          default:
            return _jsonOk({});
        }
      }, calls);

      final router = GoRouter(
        initialLocation: '/ventures/new?ideaId=idea-42',
        routes: [
          GoRoute(
            path: '/ventures/new',
            builder: (_, state) => CreateVentureScreen(
              ideaId: state.uri.queryParameters['ideaId'],
            ),
          ),
          GoRoute(
            path: '/ventures/:id',
            builder: (_, state) => Scaffold(
              body: Text('Created Venture ${state.pathParameters['id']}'),
            ),
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            rpcClientProvider.overrideWithValue(rpc),
            sessionProvider.overrideWith(
              () => _TestSessionController(_makeSignedInSession()),
            ),
          ],
          child: MaterialApp.router(
            theme: SkilientTheme.light(),
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Pre-populated from project idea
      expect(find.text('Starting from project idea by Zainab Tariq'),
          findsOneWidget);
      expect(find.text('Campus Solar Monitor'), findsOneWidget);

      // Add an initial open role
      final roleTitleField = find.widgetWithText(TextField, 'Role title');
      await tester.ensureVisible(roleTitleField);
      await tester.enterText(roleTitleField, 'Mobile Developer');
      final addRoleBtn = find.text('Add role');
      await tester.ensureVisible(addRoleBtn);
      await tester.tap(addRoleBtn);
      await tester.pumpAndSettle();

      expect(find.text('Mobile Developer (1 seat)'), findsOneWidget);

      // Submit
      final createBtn = find.text('Create venture');
      await tester.ensureVisible(createBtn);
      await tester.tap(createBtn);
      await tester.pumpAndSettle();

      final createCall = calls.firstWhere((c) => c.method == 'CreateVenture');
      expect(createCall.body['title'], 'Campus Solar Monitor');
      expect(createCall.body['ideaId'], 'idea-42');
      expect(createCall.body['visibility'], 'public');
      expect((createCall.body['roles'] as List).length, 1);
      expect(
        ((createCall.body['roles'] as List).first as Map)['title'],
        'Mobile Developer',
      );
      expect(find.text('Created Venture v-new-99'), findsOneWidget);
    });

    testWidgets('shows RefusalBanner when CreateVenture is rate limited',
        (tester) async {
      final calls = <_RecordedRpc>[];
      final rpc = _makeMockRpcClient((service, method, body) async {
        if (method == 'CreateVenture') {
          return _refusal(
            429,
            'rate_limited',
            'venture_create_rate_limited',
            'You can start up to 5 ventures every 24 hours.',
          );
        }
        return _jsonOk({});
      }, calls);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            rpcClientProvider.overrideWithValue(rpc),
            sessionProvider.overrideWith(
              () => _TestSessionController(_makeSignedInSession()),
            ),
          ],
          child: MaterialApp(
            theme: SkilientTheme.light(),
            home: const CreateVentureScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Title'),
        'Rate Limited Project',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Summary'),
        'Testing refusal banner on create.',
      );

      final createBtn = find.text('Create venture');
      await tester.ensureVisible(createBtn);
      await tester.tap(createBtn);
      await tester.pumpAndSettle();

      expect(find.byType(RefusalBanner), findsOneWidget);
      expect(
        find.text('You can start up to 5 ventures every 24 hours.'),
        findsOneWidget,
      );
    });
  });

  group('RequestsInboxScreen', () {
    testWidgets('approves incoming application and accepts invite',
        (tester) async {
      final calls = <_RecordedRpc>[];
      var appStatus = 'pending';
      var inviteStatus = 'pending';

      final rpc = _makeMockRpcClient((service, method, body) async {
        switch ('$service/$method') {
          case 'work/MyRequests':
            return _jsonOk({
              'applications': [
                {
                  'id': 'app-in-1',
                  'ventureId': 'v-1',
                  'ventureTitle': 'Campus Bus Live',
                  'ventureType': 'project',
                  'roleId': 'role-1',
                  'roleTitle': 'Backend Engineer',
                  'candidateId': 'user-3',
                  'ownerId': 'user-me',
                  'status': appStatus,
                  'message': 'Built Go services for 2 years.',
                  'answersJson': '[]',
                  'createdAt': '2026-12-22T09:00:00Z',
                  'messages': [],
                  'sent': false,
                },
                {
                  'id': 'app-sent-1',
                  'ventureId': 'v-9',
                  'ventureTitle': 'Robotics Lab',
                  'ventureType': 'project',
                  'roleTitle': 'Firmware',
                  'candidateId': 'user-me',
                  'ownerId': 'user-4',
                  'status': 'pending',
                  'message': 'Interested in ROS2.',
                  'answersJson': '[]',
                  'createdAt': '2026-12-21T09:00:00Z',
                  'messages': [],
                  'sent': true,
                },
              ],
              'invites': [
                if (inviteStatus == 'pending')
                  {
                    'id': 'inv-1',
                    'ventureId': 'v-5',
                    'ventureTitle': 'Fintech Ledger',
                    'ventureType': 'startup',
                    'inviterId': 'user-4',
                    'status': inviteStatus,
                    'createdAt': '2026-12-22T10:00:00Z',
                  },
              ],
            });
          case 'people/ProfileCards':
            return _jsonOk({
              'users': [
                {
                  'userId': 'user-3',
                  'username': 'hamza',
                  'fullName': 'Hamza Siddiqui',
                },
                {
                  'userId': 'user-4',
                  'username': 'sana',
                  'fullName': 'Sana Malik',
                },
              ],
            });
          case 'work/DecideApplication':
            appStatus = body['accept'] == true ? 'accepted' : 'declined';
            return _jsonOk({'status': appStatus});
          case 'work/RespondInvite':
            inviteStatus = body['accept'] == true ? 'accepted' : 'declined';
            return _jsonOk({'status': inviteStatus});
          case 'work/WithdrawApplication':
            return _jsonOk({'withdrawn': true});
          default:
            return _jsonOk({});
        }
      }, calls);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            rpcClientProvider.overrideWithValue(rpc),
            sessionProvider.overrideWith(
              () => _TestSessionController(_makeSignedInSession()),
            ),
          ],
          child: MaterialApp(
            theme: SkilientTheme.light(),
            home: const RequestsInboxScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Incoming tab
      expect(find.text('Campus Bus Live'), findsOneWidget);
      expect(find.text('Applicant: Hamza Siddiqui'), findsOneWidget);
      await tester.tap(find.text('Approve'));
      await tester.pumpAndSettle();

      final decideCall =
          calls.firstWhere((c) => c.method == 'DecideApplication');
      expect(decideCall.body['applicationId'], 'app-in-1');
      expect(decideCall.body['accept'], isTrue);
      expect(find.text('Accepted'), findsOneWidget);

      // Switch to Invites & Sent tab
      await tester.tap(find.textContaining('Invites & Sent'));
      await tester.pumpAndSettle();

      expect(find.text('Fintech Ledger'), findsOneWidget);
      expect(find.text('Robotics Lab'), findsOneWidget);

      await tester.tap(find.text('Accept'));
      await tester.pumpAndSettle();

      final inviteCall = calls.firstWhere((c) => c.method == 'RespondInvite');
      expect(inviteCall.body['inviteId'], 'inv-1');
      expect(inviteCall.body['accept'], isTrue);
    });
  });

  group('VentureDetailScreen (Overview, Team, Contributions, Refusals)', () {
    testWidgets(
        'applies for role as non-member and opens Venture Chat as member',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);

      final calls = <_RecordedRpc>[];
      var pendingAppId = '';

      final rpc = _makeMockRpcClient((service, method, body) async {
        switch ('$service/$method') {
          case 'work/GetVenture':
            return _jsonOk({
              'venture': {
                'id': 'v-10',
                'type': 'project',
                'title': 'Open Transit PK',
                'description': 'Real-time bus arrival feeds for university shuttles.',
                'status': 'recruiting',
                'visibility': 'public',
                'stage': 'prototype',
                'skillIds': ['flutter'],
                'teamSize': 4,
                'ownerId': 'user-owner',
                'repoFullName': 'skilient/open-transit',
                'createdAt': '2026-12-10T10:00:00Z',
              },
              'byLinkOnly': false,
              'team': [
                {
                  'userId': 'user-owner',
                  'teamRole': 'lead',
                  'joinedAt': '2026-12-10T10:00:00Z',
                  'isOwner': true,
                  'profileVisible': true,
                },
              ],
              'roles': [
                {
                  'id': 'role-flutter',
                  'title': 'Flutter Engineer',
                  'skillIds': ['flutter'],
                  'slots': 2,
                  'filled': 0,
                },
              ],
              'questions': [
                {'position': 1, 'body': 'Share a Flutter repo you built.'},
              ],
              'members': 1,
              'followers': 3,
              'deliverables': 0,
              'updates': 0,
              'isMember': false,
              'isOwner': false,
              'following': false,
              'pendingApplicationId': pendingAppId,
              'pendingInviteId': '',
            });
          case 'work/ApplyToVenture':
            pendingAppId = 'app-new-1';
            return _jsonOk({'applicationId': pendingAppId});
          case 'work/SkillCatalogue':
            return _jsonOk({
              'skills': [
                {'id': 'flutter', 'name': 'Flutter', 'category': 'framework'},
              ],
            });
          case 'people/ProfileCards':
            return _jsonOk({
              'users': [
                {
                  'userId': 'user-owner',
                  'username': 'usman',
                  'fullName': 'Usman Raza',
                },
              ],
            });
          case 'ranking/TiersFor':
            return _jsonOk({
              'tiers': [
                {'userId': 'user-owner', 'tier': 'shine'},
              ],
            });
          default:
            return _jsonOk({});
        }
      }, calls);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            rpcClientProvider.overrideWithValue(rpc),
            sessionProvider.overrideWith(
              () => _TestSessionController(_makeSignedInSession()),
            ),
          ],
          child: MaterialApp(
            theme: SkilientTheme.light(),
            home: const VentureDetailScreen(ventureId: 'v-10'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Open Transit PK'), findsAtLeastNWidgets(1));
      expect(find.text('github.com/skilient/open-transit'), findsOneWidget);
      // Manage tab hidden for non-owners
      expect(find.text('Manage'), findsNothing);

      final applyBtn = find.text('Apply for role');
      await tester.ensureVisible(applyBtn);
      await tester.tap(applyBtn);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Pitch note'),
        'I built two production Flutter apps.',
      );
      await tester.enterText(
        find.byType(TextField).last,
        'https://github.com/ayesha/transit-ui',
      );
      await tester.tap(find.text('Submit application'));
      await tester.pumpAndSettle();

      final applyCall = calls.firstWhere((c) => c.method == 'ApplyToVenture');
      expect(applyCall.body['ventureId'], 'v-10');
      expect(applyCall.body['roleId'], 'role-flutter');
      expect(applyCall.body['message'], 'I built two production Flutter apps.');
      expect(applyCall.body['answers'], ['https://github.com/ayesha/transit-ui']);
      expect(find.text('Your application is pending review.'), findsOneWidget);
    });

    testWidgets(
        'logs contribution, confirms teammate entry, endorses teammate, and handles refusals',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);

      final calls = <_RecordedRpc>[];
      var teammateConfirmed = false;
      var failConfirmOnce = true;

      final rpc = _makeMockRpcClient((service, method, body) async {
        switch ('$service/$method') {
          case 'work/GetVenture':
            return _jsonOk({
              'venture': {
                'id': 'v-20',
                'type': 'startup',
                'title': 'MedRoute Dispatch',
                'description': 'Hospital supply chain coordination.',
                'status': 'in_progress',
                'visibility': 'public',
                'stage': 'prototype',
                'skillIds': ['flutter', 'postgres'],
                'teamSize': 4,
                'ownerId': 'user-me',
                'createdAt': '2026-12-01T10:00:00Z',
              },
              'byLinkOnly': false,
              'team': [
                {
                  'userId': 'user-me',
                  'teamRole': 'lead',
                  'joinedAt': '2026-12-01T10:00:00Z',
                  'isOwner': true,
                  'profileVisible': true,
                },
                {
                  'userId': 'user-mate',
                  'teamRole': 'developer',
                  'joinedAt': '2026-12-02T10:00:00Z',
                  'isOwner': false,
                  'profileVisible': true,
                },
              ],
              'roles': [],
              'questions': [],
              'members': 2,
              'followers': 4,
              'deliverables': 1,
              'updates': 0,
              'isMember': true,
              'isOwner': true,
              'following': false,
            });
          case 'messaging/VentureChat':
            return _jsonOk({'threadId': 'thread-v20'});
          case 'work/Contributions':
            return _jsonOk({
              'contributions': [
                {
                  'id': 'c-1',
                  'currentId': 'c-1-v2',
                  'ventureId': 'v-20',
                  'userId': 'user-mate',
                  'kind': 'code',
                  'description': 'Implemented offline sync queue for deliveries.',
                  'evidenceUrl': 'https://github.com/org/medroute/pull/12',
                  'hours': 6.0,
                  'source': 'manual',
                  'createdAt': '2026-12-22T10:00:00Z',
                  'confirmations': teammateConfirmed ? 1 : 0,
                  'verified': teammateConfirmed,
                  'beforeVenture': false,
                  'skillIds': ['postgres'],
                  'aiAgent': 'claude',
                  'confirmedByMe': teammateConfirmed,
                  'byMember': true,
                },
              ],
            });
          case 'work/VerifiedContributors':
            return _jsonOk({'count': teammateConfirmed ? 2 : 1});
          case 'work/Deliverables':
            return _jsonOk({
              'deliverables': [
                {
                  'id': 'del-1',
                  'label': 'Dispatch API v1',
                  'url': 'https://medroute.example.com',
                  'addedBy': 'user-me',
                  'createdAt': '2026-12-20T10:00:00Z',
                },
              ],
            });
          case 'work/VentureUpdates':
            return _jsonOk({
              'updates': [
                {
                  'id': 'upd-1',
                  'ventureId': 'v-20',
                  'authorId': 'user-me',
                  'body': 'Shipped offline dispatch sync.',
                  'media': [
                    {'path': 'user-me/photo1.webp', 'width': 800, 'height': 600},
                  ],
                  'createdAt': '2026-12-22T12:00:00Z',
                  'canDelete': true,
                },
              ],
            });
          case 'work/EndorseOptions':
            return _jsonOk({
              'monthLeft': 18,
              'teammatesJson': jsonEncode([
                {
                  'user_id': 'user-mate',
                  'profile_visible': true,
                  'skills': [
                    {'id': 'postgres', 'name': 'PostgreSQL', 'from_venture': true},
                  ],
                  'given': [],
                  'evidence': [
                    {
                      'id': 'c-1',
                      'description':
                          'Implemented offline sync queue for deliveries.',
                      'kind': 'code',
                      'source': 'manual',
                      'peer_verified': true,
                      'skills': ['postgres'],
                    },
                  ],
                },
              ]),
            });
          case 'work/ConfirmContribution':
            if (failConfirmOnce) {
              failConfirmOnce = false;
              return _refusal(
                409,
                'not_now',
                'confirm_temporarily_locked',
                'Refresh before confirming this contribution.',
              );
            }
            teammateConfirmed = true;
            return _jsonOk({'confirmed': true});
          case 'work/LogContribution':
            return _jsonOk({'contributionId': 'c-new'});
          case 'work/Endorse':
            return _jsonOk({'given': 1});
          case 'work/SkillCatalogue':
            return _jsonOk({
              'skills': [
                {'id': 'flutter', 'name': 'Flutter', 'category': 'framework'},
                {'id': 'postgres', 'name': 'PostgreSQL', 'category': 'tool'},
              ],
            });
          case 'people/ProfileCards':
            return _jsonOk({
              'users': [
                {
                  'userId': 'user-me',
                  'username': 'ayesha',
                  'fullName': 'Ayesha Khan',
                },
                {
                  'userId': 'user-mate',
                  'username': 'bilal',
                  'fullName': 'Bilal Ahmed',
                },
              ],
            });
          case 'ranking/TiersFor':
            return _jsonOk({
              'tiers': [
                {'userId': 'user-me', 'tier': 'flare'},
                {'userId': 'user-mate', 'tier': 'spark'},
              ],
            });
          default:
            return _jsonOk({});
        }
      }, calls);

      final router = GoRouter(
        initialLocation: '/ventures/v-20',
        routes: [
          GoRoute(
            path: '/ventures/:id',
            builder: (_, state) => VentureDetailScreen(
              ventureId: state.pathParameters['id']!,
            ),
          ),
          GoRoute(
            path: '/chat/:threadId',
            builder: (_, state) => Scaffold(
              body: Text('Opened chat ${state.pathParameters['threadId']}'),
            ),
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            rpcClientProvider.overrideWithValue(rpc),
            sessionProvider.overrideWith(
              () => _TestSessionController(_makeSignedInSession()),
            ),
          ],
          child: MaterialApp.router(
            theme: SkilientTheme.light(),
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Manage tab shown for owner
      expect(find.text('Manage'), findsOneWidget);

      // Go to Contributions tab
      await tester.tap(find.text('Contributions (1)'));
      await tester.pumpAndSettle();

      expect(
        find.text('Implemented offline sync queue for deliveries.'),
        findsOneWidget,
      );
      // Strict Dec 2026 rule: NEVER display AI-assisted labels
      expect(find.textContaining('AI-assisted'), findsNothing);

      // Log contribution
      await tester.tap(find.text('Log work'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Contribution summary'),
        'Built Flutter route planner screens.',
      );
      await tester.tap(find.text('Log contribution').last);
      await tester.pumpAndSettle();

      final logCall = calls.firstWhere((c) => c.method == 'LogContribution');
      expect(logCall.body['ventureId'], 'v-20');
      expect(logCall.body['description'], 'Built Flutter route planner screens.');

      // Allow floating SnackBar to clear before tapping Confirm
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // Attempt Confirm -> first call returns refusal -> shows RefusalBanner
      final confirmBtn = find.text('Confirm');
      await tester.ensureVisible(confirmBtn);
      await tester.tap(confirmBtn);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm').last);
      await tester.pumpAndSettle();

      expect(
        find.text('Refresh before confirming this contribution.'),
        findsOneWidget,
      );

      // Retry Confirm -> succeeds and shows Peer-verified chip
      await tester.ensureVisible(find.text('Confirm'));
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm').last);
      await tester.pumpAndSettle();

      final confirmCall =
          calls.lastWhere((c) => c.method == 'ConfirmContribution');
      expect(confirmCall.body['contributionId'], 'c-1-v2');
      expect(find.text('Peer-verified'), findsOneWidget);

      // Clear SnackBar before navigating tabs
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // Go to Team tab and endorse teammate
      await tester.tap(find.text('Team (2)'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Endorse teammate'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('PostgreSQL'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Proof note (optional)'),
        'Designed resilient offline queue.',
      );
      await tester.tap(find.text('Send endorsement'));
      await tester.pumpAndSettle();

      final endorseCall = calls.firstWhere((c) => c.method == 'Endorse');
      expect(endorseCall.body['endorseeId'], 'user-mate');
      expect(endorseCall.body['ventureId'], 'v-20');
      expect(endorseCall.body['note'], 'Designed resilient offline queue.');
      expect(
        ((endorseCall.body['items'] as List).first as Map)['skillId'],
        'postgres',
      );

      // Tap quick Venture Chat button in AppBar -> navigates to /chat/thread-v20
      await tester.tap(find.text('Chat'));
      await tester.pumpAndSettle();
      expect(find.text('Opened chat thread-v20'), findsOneWidget);
    });
  });

  group('VentureDetailController unit tests', () {
    test('loads notFound refusal and exposes deliverable, update, and dispute actions',
        () async {
      final calls = <_RecordedRpc>[];
      final container = ProviderContainer(
        overrides: [
          rpcClientProvider.overrideWithValue(
            _makeMockRpcClient((service, method, body) async {
              if (method == 'GetVenture') {
                return _refusal(
                  404,
                  'not_found',
                  'venture_not_found',
                  'Venture does not exist.',
                );
              }
              if (method == 'AddVentureDeliverable') {
                return _jsonOk({'deliverableId': 'del-9'});
              }
              if (method == 'PostVentureUpdate') {
                return _jsonOk({'updateId': 'upd-9'});
              }
              if (method == 'SubmitReport') {
                return _jsonOk({'caseId': 'case-9'});
              }
              return _jsonOk({});
            }, calls),
          ),
          sessionProvider.overrideWith(
            () => _TestSessionController(_makeSignedInSession()),
          ),
        ],
      );
      addTearDown(container.dispose);

      // Keep autoDispose provider alive during async load
      final sub = container.listen(
        ventureDetailProvider('missing-id'),
        (_, _) {},
        fireImmediately: true,
      );
      addTearDown(sub.close);

      await container.read(ventureDetailProvider('missing-id').notifier).load();
      final state = container.read(ventureDetailProvider('missing-id'));
      expect(state.notFound, isTrue);
      expect(state.error, 'Venture does not exist.');

      await container
          .read(ventureDetailProvider('missing-id').notifier)
          .addDeliverable(label: 'Release v1', url: 'https://example.com/v1');
      await container
          .read(ventureDetailProvider('missing-id').notifier)
          .postUpdate(body: 'Shipped milestone 1.');
      await container
          .read(ventureDetailProvider('missing-id').notifier)
          .disputeContribution('c-1', 'Commit belongs to another repo.');

      expect(
        calls.any((c) => c.method == 'AddVentureDeliverable'),
        isTrue,
      );
      expect(calls.any((c) => c.method == 'PostVentureUpdate'), isTrue);
      final dispute = calls.firstWhere((c) => c.method == 'SubmitReport');
      expect(dispute.body['targetType'], 'venture');
      expect(dispute.body['reason'], 'misinformation');
    });

    test('resolves VentureUpdates media paths against post-media bucket',
        () async {
      final calls = <_RecordedRpc>[];
      final container = ProviderContainer(
        overrides: [
          apiConfigProvider.overrideWithValue(
            const ApiConfig(
              apiBaseUrl: 'https://api.skilient.test',
              realtimeUrl: 'wss://rt.skilient.test/realtime',
              mediaBaseUrl: 'https://media.skilient.test',
            ),
          ),
          rpcClientProvider.overrideWithValue(
            _makeMockRpcClient((service, method, body) async {
              switch ('$service/$method') {
                case 'work/GetVenture':
                  return _jsonOk({
                    'venture': {
                      'id': 'v-media',
                      'type': 'project',
                      'title': 'Media Test Venture',
                      'description': 'Verifying post-media bucket.',
                      'status': 'in_progress',
                      'visibility': 'public',
                      'teamSize': 4,
                      'ownerId': 'user-me',
                      'createdAt': '2026-12-20T10:00:00Z',
                    },
                    'isMember': true,
                    'isOwner': true,
                    'members': 1,
                    'updates': 1,
                  });
                case 'work/VentureUpdates':
                  return _jsonOk({
                    'updates': [
                      {
                        'id': 'u-1',
                        'ventureId': 'v-media',
                        'authorId': 'user-me',
                        'body': 'Uploaded prototype photo.',
                        'media': [
                          {
                            'path': 'user-me/demo.webp',
                            'width': 640,
                            'height': 480,
                          },
                        ],
                        'createdAt': '2026-12-22T12:00:00Z',
                        'canDelete': true,
                      },
                    ],
                  });
                default:
                  return _jsonOk({});
              }
            }, calls),
          ),
          sessionProvider.overrideWith(
            () => _TestSessionController(_makeSignedInSession()),
          ),
        ],
      );
      addTearDown(container.dispose);

      final sub = container.listen(
        ventureDetailProvider('v-media'),
        (_, _) {},
        fireImmediately: true,
      );
      addTearDown(sub.close);

      await container.read(ventureDetailProvider('v-media').notifier).load();
      final detail = container.read(ventureDetailProvider('v-media')).detail;
      expect(detail, isNotNull);
      expect(detail!.updates.length, 1);
      expect(
        detail.updates.first.media.first.path,
        'https://media.skilient.test/post-media/user-me/demo.webp',
      );
    });
  });
}
