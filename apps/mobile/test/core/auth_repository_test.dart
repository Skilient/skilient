import 'dart:async';

import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/auth/live_auth_repository.dart';
import 'package:skilient/core/config/app_env.dart';
import 'package:skilient/core/fakes/fakes.dart';
import 'package:skilient/core/native/native_platform.dart';
import 'package:skilient/core/session/session.dart';
import 'package:skilient/gen/skilient/identity/v1/identity.connect.spec.dart';
import 'package:skilient/gen/skilient/identity/v1/identity.pb.dart' as pb;

import 'support/fake_time.dart';
import 'support/fakes.dart';

void main() {
  final now = DateTime(2026, 12, 28, 12);
  Session session({String access = 'access-0', String refresh = 'refresh-0', Duration left = const Duration(minutes: 10)}) =>
      Session(accessToken: access, refreshToken: refresh, expiresAt: now.add(left));

  LiveAuthRepository repository(FakeGateway gateway, FakeSessionStore store, {FakeApiClient? api, AppEnv? env, Future<void> Function()? unregisterPushes}) =>
      LiveAuthRepository(env: env ?? previewEnv, store: store, gateway: gateway.gateway, api: () => api ?? FakeApiClient(), unregisterPushes: unregisterPushes, now: () => now);

  const channel = MethodChannel('com.skilient.app/platform');
  final native = <MethodCall>[];
  Object? idToken;
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    native.clear();
    idToken = 'google-id-token';
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      native.add(call);
      if (call.method == 'integrityToken') return 'play-${native.length}';
      if (idToken is Exception) throw idToken!;
      return idToken;
    });
  });

  group('signing in', () {
    test('sends what the gateway asks for and keeps the session', () async {
      final gateway = FakeGateway((_) => sessionReply());
      final store = FakeSessionStore();
      await repository(gateway, store).signInWithPassword(email: ' Ayesha@lums.edu.pk ', password: ' pass word ');
      expect(gateway.paths, ['auth/password']);
      expect(gateway.body(0), {'email': 'Ayesha@lums.edu.pk', 'password': ' pass word ', 'install_id': await store.installId(), 'integrity_token': ''});
      expect(gateway.requests.single.headers, containsPair('user-agent', 'Skilient Android 0.1.0 (Pixel 8)'));
      expect(gateway.requests.single.headers, containsPair('CF-Access-Client-Id', 'access-id'));
      expect(gateway.requests.single.headers['x-request-id'], hasLength(36));
      expect((store.current!.accessToken, store.current!.refreshToken, store.current!.expiresAt), ('access-1', 'refresh-1', now.add(const Duration(minutes: 10))));
    });

    test('each step has its own route', () async {
      final gateway = FakeGateway((r) => r.url.path.endsWith('request') || r.url.path.endsWith('signup') ? json({}) : sessionReply());
      final auth = repository(gateway, FakeSessionStore());
      await auth.requestSignInCode('a@b.pk');
      await auth.signInWithCode(email: 'a@b.pk', code: ' 123456 ');
      await auth.signUp(fullName: 'Ayesha Khan', email: 'a@b.pk', password: 'secret-password', universityId: 'u1');
      await auth.resendVerification('a@b.pk');
      await auth.verifyEmail(email: 'a@b.pk', code: '123456');
      await auth.requestPasswordReset('a@b.pk');
      await auth.resetPassword(token: 't', newPassword: 'secret-password');
      expect(gateway.paths, ['auth/code/request', 'auth/code/confirm', 'auth/signup', 'auth/code/request', 'auth/verify-email', 'auth/reset/request', 'auth/reset/confirm']);
      expect(gateway.body(0), {'email': 'a@b.pk', 'integrity_token': '', 'verify': false});
      expect(gateway.body(1), {'email': 'a@b.pk', 'code': '123456', 'install_id': isNotEmpty});
      expect(gateway.body(2), {
        'full_name': 'Ayesha Khan',
        'email': 'a@b.pk',
        'password': 'secret-password',
        'university_id': 'u1',
        'accept_agreement': true,
        'integrity_token': '',
      });
      expect(gateway.body(3), containsPair('verify', true));
      expect(gateway.body(4), {'email': 'a@b.pk', 'code': '123456'});
      expect(gateway.body(6), {'token': 't', 'new_password': 'secret-password'});
    });

    test('an unconfirmed email gets a new code, with an integrity token of its own', () async {
      final env = AppEnv(flavor: AppFlavor.preview, webUrl: previewEnv.webUrl, integrityProject: '123');
      final gateway = FakeGateway((r) => r.url.path.endsWith('password') ? refusal(403, 'email_not_confirmed', message: 'Confirm your email.') : json({}));
      final failure = await failureOf(repository(gateway, FakeSessionStore(), env: env).signInWithPassword(email: 'a@b.pk', password: 'x'));
      expect((failure.reason, failure.message), ('email_not_confirmed', 'Confirm your email.'));
      expect(gateway.paths, ['auth/password', 'auth/code/request']);
      expect(gateway.body(0)['integrity_token'], 'pi1:play-1');
      expect(gateway.body(1), {'email': 'a@b.pk', 'integrity_token': 'pi1:play-2', 'verify': true});
      expect(native.map((c) => (c.arguments as Map<Object?, Object?>)['requestHash']), [sha256Hex('a@b.pk:sign_in'), sha256Hex('a@b.pk:email_code')]);
    });

    test('an unconfirmed email is still what went wrong when the code is refused too', () async {
      for (final answer in <http.Response Function()>[() => refusal(429, 'rate_limited'), () => throw http.ClientException('gone')]) {
        final gateway = FakeGateway((r) => r.url.path.endsWith('password') ? refusal(403, 'email_not_confirmed') : answer());
        final failure = await failureOf(repository(gateway, FakeSessionStore()).signInWithPassword(email: 'a@b.pk', password: 'x'));
        expect(failure.reason, 'email_not_confirmed');
        // Previews have no Play Integrity: an empty token is sent, and that is fine.
        expect(gateway.body(1)['integrity_token'], '');
      }
    });

    test("a refusal has the gateway's words, its reason and how long to wait", () async {
      final gateway = FakeGateway((_) => refusal(429, 'slow_down', message: 'Too many tries. Wait 30 seconds.', retryAfter: 30));
      final store = FakeSessionStore();
      final failure = await failureOf(repository(gateway, store).signInWithPassword(email: 'a@b.pk', password: 'x'));
      expect((failure.kind, failure.service, failure.reason, failure.message), (FailureKind.refused, 'identity', 'slow_down', 'Too many tries. Wait 30 seconds.'));
      expect((failure.retryAfter, failure.requestId), (const Duration(seconds: 30), 'gateway-request'));
      expect((store.current, gateway.requests.length), (null, 1));
    });

    test('a wrong password is a refusal, not an ended session', () async {
      final failure = await failureOf(repository(FakeGateway((_) => refusal(401, 'invalid_credentials')), FakeSessionStore()).signInWithPassword(email: 'a@b.pk', password: 'x'));
      expect(failure.kind, FailureKind.refused);
    });

    test("an answer that isn't the gateway's is an outage; no answer is offline", () async {
      final page = await failureOf(repository(FakeGateway((_) => http.Response('<html>Sign in</html>', 403)), FakeSessionStore()).requestSignInCode('a@b.pk'));
      expect((page.kind, page.requestId.length), (FailureKind.unavailable, 36));
      final named = await failureOf(repository(FakeGateway((_) => http.Response('', 502, headers: {'x-request-id': 'its-own'})), FakeSessionStore()).requestSignInCode('a@b.pk'));
      expect(named.requestId, 'its-own');
      final none = await failureOf(repository(FakeGateway((_) => throw http.ClientException('Connection closed')), FakeSessionStore()).requestSignInCode('a@b.pk'));
      expect((none.kind, none.message), (FailureKind.offline, ApiFailure.offlineMessage));
    });

    test('Play Integrity answers for this email and action, once it is set up', () async {
      final env = AppEnv(flavor: AppFlavor.preview, webUrl: previewEnv.webUrl, integrityProject: '123');
      final gateway = FakeGateway((_) => json({}));
      await repository(gateway, FakeSessionStore(), env: env).requestPasswordReset(' Ayesha@LUMS.edu.pk');
      expect(gateway.body(0)['integrity_token'], 'pi1:play-1');
      expect(native.single.arguments, {'cloudProjectNumber': '123', 'requestHash': sha256Hex('ayesha@lums.edu.pk:password_reset')});
    });
  });

  group('Google', () {
    test('uses a new nonce each time and gives Google only its hash', () async {
      final gateway = FakeGateway((_) => sessionReply());
      final auth = repository(gateway, FakeSessionStore());
      expect(auth.googleAvailable, isTrue);
      expect(await auth.signInWithGoogle(acceptAgreement: true), isTrue);
      await auth.signInWithGoogle(acceptAgreement: false);
      final nonces = [for (var i = 0; i < 2; i++) gateway.body(i)['nonce']! as String];
      expect(nonces.toSet(), hasLength(2));
      expect(native.map((c) => (c.arguments as Map<Object?, Object?>)['nonce']), nonces.map(sha256Hex));
      expect(gateway.body(0), containsPair('id_token', 'google-id-token'));
      expect(gateway.body(0), containsPair('accept_agreement', true));
      expect(gateway.body(1), containsPair('accept_agreement', false));
    });

    test('closing the picker changes nothing; a phone without Google says so', () async {
      final gateway = FakeGateway((_) => sessionReply());
      final auth = repository(gateway, FakeSessionStore());
      idToken = null;
      expect(await auth.signInWithGoogle(acceptAgreement: true), isFalse);
      idToken = PlatformException(code: 'unavailable');
      expect((await failureOf(auth.signInWithGoogle(acceptAgreement: true))).reason, 'google_unavailable');
      expect(gateway.requests, isEmpty);
      expect(
        repository(
          gateway,
          FakeSessionStore(),
          env: AppEnv(flavor: AppFlavor.preview, webUrl: previewEnv.webUrl),
        ).googleAvailable,
        isFalse,
      );
    });
  });

  group('two-factor', () {
    final raised = pb.Session(accessToken: 'aal2', refreshToken: 'r2', expiresInSeconds: 600);

    test('a right code raises the session', () async {
      final codes = <String>[];
      final api = FakeApiClient(
        (b) => b
          ..unary(IdentityService.verifyTotp, (request, _) {
            codes.add('${request.factorId}|${request.code}');
            return pb.VerifyTotpResponse(session: raised);
          })
          ..unary(IdentityService.useBackupCode, (request, _) {
            codes.add(request.code);
            return pb.UseBackupCodeResponse(ok: true, session: raised);
          }),
      );
      final store = FakeSessionStore(session());
      final auth = repository(FakeGateway((_) => json({})), store, api: api);
      await auth.verifyTwoFactor('123456');
      expect(store.current!.accessToken, 'aal2');
      await auth.useBackupCode('ABCDE-12345');
      expect(codes, ['|123456', 'abcde12345']);
    });

    test("a wrong one has web's words", () async {
      final api = FakeApiClient(
        (b) => b
          ..unary(IdentityService.verifyTotp, (_, _) => throw fakeRefusal('identity', 'invalid_code'))
          ..unary(IdentityService.useBackupCode, (_, _) => pb.UseBackupCodeResponse()),
      );
      final auth = repository(FakeGateway((_) => json({})), FakeSessionStore(session()), api: api);
      expect((await failureOf(auth.verifyTwoFactor('1'))).message, "That code didn't work. Try the newest code in your app.");
      final used = await failureOf(auth.useBackupCode('1'));
      expect((used.reason, used.message), ('invalid_code', "That backup code isn't right, or it was already used."));

      final locked = FakeApiClient((b) => b.unary(IdentityService.verifyTotp, (_, _) => throw fakeRefusal('identity', 'too_many_attempts', code: connect.Code.resourceExhausted)));
      expect(
        (await failureOf(repository(FakeGateway((_) => json({})), FakeSessionStore(session()), api: locked).verifyTwoFactor('1'))).message,
        'Too many attempts. Wait 15 minutes and try again.',
      );
    });
  });

  group('the access token', () {
    test('is used while it is good for 30 more seconds, and replaced after that', () async {
      final gateway = FakeGateway((_) => sessionReply());
      expect(await repository(gateway, FakeSessionStore(session(left: const Duration(seconds: 31)))).accessToken(), 'access-0');
      expect(gateway.requests, isEmpty);
      final store = FakeSessionStore(session(left: const Duration(seconds: 30)));
      expect(await repository(gateway, store).accessToken(), 'access-1');
      expect(gateway.body(0), {'refresh_token': 'refresh-0'});
      expect(store.current!.refreshToken, 'refresh-1');
      expect(await repository(gateway, FakeSessionStore()).accessToken(), isNull);
    });

    test('is refreshed once for everyone who asks at the same time', () async {
      final answer = Completer<http.Response>();
      final gateway = FakeGateway((_) => answer.future);
      final auth = repository(gateway, FakeSessionStore(session()));
      final tokens = Future.wait([auth.accessToken(forceRefresh: true), auth.accessToken(forceRefresh: true), auth.accessToken()]);
      await pumpEventQueue();
      answer.complete(sessionReply());
      expect(await tokens, ['access-1', 'access-1', 'access-1']);
      expect(gateway.requests, hasLength(1));
    });

    test('an ended session is cleared; an outage or no connection keeps it', () async {
      final store = FakeSessionStore(session());
      expect(await repository(FakeGateway((_) => refusal(401, 'session_ended')), store).accessToken(forceRefresh: true), isNull);
      expect(store.current, isNull);

      for (final (answer, kind) in <(http.Response Function(), FailureKind)>[
        (() => refusal(503, 'unavailable'), FailureKind.unavailable),
        (() => refusal(429, 'rate_limited'), FailureKind.refused),
        (() => throw http.ClientException('gone'), FailureKind.offline),
      ]) {
        final kept = FakeSessionStore(session());
        expect((await failureOf(repository(FakeGateway((_) => answer()), kept).accessToken(forceRefresh: true))).kind, kind);
        expect(kept.current, isNotNull);
      }
    });

    test('a refresh whose answer got lost is sent again at once', () async {
      var calls = 0;
      final gateway = FakeGateway((_) => calls++ == 0 ? throw http.ClientException('gone') : sessionReply());
      expect(await repository(gateway, FakeSessionStore(session())).accessToken(forceRefresh: true), 'access-1');
      expect(gateway.requests, hasLength(2));
    });

    test('a refresh that answers after signing out does not sign back in', () async {
      final answer = Completer<http.Response>();
      final gateway = FakeGateway((_) => answer.future);
      final store = FakeSessionStore(session());
      final token = repository(gateway, store).accessToken(forceRefresh: true);
      await pumpEventQueue();
      await store.clear();
      answer.complete(sessionReply());
      expect(await token, isNull);
      expect(store.current, isNull);
    });

    group('after the gate moves', () {
      final step2 = fakeSession(gate: fakeGate(onboarded: false, step: 2));
      pb.GetGateStateResponse gate({int step = 2, bool agreed = true, String status = 'active'}) =>
          pb.GetGateStateResponse(hasProfile: true, onboardingStep: step, agreementAccepted: agreed, emailAllowed: true, status: status);

      /// Refreshes the gate while identity answers [answers] in turn; how often it was asked, how long it took, and the token held then.
      (int, Duration, String?) run(List<pb.GetGateStateResponse Function()> answers, {FakeGateway? gateway}) {
        var asked = 0;
        final api = FakeApiClient((b) => b.unary(IdentityService.getGateState, (_, _) => answers[asked++ < answers.length ? asked - 1 : answers.length - 1]()));
        final store = FakeSessionStore(step2);
        var took = Duration.zero;
        fakeAsync((async) {
          var done = false;
          repository(gateway ?? FakeGateway((_) => sessionReply()), store, api: api).refreshGate().then((_) => done = true);
          while (!done && took < const Duration(seconds: 30)) {
            async.elapse(const Duration(milliseconds: 100));
            took = async.elapsed;
          }
          expect(done, isTrue);
        });
        return (asked, took, store.current?.accessToken);
      }

      test('waits until identity shows it, then asks for the token', () {
        final (asked, took, token) = run([gate, gate, () => gate(step: 3)]);
        expect((asked, token), (3, 'access-1'));
        expect(took, lessThan(const Duration(seconds: 1)));
      });

      test('sees every change a person can make', () {
        for (final moved in [gate(step: 3), gate(agreed: false), gate(status: 'deleting'), gate()..onboardingComplete = true, gate()..hasProfile = false]) {
          expect(run([() => moved]).$1, 1);
        }
      });

      test('asks for the token anyway when nothing shows, or identity cannot say', () {
        final (asked, took, token) = run([gate]);
        expect((asked, token), (10, 'access-1'));
        expect(took, lessThan(const Duration(seconds: 3)));
        expect(run([() => throw fakeRefusal('identity', 'unavailable', code: connect.Code.unavailable)]).$1, 1);
      });

      test('a refresh already on its way does not count', () async {
        final first = Completer<http.Response>();
        var calls = 0;
        final gateway = FakeGateway((_) => calls++ == 0 ? first.future : sessionReply(access: 'access-2', refresh: 'refresh-2'));
        final store = FakeSessionStore(step2);
        final auth = repository(gateway, store, api: FakeApiClient((b) => b.unary(IdentityService.getGateState, (_, _) => gate(step: 3))));
        final early = auth.accessToken(forceRefresh: true);
        final moved = auth.refreshGate();
        await pumpEventQueue();
        first.complete(sessionReply());
        await moved;
        expect(await early, 'access-1');
        expect(store.current!.accessToken, 'access-2');
        expect(gateway.body(1), {'refresh_token': 'refresh-1'});
      });
    });
  });

  group('signing out', () {
    test('unregisters pushes, ends the session, then clears the phone', () async {
      final order = <String>[];
      final store = FakeSessionStore(session());
      final gateway = FakeGateway((r) {
        order.add('${r.url.path.split('/').last} ${r.headers['authorization']}');
        return json({});
      });
      await repository(gateway, store, unregisterPushes: () async => order.add('pushes ${store.current?.accessToken}')).signOut();
      expect(order, ['pushes access-0', 'signout Bearer access-0']);
      expect(store.current, isNull);
    });

    test('clears the phone when offline, when pushes fail, and when the server hangs', () {
      fakeAsync((async) {
        var pushes = 0;
        final offline = FakeSessionStore(session(left: Duration.zero));
        repository(FakeGateway((_) => throw http.ClientException('gone')), offline, unregisterPushes: () async => pushes++).signOut();
        async.flushMicrotasks();
        expect((offline.current, pushes), (null, 1));

        final broken = FakeSessionStore(session());
        final gateway = FakeGateway((_) => json({}));
        repository(gateway, broken, unregisterPushes: () async => throw StateError('no')).signOut();
        async.elapse(const Duration(seconds: 1));
        expect((broken.current, gateway.paths.single), (null, 'auth/signout'));

        final hanging = FakeSessionStore(session());
        repository(FakeGateway((_) => Completer<http.Response>().future), hanging).signOut();
        async.elapse(const Duration(seconds: 8));
        expect(hanging.current, isNull);
      });
    });
  });

  test('no failure repeats what was sent', () async {
    for (final answer in <http.Response Function()>[
      () => refusal(400, 'invalid_input'),
      () => throw http.ClientException('gone', Uri.parse('https://x/?q=1')),
      () => http.Response('oops', 500),
    ]) {
      final failure = await failureOf(repository(FakeGateway((_) => answer()), FakeSessionStore()).signInWithPassword(email: 'ayesha@lums.edu.pk', password: 'hunter2hunter2'));
      expect('$failure ${failure.message}', isNot(anyOf(contains('ayesha'), contains('hunter2'))));
    }
  });
}
