import 'dart:convert';

import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/core/config/app_config.dart';
import 'package:skilient/core/fakes/fakes.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/onboarding/pickers.dart';
import 'package:skilient/gen/skilient/credentials/v1/credentials.connect.spec.dart' show CredentialsService;
import 'package:skilient/gen/skilient/credentials/v1/credentials.pb.dart';
import 'package:skilient/gen/skilient/messaging/v1/messaging.connect.spec.dart' show MessagingService;
import 'package:skilient/gen/skilient/messaging/v1/messaging.pb.dart' show GetOrCreateDmResponse;
import 'package:skilient/gen/skilient/people/v1/people.connect.spec.dart' show PeopleService;
import 'package:skilient/gen/skilient/people/v1/people.pb.dart';
import 'package:skilient/gen/skilient/trust/v1/trust.connect.spec.dart' show TrustService;
import 'package:skilient/gen/skilient/trust/v1/trust.pb.dart' show SubmitReportResponse;
import 'package:skilient/gen/skilient/work/v1/work.connect.spec.dart' show WorkService;
import 'package:skilient/gen/skilient/work/v1/work.pb.dart' hide Media;
import 'package:skilient/providers.dart';

import '../auth/support.dart' show Api, field;
import '../onboarding/support.dart' show orangePng;
import '../post/support.dart';

/// Hira's profile, or your own, as people, work and credentials send it.
class FakeProfile {
  FakeProfile({this.own = false, this.state = 'none', this.bare = false});

  final bool own;

  /// Nothing on it yet.
  final bool bare;
  String state;

  /// `friends` or `university` to show the card only; empty for all of it.
  String restricted = '';
  bool missing = false;
  final posts = FakePosts();
  final calls = <String>[];
  final failures = <String, connect.ConnectException>{};
  bool endorsementHidden = false, certificateHidden = false;
  UpdateProfileRequest? saved;

  String get userId => own ? fakeUserId : 'user-hira';
  String get username => own ? 'ayesha' : 'hira';
  String get fullName => own ? 'Ayesha Khan' : 'Hira Malik';

  T _done<T>(String name, T reply) {
    if (failures[name.split(' ').first] case final f?) throw f;
    calls.add(name);
    return reply;
  }

  void register(Api b) {
    posts
      ..tiers = {'user-hira': 'flare', fakeUserId: 'spark'}
      ..register(b);
    b
      ..unary(PeopleService.getProfile, (req, ctx) async {
        if (failures['getProfile'] case final f?) throw f;
        if (missing || req.username != username) return GetProfileResponse(notFound: true);
        if (restricted.isNotEmpty) {
          return GetProfileResponse(
            card: GetProfileResponse_Card(userId: userId, username: username, fullName: fullName, department: 'Computer Science', graduationYear: 2027, visibility: restricted),
          );
        }
        return GetProfileResponse(
          full: GetProfileResponse_Full(
            userId: userId,
            username: username,
            fullName: fullName,
            universityName: 'National University of Technology',
            department: 'Computer Science',
            graduationYear: 2027,
            programme: bare ? '' : 'BS Computer Science',
            bio: bare ? '' : 'I build small tools for campus problems. Ask me about timetables.',
            visibility: 'university',
            lookingFor: bare ? [] : ['teammates', 'internship'],
            isOwner: own,
            coverPath: bare ? '' : 'user/cover.webp',
          ),
        );
      })
      ..unary(PeopleService.friendshipState, (req, ctx) async => FriendshipStateResponse(state: state, requestId: state == 'sent' || state == 'received' ? 'request-1' : ''))
      ..unary(PeopleService.sendFriendRequest, (req, ctx) async {
        _done('sendFriendRequest', null);
        state = 'sent';
        return SendFriendRequestResponse(requestId: 'request-1', status: 'pending');
      })
      ..unary(PeopleService.cancelFriendRequest, (req, ctx) async {
        _done('cancelFriendRequest ${req.requestId}', null);
        state = 'none';
        return CancelFriendRequestResponse();
      })
      ..unary(PeopleService.respondFriendRequest, (req, ctx) async {
        _done('respondFriendRequest ${req.accept}', null);
        state = req.accept ? 'friends' : 'none';
        return RespondFriendRequestResponse();
      })
      ..unary(PeopleService.unfriend, (req, ctx) async {
        _done('unfriend', null);
        state = 'none';
        return UnfriendResponse();
      })
      ..unary(PeopleService.blockUser, (req, ctx) async {
        _done('blockUser', null);
        missing = true;
        return BlockUserResponse();
      })
      ..unary(PeopleService.unblockUser, (req, ctx) async {
        _done('unblockUser', null);
        state = 'none';
        return UnblockUserResponse();
      })
      ..unary(MessagingService.getOrCreateDm, (req, ctx) async => _done('getOrCreateDm', GetOrCreateDmResponse(threadId: 't9')))
      ..unary(TrustService.submitReport, (req, ctx) async => _done('submitReport ${req.targetType} ${req.targetId}', SubmitReportResponse(caseId: 'c1')))
      ..unary(
        PeopleService.profileCards,
        (req, ctx) async => ProfileCardsResponse(
          users: [for (final u in req.userIds) ProfileCardsResponse_Entry(userId: u, fullName: u == 'user-bilal' ? 'Bilal Ahmed' : 'Sana Tariq', username: u.substring(5))],
        ),
      )
      ..unary(WorkService.githubLoginOf, (req, ctx) async => GithubLoginOfResponse(login: bare ? '' : 'hiramalik'))
      ..unary(WorkService.githubOverview, (req, ctx) async => GithubOverviewResponse())
      ..unary(
        WorkService.skillsOf,
        (req, ctx) async => SkillsOfResponse(
          skills: bare
              ? []
              : [
                  SkillsOfResponse_Entry(userId: userId, skillId: 'python', level: 4, peerVerified: true),
                  SkillsOfResponse_Entry(userId: userId, skillId: 'flutter', level: 2),
                  SkillsOfResponse_Entry(userId: userId, skillId: 'sql', level: 1),
                ],
        ),
      )
      ..unary(
        WorkService.mySkills,
        (req, ctx) async => MySkillsResponse(
          heldCommits: bare ? 0 : 2,
          skills: bare
              ? []
              : [
                  SkillLevel(skillId: 'python', level: 3, activeDays: 40, lines: 5200, repos: 4, aiLines: 520, lastUsedAt: '2026-12-20T10:00:00Z'),
                  SkillLevel(skillId: 'flutter', level: 1, activeDays: 2, hits: 1, repos: 1, lastUsedAt: '2026-12-10T10:00:00Z'),
                ],
        ),
      )
      ..unary(
        WorkService.skillCatalogue,
        (req, ctx) async => SkillCatalogueResponse(
          skills: [
            SkillCatalogueResponse_Skill(id: 'python', name: 'Python', category: 'language'),
            SkillCatalogueResponse_Skill(id: 'flutter', name: 'Flutter', category: 'framework'),
            SkillCatalogueResponse_Skill(id: 'sql', name: 'SQL', category: 'language'),
          ],
        ),
      )
      ..unary(
        WorkService.skillEvidence,
        (req, ctx) async => SkillEvidenceResponse(
          total: 31,
          proofs: [
            SkillEvidenceResponse_Proof(
              kind: 'pull_request',
              level: 3,
              title: 'pallets/flask #5120',
              url: 'https://github.com/pallets/flask/pull/5120',
              occurredAt: '2026-11-02T10:00:00Z',
            ),
          ],
          items: [
            SkillEvidenceResponse_Item(
              repoFullName: 'ayesha/planner',
              sha: '0000000000000000000000000000000000000001',
              detectors: ['lines'],
              lines: 120,
              occurredAt: '2026-12-20T10:00:00Z',
              status: 'counted',
              paths: ['parser.py'],
            ),
            SkillEvidenceResponse_Item(
              repoFullName: 'ayesha/planner',
              sha: '0000000000000000000000000000000000000002',
              detectors: ['lines'],
              lines: 9,
              occurredAt: '2026-12-19T10:00:00Z',
              status: 'excluded',
              exclusion: 'formatting_only',
            ),
          ],
        ),
      )
      ..unary(
        WorkService.endorsementsFor,
        (req, ctx) async => EndorsementsForResponse(
          endorsements: bare
              ? []
              : [
                  EndorsementsForResponse_Entry(
                    id: 'n1',
                    skillId: 'python',
                    skillName: 'Python',
                    endorserId: 'user-bilal',
                    endorserVisible: true,
                    ventureId: 'v1',
                    ventureTitle: 'Campus Rides',
                    note: 'Wrote the matching engine.',
                    hasEvidence: true,
                    hidden: endorsementHidden,
                    createdAt: '2026-11-20T10:00:00Z',
                  ),
                  EndorsementsForResponse_Entry(
                    id: 'n2',
                    skillId: 'python',
                    skillName: 'Python',
                    endorserId: 'user-sana',
                    ventureId: 'v1',
                    ventureTitle: 'Campus Rides',
                    createdAt: '2026-11-21T10:00:00Z',
                  ),
                ],
        ),
      )
      ..unary(WorkService.hideEndorsement, (req, ctx) async {
        _done('hideEndorsement ${req.hidden}', null);
        endorsementHidden = req.hidden;
        return HideEndorsementResponse(hidden: req.hidden);
      })
      ..unary(
        WorkService.credentialsFor,
        (req, ctx) async => CredentialsForResponse(
          credentials: bare
              ? []
              : [Credential(id: 'c1', title: 'Python for Everybody', issuer: 'Coursera', issuedOn: '2026-05-01', verifyUrl: 'https://example.com/verify', recognised: true)],
        ),
      )
      ..unary(
        CredentialsService.profileCertificates,
        (req, ctx) async => ProfileCertificatesResponse(
          json: bare || certificateHidden
              ? '[]'
              : jsonEncode([
                  {
                    'id': 'entry-1',
                    'kind': 'result',
                    'title': 'Ideathon 2025',
                    'issuer_name': 'IEEE NUTECH',
                    'line': 'First place, team of 3',
                    'occurred_on': '2025-11-30',
                    'code': 'ABCDEFGHIJ',
                  },
                ]),
        ),
      )
      ..unary(CredentialsService.setRecordDisplay, (req, ctx) async {
        _done('setRecordDisplay ${req.entryId} ${req.hidden}', null);
        certificateHidden = true;
        return SetRecordDisplayResponse();
      })
      ..unary(
        CredentialsService.recordHighlights,
        (req, ctx) async => RecordHighlightsResponse(
          json: bare
              ? '[]'
              : jsonEncode([
                  {
                    'id': 'entry-2',
                    'kind': 'office_bearer',
                    'title': 'Treasurer 2025-26',
                    'issuer_name': 'IEEE NUTECH',
                    'line': 'September 2025 to June 2026',
                    'occurred_on': '2026-06-30',
                    'code': 'KLMNOPQRST',
                  },
                ]),
        ),
      )
      ..unary(
        WorkService.profileVentures,
        (req, ctx) async => ProfileVenturesResponse(
          ventures: bare
              ? []
              : [
                  ProfileVenturesResponse_Entry(id: 'v1', type: 'startup', title: 'Campus Rides', status: 'in_progress', isOwner: true),
                  ProfileVenturesResponse_Entry(id: 'v3', type: 'project', title: 'Old Notes App', status: 'abandoned', teamRole: 'designer'),
                ],
        ),
      )
      ..unary(
        WorkService.contributionSummary,
        (req, ctx) async => ContributionSummaryResponse(
          ventures: [
            ContributionSummaryResponse_Entry(ventureId: 'v1', entries: 6, verified: 4),
            if (!bare) ContributionSummaryResponse_Entry(ventureId: 'v2', entries: 3, verified: 1),
          ],
        ),
      )
      ..unary(
        WorkService.ventureTitles,
        (req, ctx) async => VentureTitlesResponse(
          ventures: [for (final v in req.ventureIds) VentureTitlesResponse_Entry(ventureId: v, title: 'Timetable Planner')],
        ),
      )
      ..unary(
        PeopleService.getMyProfile,
        (req, ctx) async => GetMyProfileResponse(
          fullName: 'Ayesha Khan',
          username: 'ayesha',
          universityName: 'National University of Technology',
          department: 'Computer Science',
          graduationYear: 2027,
          programme: 'BS Computer Science',
          bio: 'Building things.',
          visibility: 'university',
          lookingFor: ['internship'],
          recruiterVisible: true,
        ),
      )
      ..unary(PeopleService.departmentOptions, (req, ctx) async => DepartmentOptionsResponse())
      ..unary(PeopleService.usernameAvailable, (req, ctx) async => UsernameAvailableResponse(available: true))
      ..unary(PeopleService.updateProfile, (req, ctx) async {
        _done('updateProfile', null);
        saved = req;
        return UpdateProfileResponse();
      })
      ..unary(PeopleService.setProfileImage, (req, ctx) async => _done('setProfileImage ${req.kind}', SetProfileImageResponse()));
  }
}

void main() {
  screenStates("a stranger's profile", 'profile', () => Phone(api: FakeProfile().register), '/profile/hira');
  screenStates(
    'your own profile',
    'profile_own',
    () => Phone(api: FakeProfile(own: true).register),
    '/profile/ayesha',
    then: (tester) async {
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -700));
      await tester.pumpAndSettle();
    },
  );
  screenStates('an empty profile', 'profile_bare', () => Phone(api: FakeProfile(own: true, bare: true).register), '/profile/ayesha');
  screenStates('a private profile', 'profile_private', () => Phone(api: (FakeProfile()..restricted = 'friends').register), '/profile/hira');
  screenStates('a missing profile', 'profile_missing', () => Phone(api: (FakeProfile()..missing = true).register), '/profile/hira');
  screenStates('ventures', 'profile_ventures', () => Phone(api: FakeProfile().register), '/profile/hira/ventures');
  screenStates('your skills', 'profile_skills', () => Phone(api: FakeProfile(own: true).register), '/profile/ayesha/skills');
  screenStates(
    'a skill with its evidence',
    'profile_skill',
    () => Phone(api: FakeProfile(own: true).register),
    '/profile/ayesha/skills',
    then: (tester) async {
      await tester.ensureVisible(find.text('Python'));
      await tester.tap(find.text('Python'));
      await tester.pumpAndSettle();
    },
  );
  screenStates('editing', 'profile_edit', () => Phone(api: FakeProfile(own: true).register), '/settings/profile');

  Future<Phone> open(WidgetTester tester, FakeProfile profile, {String at = '/profile/hira'}) async {
    final phone = Phone(api: profile.register);
    await phone.open(tester, at);
    return phone;
  }

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> menu(WidgetTester tester, String choice) async {
    await tap(tester, find.byTooltip('More actions for Hira Malik'));
    await tester.tap(find.text(choice));
    await tester.pumpAndSettle();
  }

  group('what can be done about someone', () {
    testWidgets('a stranger is added, and the request can be taken back', (tester) async {
      final profile = FakeProfile();
      await open(tester, profile);
      await tap(tester, find.text('Add friend'));
      expect(find.text('Request sent'), findsOneWidget);
      await tap(tester, find.text('Cancel request'));
      expect(find.text('Add friend'), findsOneWidget);
      expect(profile.calls, ['sendFriendRequest', 'cancelFriendRequest request-1']);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a request is answered', (tester) async {
      final profile = FakeProfile(state: 'received');
      await open(tester, profile);
      expect(find.text('Decline'), findsOneWidget);
      await tap(tester, find.text('Accept request'));
      expect(find.text('Friends'), findsOneWidget);
      expect(profile.calls, ['respondFriendRequest true']);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a message opens the chat, or says who may write', (tester) async {
      final profile = FakeProfile()..failures['getOrCreateDm'] = fakeRefusal('messaging', 'dm_not_allowed');
      final phone = await open(tester, profile);
      await tap(tester, find.text('Message'));
      expect(find.text('This person only accepts messages from friends or their university.'), findsOneWidget);
      profile.failures.clear();
      await tap(tester, find.text('Message'));
      expect(phone.location, '/chat/t9');
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a friend can be unfriended, after asking', (tester) async {
      final profile = FakeProfile(state: 'friends');
      await open(tester, profile);
      await menu(tester, 'Unfriend');
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(profile.calls, isEmpty);
      await menu(tester, 'Unfriend');
      await tester.tap(find.widgetWithText(TextButton, 'Unfriend'));
      await tester.pumpAndSettle();
      expect(profile.calls, ['unfriend']);
      expect(find.text('Add friend'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('blocking leaves the profile, and it can be undone where it still shows', (tester) async {
      final profile = FakeProfile();
      final phone = Phone(api: profile.register);
      await phone.open(tester, '/me');
      phone.router.push('/profile/hira').ignore();
      await tester.pumpAndSettle();
      await menu(tester, 'Block');
      await tester.tap(find.widgetWithText(TextButton, 'Block'));
      await tester.pumpAndSettle();
      expect(phone.location, '/me');
      expect(find.text('You blocked Hira.'), findsOneWidget);

      profile
        ..missing = false
        ..restricted = 'university'
        ..state = 'blocked';
      phone.router.push('/profile/hira').ignore();
      await tester.pumpAndSettle();
      await tap(tester, find.text('Unblock'));
      expect(profile.calls, ['blockUser', 'unblockUser']);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a report names the person', (tester) async {
      final profile = FakeProfile();
      await open(tester, profile);
      await menu(tester, 'Report');
      await tap(tester, find.text('Impersonation'));
      await tap(tester, find.text('Send report'));
      expect(profile.calls, ['submitReport profile user-hira']);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a refusal is said under the buttons', (tester) async {
      final profile = FakeProfile()..failures['sendFriendRequest'] = FakePosts.offline;
      await open(tester, profile);
      await tap(tester, find.text('Add friend'));
      expect(find.textContaining("You're offline."), findsOneWidget);
      expect(find.text('Add friend'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });

  testWidgets('too many profiles in a day says when to come back', (tester) async {
    await open(tester, FakeProfile()..failures['getProfile'] = fakeRefusal('people', 'profile_views_limited', code: connect.Code.resourceExhausted));
    expect(find.text("That's a lot of profiles for one day"), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a name nobody can have is not asked for', (tester) async {
    await open(tester, FakeProfile(), at: '/profile/No%20one');
    expect(find.text("We couldn't find that page"), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets("others see a skill's level, and never the commits behind it", (tester) async {
    await open(tester, FakeProfile(), at: '/profile/hira/skills');
    await tap(tester, find.text('Python'));
    expect(find.textContaining('are private to Hira'), findsOneWidget);
    expect(find.text('Evidence'), findsNothing);
    expect(find.textContaining('Peer-verified: at least two teammates endorsed Hira for Python.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the owner sees the evidence and the next step', (tester) async {
    final phone = await open(tester, FakeProfile(own: true), at: '/profile/ayesha/skills');
    expect(find.textContaining('Some of your activity is being reviewed (2 commits).'), findsOneWidget);
    await tap(tester, find.text('Python'));
    expect(find.text('10% of these lines were written with an AI coding agent.'), findsOneWidget);
    expect(find.text('To reach L4, get endorsements from two teammates tied to your contributions.'), findsOneWidget);
    expect(find.text('Only reformats code'), findsOneWidget);
    expect(find.text('Showing your latest 2 of 31 commits.'), findsOneWidget);
    await tap(tester, find.text('pallets/flask #5120'));
    expect(phone.web.opened, ['https://github.com/pallets/flask/pull/5120']);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('two teammates make a skill peer-verified until the owner hides one', (tester) async {
    final profile = FakeProfile(own: true);
    await open(tester, profile, at: '/profile/ayesha');
    expect(find.text('2 teammates'), findsOneWidget);
    expect(find.text('Peer-verified'), findsOneWidget);
    await tap(tester, find.text('Hide').first);
    expect(profile.calls, ['hideEndorsement true']);
    expect(find.text('1 teammate'), findsOneWidget);
    expect(find.text('Peer-verified'), findsNothing);
    expect(find.text('Hidden from others'), findsOneWidget);
    await tap(tester, find.text('Hide from profile'));
    expect(profile.calls.last, 'setRecordDisplay entry-1 true');
    expect(find.text('Result: Ideathon 2025'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('certificates and highlights are checked on the website', (tester) async {
    final phone = await open(tester, FakeProfile());
    await tap(tester, find.text('KLMNO-PQRST'));
    expect(phone.web.opened, ['/verify/KLMNOPQRST']);
    expect(find.text('Recognised issuer'), findsOneWidget);
    expect(find.text('Hide'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('ventures open the website, abandoned ones only when asked for', (tester) async {
    final phone = await open(tester, FakeProfile(), at: '/profile/hira/ventures');
    expect(find.text('Startup · Owner · 6 contributions, 4 peer-verified'), findsOneWidget);
    expect(find.text('Former member · 1 peer-verified contribution'), findsOneWidget);
    expect(find.text('Old Notes App'), findsNothing);
    await tap(tester, find.text('Show abandoned (1)'));
    expect(find.text('Old Notes App'), findsOneWidget);
    await tap(tester, find.text('Campus Rides'));
    expect(phone.web.opened, ['/ventures/v1']);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('activity pages through their posts', (tester) async {
    final profile = FakeProfile();
    profile.posts.posts.addAll({
      for (var i = 1; i <= 24; i++)
        id(i): card(
          i,
          body: 'Post number $i',
          age: Duration(hours: i),
        ),
    });
    await open(tester, profile, at: '/profile/hira/activity');
    await tester.scrollUntilVisible(find.text("You're all caught up."), 700, scrollable: find.byType(Scrollable).first);
    expect(profile.posts.named('listPosts'), ['listPosts author user-hira', 'listPosts author user-hira ${id(20)}']);
    await tester.pumpWidget(const SizedBox());
  });

  group('editing', () {
    testWidgets('saves every field, and says when a username is taken', (tester) async {
      final profile = FakeProfile(own: true);
      await open(tester, profile, at: '/settings/profile');
      expect(tester.widget<SkButton>(find.widgetWithText(SkButton, 'Save changes')).onPressed, isNull);
      await tester.enterText(field('Full name'), 'A');
      await tap(tester, find.text('Save changes'));
      expect(find.text('Enter your name (2 to 60 characters).'), findsOneWidget);
      await tester.enterText(field('Full name'), 'Ayesha K');
      await tester.enterText(field('Intro'), ' New intro ');
      await tap(tester, find.text('Everyone on Skilient'));
      await tap(tester, find.text('Teammates'));
      profile.failures['updateProfile'] = fakeRefusal('people', 'username_taken');
      await tap(tester, find.text('Save changes'));
      expect(find.text('That username is taken. Try another.'), findsOneWidget);
      profile.failures.clear();
      await tap(tester, find.text('Save changes'));
      expect(find.text('Saved.'), findsOneWidget);
      final saved = profile.saved!;
      expect((saved.fullName, saved.username, saved.bio, saved.visibility, saved.graduationYear), ('Ayesha K', 'ayesha', 'New intro', 'global', 2027));
      expect(saved.lookingFor, ['teammates', 'internship']);
      expect(saved.lookingForSet, isTrue);
      expect(saved.recruiterVisible, isTrue, reason: 'the switch is hidden while that portal is closed, and its value kept');
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a photo saves on its own', (tester) async {
      final profile = FakeProfile(own: true);
      final phone = Phone(api: profile.register, overrides: [pickImageProvider.overrideWithValue((kind) async => orangePng)]);
      await phone.open(tester, '/settings/profile');
      await tap(tester, find.text('Add a photo'));
      expect(profile.calls, ['setProfileImage avatar']);
      expect(find.text('Unsaved changes'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('leaving asks about changes that are not saved', (tester) async {
      final phone = Phone(api: FakeProfile(own: true).register);
      await phone.open(tester, '/me');
      phone.router.push('/settings/profile').ignore();
      await tester.pumpAndSettle();
      await tester.enterText(field('Full name'), 'Someone else');
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Leave without saving?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(phone.location, '/settings/profile');
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Leave'));
      await tester.pumpAndSettle();
      expect(phone.location, '/me');
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('the recruiter switch shows only while their portal is open', (tester) async {
      final phone = Phone(
        api: FakeProfile(own: true).register,
        overrides: [
          configRepositoryProvider.overrideWithValue(
            FakeConfigRepository(AppConfig(realtimeUrl: Uri.parse('http://localhost:8082'), mediaUrl: Uri.parse('http://localhost:8083'), recruiterPortal: true)),
          ),
        ],
      );
      await phone.open(tester, '/settings/profile');
      expect(find.text('Let recruiters find me'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });
}
