import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/config/app_config.dart';
import 'package:skilient/core/fakes/fakes.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/onboarding/github_step.dart';
import 'package:skilient/features/onboarding/onboarding_options.dart';
import 'package:skilient/features/onboarding/onboarding_screen.dart';
import 'package:skilient/features/onboarding/widgets/wizard_frame.dart';
import 'package:skilient/gen/skilient/people/v1/people.connect.spec.dart' show PeopleService;
import 'package:skilient/gen/skilient/people/v1/people.pb.dart' show University;
import 'package:skilient/gen/skilient/work/v1/work.pb.dart';
import 'package:skilient/providers.dart';

import '../auth/support.dart';
import 'support.dart';

void main() {
  test('the choices match web', () {
    expect(minutesLeft(1), 'about 6 min left');
    expect(minutesLeft(6), 'about 1 min left');
    expect(graduationYears(DateTime(2026, 12, 28)).take(8), [2026, 2027, 2028, 2029, 2030, 2031, 2032, 2025]);
    expect(graduationYears(DateTime(2026)).last, 2011);
    expect(usernameError('ab'), usernameHint);
    expect(usernameError('support'), 'That username is reserved. Try another.');
    expect(usernameError('ayesha_khan'), isNull);
    expect(usernameVariants('ayesha', DateTime(2026)).take(3), ['ayesha_1', 'ayesha_2', 'ayesha26']);
    expect(usernameVariants('a' * 30, DateTime(2026)).every((v) => v.length <= 30), isTrue);
  });

  test('says where reading the repositories has got to', () {
    expect(syncLine(null), 'Not synced yet.');
    expect(syncLine(GithubOverviewResponse_Sync(status: 'queued')), startsWith('Finding the repositories'));
    expect(syncLine(GithubOverviewResponse_Sync(status: 'running', reposTotal: 1, commitsAnalysed: 12)), contains('0 of 1 repo · 12 commits analysed · 0 skills'));
    expect(syncLine(GithubOverviewResponse_Sync(status: 'done', reposTotal: 14, finishedAt: '2026-12-28T10:00:00Z')), endsWith('Last synced 28 Dec 2026, 15:00.'));
  });

  testWidgets('goes from the first step to the welcome, saving each one', (tester) async {
    final o = FakeOnboarding();
    final app = o.app();
    await app.start(tester);
    expect(app.location, '/onboarding/university');
    expect(find.text('Step 1 of 6 · about 6 min left'), findsOneWidget);
    expect(find.text('National University of Technology'), findsOneWidget);

    await press(tester, 'Choose your department');
    await tester.enterText(field('Search'), 'comp');
    await tester.pumpAndSettle();
    await press(tester, 'Computer Science');
    await tester.enterText(field('Programme'), ' BS Computer Science ');
    await press(tester, 'Choose your batch');
    await press(tester, 'Batch of ${DateTime.now().year + 1}');
    await press(tester, 'Continue');
    expect(o.calls.last, 'saveUniversityStep u-nutech, Computer Science, BS Computer Science, ${DateTime.now().year + 1}, ');

    expect(app.location, '/onboarding/profile');
    await tester.enterText(field('Username'), 'AyeshaKhan');
    await tester.enterText(field('One-line intro (optional)'), 'Building things');
    await press(tester, 'Continue');
    expect(o.calls.last, 'saveProfileStep ayeshakhan, Building things');

    expect(app.location, '/onboarding/github');
    await press(tester, 'Skip for now');
    expect(o.calls.last, 'saveGithubStep skipped');

    expect(app.location, '/onboarding/skills');
    await tester.enterText(field('Add a skill you have (optional, shown as claimed)'), 'flu');
    await tester.pumpAndSettle();
    await press(tester, 'Add Flutter');
    await press(tester, 'Continue');
    expect(o.calls, containsAllInOrder(['setClaimedSkills flutter', 'saveSkillsStep']));

    expect(app.location, '/onboarding/looking-for');
    await press(tester, 'An internship');
    await press(tester, 'Teammates');
    await press(tester, 'Continue');
    expect(o.calls.last, 'saveLookingForStep teammates+internship, false');

    expect(app.location, '/onboarding/people');
    await press(tester, 'Finish');
    expect(o.calls.last, 'completeOnboarding');
    expect(app.location, '/onboarding/done');
    await press(tester, 'Go to Home');
    expect(app.location, '/feed');
  });

  testWidgets('opens at the saved step, and Back keeps what is typed', (tester) async {
    final o = FakeOnboarding(step: 2, filled: true);
    final app = o.app();
    await app.start(tester);
    expect(app.location, '/onboarding/profile');
    await tester.enterText(field('One-line intro (optional)'), 'Half a sentence');
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(app.location, '/onboarding/university');
    expect(find.text('Computer Science'), findsOneWidget);
    await press(tester, 'Continue');
    expect(app.location, '/onboarding/profile');
    expect(find.text('Half a sentence'), findsOneWidget);
  });

  testWidgets("the phone's own Back goes one step back, not out of the app", (tester) async {
    final app = FakeOnboarding(step: 3, filled: true).app();
    await app.start(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(app.location, '/onboarding/profile');
  });

  testWidgets('a step that fails to save keeps everything and can be sent again', (tester) async {
    final o = FakeOnboarding(step: 2);
    final app = o.app();
    await app.start(tester);
    await tester.enterText(field('Username'), 'ayeshakhan');
    await tester.enterText(field('One-line intro (optional)'), 'Building things');
    o.failures['saveProfileStep'] = FakeOnboarding.down;
    await press(tester, 'Continue');
    expect(app.location, '/onboarding/profile');
    expect(find.text(ApiFailure.unavailableMessage), findsOneWidget);
    expect(find.text('Building things'), findsOneWidget);
    o.failures.clear();
    await press(tester, 'Continue');
    expect(app.location, '/onboarding/github');
    expect(o.calls, ['saveProfileStep ayeshakhan, Building things', 'saveProfileStep ayeshakhan, Building things']);
  });

  testWidgets('says so when the next step is slow to open', (tester) async {
    final o = FakeOnboarding(step: 3);
    final app = o.app();
    await app.start(tester);
    // The step is saved, but identity hears of it later than the app waits.
    app.auth.failures.clear();
    final frozen = {...o.account.gate};
    await tester.tap(find.text('Skip for now'));
    for (var i = 0; i < 20; i++) {
      o.account.gate.addAll(frozen);
      await tester.pump(const Duration(milliseconds: 200));
    }
    await tester.pumpAndSettle();
    expect(app.location, '/onboarding/github');
    expect(find.textContaining('taking a moment to open'), findsOneWidget);
    await press(tester, 'Skip for now');
    expect(app.location, '/onboarding/skills');
  });

  testWidgets('waits for a brand-new profile, and asks to try again when there is none to read', (tester) async {
    final o = FakeOnboarding()..notReady = 3;
    final app = o.app();
    await app.start(tester);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Join your university'), findsOneWidget);

    final broken = FakeOnboarding();
    var down = true;
    final second = TestApp(
      store: FakeSessionStore(fakeSession(gate: broken.account.gate)),
      account: broken.account,
      api: (b) {
        broken.register(b);
        b.unary(PeopleService.getOnboarding, (req, ctx) async => throw down ? FakeOnboarding.down : fakeRefusal('people', 'not_found', code: connect.Code.notFound));
      },
    );
    await second.start(tester);
    expect(find.text('Try again'), findsOneWidget);
    expect(find.text('Sign out'), findsOneWidget);
    down = false;
    await tester.tap(find.text('Try again'));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Try again'), findsOneWidget);
  });

  group('step 1', () {
    testWidgets('asks for what is missing, and offers a choice on a shared domain', (tester) async {
      final o = FakeOnboarding()
        ..universities = [University(id: 'u-fast', name: 'FAST-NUCES'), University(id: 'u-khi', name: 'FAST-NUCES Karachi')]
        ..departments = const ['Computing', 'Management'];
      final app = o.app();
      await app.start(tester);
      await press(tester, 'Continue');
      expect(find.text('Choose your university.'), findsOneWidget);
      expect(find.text('Choose your department.'), findsOneWidget);
      expect(find.text('Choose your batch.'), findsOneWidget);
      expect(o.calls, isEmpty);

      await press(tester, 'Choose your university');
      await press(tester, 'FAST-NUCES Karachi');
      await press(tester, 'Choose your department');
      expect(find.text('Accounting and Finance'), findsNothing, reason: "the university's own list replaces the platform's");
      await press(tester, 'Computing');
      await press(tester, 'Choose your batch');
      await press(tester, 'Batch of ${DateTime.now().year}');
      o.failures['saveUniversityStep'] = fakeRefusal('people', 'department_not_listed');
      await press(tester, 'Continue');
      expect(find.text("Choose one of your university's departments."), findsOneWidget);
    });
  });

  group('step 2', () {
    testWidgets('checks a username while it is typed and offers free ones', (tester) async {
      final o = FakeOnboarding(step: 2);
      final app = o.app();
      await app.start(tester);
      await tester.enterText(field('Username'), 'ab');
      await tester.pumpAndSettle();
      expect(find.text(usernameHint), findsOneWidget);
      await tester.enterText(field('Username'), 'ayesha');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(find.text('That username is taken. Try another.'), findsOneWidget);
      await press(tester, '@ayesha_2');
      expect(find.text('Available'), findsOneWidget);
      await press(tester, 'Continue');
      expect(o.calls.last, 'saveProfileStep ayesha_2, ');
    });

    testWidgets('says when the username went to someone else meanwhile', (tester) async {
      final o = FakeOnboarding(step: 2)..failures['saveProfileStep'] = fakeRefusal('people', 'username_taken', code: connect.Code.alreadyExists);
      final app = o.app();
      await app.start(tester);
      await tester.enterText(field('Username'), 'ayeshakhan');
      await press(tester, 'Continue');
      expect(find.text('That username is taken. Try another.'), findsOneWidget);
      expect(app.location, '/onboarding/profile');
    });

    testWidgets('uploads a photo and a cover, tries again, and removes one', (tester) async {
      final o = FakeOnboarding(step: 2);
      final uploader = FakeMediaUploader();
      final app = o.app(overrides: [pickedImage, mediaUploaderProvider.overrideWithValue(uploader)]);
      await app.start(tester);
      uploader.failure = const ApiFailure(kind: FailureKind.refused, service: 'app', reason: 'too_large', message: 'Images must be under 5 MB.');
      await press(tester, 'Add a photo');
      expect(find.text('Images must be under 5 MB.'), findsOneWidget);
      expect(o.calls, isEmpty);
      uploader.failure = null;
      await press(tester, 'Try again');
      expect(o.calls.last, 'setProfileImage avatar $fakeUserId/2.webp');
      await press(tester, 'Add a cover image');
      expect(uploader.uploads.last.kind.name, 'cover');
      expect(o.calls.last, 'setProfileImage cover $fakeUserId/3.webp');
      await press(tester, 'Remove photo');
      expect(o.calls.last, 'setProfileImage avatar ');
      expect(find.text('Add a photo'), findsOneWidget);
    });
  });

  group('step 3', () {
    testWidgets('connects on the website and notices when the person is back', (tester) async {
      final o = FakeOnboarding(step: 3);
      final app = o.app();
      await app.start(tester);
      await press(tester, 'Connect on the website');
      expect(app.web.opened, ['/onboarding/github']);
      expect(find.textContaining("isn't connected yet"), findsOneWidget);
      o.github = GithubOverviewResponse(
        connected: true,
        login: 'ayesha-dev',
        sync: GithubOverviewResponse_Sync(status: 'done', reposTotal: 3, commitsAnalysed: 40, skillsFound: 5, finishedAt: '2026-12-28T10:00:00Z'),
      );
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();
      expect(find.text('Connected as @ayesha-dev'), findsOneWidget);
      await press(tester, 'Continue');
      expect(o.calls.last, 'saveGithubStep connected');
    });

    testWidgets('goes Home when onboarding was finished on the website', (tester) async {
      final o = FakeOnboarding(step: 3)..failures['saveGithubStep'] = fakeRefusal('people', 'already_onboarded');
      final app = o.app();
      await app.start(tester);
      o.account.gate['onboarding_complete'] = true;
      await press(tester, 'Skip for now');
      expect(app.location, '/feed');
    });
  });

  testWidgets('step 5 shows the recruiter switch only while that portal is open', (tester) async {
    final o = FakeOnboarding(step: 5);
    final config = AppConfig(realtimeUrl: Uri.parse('http://localhost'), mediaUrl: Uri.parse('http://localhost'), recruiterPortal: true);
    final app = o.app(overrides: [configRepositoryProvider.overrideWithValue(FakeConfigRepository(config))]);
    await app.start(tester);
    await press(tester, 'Let recruiters find me');
    await press(tester, 'Continue');
    expect(o.calls.last, 'saveLookingForStep , true');
  });

  group('step 6', () {
    testWidgets('adds a classmate in place', (tester) async {
      final o = FakeOnboarding(step: 6, filled: true)..classmates = someClassmates;
      final app = o.app();
      await app.start(tester);
      await tester.tap(find.byTooltip('Add friend: Bilal Ahmed'));
      await tester.pumpAndSettle();
      expect(o.calls, ['sendFriendRequest bilal']);
      expect(find.text('Requested'), findsOneWidget);
    });

    testWidgets('says what is missing, or that finishing failed, and stays', (tester) async {
      final o = FakeOnboarding(step: 6)..complete = false;
      final app = o.app();
      await app.start(tester);
      await press(tester, 'Finish');
      expect(find.textContaining('A few details are still missing'), findsOneWidget);
      o
        ..complete = true
        ..failures['completeOnboarding'] = FakeOnboarding.down;
      await press(tester, 'Finish');
      expect(find.text(ApiFailure.unavailableMessage), findsOneWidget);
      o.failures.clear();
      await press(tester, 'Finish');
      expect(app.location, '/onboarding/done');
    });
  });

  testWidgets('signing out asks first', (tester) async {
    final app = FakeOnboarding(step: 2).app();
    await app.start(tester);
    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(app.auth.calls, isEmpty);
    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Sign out'));
    await tester.pumpAndSettle();
    expect(app.location, startsWith('/welcome'));
  });

  screenTests('step 1, empty', 'step1_university', () => const OnboardingScreen(step: 'university'), overrides: () => FakeOnboarding().overrides());
  screenTests(
    'step 1 with what is missing',
    'step1_missing',
    () => const OnboardingScreen(step: 'university'),
    overrides: () => (FakeOnboarding()..universities = [University(id: 'a', name: 'FAST-NUCES'), University(id: 'b', name: 'FAST-NUCES Karachi')]).overrides(),
    settle: (tester) async {
      await tester.pumpAndSettle();
      await press(tester, 'Continue');
    },
  );
  screenTests('step 2, filled in', 'step2_profile', () => const OnboardingScreen(step: 'profile'), overrides: () => FakeOnboarding(step: 2, filled: true).overrides());
  screenTests(
    'step 2 with a taken username',
    'step2_taken',
    () => const OnboardingScreen(step: 'profile'),
    overrides: () => FakeOnboarding(step: 2).overrides(),
    settle: (tester) async {
      await tester.pumpAndSettle();
      await tester.enterText(field('Username'), 'ayesha');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('@ayesha_1'));
    },
  );
  screenTests('step 3', 'step3_github', () => const OnboardingScreen(step: 'github'), overrides: () => FakeOnboarding(step: 3).overrides());
  screenTests(
    'step 3, connected',
    'step3_connected',
    () => const OnboardingScreen(step: 'github'),
    overrides: () =>
        (FakeOnboarding(step: 3)
              ..github = GithubOverviewResponse(
                connected: true,
                login: 'ayesha-dev',
                sync: GithubOverviewResponse_Sync(status: 'done', reposTotal: 14, commitsAnalysed: 212, skillsFound: 9, finishedAt: '2026-12-28T10:00:00Z'),
              ))
            .overrides(),
  );
  screenTests('step 4, nothing found yet', 'step4_skills', () => const OnboardingScreen(step: 'skills'), overrides: () => FakeOnboarding(step: 4).overrides());
  screenTests(
    'step 4 with skills found and claimed',
    'step4_found',
    () => const OnboardingScreen(step: 'skills'),
    overrides: () => (FakeOnboarding(step: 4)..skills = [SkillLevel(skillId: 'react', level: 2), SkillLevel(skillId: 'typescript', level: 1)]).overrides(),
    settle: (tester) async {
      await tester.pumpAndSettle();
      await tester.enterText(field('Add a skill you have (optional, shown as claimed)'), 'flutter');
      await tester.pumpAndSettle();
      await press(tester, 'Add Flutter');
    },
  );
  screenTests('step 5', 'step5_looking_for', () => const OnboardingScreen(step: 'looking-for'), overrides: () => FakeOnboarding(step: 5, filled: true).overrides());
  screenTests(
    'step 6',
    'step6_people',
    () => const OnboardingScreen(step: 'people'),
    overrides: () =>
        (FakeOnboarding(step: 6, filled: true)
              ..classmates = someClassmates
              ..ventures = someVentures)
            .overrides(),
  );
  screenTests('step 6 with nobody yet', 'step6_early', () => const OnboardingScreen(step: 'people'), overrides: () => FakeOnboarding(step: 6, filled: true).overrides());
  screenTests(
    'a wizard that will not load',
    'error',
    () => const OnboardingScreen(step: 'university'),
    overrides: () => signedIn(fakeGate(onboarded: false, step: 1), api: (b) => b.unary(PeopleService.getOnboarding, (req, ctx) async => throw FakeOnboarding.down)),
  );
}
