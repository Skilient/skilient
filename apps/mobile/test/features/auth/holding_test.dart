import 'dart:async';

import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/core/fakes/fakes.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/auth/holding_screens.dart';
import 'package:skilient/gen/skilient/identity/v1/identity.connect.spec.dart' show IdentityService;
import 'package:skilient/gen/skilient/identity/v1/identity.pb.dart';
import 'package:skilient/gen/skilient/people/v1/people.connect.spec.dart' show PeopleService;
import 'package:skilient/gen/skilient/people/v1/people.pb.dart' show GetMyProfileResponse;

import 'support.dart';

void main() {
  group('the agreement', () {
    final gate = fakeGate(agreed: false);

    testWidgets('is accepted in the version that was read, and opens the app', (tester) async {
      final account = FakeAccount(gate: gate);
      final accepted = <int>[];
      final app = TestApp(
        store: FakeSessionStore(fakeSession(gate: gate)),
        account: account,
        api: (b) => b.unary(IdentityService.acceptAgreement, (req, ctx) async {
          accepted.add(req.version);
          account.gate['agreement_accepted'] = true;
          return AcceptAgreementResponse();
        }),
      );
      await app.start(tester);
      expect(app.location, '/agreement');
      await press(tester, 'I agree');
      expect(accepted, [3]);
      expect(app.location, '/feed');
    });

    testWidgets('shows progress until the new token is here', (tester) async {
      final account = FakeAccount(gate: gate);
      final app = TestApp(
        store: FakeSessionStore(fakeSession(gate: gate)),
        account: account,
        api: (b) => b.unary(IdentityService.acceptAgreement, (req, ctx) async => AcceptAgreementResponse()),
      );
      await app.start(tester);
      app.auth.gateMoving = Completer();
      await tester.tap(find.text('I agree'));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.widget<SkButton>(find.widgetWithText(SkButton, 'I agree')).loading, isTrue);
      expect(app.location, '/agreement');
      account.gate['agreement_accepted'] = true;
      app.auth.gateMoving!.complete();
      await tester.pumpAndSettle();
      expect(app.location, '/feed');
    });

    testWidgets('that was replaced meanwhile is shown again', (tester) async {
      final app = TestApp(
        store: FakeSessionStore(fakeSession(gate: gate)),
        account: FakeAccount(gate: gate),
        api: (b) => b.unary(IdentityService.acceptAgreement, (req, ctx) async => throw refusedBy('identity', 'stale_version')),
      );
      await app.start(tester);
      await press(tester, 'I agree');
      expect(find.text('A newer version was just published. Read it, then accept.'), findsOneWidget);
      expect(app.location, '/agreement');
    });

    testWidgets('that fails to save can be tried again; the way out is the website or signing out', (tester) async {
      final app = TestApp(
        store: FakeSessionStore(fakeSession(gate: gate)),
        account: FakeAccount(gate: gate),
        api: (b) => b.unary(IdentityService.acceptAgreement, (req, ctx) async => throw connect.ConnectException(connect.Code.unavailable, 'down')),
      );
      await app.start(tester);
      await press(tester, 'I agree');
      expect(find.text("Couldn't save your acceptance. Try again."), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Delete your account'), 300);
      await press(tester, 'Delete your account');
      expect(app.web.opened, ['/settings/account/delete']);
      await press(tester, 'Not now, sign out');
      expect(app.location, startsWith('/welcome'));
    });

    screenTests('the agreement for a new account', 'agreement', () => const AgreementScreen(), overrides: () => signedIn(gate));
    screenTests('an updated agreement', 'agreement_updated', () => const AgreementScreen(), overrides: () => signedIn({...gate, 'has_accepted_before': true}));
    screenTests(
      'an agreement that will not load',
      'agreement_error',
      () => const AgreementScreen(),
      overrides: () =>
          signedIn(gate, api: (b) => b.unary(IdentityService.currentAgreementVersion, (req, ctx) async => throw connect.ConnectException(connect.Code.unavailable, 'down'))),
    );
  });

  testWidgets('an agreement that will not load, or has nothing to accept, still lets the person out', (tester) async {
    final gate = fakeGate(agreed: false);
    final account = FakeAccount(gate: gate);
    final app = TestApp(
      store: FakeSessionStore(fakeSession(gate: gate)),
      account: account,
      api: (b) => b.unary(IdentityService.currentAgreementVersion, (req, ctx) async => CurrentAgreementVersionResponse()),
    );
    await app.start(tester);
    expect(find.text('Sign out'), findsOneWidget);
    account.gate['agreement_accepted'] = true;
    await press(tester, 'Continue');
    expect(app.location, '/feed');

    final broken = TestApp(
      store: FakeSessionStore(fakeSession(gate: gate)),
      api: (b) => b.unary(IdentityService.currentAgreementVersion, (req, ctx) async => throw connect.ConnectException(connect.Code.unavailable, 'down')),
    );
    await broken.start(tester);
    expect(find.text('Try again'), findsOneWidget);
    await press(tester, 'Sign out');
    expect(broken.location, startsWith('/welcome'));
  });

  testWidgets('an account that is not a student goes to the website', (tester) async {
    final app = TestApp(store: FakeSessionStore(fakeSession(gate: {...fakeGate(), 'role': 'recruiter'})));
    await app.start(tester);
    expect(app.location, '/use-website');
    await press(tester, 'Open skilient.com');
    expect(app.web.opened, ['/']);
    await press(tester, 'Sign out');
    expect(app.location, startsWith('/welcome'));
  });

  group('an account being deleted', () {
    final gate = {...fakeGate(), 'status': 'deleting'};
    void profile(Api b) => b.unary(PeopleService.getMyProfile, (req, ctx) async => GetMyProfileResponse(status: 'deleting', deleteAfter: '2027-01-10T20:00:00Z'));

    test('gives the day on the calendar in Pakistan', () => expect(deletionDay(DateTime.parse('2027-01-10T20:00:00Z')), 'Monday 11 January 2027'));

    testWidgets('can be kept', (tester) async {
      final account = FakeAccount(gate: gate);
      final app = TestApp(
        store: FakeSessionStore(fakeSession(gate: gate)),
        account: account,
        api: (b) {
          profile(b);
          b.unary(IdentityService.cancelAccountDeletion, (req, ctx) async {
            account.gate['status'] = 'active';
            return CancelAccountDeletionResponse();
          });
        },
      );
      await app.start(tester);
      expect(app.location, '/account-deleting');
      expect(find.textContaining('Monday 11 January 2027', findRichText: true), findsOneWidget);
      await press(tester, 'Keep my account');
      expect(app.location, '/feed');
    });

    testWidgets('says when it could not be kept', (tester) async {
      final app = TestApp(
        store: FakeSessionStore(fakeSession(gate: gate)),
        api: (b) {
          profile(b);
          b.unary(IdentityService.cancelAccountDeletion, (req, ctx) async => throw connect.ConnectException(connect.Code.unavailable, 'down'));
        },
      );
      await app.start(tester);
      await press(tester, 'Keep my account');
      expect(find.byIcon(Ph.warningCircle), findsOneWidget);
      expect(app.location, '/account-deleting');
    });

    screenTests('an account being deleted', 'deleting', () => const AccountDeletingScreen(), overrides: () => signedIn(gate, api: profile));
  });

  screenTests('an account for the website', 'use_website', () => const UseWebsiteScreen(), overrides: () => signedIn({...fakeGate(), 'role': 'recruiter'}));
}
