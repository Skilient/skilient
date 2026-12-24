import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:skilient_mobile/core/auth/token_store.dart';
import 'package:skilient_mobile/core/models/auth_models.dart';
import 'package:skilient_mobile/core/network/api_config.dart';
import 'package:skilient_mobile/core/network/realtime_socket.dart';
import 'package:skilient_mobile/core/network/skilient_rpc_client.dart';
import 'package:skilient_mobile/core/providers.dart';
import 'package:skilient_mobile/core/storage/offline_cache.dart';
import 'package:skilient_mobile/core/theme/skilient_theme.dart';
import 'package:skilient_mobile/core/widgets/widgets.dart';
import 'package:skilient_mobile/features/auth/auth_feature.dart';

class _FakeTurnstileWidget extends StatefulWidget {
  const _FakeTurnstileWidget({
    required this.action,
    required this.onTokenChanged,
    required this.resetCounter,
  });

  final String action;
  final ValueChanged<String?> onTokenChanged;
  final int resetCounter;

  @override
  State<_FakeTurnstileWidget> createState() => _FakeTurnstileWidgetState();
}

class _FakeTurnstileWidgetState extends State<_FakeTurnstileWidget> {
  void _emitToken() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.onTokenChanged('tok-${widget.action}-${widget.resetCounter}');
    });
  }

  @override
  void initState() {
    super.initState();
    _emitToken();
  }

  @override
  void didUpdateWidget(covariant _FakeTurnstileWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.resetCounter != widget.resetCounter ||
        oldWidget.action != widget.action) {
      _emitToken();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      key: Key('fake-turnstile-${widget.action}'),
      height: 48,
      alignment: Alignment.center,
      child: Text('Turnstile ${widget.action} #${widget.resetCounter}'),
    );
  }
}

class _RpcRecord {
  _RpcRecord(this.path, this.body);
  final String path;
  final Map<String, dynamic> body;
}

typedef _RpcHandler = http.Response Function(
  String rpcPath,
  Map<String, dynamic> body,
  Map<String, String> headers,
);

Map<String, dynamic> _sessionPayload({String aal = 'aal1'}) => {
      'session': {
        'accessToken': 'at-$aal',
        'refreshToken': 'rt-$aal',
        'expiresInSeconds': 600,
        'sessionId': 'sess-1',
        'aal': aal,
      },
    };

Map<String, dynamic> _gateReadyPayload({
  bool agreementAccepted = true,
  bool onboardingComplete = true,
  int onboardingStep = 6,
  String status = 'active',
  bool hasAcceptedBefore = false,
}) =>
    {
      'hasProfile': true,
      'role': 'ACCOUNT_ROLE_STUDENT',
      'universityId': 'uni-nust',
      'onboardingComplete': onboardingComplete,
      'onboardingStep': onboardingStep,
      'agreementVersion': 2,
      'agreementAccepted': agreementAccepted,
      'emailAllowed': true,
      'status': status,
      'hasAcceptedBefore': hasAcceptedBefore,
      'portals': {'recruiter': false, 'university': false},
    };

final _hex64Re = RegExp(r'^[0-9a-f]{64}$');

class _TestHarness {
  _TestHarness({
    required _RpcHandler handler,
    SessionTokens? initialTokens,
  })  : tokenStore = MemoryTokenStore(initialTokens),
        cache = MemoryOfflineCache() {
    httpClient = MockClient((req) async {
      final path = req.url.path;
      final rpcPrefix = '/api/mobile/rpc/';
      final rpcPath = path.startsWith(rpcPrefix)
          ? path.substring(rpcPrefix.length)
          : path;
      final decoded = req.body.trim().isEmpty
          ? <String, dynamic>{}
          : Map<String, dynamic>.from(jsonDecode(req.body) as Map);
      calls.add(_RpcRecord(rpcPath, decoded));
      return handler(rpcPath, decoded, req.headers);
    });
  }

  final List<_RpcRecord> calls = [];
  final List<Uri> launchedUris = [];
  final MemoryTokenStore tokenStore;
  final MemoryOfflineCache cache;
  late final MockClient httpClient;
  late GoRouter router;

  Widget buildApp({
    required String initialLocation,
    ThemeData? theme,
  }) {
    router = GoRouter(
      initialLocation: initialLocation,
      routes: [
        ...authRoutes(),
        GoRoute(
          path: '/feed',
          builder: (_, _) => const Scaffold(body: Text('FEED_HOME')),
        ),
        GoRoute(
          path: '/record',
          builder: (_, _) => const Scaffold(body: Text('THE_RECORD_PAGE')),
        ),
      ],
    );

    const apiConfig = ApiConfig(
      apiBaseUrl: 'https://api.skilient.test',
      realtimeUrl: 'wss://rt.skilient.test/realtime',
      mediaBaseUrl: 'https://media.skilient.test',
    );

    return ProviderScope(
      overrides: [
        apiConfigProvider.overrideWithValue(apiConfig),
        tokenStoreProvider.overrideWithValue(tokenStore),
        offlineCacheProvider.overrideWithValue(cache),
        httpClientProvider.overrideWithValue(httpClient),
        googleAuthLauncherProvider.overrideWithValue((uri) async {
          launchedUris.add(uri);
          return true;
        }),
        realtimeSocketProvider.overrideWith((ref) {
          final socket = RealtimeSocket(
            url: '',
            tokenProvider: () async => null,
          );
          ref.onDispose(socket.dispose);
          return socket;
        }),
        turnstileBuilderProvider.overrideWithValue(
          (
            context, {
            required action,
            required onTokenChanged,
            required resetCounter,
          }) =>
              _FakeTurnstileWidget(
            action: action,
            onTokenChanged: onTokenChanged,
            resetCounter: resetCounter,
          ),
        ),
        rpcClientProvider.overrideWith((ref) {
          return SkilientRpcClient(
            config: apiConfig,
            tokenStore: tokenStore,
            httpClient: httpClient,
          );
        }),
      ],
      child: MaterialApp.router(
        theme: theme ?? SkilientTheme.light(),
        routerConfig: router,
      ),
    );
  }
}

SessionTokens _signedInTokens({String aal = 'aal1'}) => SessionTokens(
      accessToken: 'at-initial',
      refreshToken: 'rt-initial',
      expiresAt: DateTime.now().toUtc().add(const Duration(minutes: 10)),
      sessionId: 'sess-init',
      aal: aal,
    );

void main() {
  setUpAll(() {
    SkilientTypography.useSystemFallback = true;
  });

  group('SignInScreen', () {
    testWidgets('signs in with password and applies session tokens',
        (tester) async {
      final harness = _TestHarness(
        handler: (rpc, body, _) {
          switch (rpc) {
            case 'identity/SigninStatus':
              return http.Response(
                jsonEncode({
                  'failures': 0,
                  'captchaRequired': false,
                  'retryAfterSeconds': 0,
                }),
                200,
              );
            case 'identity/SignInPassword':
              expect(
                _hex64Re.hasMatch(body['deviceHash']?.toString() ?? ''),
                isTrue,
              );
              return http.Response(
                jsonEncode({
                  ..._sessionPayload(),
                  'twoFactorRequired': false,
                }),
                200,
              );
            case 'identity/GetGateState':
              return http.Response(jsonEncode(_gateReadyPayload()), 200);
            case 'identity/ListAuthenticators':
              return http.Response(jsonEncode({'authenticators': []}), 200);
            case 'people/GetShell':
              return http.Response(
                jsonEncode({
                  'me': {'userId': 'u-1', 'fullName': 'Bilal Ahmed'},
                  'badges': {},
                }),
                200,
              );
            default:
              return http.Response(jsonEncode({}), 200);
          }
        },
      );

      await tester.pumpWidget(harness.buildApp(initialLocation: '/signin'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('signin-email-field')),
        'bilal@seecs.edu.pk',
      );
      await tester.enterText(
        find.byKey(const Key('signin-password-field')),
        'StrongPass2026!',
      );
      await tester.tap(find.byKey(const Key('signin-password-submit')));
      await tester.pumpAndSettle();

      expect(
        harness.calls.map((c) => c.path),
        containsAll(['identity/SigninStatus', 'identity/SignInPassword']),
      );
      final stored = await harness.tokenStore.read();
      expect(stored?.accessToken, 'at-aal1');
    });

    testWidgets('displays structured server refusal banner on wrong password',
        (tester) async {
      final harness = _TestHarness(
        handler: (rpc, body, _) {
          if (rpc == 'identity/SigninStatus') {
            return http.Response(
              jsonEncode({
                'failures': 1,
                'captchaRequired': false,
                'retryAfterSeconds': 0,
              }),
              200,
            );
          }
          if (rpc == 'identity/SignInPassword') {
            return http.Response(
              jsonEncode({
                'error': {
                  'code': 'no_session',
                  'reason': 'invalid_credentials',
                  'message': 'That email and password do not match.',
                },
              }),
              401,
            );
          }
          return http.Response(jsonEncode({}), 200);
        },
      );

      await tester.pumpWidget(
        harness.buildApp(
          initialLocation: '/signin',
          theme: SkilientTheme.dark(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('signin-email-field')),
        'bilal@seecs.edu.pk',
      );
      await tester.enterText(
        find.byKey(const Key('signin-password-field')),
        'wrong-pass',
      );
      await tester.tap(find.byKey(const Key('signin-password-submit')));
      await tester.pumpAndSettle();

      expect(
        find.text('That email and password do not match.'),
        findsOneWidget,
      );
    });

    testWidgets(
        'renders conditional Turnstile on Password tab when captchaRequired',
        (tester) async {
      final harness = _TestHarness(
        handler: (rpc, body, _) {
          switch (rpc) {
            case 'identity/SigninStatus':
              return http.Response(
                jsonEncode({
                  'failures': 3,
                  'captchaRequired': true,
                  'retryAfterSeconds': 0,
                }),
                200,
              );
            case 'identity/SignInPassword':
              expect(body['captchaToken'], 'tok-signin-0');
              return http.Response(
                jsonEncode({
                  ..._sessionPayload(),
                  'twoFactorRequired': false,
                }),
                200,
              );
            case 'identity/GetGateState':
              return http.Response(jsonEncode(_gateReadyPayload()), 200);
            case 'identity/ListAuthenticators':
              return http.Response(jsonEncode({'authenticators': []}), 200);
            case 'people/GetShell':
              return http.Response(
                jsonEncode({'me': {'userId': 'u-1', 'fullName': 'Bilal'}}),
                200,
              );
            default:
              return http.Response(jsonEncode({}), 200);
          }
        },
      );

      await tester.pumpWidget(harness.buildApp(initialLocation: '/signin'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('signin-email-field')),
        'bilal@seecs.edu.pk',
      );
      await tester.enterText(
        find.byKey(const Key('signin-password-field')),
        'StrongPass2026!',
      );
      await tester.tap(find.byKey(const Key('signin-password-submit')));
      await tester.pumpAndSettle();

      // Turnstile widget now shown and auto-emits tok-signin-0
      expect(find.byKey(const Key('fake-turnstile-signin')), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const Key('signin-password-submit')),
      );
      await tester.tap(find.byKey(const Key('signin-password-submit')));
      await tester.pumpAndSettle();

      expect(
        harness.calls.map((c) => c.path),
        contains('identity/SignInPassword'),
      );
      expect((await harness.tokenStore.read())?.accessToken, 'at-aal1');
    });

    testWidgets('supports 6-digit email OTP sign-in tab with Turnstile token',
        (tester) async {
      final harness = _TestHarness(
        handler: (rpc, body, _) {
          switch (rpc) {
            case 'identity/RequestEmailCode':
              expect(body['captchaToken'], 'tok-email_code-0');
              return http.Response(jsonEncode({}), 200);
            case 'identity/SignInWithCode':
              expect(body['code'], '482910');
              expect(
                _hex64Re.hasMatch(body['deviceHash']?.toString() ?? ''),
                isTrue,
              );
              return http.Response(jsonEncode(_sessionPayload()), 200);
            case 'identity/GetGateState':
              return http.Response(jsonEncode(_gateReadyPayload()), 200);
            case 'identity/ListAuthenticators':
              return http.Response(jsonEncode({'authenticators': []}), 200);
            case 'people/GetShell':
              return http.Response(
                jsonEncode({'me': {'userId': 'u-1', 'fullName': 'Ayesha'}}),
                200,
              );
            default:
              return http.Response(jsonEncode({}), 200);
          }
        },
      );

      await tester.pumpWidget(harness.buildApp(initialLocation: '/signin'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('signin-tab-otp')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('signin-email-field')),
        'ayesha@nu.edu.pk',
      );
      await tester.ensureVisible(
        find.byKey(const Key('signin-request-code-btn')),
      );
      await tester.tap(find.byKey(const Key('signin-request-code-btn')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('signin-otp-field')), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('signin-otp-field')),
        '482910',
      );
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const Key('signin-verify-code-btn')),
      );
      await tester.tap(find.byKey(const Key('signin-verify-code-btn')));
      await tester.pumpAndSettle();

      expect(
        harness.calls.map((c) => c.path),
        containsAll(['identity/RequestEmailCode', 'identity/SignInWithCode']),
      );
      expect((await harness.tokenStore.read())?.accessToken, 'at-aal1');
    });
  });

  group('SignUpScreen', () {
    testWidgets(
        'detects university domain live, completes SignUp and VerifyEmail',
        (tester) async {
      final harness = _TestHarness(
        handler: (rpc, body, _) {
          switch (rpc) {
            case 'people/DomainDirectory':
              return http.Response(
                jsonEncode({
                  'entries': [
                    {
                      'domain': 'seecs.edu.pk',
                      'university': {
                        'id': 'uni-nust',
                        'name': 'NUST',
                        'slug': 'nust',
                        'live': true,
                      },
                    },
                  ],
                }),
                200,
              );
            case 'identity/PersonalEmailDomains':
              return http.Response(
                jsonEncode({
                  'domains': ['gmail.com'],
                }),
                200,
              );
            case 'identity/CurrentAgreementVersion':
              return http.Response(
                jsonEncode({
                  'version': 2,
                  'title': 'Skilient User Agreement',
                  'bodyMd': 'Terms text',
                }),
                200,
              );
            case 'identity/SignUp':
              expect(body['universityId'], 'uni-nust');
              expect(body['agreementVersion'], 2);
              expect(body['captchaToken'], 'tok-signup-0');
              return http.Response(
                jsonEncode({'userId': 'u-new', 'verificationSent': true}),
                200,
              );
            case 'identity/VerifyEmail':
              expect(body['code'], '123456');
              return http.Response(jsonEncode(_sessionPayload()), 200);
            case 'identity/GetGateState':
              return http.Response(
                jsonEncode(_gateReadyPayload(onboardingComplete: false, onboardingStep: 1)),
                200,
              );
            case 'identity/ListAuthenticators':
              return http.Response(jsonEncode({'authenticators': []}), 200);
            default:
              return http.Response(jsonEncode({}), 200);
          }
        },
      );

      await tester.pumpWidget(harness.buildApp(initialLocation: '/signup'));
      await tester.pumpAndSettle();

      // Personal domain shows instant error
      await tester.enterText(
        find.byKey(const Key('signup-email-field')),
        'ali@gmail.com',
      );
      await tester.pump();
      expect(find.text('Use your university email.'), findsOneWidget);

      // Typo suggests closest live university domain
      await tester.enterText(
        find.byKey(const Key('signup-email-field')),
        'ali@seecs.edu',
      );
      await tester.pump();
      expect(find.text('Did you mean @seecs.edu.pk?'), findsOneWidget);

      await tester.tap(find.byKey(const Key('signup-typo-suggestion')));
      await tester.pump();
      expect(
        find.text('Signing up as a student of NUST.'),
        findsOneWidget,
      );

      // Complete sign-up fields
      await tester.enterText(
        find.byKey(const Key('signup-fullname-field')),
        'Ali Raza',
      );
      await tester.enterText(
        find.byKey(const Key('signup-password-field')),
        'CampusBuilder2026!',
      );
      await tester.ensureVisible(
        find.byKey(const Key('signup-agreement-checkbox')),
      );
      await tester.tap(find.byKey(const Key('signup-agreement-checkbox')));
      await tester.pump();

      await tester.ensureVisible(find.byKey(const Key('signup-submit-btn')));
      await tester.tap(find.byKey(const Key('signup-submit-btn')));
      await tester.pumpAndSettle();

      // Now on 6-digit verification step
      expect(find.byKey(const Key('signup-verify-code-field')), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('signup-verify-code-field')),
        '123456',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('signup-verify-submit-btn')));
      await tester.pumpAndSettle();

      expect(
        harness.calls.map((c) => c.path),
        containsAll(['identity/SignUp', 'identity/VerifyEmail']),
      );
      expect((await harness.tokenStore.read())?.accessToken, 'at-aal1');
    });

    testWidgets(
        'submits unlisted university request with Turnstile captchaToken',
        (tester) async {
      final harness = _TestHarness(
        handler: (rpc, body, _) {
          switch (rpc) {
            case 'people/DomainDirectory':
              return http.Response(
                jsonEncode({
                  'entries': [
                    {
                      'domain': 'seecs.edu.pk',
                      'university': {
                        'id': 'uni-nust',
                        'name': 'NUST',
                        'slug': 'nust',
                        'live': true,
                      },
                    },
                  ],
                }),
                200,
              );
            case 'identity/PersonalEmailDomains':
              return http.Response(jsonEncode({'domains': []}), 200);
            case 'identity/CurrentAgreementVersion':
              return http.Response(
                jsonEncode({'version': 2, 'title': 'Terms', 'bodyMd': 'Body'}),
                200,
              );
            case 'people/RequestUniversity':
              expect(body['email'], 'sara@newuni.edu.pk');
              expect(body['universityName'], 'New University');
              expect(body['captchaToken'], 'tok-request_university-0');
              return http.Response(
                jsonEncode({
                  'status': 'created',
                  'university': 'New University',
                }),
                200,
              );
            default:
              return http.Response(jsonEncode({}), 200);
          }
        },
      );

      await tester.pumpWidget(harness.buildApp(initialLocation: '/signup'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('signup-email-field')),
        'sara@newuni.edu.pk',
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.byKey(const Key('signup-request-uni-btn')),
      );
      await tester.tap(find.byKey(const Key('signup-request-uni-btn')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('fake-turnstile-request_university')),
        findsOneWidget,
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'University name'),
        'New University',
      );
      await tester.ensureVisible(
        find.byKey(const Key('request-university-submit-btn')),
      );
      await tester.tap(find.byKey(const Key('request-university-submit-btn')));
      await tester.pumpAndSettle();

      expect(
        harness.calls.map((c) => c.path),
        contains('people/RequestUniversity'),
      );
      expect(find.text('Request recorded'), findsOneWidget);
    });
  });

  group('MfaChallengeScreen', () {
    testWidgets('verifies 6-digit TOTP and falls back to backup code',
        (tester) async {
      final harness = _TestHarness(
        initialTokens: _signedInTokens(aal: 'aal1'),
        handler: (rpc, body, _) {
          switch (rpc) {
            case 'identity/VerifyTotp':
              expect(body['code'], '654321');
              return http.Response(
                jsonEncode(_sessionPayload(aal: 'aal2')),
                200,
              );
            case 'identity/UseBackupCode':
              expect(body['code'], 'abcde12345');
              return http.Response(
                jsonEncode({'ok': true, ..._sessionPayload(aal: 'aal2')}),
                200,
              );
            case 'identity/GetGateState':
              return http.Response(jsonEncode(_gateReadyPayload()), 200);
            case 'identity/ListAuthenticators':
              return http.Response(
                jsonEncode({
                  'authenticators': [
                    {'factorId': 'f-1', 'verified': true},
                  ],
                }),
                200,
              );
            case 'people/GetShell':
              return http.Response(
                jsonEncode({'me': {'userId': 'u-1', 'fullName': 'Hamza'}}),
                200,
              );
            default:
              return http.Response(jsonEncode({}), 200);
          }
        },
      );

      await tester.pumpWidget(harness.buildApp(initialLocation: '/signin/mfa'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('mfa-totp-field')), '654321');
      await tester.pump();
      await tester.tap(find.byKey(const Key('mfa-submit-btn')));
      await tester.pumpAndSettle();

      expect(harness.calls.map((c) => c.path), contains('identity/VerifyTotp'));
      expect((await harness.tokenStore.read())?.aal, 'aal2');

      // Switch to backup code mode and verify
      await tester.tap(find.byKey(const Key('mfa-toggle-mode-btn')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('mfa-backup-field')),
        'ABCDE-12345',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('mfa-submit-btn')));
      await tester.pumpAndSettle();

      expect(
        harness.calls.map((c) => c.path),
        contains('identity/UseBackupCode'),
      );
    });
  });

  group('AgreementScreen', () {
    testWidgets('fetches terms and accepts agreement version', (tester) async {
      final harness = _TestHarness(
        initialTokens: _signedInTokens(),
        handler: (rpc, body, _) {
          switch (rpc) {
            case 'identity/CurrentAgreementVersion':
              return http.Response(
                jsonEncode({
                  'version': 3,
                  'title': 'Skilient User Agreement',
                  'summaryMd': 'Updated privacy section.',
                  'bodyMd': '# Terms\n- Be truthful about your work.',
                }),
                200,
              );
            case 'identity/AcceptAgreement':
              expect(body['version'], 3);
              return http.Response(jsonEncode({}), 200);
            case 'identity/GetGateState':
              return http.Response(jsonEncode(_gateReadyPayload()), 200);
            case 'identity/ListAuthenticators':
              return http.Response(jsonEncode({'authenticators': []}), 200);
            case 'people/GetShell':
              return http.Response(
                jsonEncode({'me': {'userId': 'u-1', 'fullName': 'Zainab'}}),
                200,
              );
            default:
              return http.Response(jsonEncode({}), 200);
          }
        },
      );

      await tester.pumpWidget(harness.buildApp(initialLocation: '/agreement'));
      await tester.pumpAndSettle();

      expect(find.text('Skilient User Agreement'), findsOneWidget);
      expect(find.text('Be truthful about your work.'), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('agreement-accept-btn')));
      await tester.tap(find.byKey(const Key('agreement-accept-btn')));
      await tester.pumpAndSettle();

      expect(
        harness.calls.map((c) => c.path),
        containsAll([
          'identity/CurrentAgreementVersion',
          'identity/AcceptAgreement',
          'identity/GetGateState',
        ]),
      );
    });
  });

  group('Onboarding progression & Done screen', () {
    testWidgets('progresses through Step 1 -> Step 2 -> Step 3 -> Done',
        (tester) async {
      var currentStep = 1;
      final harness = _TestHarness(
        initialTokens: _signedInTokens(),
        handler: (rpc, body, _) {
          switch (rpc) {
            case 'people/GetOnboarding':
              return http.Response(
                jsonEncode({
                  'step': currentStep,
                  'completed': false,
                  'profile': {
                    'userId': 'u-1',
                    'role': 'student',
                    'universityId': 'uni-nust',
                    'universityName': 'NUST',
                    'fullName': 'Usman Tariq',
                    'username': 'usman_t',
                    'department': 'Computer Science',
                    'graduationYear': 2027,
                  },
                  'universities': [
                    {
                      'id': 'uni-nust',
                      'name': 'NUST',
                      'slug': 'nust',
                      'live': true,
                    },
                  ],
                  'departments': [
                    {
                      'id': 'd-cs',
                      'name': 'Computer Science',
                      'programmes': ['BS Computer Science'],
                    },
                  ],
                }),
                200,
              );
            case 'people/SaveUniversityStep':
              currentStep = 2;
              return http.Response(jsonEncode({'nextStep': 2}), 200);
            case 'people/SaveProfileStep':
              currentStep = 3;
              return http.Response(jsonEncode({'nextStep': 3}), 200);
            case 'work/GithubOverview':
              return http.Response(jsonEncode({'connected': false}), 200);
            case 'people/SaveGithubStep':
              expect(body['choice'], 'skipped');
              currentStep = 4;
              return http.Response(jsonEncode({'nextStep': 4}), 200);
            case 'work/MySkills':
              return http.Response(jsonEncode({'skills': []}), 200);
            case 'work/SkillCatalogue':
              return http.Response(
                jsonEncode({
                  'skills': [
                    {'id': 'dart', 'name': 'Dart', 'category': 'language'},
                    {'id': 'flutter', 'name': 'Flutter', 'category': 'framework'},
                  ],
                }),
                200,
              );
            case 'work/ClaimedSkills':
              return http.Response(jsonEncode({'skillIds': []}), 200);
            case 'work/SetClaimedSkills':
              return http.Response(jsonEncode({'skillIds': ['flutter']}), 200);
            case 'people/SaveSkillsStep':
              currentStep = 5;
              return http.Response(jsonEncode({'nextStep': 5}), 200);
            case 'people/SaveLookingForStep':
              currentStep = 6;
              return http.Response(jsonEncode({'nextStep': 6}), 200);
            case 'people/Classmates':
              return http.Response(
                jsonEncode({
                  'people': [
                    {
                      'userId': 'u-2',
                      'username': 'sara_k',
                      'fullName': 'Sara Khan',
                      'department': 'Computer Science',
                      'graduationYear': 2027,
                    },
                  ],
                }),
                200,
              );
            case 'people/PeopleYouMayKnow':
              return http.Response(jsonEncode({'suggestions': []}), 200);
            case 'people/CompleteOnboarding':
              return http.Response(jsonEncode({'completed': true}), 200);
            case 'credentials/RecordWaiting':
              return http.Response(jsonEncode({'count': 2}), 200);
            case 'credentials/ClaimRecordEntries':
              return http.Response(jsonEncode({'claimed': 2}), 200);
            case 'identity/GetGateState':
              return http.Response(
                jsonEncode(
                  _gateReadyPayload(
                    onboardingComplete: currentStep >= 6,
                    onboardingStep: currentStep,
                  ),
                ),
                200,
              );
            case 'identity/ListAuthenticators':
              return http.Response(jsonEncode({'authenticators': []}), 200);
            case 'people/GetShell':
              return http.Response(
                jsonEncode({'me': {'userId': 'u-1', 'fullName': 'Usman Tariq'}}),
                200,
              );
            default:
              return http.Response(jsonEncode({}), 200);
          }
        },
      );

      await tester.pumpWidget(
        harness.buildApp(initialLocation: '/onboarding/university'),
      );
      await tester.pumpAndSettle();

      // Step 1 -> Step 2
      expect(find.text('NUST'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('onboarding-step1-next')));
      await tester.tap(find.byKey(const Key('onboarding-step1-next')));
      await tester.pumpAndSettle();

      // Step 2 -> Step 3
      expect(find.text('Your profile'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('onboarding-step2-next')));
      await tester.tap(find.byKey(const Key('onboarding-step2-next')));
      await tester.pumpAndSettle();

      // Step 3 (Skip GitHub) -> Step 4
      expect(find.text('Connect GitHub'), findsAtLeastNWidgets(1));
      await tester.ensureVisible(find.byKey(const Key('onboarding-step3-next')));
      await tester.tap(find.byKey(const Key('onboarding-step3-next')));
      await tester.pumpAndSettle();

      // Step 4 (Pick Flutter skill) -> Step 5
      expect(find.text('Flutter'), findsOneWidget);
      await tester.tap(find.text('Flutter'));
      await tester.pump();
      await tester.ensureVisible(find.byKey(const Key('onboarding-step4-next')));
      await tester.tap(find.byKey(const Key('onboarding-step4-next')));
      await tester.pumpAndSettle();

      // Step 5 (Pick Teammates) -> Step 6
      expect(find.text('What you are looking for'), findsOneWidget);
      await tester.tap(find.byKey(const Key('looking-for-teammates')));
      await tester.pump();
      await tester.ensureVisible(find.byKey(const Key('onboarding-step5-next')));
      await tester.tap(find.byKey(const Key('onboarding-step5-next')));
      await tester.pumpAndSettle();

      // Step 6 -> Finish -> /onboarding/done
      expect(find.text('Sara Khan'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('onboarding-finish-btn')));
      await tester.tap(find.byKey(const Key('onboarding-finish-btn')));
      await tester.pumpAndSettle();

      // Welcome screen + Record Claim
      expect(find.byKey(const Key('welcome-claim-card')), findsOneWidget);
      expect(find.text('You have 2 certificates waiting'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('welcome-claim-btn')));
      await tester.tap(find.byKey(const Key('welcome-claim-btn')));
      await tester.pumpAndSettle();
      expect(find.text('2 certificates added to your Record'), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const Key('welcome-enter-feed-btn')),
      );
      await tester.tap(find.byKey(const Key('welcome-enter-feed-btn')));
      await tester.pumpAndSettle();
      expect(find.text('FEED_HOME'), findsOneWidget);
    });
  });

  group('AccountDeletionScreen', () {
    testWidgets('shows pending deletion status and cancels deletion',
        (tester) async {
      final harness = _TestHarness(
        initialTokens: _signedInTokens(),
        handler: (rpc, body, _) {
          switch (rpc) {
            case 'people/GetMyProfile':
              return http.Response(
                jsonEncode({
                  'userId': 'u-1',
                  'username': 'bilal',
                  'status': 'deleting',
                  'deleteAfter': '2027-01-06T00:00:00Z',
                }),
                200,
              );
            case 'identity/CancelAccountDeletion':
              return http.Response(jsonEncode({}), 200);
            case 'identity/GetGateState':
              return http.Response(jsonEncode(_gateReadyPayload()), 200);
            case 'identity/ListAuthenticators':
              return http.Response(jsonEncode({'authenticators': []}), 200);
            case 'people/GetShell':
              return http.Response(
                jsonEncode({'me': {'userId': 'u-1', 'fullName': 'Bilal'}}),
                200,
              );
            default:
              return http.Response(jsonEncode({}), 200);
          }
        },
      );

      await tester.pumpWidget(
        harness.buildApp(initialLocation: '/settings/account/delete'),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('account-deletion-pending-card')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('account-deletion-cancel-btn')));
      await tester.pumpAndSettle();

      expect(
        harness.calls.map((c) => c.path),
        contains('identity/CancelAccountDeletion'),
      );
      expect(find.text('FEED_HOME'), findsOneWidget);
    });
  });

  group('Password reset screens', () {
    testWidgets('requests reset link and submits new password with token',
        (tester) async {
      final harness = _TestHarness(
        handler: (rpc, body, _) {
          switch (rpc) {
            case 'identity/RequestPasswordReset':
              expect(body['email'], 'bilal@seecs.edu.pk');
              return http.Response(jsonEncode({}), 200);
            case 'identity/ResetPassword':
              expect(body['token'], 'tok-123');
              expect(body['newPassword'], 'NewStrongPass2026!');
              return http.Response(jsonEncode(_sessionPayload()), 200);
            case 'identity/GetGateState':
              return http.Response(jsonEncode(_gateReadyPayload()), 200);
            case 'identity/ListAuthenticators':
              return http.Response(jsonEncode({'authenticators': []}), 200);
            case 'people/GetShell':
              return http.Response(
                jsonEncode({'me': {'userId': 'u-1', 'fullName': 'Bilal'}}),
                200,
              );
            default:
              return http.Response(jsonEncode({}), 200);
          }
        },
      );

      await tester.pumpWidget(
        harness.buildApp(initialLocation: '/forgot-password'),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('forgot-email-field')),
        'bilal@seecs.edu.pk',
      );
      await tester.tap(find.byKey(const Key('forgot-submit-btn')));
      await tester.pumpAndSettle();

      expect(find.text('Check your inbox'), findsOneWidget);

      await tester.tap(find.text('Enter reset token'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('reset-token-field')),
        'tok-123',
      );
      await tester.enterText(
        find.byKey(const Key('reset-password-field')),
        'NewStrongPass2026!',
      );
      await tester.enterText(
        find.byKey(const Key('reset-confirm-field')),
        'NewStrongPass2026!',
      );
      await tester.ensureVisible(find.byKey(const Key('reset-submit-btn')));
      await tester.tap(find.byKey(const Key('reset-submit-btn')));
      await tester.pumpAndSettle();

      expect(
        harness.calls.map((c) => c.path),
        containsAll([
          'identity/RequestPasswordReset',
          'identity/ResetPassword',
        ]),
      );
      expect((await harness.tokenStore.read())?.accessToken, 'at-aal1');
    });

    testWidgets(
        'deep link /reset-password?token=... pre-fills and hides token input',
        (tester) async {
      final harness = _TestHarness(
        handler: (rpc, body, _) {
          switch (rpc) {
            case 'identity/ResetPassword':
              expect(body['token'], 'deep-link-token-1234567890');
              expect(body['newPassword'], 'DeepLinkPass2026!');
              return http.Response(jsonEncode(_sessionPayload()), 200);
            case 'identity/GetGateState':
              return http.Response(jsonEncode(_gateReadyPayload()), 200);
            case 'identity/ListAuthenticators':
              return http.Response(jsonEncode({'authenticators': []}), 200);
            case 'people/GetShell':
              return http.Response(
                jsonEncode({'me': {'userId': 'u-1', 'fullName': 'Bilal'}}),
                200,
              );
            default:
              return http.Response(jsonEncode({}), 200);
          }
        },
      );

      await tester.pumpWidget(
        harness.buildApp(
          initialLocation: '/reset-password?token=deep-link-token-1234567890',
        ),
      );
      await tester.pumpAndSettle();

      // Token field is hidden when pre-filled from email App Link
      expect(find.byKey(const Key('reset-token-field')), findsNothing);

      await tester.enterText(
        find.byKey(const Key('reset-password-field')),
        'DeepLinkPass2026!',
      );
      await tester.enterText(
        find.byKey(const Key('reset-confirm-field')),
        'DeepLinkPass2026!',
      );
      await tester.ensureVisible(find.byKey(const Key('reset-submit-btn')));
      await tester.tap(find.byKey(const Key('reset-submit-btn')));
      await tester.pumpAndSettle();

      expect(
        harness.calls.map((c) => c.path),
        contains('identity/ResetPassword'),
      );
      expect((await harness.tokenStore.read())?.accessToken, 'at-aal1');
    });
  });

  group('Google OAuth PKCE Sign-In & Callback', () {
    testWidgets(
        'launches PKCE OAuth from SignInScreen and exchanges code at /auth/google',
        (tester) async {
      final harness = _TestHarness(
        handler: (rpc, body, _) {
          switch (rpc) {
            case '/api/mobile/health':
              return http.Response(
                jsonEncode({
                  'ok': true,
                  'apiVersion': 1,
                  'googleClientId': 'google-web-client-123.apps.googleusercontent.com',
                }),
                200,
              );
            case 'identity/SignInWithGoogle':
              expect(body['code'], 'g-auth-code-99');
              expect(
                body['redirectUri'],
                'https://api.skilient.test/auth/callback',
              );
              expect(
                RegExp(r'^[A-Za-z0-9._~-]{43,128}$')
                    .hasMatch(body['codeVerifier']?.toString() ?? ''),
                isTrue,
              );
              expect(
                _hex64Re.hasMatch(body['deviceHash']?.toString() ?? ''),
                isTrue,
              );
              return http.Response(
                jsonEncode({..._sessionPayload(), 'newAccount': false}),
                200,
              );
            case 'identity/GetGateState':
              return http.Response(jsonEncode(_gateReadyPayload()), 200);
            case 'identity/ListAuthenticators':
              return http.Response(jsonEncode({'authenticators': []}), 200);
            case 'people/GetShell':
              return http.Response(
                jsonEncode({'me': {'userId': 'u-1', 'fullName': 'Bilal'}}),
                200,
              );
            default:
              return http.Response(jsonEncode({}), 200);
          }
        },
      );

      await tester.pumpWidget(harness.buildApp(initialLocation: '/signin'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('signin-email-field')),
        'bilal@seecs.edu.pk',
      );
      await tester.tap(find.byKey(const Key('signin-google-btn')));
      await tester.pumpAndSettle();

      expect(harness.launchedUris.length, 1);
      final authUri = harness.launchedUris.single;
      expect(authUri.host, 'accounts.google.com');
      expect(
        authUri.queryParameters['client_id'],
        'google-web-client-123.apps.googleusercontent.com',
      );
      expect(
        authUri.queryParameters['redirect_uri'],
        'https://api.skilient.test/auth/callback',
      );
      expect(authUri.queryParameters['code_challenge_method'], 'S256');
      expect(authUri.queryParameters['hd'], 'seecs.edu.pk');
      final state = authUri.queryParameters['state']!;
      expect(state.startsWith('mob_'), isTrue);

      // Simulate Chrome returning via skilient://auth/google?code=...&state=...
      harness.router.go('/auth/google?code=g-auth-code-99&state=$state');
      await tester.pumpAndSettle();

      expect(
        harness.calls.map((c) => c.path),
        contains('identity/SignInWithGoogle'),
      );
      expect((await harness.tokenStore.read())?.accessToken, 'at-aal1');
      // Pending OAuth state is cleared after consumption
      expect(await harness.cache.getPendingGoogleAuth(), isNull);
    });

    testWidgets('rejects mismatched state and cancelled error on /auth/google',
        (tester) async {
      final harness = _TestHarness(
        handler: (rpc, body, _) => http.Response(jsonEncode({}), 200),
      );
      await harness.cache.savePendingGoogleAuth({
        'state': 'mob_expectedstate1234567890abcdef',
        'codeVerifier': 'a' * 64,
        'redirectUri': 'https://api.skilient.test/auth/callback',
        'agreementVersion': 0,
        'createdAtMs': DateTime.now().toUtc().millisecondsSinceEpoch,
      });

      await tester.pumpWidget(
        harness.buildApp(
          initialLocation: '/auth/google?code=abc&state=mob_wrongstate',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('google-callback-error')), findsOneWidget);
      expect(
        harness.calls.map((c) => c.path),
        isNot(contains('identity/SignInWithGoogle')),
      );

      // Cancelled by user
      harness.router.go('/auth/google?error=access_denied&state=mob_any');
      await tester.pumpAndSettle();
      expect(find.text('Google sign-in was cancelled.'), findsOneWidget);
    });

    testWidgets('SignUpScreen requires agreement checkbox before Google OAuth',
        (tester) async {
      final harness = _TestHarness(
        handler: (rpc, body, _) {
          switch (rpc) {
            case '/api/mobile/health':
              return http.Response(
                jsonEncode({
                  'ok': true,
                  'apiVersion': 1,
                  'googleClientId': 'google-web-client-123.apps.googleusercontent.com',
                }),
                200,
              );
            case 'people/DomainDirectory':
              return http.Response(jsonEncode({'entries': []}), 200);
            case 'identity/PersonalEmailDomains':
              return http.Response(jsonEncode({'domains': []}), 200);
            case 'identity/CurrentAgreementVersion':
              return http.Response(
                jsonEncode({'version': 2, 'title': 'Terms', 'bodyMd': 'Body'}),
                200,
              );
            default:
              return http.Response(jsonEncode({}), 200);
          }
        },
      );

      await tester.pumpWidget(harness.buildApp(initialLocation: '/signup'));
      await tester.pumpAndSettle();

      // Without agreement ticked -> blocked locally, does not launch OAuth
      await tester.ensureVisible(find.byKey(const Key('signup-google-btn')));
      await tester.tap(find.byKey(const Key('signup-google-btn')));
      await tester.pumpAndSettle();
      expect(harness.launchedUris, isEmpty);

      // Tick agreement -> launches Google OAuth and persists agreementVersion: 2
      await tester.ensureVisible(
        find.byKey(const Key('signup-agreement-checkbox')),
      );
      await tester.tap(find.byKey(const Key('signup-agreement-checkbox')));
      await tester.pump();

      await tester.ensureVisible(find.byKey(const Key('signup-google-btn')));
      await tester.tap(find.byKey(const Key('signup-google-btn')));
      await tester.pumpAndSettle();

      expect(harness.launchedUris.length, 1);
      final pending = await harness.cache.getPendingGoogleAuth();
      expect(pending?['agreementVersion'], 2);
    });
  });
}
