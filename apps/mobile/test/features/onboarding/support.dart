import 'dart:typed_data';

import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:skilient/core/fakes/fakes.dart';
import 'package:skilient/features/onboarding/pickers.dart';
import 'package:skilient/gen/skilient/credentials/v1/credentials.connect.spec.dart' show CredentialsService;
import 'package:skilient/gen/skilient/credentials/v1/credentials.pb.dart';
import 'package:skilient/gen/skilient/people/v1/people.connect.spec.dart' show PeopleService;
import 'package:skilient/gen/skilient/people/v1/people.pb.dart';
import 'package:skilient/gen/skilient/work/v1/work.connect.spec.dart' show WorkService;
import 'package:skilient/gen/skilient/work/v1/work.pb.dart';

import '../auth/support.dart';

/// People, work and credentials for one student in the wizard, kept in memory. A step saved here moves [account], as
/// identity's copy does.
class FakeOnboarding {
  FakeOnboarding({int step = 1, this.filled = false}) : account = FakeAccount(gate: fakeGate(onboarded: false, step: step));

  final FakeAccount account;

  /// Whether the profile already holds what steps 1 to 5 ask for.
  final bool filled;

  /// Every write, in order.
  final calls = <String>[];

  /// Thrown by the next writes with this name, until removed.
  final failures = <String, connect.ConnectException>{};

  List<University> universities = [University(id: 'u-nutech', name: 'National University of Technology', live: true)];
  List<String> departments = const [];
  Set<String> takenUsernames = {'ayesha'};
  GithubOverviewResponse github = GithubOverviewResponse();
  List<SkillLevel> skills = const [];
  List<PersonCard> classmates = const [];
  List<VentureSummary> ventures = const [];
  int waiting = 0;

  /// How many times the Record is asked for before the gateway sees the new token.
  int gatedReads = 0;
  bool complete = true;

  /// How many reads find no profile yet, as right after signing up.
  int notReady = 0;

  static const offline = connect.Code.unavailable;
  static connect.ConnectException get down => connect.ConnectException(offline, 'down');

  void _write(String name, [String detail = '']) {
    calls.add(detail.isEmpty ? name : '$name $detail');
    if (failures[name] case final f?) throw f;
  }

  /// Whether identity has yet to hear of what people saved.
  bool identityLags = false;

  void _saved(int step) {
    if (!identityLags && (account.gate['onboarding_step']! as int) <= step) account.gate['onboarding_step'] = step + 1;
  }

  void register(Api b) {
    b
      ..unary(PeopleService.getOnboarding, (req, ctx) async {
        if (notReady > 0) {
          notReady--;
          return GetOnboardingResponse(profile: GetMyProfileResponse());
        }
        return GetOnboardingResponse(
          universities: universities,
          ownList: departments.isNotEmpty,
          departments: [for (final d in departments) Department(name: d)],
          profile: GetMyProfileResponse(
            fullName: 'Ayesha Khan',
            universityId: universities.length == 1 ? universities.single.id : '',
            department: filled ? 'Computer Science' : '',
            programme: filled ? 'BS Computer Science' : '',
            graduationYear: filled ? 2027 : 0,
            username: filled ? 'ayeshakhan' : '',
            bio: filled ? 'Final-year CS student building a campus ride-share app' : '',
            lookingFor: filled ? ['teammates', 'internship'] : [],
          ),
        );
      })
      ..unary(PeopleService.saveUniversityStep, (req, ctx) async {
        _write('saveUniversityStep', '${req.universityId}, ${req.department}, ${req.programme}, ${req.graduationYear}, ${req.campus}');
        _saved(1);
        return SaveUniversityStepResponse(nextStep: 2);
      })
      ..unary(PeopleService.usernameAvailable, (req, ctx) async => UsernameAvailableResponse(available: !takenUsernames.contains(req.username)))
      ..unary(PeopleService.setProfileImage, (req, ctx) async {
        _write('setProfileImage', '${req.kind} ${req.path}');
        return SetProfileImageResponse();
      })
      ..unary(PeopleService.saveProfileStep, (req, ctx) async {
        _write('saveProfileStep', '${req.username}, ${req.bio}');
        _saved(2);
        return SaveProfileStepResponse(nextStep: 3);
      })
      ..unary(PeopleService.saveGithubStep, (req, ctx) async {
        _write('saveGithubStep', req.choice);
        _saved(3);
        return SaveGithubStepResponse(nextStep: 4);
      })
      ..unary(PeopleService.saveSkillsStep, (req, ctx) async {
        _write('saveSkillsStep');
        _saved(4);
        return SaveSkillsStepResponse(nextStep: 5);
      })
      ..unary(PeopleService.saveLookingForStep, (req, ctx) async {
        _write('saveLookingForStep', '${req.lookingFor.join('+')}, ${req.recruiterVisible}');
        _saved(5);
        return SaveLookingForStepResponse(nextStep: 6);
      })
      ..unary(PeopleService.completeOnboarding, (req, ctx) async {
        _write('completeOnboarding');
        if (complete) account.gate['onboarding_complete'] = true;
        return CompleteOnboardingResponse(completed: complete);
      })
      ..unary(PeopleService.classmates, (req, ctx) async => ClassmatesResponse(people: classmates))
      ..unary(PeopleService.sendFriendRequest, (req, ctx) async {
        _write('sendFriendRequest', req.username);
        return SendFriendRequestResponse(requestId: 'r1', status: 'pending');
      })
      ..unary(WorkService.githubOverview, (req, ctx) async => github)
      ..unary(WorkService.mySkills, (req, ctx) async => MySkillsResponse(skills: skills, githubLogin: github.login))
      ..unary(
        WorkService.skillCatalogue,
        (req, ctx) async => SkillCatalogueResponse(
          skills: [
            for (final (id, name) in const [('react', 'React'), ('typescript', 'TypeScript'), ('python', 'Python'), ('flutter', 'Flutter'), ('postgresql', 'PostgreSQL')])
              if (req.skillIds.isEmpty || req.skillIds.contains(id)) SkillCatalogueResponse_Skill(id: id, name: name),
          ],
        ),
      )
      ..unary(WorkService.claimedSkills, (req, ctx) async => ClaimedSkillsResponse())
      ..unary(WorkService.setClaimedSkills, (req, ctx) async {
        _write('setClaimedSkills', req.skillIds.join('+'));
        return SetClaimedSkillsResponse(skillIds: req.skillIds);
      })
      ..unary(
        WorkService.browseVentures,
        (req, ctx) async => BrowseVenturesResponse(
          ventures: [
            for (final v in ventures)
              if (v.type == req.type) v,
          ],
        ),
      )
      ..unary(CredentialsService.recordWaiting, (req, ctx) async {
        if (gatedReads-- > 0) throw fakeRefusal('app', 'gate', values: ['onboarding:people']);
        return RecordWaitingResponse(count: waiting);
      })
      ..unary(CredentialsService.claimRecordEntries, (req, ctx) async {
        _write('claimRecordEntries');
        return ClaimRecordEntriesResponse(claimed: waiting);
      });
  }

  /// The app at the saved step.
  TestApp app({List<Override> overrides = const []}) => TestApp(
    store: FakeSessionStore(fakeSession(gate: {...account.gate})),
    account: account,
    api: register,
    overrides: overrides,
  );

  /// One screen on its own.
  List<Override> overrides() => signedIn(account.gate, api: register);
}

/// A gallery with one picture in it: a small orange square.
final pickedImage = pickImageProvider.overrideWithValue((kind) async => orangePng);

final orangePng = Uint8List.fromList(const [
  0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, 0x00, 0x00, 0x00, 0x0d, 0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, //
  0x08, 0x02, 0x00, 0x00, 0x00, 0x90, 0x77, 0x53, 0xde, 0x00, 0x00, 0x00, 0x0c, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9c, 0x63, 0xf8, 0x59, 0x2c, 0x06, //
  0x00, 0x03, 0xeb, 0x01, 0x83, 0xe2, 0x8c, 0x87, 0x0b, 0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4e, 0x44, 0xae, 0x42, 0x60, 0x82,
]);

final someClassmates = [
  PersonCard(userId: '1', username: 'bilal', fullName: 'Bilal Ahmed', department: 'Computer Science', graduationYear: 2027),
  PersonCard(userId: '2', username: 'sana', fullName: 'Sana Tariq', department: 'Computer Science', graduationYear: 2027),
];

final someVentures = [
  VentureSummary(
    id: 'v1',
    type: 'project',
    title: 'Campus Timetable Planner',
    summary: 'Reads the timetable PDF every department publishes and puts your classes in one calendar.',
    openSlots: 3,
    skillIds: ['react', 'typescript'],
    createdAt: '2026-12-20T10:00:00Z',
  ),
  VentureSummary(id: 'v2', type: 'startup', title: 'RideShare NUTECH', summary: 'Shared rides to campus.', openSlots: 1, skillIds: ['flutter'], createdAt: '2026-12-22T10:00:00Z'),
];
