@Timeout(Duration(minutes: 2))
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/api/app_identity.dart';
import 'package:skilient/core/config/app_env.dart';
import 'package:skilient/core/gate/gate.dart';
import 'package:skilient/core/live.dart';
import 'package:skilient/core/media/media_uploader.dart';
import 'package:skilient/core/push/notification_shade.dart';
import 'package:skilient/core/realtime/realtime_client.dart';
import 'package:skilient/gen/skilient/content/v1/content.pb.dart';
import 'package:skilient/gen/skilient/messaging/v1/messaging.pb.dart' hide Media;
import 'package:skilient/gen/skilient/people/v1/people.pb.dart';

import '../core/support/fakes.dart' show MemoryStore;

/// The app's own core against the real services, through the real gateway: what every other test stands in for with a
/// fake. Skipped without a stack; mobile.yml starts one (docs/mobile/README.md says how to on a computer).
const _url = String.fromEnvironment('SK_WEB_URL'), _mail = String.fromEnvironment('SK_LIVE_MAIL');
const _from = String.fromEnvironment('SK_LATENCY_FROM'), _to = String.fromEnvironment('SK_LATENCY_TO'), _password = String.fromEnvironment('SK_LATENCY_PASSWORD');

Future<LiveCore> phone() async {
  final core = LiveCore(
    env: AppEnv(flavor: AppFlavor.dev, webUrl: Uri.parse(_url)),
    identity: AppIdentity(version: '1.0', build: '1', model: 'Live test'),
    secure: MemoryStore(),
    preferences: MemoryStore(),
    client: IOClient(HttpClient()),
    pushTransport: null,
    shade: LocalNotificationShade(),
  );
  addTearDown(core.dispose);
  await core.config.load();
  return core;
}

Future<LiveCore> signedIn(String email) async {
  final core = await phone();
  await core.auth.signInWithPassword(email: email, password: _password);
  return core;
}

Future<ApiFailure> failure(Future<Object?> call) => call.then((_) => fail('expected a failure'), onError: (Object e) => ApiFailure.from(e));

AppStage stage(LiveCore core) => core.gate.stage(core.session.current?.claims);

/// The six digits of the newest email to [address].
Future<String> codeFor(String address) async {
  final search = Uri.parse('$_mail/api/v1/search').replace(queryParameters: {'query': 'to:"$address"'});
  for (var i = 0; i < 50; i++) {
    final found = (jsonDecode((await http.get(search)).body) as Map<String, Object?>)['messages']! as List<Object?>;
    if (found.isNotEmpty) return RegExp(r'\d{6}').firstMatch((found.first! as Map<String, Object?>)['Subject']! as String)!.group(0)!;
    await Future<void>.delayed(const Duration(milliseconds: 400));
  }
  fail('no email for a new student');
}

void main() {
  group('the app on the real services', skip: _url.isEmpty ? 'Needs a running stack: see above.' : null, () {
    // Flutter's tests answer every request with a 400 otherwise.
    setUpAll(() => HttpOverrides.global = null);

    test('a wrong password is refused in words, and the right one opens the app', () async {
      final core = await phone();
      final refused = await failure(core.auth.signInWithPassword(email: _from, password: 'not the password'));
      expect((refused.kind, refused.reason), (FailureKind.refused, 'invalid_credentials'));
      expect(refused.message, isNotEmpty);
      await core.auth.signInWithPassword(email: _from, password: _password);
      expect(stage(core), AppStage.ready);
      expect((await core.api.people.getMyProfile(GetMyProfileRequest())).username, isNotEmpty);
    });

    test('a new student signs up with the emailed code, and moves through onboarding', () async {
      final core = await phone();
      final email = 'live.${DateTime.now().microsecondsSinceEpoch}@nutech.edu.pk';
      await core.auth.signUp(fullName: 'Hira Live', email: email, password: _password);
      final early = await failure(core.auth.signInWithPassword(email: email, password: _password));
      expect(early.reason, 'email_not_confirmed');
      expect((await failure(core.auth.verifyEmail(email: email, code: '000000'))).reason, 'invalid_code');
      await core.auth.verifyEmail(email: email, code: await codeFor(email));
      expect(stage(core), const AppStage(StageKind.onboarding, onboardingStep: 'university'));

      // People makes the profile a moment after identity makes the account.
      var onboarding = GetOnboardingResponse();
      for (var i = 0; i < 40 && onboarding.profile.universityId.isEmpty && onboarding.universities.isEmpty; i++) {
        onboarding = await core.api.people.getOnboarding(GetOnboardingRequest()).catchError((Object _) => GetOnboardingResponse());
        await Future<void>.delayed(const Duration(milliseconds: 250));
      }
      final university = onboarding.profile.universityId.isNotEmpty ? onboarding.profile.universityId : onboarding.universities.first.id;
      final closed = await failure(core.api.content.feedPage(FeedPageRequest(audience: 'university', filter: 'all', limit: 5)));
      expect((closed.service, closed.reason), ('app', 'gate'));
      await core.api.people.saveUniversityStep(SaveUniversityStepRequest(universityId: university, department: 'Computer Science', graduationYear: 2027));
      await core.auth.refreshGate();
      expect(stage(core), const AppStage(StageKind.onboarding, onboardingStep: 'profile'));
    });

    test('a post with a photo is made once however often it is sent, and comes back in the feed', () async {
      final core = await signedIn(_from);
      final photo = await core.media.upload(File('assets/objects/seal.webp').readAsBytesSync(), kind: UploadKind.post);
      expect(photo.width, greaterThan(0));
      final body = 'Live ${DateTime.now().microsecondsSinceEpoch}';
      final action = UserAction();
      final request = CreatePostRequest(type: 'general', audience: 'university', body: body, media: [Media(path: photo.path, width: photo.width, height: photo.height)]);
      final first = await core.api.content.createPost(request, headers: action.headers);
      final again = await core.api.content.createPost(request, headers: action.headers);
      expect(again.postId, first.postId);

      final card = (await core.api.content.postCards(PostCardsRequest(postIds: [first.postId]))).cards.single;
      expect(card.body, body);
      final image = await http.get(Uri.parse(core.config.current!.imageUrl('post-media', photo.path)!));
      expect((image.statusCode, image.headers['content-type']), (200, 'image/webp'));
      final page = await core.api.content.feedPage(FeedPageRequest(audience: 'university', filter: 'all', limit: 10, withCards: true));
      expect(page.items, isNotEmpty);
    });

    test("a service's refusal arrives with its reason, its words and a reference", () async {
      final core = await signedIn(_from);
      final refused = await failure(core.api.people.sendFriendRequest(SendFriendRequestRequest(username: 'nobody_by_this_name')));
      expect((refused.kind, refused.service), (FailureKind.refused, 'people'));
      expect(refused.reason, isNotEmpty);
      expect(refused.message, isNot(contains('_')));
      expect(refused.requestId, hasLength(36));
    });

    test('calls at once share one refresh, and the new session works', () async {
      final core = await signedIn(_from);
      final before = core.session.current!;
      final tokens = await Future.wait([for (var i = 0; i < 3; i++) core.auth.accessToken(forceRefresh: true)]);
      expect(tokens.toSet(), hasLength(1));
      expect(core.session.current!.refreshToken, isNot(before.refreshToken));
      expect((await core.api.people.getMyProfile(GetMyProfileRequest())).username, isNotEmpty);
    });

    test('a message, its badge and typing reach the other phone live', () async {
      final from = await signedIn(_from), to = await signedIn(_to);
      final username = (await to.api.people.getMyProfile(GetMyProfileRequest())).username;
      final thread = (await from.api.messaging.getOrCreateDm(GetOrCreateDmRequest(username: username))).threadId;
      final heard = <String>{};
      final all = Completer<void>();
      void hear(RealtimeMessage m) {
        heard.add(m.event == 'badge' ? 'badge:${m.payload['key']}' : m.event);
        if (heard.containsAll({'message.sent', 'typing', 'badge:chat'}) && !all.isCompleted) all.complete();
      }

      final live = [for (final core in [from, to]) core.realtime.subscribe(threadTopic(thread)).firstWhere((m) => m.event == RealtimeMessage.subscribed)];
      final subscriptions = [
        from.realtime.subscribe(threadTopic(thread)).listen((_) {}),
        to.realtime.subscribe(threadTopic(thread)).listen(hear),
        to.realtime.subscribe(userTopic(to.session.current!.claims!.userId)).listen(hear),
      ];
      await Future.wait([from.realtime.connect(), to.realtime.connect()]);
      await Future.wait(live).timeout(const Duration(seconds: 30));
      from.realtime.typing(thread);
      await from.api.messaging.sendMessage(SendMessageRequest(threadId: thread, body: 'Hello'), headers: UserAction().headers);
      await all.future.timeout(const Duration(seconds: 15), onTimeout: () => fail('only heard $heard'));
      for (final subscription in subscriptions) {
        await subscription.cancel();
      }
    });

    test('signing out ends the session on the server too', () async {
      final core = await signedIn(_to);
      final session = core.session.current!;
      await core.auth.signOut();
      expect(stage(core), AppStage.signedOut);
      await core.session.save(session);
      expect(await core.auth.accessToken(forceRefresh: true), isNull);
      expect(core.session.current, isNull);
    });
  });
}
