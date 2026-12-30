import 'dart:async';

import 'package:connectrpc/connect.dart' as connect;
import 'package:connectrpc/test.dart' as connect_test;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skilient/app.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/fakes/fakes.dart';
import 'package:skilient/core/gate/gate.dart';
import 'package:skilient/core/session/session.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/gen/skilient/identity/v1/identity.connect.spec.dart' show IdentityService;
import 'package:skilient/gen/skilient/identity/v1/identity.pb.dart';
import 'package:skilient/gen/skilient/people/v1/people.connect.spec.dart' show PeopleService;
import 'package:skilient/gen/skilient/people/v1/people.pb.dart';
import 'package:skilient/providers.dart';
import 'package:skilient/router.dart';

import '../../support/pump.dart';

typedef Api = connect_test.FakeTransportBuilder;

/// Reads the stage from the token's own claims, in web's order, for the screens' tests that move from one to the next.
class ClaimsGate implements Gate {
  @override
  AppStage stage(AccessClaims? claims) {
    final gate = claims?.gate;
    if (gate == null) return AppStage.signedOut;
    if (gate['has_factor'] == true && claims!.aal != 'aal2') return const AppStage(StageKind.twoFactor);
    if (gate['email_allowed'] == false) return const AppStage(StageKind.emailNotAllowed);
    if (gate['role'] != 'student') return const AppStage(StageKind.useWebsite);
    if (gate['status'] == 'deleting') return const AppStage(StageKind.deleting);
    if (gate['agreement_accepted'] != true) return const AppStage(StageKind.agreement);
    if (gate['onboarding_complete'] != true) return AppStage(StageKind.onboarding, onboardingStep: onboardingSteps[(gate['onboarding_step']! as int) - 1]);
    return AppStage.ready;
  }
}

/// Identity's side of the gate: what the next token will say. `GetGateState` and `refreshGate` both read it.
class FakeAccount {
  FakeAccount({Map<String, Object?>? gate}) : gate = {...gate ?? fakeGate()};

  final Map<String, Object?> gate;

  void register(Api b) => b.unary(
    IdentityService.getGateState,
    (req, ctx) async => GetGateStateResponse(
      hasProfile: true,
      onboardingComplete: gate['onboarding_complete']! as bool,
      onboardingStep: gate['onboarding_step']! as int,
      agreementAccepted: gate['agreement_accepted']! as bool,
      status: gate['status']! as String,
      hasAcceptedBefore: gate['has_accepted_before'] == true,
    ),
  );
}

/// The shared fake, with what these tests need on top: a wrong answer for one method at a time, and tokens that follow
/// a [FakeAccount].
class TestAuth extends FakeAuthRepository {
  TestAuth(super.store, {super.googleAvailable, this.account});

  final FakeAccount? account;

  /// By method name; stays until it is removed.
  final failures = <String, ApiFailure>{};

  /// What the person did with Google's picker.
  bool googlePicked = true;

  void _fail(String method) {
    if (failures[method] case final f?) {
      calls.add('$method refused');
      throw f;
    }
  }

  @override
  Future<void> signInWithPassword({required String email, required String password}) async {
    _fail('signInWithPassword');
    await super.signInWithPassword(email: email, password: password);
  }

  @override
  Future<void> signUp({required String fullName, required String email, required String password, String universityId = ''}) async {
    _fail('signUp');
    await super.signUp(fullName: fullName, email: email, password: password, universityId: universityId);
    calls.add('signUp university $universityId');
  }

  @override
  Future<void> verifyEmail({required String email, required String code}) async {
    _fail('verifyEmail');
    await super.verifyEmail(email: email, code: code);
  }

  @override
  Future<void> requestSignInCode(String email) async {
    _fail('requestSignInCode');
    await super.requestSignInCode(email);
  }

  @override
  Future<void> signInWithCode({required String email, required String code}) async {
    _fail('signInWithCode');
    await super.signInWithCode(email: email, code: code);
  }

  @override
  Future<bool> signInWithGoogle({required bool acceptAgreement}) async {
    _fail('signInWithGoogle');
    if (googlePicked) return super.signInWithGoogle(acceptAgreement: acceptAgreement);
    calls.add('signInWithGoogle closed');
    return false;
  }

  @override
  Future<void> resetPassword({required String token, required String newPassword}) async {
    _fail('resetPassword');
    await super.resetPassword(token: token, newPassword: newPassword);
  }

  @override
  Future<void> useBackupCode(String code) async {
    _fail('useBackupCode');
    await super.useBackupCode(code);
  }

  /// Holds `refreshGate` back, as the real one does while it waits for identity.
  Completer<void>? gateMoving;

  @override
  Future<void> refreshGate() async {
    await super.refreshGate();
    await gateMoving?.future;
    if (account case final a?) await store.save(fakeSession(gate: {...a.gate}));
  }
}

ApiFailure refusal(String reason, String message, {List<Object> values = const [], Duration retryAfter = Duration.zero}) =>
    ApiFailure(kind: FailureKind.refused, service: 'identity', reason: reason, message: message, values: values, retryAfter: retryAfter);

const outage = ApiFailure(kind: FailureKind.unavailable, message: ApiFailure.unavailableMessage, requestId: '12345678-0000');

const agreementBody = '''
## 1. Who can join

Skilient is for students at a university on our list. You sign up with your university email.

## 2. What you post

You own what you post. You let us show it to the people you choose.

## 3. Privacy notice

We keep what we need to run Skilient and to prove your work, and we never sell it.''';

/// What the sign-up screens read: the agreement, the webmail domains, and three universities (two share a domain, one
/// isn't open yet).
void signedOutApi(Api b) {
  final nutech = University(id: 'u-nutech', name: 'National University of Technology', live: true);
  final fast = University(id: 'u-fast', name: 'FAST-NUCES', live: true);
  final fastKhi = University(id: 'u-fast-khi', name: 'FAST-NUCES Karachi', live: true);
  final lums = University(id: 'u-lums', name: 'LUMS');
  b
    ..unary(
      IdentityService.currentAgreementVersion,
      (req, ctx) async =>
          CurrentAgreementVersionResponse(version: 3, title: 'User Agreement', summaryMd: 'We now say how long we keep guest registrations.', bodyMd: agreementBody),
    )
    ..unary(IdentityService.personalEmailDomains, (req, ctx) async => PersonalEmailDomainsResponse(domains: ['gmail.com']))
    ..unary(
      PeopleService.domainDirectory,
      (req, ctx) async => DomainDirectoryResponse(
        entries: [
          DomainDirectoryResponse_Entry(domain: 'nutech.edu.pk', university: nutech),
          DomainDirectoryResponse_Entry(domain: 'nu.edu.pk', university: fast),
          DomainDirectoryResponse_Entry(domain: 'nu.edu.pk', university: fastKhi),
          DomainDirectoryResponse_Entry(domain: 'lums.edu.pk', university: lums),
        ],
      ),
    )
    ..unary(PeopleService.listUniversities, (req, ctx) async => ListUniversitiesResponse(universities: [fastKhi, fast, lums]));
}

/// The app's own router over fakes, for what happens between screens. Starts at [at].
class TestApp {
  TestApp({void Function(Api b)? api, FakeSessionStore? store, bool google = true, this.account, List<Override> overrides = const []})
    : store = store ?? FakeSessionStore(),
      web = FakeWebOpener() {
    auth = TestAuth(this.store, googleAvailable: google, account: account);
    _overrides = [
      sessionStoreProvider.overrideWithValue(this.store),
      gateProvider.overrideWithValue(ClaimsGate()),
      authRepositoryProvider.overrideWithValue(auth),
      webOpenerProvider.overrideWithValue(web),
      apiClientProvider.overrideWithValue(
        FakeApiClient((b) {
          signedOutApi(b);
          account?.register(b);
          api?.call(b);
        }),
      ),
      ...overrides,
    ];
  }

  final FakeSessionStore store;
  final FakeWebOpener web;
  final FakeAccount? account;
  late final TestAuth auth;
  late final List<Override> _overrides;
  late GoRouter router;

  /// The page on top, pushed ones included.
  String get location => router.state.uri.toString();

  Future<void> start(WidgetTester tester, {String? at, bool seen = true}) async {
    SharedPreferences.setMockInitialValues({'welcome_seen': seen});
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = phone;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    // A scope of its own even when a test starts a second app.
    await tester.pumpWidget(ProviderScope(key: UniqueKey(), retry: (_, _) => null, overrides: _overrides, child: const SkilientApp()));
    router = ProviderScope.containerOf(tester.element(find.byType(SkilientApp))).read(routerProvider);
    await tester.pumpAndSettle();
    if (at != null) {
      router.go(at);
      await tester.pumpAndSettle();
    }
  }
}

/// The text field with this label.
Finder field(String label) => find.descendant(of: find.byWidgetPredicate((w) => w is SkField && w.label == label), matching: find.byType(TextField));

/// Presses a button or link by its words, scrolling to it first.
Future<void> press(WidgetTester tester, String label) async {
  final target = find.text(label).last;
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

/// Loads the asset pictures on screen, which a test otherwise leaves blank.
Future<void> settleImages(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.runAsync(() async {
    for (final element in find.byType(Image).evaluate().toList()) {
      final image = (element.widget as Image).image;
      if (image is! NetworkImage) await precacheImage(image, element);
    }
  });
  await tester.pumpAndSettle();
}

/// Every screen: TalkBack can name and reach each control, and nothing overflows with text at 1.3.
void accessibleTest(String name, Widget Function() screen, {List<Override> Function()? overrides, Future<void> Function(WidgetTester tester)? settle}) {
  testWidgets('$name is accessible, and fits text at 1.3', (tester) async {
    await pumpScreen(tester, screen(), overrides: overrides?.call() ?? const []);
    await (settle?.call(tester) ?? tester.pumpAndSettle());
    await expectAccessible(tester);
    await tester.pumpWidget(const SizedBox());
    await pumpScreen(tester, screen(), overrides: overrides?.call() ?? const [], textScale: 1.3);
    await (settle?.call(tester) ?? tester.pumpAndSettle());
    expect(tester.takeException(), isNull);
  });
}

/// The three checks of a screen's state: light, dark, and [accessibleTest].
void screenTests(String name, String golden, Widget Function() screen, {List<Override> Function()? overrides, Future<void> Function(WidgetTester tester)? settle}) {
  Future<void> ready(WidgetTester tester) async {
    await settle?.call(tester);
    await settleImages(tester);
  }

  goldenTest(name, golden, screen, overrides: overrides, settle: ready);
  accessibleTest(name, screen, overrides: overrides, settle: ready);
}

/// A signed-out phone over [signedOutApi].
List<Override> signedOut({void Function(Api b)? api, bool google = true, Map<String, ApiFailure> failures = const {}}) {
  final store = FakeSessionStore();
  return [
    sessionStoreProvider.overrideWithValue(store),
    authRepositoryProvider.overrideWithValue(TestAuth(store, googleAvailable: google)..failures.addAll(failures)),
    gateProvider.overrideWithValue(ClaimsGate()),
    apiClientProvider.overrideWithValue(
      FakeApiClient((b) {
        signedOutApi(b);
        api?.call(b);
      }),
    ),
  ];
}

/// A signed-in person held at [gate].
List<Override> signedIn(Map<String, Object?> gate, {void Function(Api b)? api}) {
  final account = FakeAccount(gate: gate);
  final store = FakeSessionStore(fakeSession(gate: gate));
  return [
    sessionStoreProvider.overrideWithValue(store),
    authRepositoryProvider.overrideWithValue(TestAuth(store, account: account)),
    gateProvider.overrideWithValue(ClaimsGate()),
    apiClientProvider.overrideWithValue(
      FakeApiClient((b) {
        signedOutApi(b);
        account.register(b);
        api?.call(b);
      }),
    ),
  ];
}

connect.ConnectException refusedBy(String service, String reason, {connect.Code code = connect.Code.failedPrecondition}) => fakeRefusal(service, reason, code: code);
