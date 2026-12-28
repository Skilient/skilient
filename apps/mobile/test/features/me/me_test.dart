import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/core/fakes/fakes.dart';
import 'package:skilient/features/me/cv_data.dart';
import 'package:skilient/features/me/cv_screen.dart';
import 'package:skilient/features/me/me_screen.dart';
import 'package:skilient/features/me/record_data.dart';
import 'package:skilient/features/me/record_screen.dart';
import 'package:skilient/features/me/score_data.dart';
import 'package:skilient/features/me/score_screen.dart';
import 'package:skilient/features/me/shared/json_doc.dart';
import 'package:skilient/features/me/skills_data.dart';
import 'package:skilient/features/me/skills_screen.dart';
import 'package:skilient/gen/skilient/credentials/v1/credentials.connect.spec.dart' show CredentialsService;
import 'package:skilient/gen/skilient/credentials/v1/credentials.pb.dart';
import 'package:skilient/gen/skilient/people/v1/people.connect.spec.dart' show PeopleService;
import 'package:skilient/gen/skilient/people/v1/people.pb.dart' show ProfileCardsResponse, ProfileCardsResponse_Entry;
import 'package:skilient/gen/skilient/ranking/v1/ranking.connect.spec.dart' show RankingService;
import 'package:skilient/gen/skilient/ranking/v1/ranking.pb.dart';
import 'package:skilient/gen/skilient/work/v1/work.connect.spec.dart' show WorkService;
import 'package:skilient/gen/skilient/work/v1/work.pb.dart';

import 'support.dart';

const catalogue = {'typescript': ('TypeScript', 'language'), 'react': ('React', 'framework'), 'docker': ('Docker', 'tool'), 'python': ('Python', 'language')};

Json scoreDoc({Json? more}) => {
  'scored': true,
  'ranked': true,
  'tier': 'flare',
  'tier_met': 'flare',
  'total': 1284.4,
  'published_at': '2026-12-27T22:00:00Z',
  'computed_at': '2026-12-27T22:00:00Z',
  'held': false,
  'formula_version': 3,
  'last_week': {
    'week': '2026-12-20T19:00:00Z',
    'total': 1272,
    'components': {'work': 600, 'skills': 210, 'endorsements': 80, 'credentials': 0, 'record': 45, 'momentum': 220},
  },
  'names': {
    'skills': {'react': 'React'},
  },
  'evidence': {
    'ventures': [id(90)],
    'people': [id(91)],
    'record': [id(92)],
  },
  'components': {
    'work': {
      'points': 612,
      'ventures': [
        {'venture_id': id(90), 'creator': true, 'complexity': 1.25, 'share': 0.4, 'points': 592},
      ],
      'prs': {'count': 2, 'points': 20},
    },
    'skills': {
      'points': 210,
      'items': [
        {'skill_id': 'react', 'level': 3, 'points': 120},
        {'skill_id': 'typescript', 'level': 2, 'points': 90},
      ],
    },
    'endorsements': {
      'points': 80,
      'items': [
        {'endorser_id': id(91), 'skill_id': 'react', 'weight': 1.5, 'mutual': true, 'points': 80},
      ],
    },
    'credentials': {'points': 0, 'items': <Json>[]},
    'record': {
      'points': 50,
      'items': [
        {'id': id(92), 'points': 50},
      ],
      'societies': [
        {'raw': 70, 'points': 50},
      ],
    },
    'momentum': {
      'points': 220,
      'content': {'posts': <Json>[], 'points': 0},
      'consistency': {'weeks': 9, 'points': 90},
      'citizenship': {'joins': 1, 'confirmations': 4, 'points': 130},
      'decay': {'weeks': 0, 'factor': 1},
    },
  },
  'next': {
    'next': 'shine',
    'needs': [
      {'key': 'points', 'have': 1284.4, 'need': 2000},
      {'key': 'completed_ventures', 'have': 0, 'need': 1},
    ],
  },
  ...?more,
};

Json entry(int n, {String kind = 'attended', String title = 'Spring Hackathon', String status = 'sealed', Json? more}) => {
  'id': id(n),
  'kind': kind,
  'title': title,
  'issuer_type': 'society',
  'issuer_name': 'CS Society',
  'line': 'Checked in to 2 of 2 sessions',
  'occurred_on': '2026-11-14',
  'status': status,
  'code': status == 'pending' ? null : 'ENTRYCODE$n',
  'signed_at': status == 'sealed' ? '2026-11-15T10:00:00Z' : null,
  'hidden': false,
  'pinned': false,
  'academic_year': 2026,
  'mistake_open': false,
  'appealable': false,
  ...?more,
};

Json cvDoc({Json? more, Json? newest}) => {
  'settings': {'visibility': 'link'},
  'records': [
    {
      'id': id(60),
      'code': 'SAMPLECODE',
      'version': 2,
      'issued_at': '2026-12-01T00:30:00Z',
      'revoked_at': null,
      'snapshot': {
        'person': {'name': 'Ayesha Khan', 'university': 'National University of Technology', 'department': 'Computer Science', 'graduation_year': 2027, 'email': null},
        'standing': {'tier': 'flare', 'top_percent': 18},
        'sections': ['summary', 'projects', 'skills', 'activities', 'education'],
        'summary': 'Computer Science student with verified work in React and TypeScript across 2 team projects.',
        'projects': [
          {
            'title': 'Campus Timetable Planner',
            'type': 'project',
            'status': 'completed',
            'role': 'lead',
            'owner': true,
            'started': '2026-06',
            'completed': '2026-09',
            'team_size': 3,
            'skills': ['React', 'TypeScript'],
            'description': 'A timetable planner for students.',
            'highlights': ["Built the parser that reads every department's schedule"],
          },
        ],
        'skills': [
          {'name': 'TypeScript', 'category': 'language'},
          {'name': 'React', 'category': 'framework'},
        ],
        'activities': [
          {'label': 'General Secretary', 'issuer': 'CS Society', 'when': 'Sep 2025 – Jun 2026'},
        ],
        'education': {'university': 'National University of Technology', 'department': 'Computer Science', 'graduation_year': 2027},
      },
      ...?newest,
    },
    {'id': id(61), 'code': 'OLDERCODES', 'version': 1, 'issued_at': '2026-11-01T00:30:00Z', 'revoked_at': null},
  ],
  'links': [
    {'id': id(62), 'label': 'For Systems Ltd', 'expires_at': '2031-01-30T00:00:00Z', 'created_at': '2026-12-02T00:00:00Z', 'view_count': 4},
  ],
  'views': {'total': 9, 'last_30_days': 4},
  'tier': 'flare',
  'username': 'ayeshakhan',
  'rights': {'refresh_on_demand': false},
  ...?more,
};

class FakeMe {
  late final campus = FakeCampus(more: register);
  Json score = scoreDoc();
  Json cv = cvDoc();
  List<Json> entries = [
    entry(92, kind: 'office_bearer', title: 'General Secretary', more: {'line': 'Sep 2025 – Jun 2026', 'pinned': true}),
    entry(93),
    entry(
      94,
      title: 'Rust workshop',
      status: 'revoked',
      more: {'revoked_at': '2026-12-01T00:00:00Z', 'revoked_reason': 'Issued twice', 'revoked_category': 'issued_in_error', 'appealable': true},
    ),
  ];
  int waiting = 0;
  bool github = true;
  List<SkillLevel> skills = [
    SkillLevel(skillId: 'typescript', level: 2, activeDays: 40, lines: 5200, repos: 4, lastUsedAt: '2026-12-20T00:00:00Z', aiLines: 1300),
    SkillLevel(skillId: 'react', level: 4, activeDays: 60, hits: 44, repos: 5, lastUsedAt: '2026-12-21T00:00:00Z', peerVerified: true),
    SkillLevel(skillId: 'docker', level: 1, activeDays: 1, hits: 1, repos: 1),
  ];
  List<String> claimed = ['python'];

  void register(Api b) => b
    ..unary(RankingService.myScore, (req, ctx) async {
      campus.fail('myScore');
      return MyScoreResponse(scoreJson: jsonEncode(score));
    })
    ..unary(
      WorkService.ventureTitles,
      (req, ctx) async => VentureTitlesResponse(
        ventures: [VentureTitlesResponse_Entry(ventureId: id(90), title: 'Campus Timetable Planner')],
      ),
    )
    ..unary(
      PeopleService.profileCards,
      (req, ctx) async => ProfileCardsResponse(
        users: [ProfileCardsResponse_Entry(userId: id(91), fullName: 'Bilal Ahmed', username: 'bilal')],
      ),
    )
    ..unary(
      WorkService.skillCatalogue,
      (req, ctx) async => SkillCatalogueResponse(
        skills: [
          for (final MapEntry(key: skill, value: (name, category)) in catalogue.entries)
            if (req.skillIds.isEmpty || req.skillIds.contains(skill)) SkillCatalogueResponse_Skill(id: skill, name: name, category: category),
        ],
      ),
    )
    ..unary(WorkService.mySkills, (req, ctx) async => MySkillsResponse(skills: skills, heldCommits: 3))
    ..unary(WorkService.githubOverview, (req, ctx) async => GithubOverviewResponse(connected: github))
    ..unary(WorkService.claimedSkills, (req, ctx) async => ClaimedSkillsResponse(skillIds: claimed))
    ..unary(WorkService.setClaimedSkills, (req, ctx) async {
      campus.write('setClaimedSkills', req.skillIds.join('+'));
      claimed = [...req.skillIds];
      return SetClaimedSkillsResponse(skillIds: claimed);
    })
    ..unary(
      WorkService.skillEvidence,
      (req, ctx) async => SkillEvidenceResponse(
        proofs: [SkillEvidenceResponse_Proof(kind: 'pull_request', level: 3, title: 'Fix hydration', url: 'https://github.com/org/app/pull/7', occurredAt: '2026-12-10T00:00:00Z')],
        items: [
          SkillEvidenceResponse_Item(
            repoFullName: 'ayeshakhan/timetable',
            sha: 'first commit',
            detectors: ['lines', 'import'],
            lines: 120,
            paths: ['src/app.tsx'],
            occurredAt: '2026-12-09T00:00:00Z',
            status: 'counted',
            signed: true,
          ),
        ],
        total: 31,
      ),
    )
    ..unary(
      CredentialsService.myRecord,
      (req, ctx) async => MyRecordResponse(json: jsonEncode({'entries': entries, 'superseded': <Json>[], 'waiting': waiting, 'pins': 1, 'links': <Json>[]})),
    )
    ..unary(CredentialsService.setRecordDisplay, (req, ctx) async {
      campus.write('setRecordDisplay', '${req.entryId} pinned ${req.pinned}, hidden ${req.hidden}');
      entries = [
        for (final e in entries) e['id'] == req.entryId ? {...e, 'pinned': req.pinned, 'hidden': req.hidden} : e,
      ];
      return SetRecordDisplayResponse();
    })
    ..unary(CredentialsService.reportRecordMistake, (req, ctx) async {
      campus.write('reportRecordMistake', req.note);
      entries = [
        for (final e in entries) e['id'] == req.entryId ? {...e, 'mistake_open': true} : e,
      ];
      return ReportRecordMistakeResponse();
    })
    ..unary(CredentialsService.claimRecordEntries, (req, ctx) async {
      campus.write('claimRecordEntries');
      final claimed = waiting;
      waiting = 0;
      return ClaimRecordEntriesResponse(claimed: claimed);
    })
    ..unary(CredentialsService.createRecordShareLink, (req, ctx) async {
      campus.write('createRecordShareLink', '${req.label} ${req.days}');
      return CreateRecordShareLinkResponse(linkId: id(63), token: 'shown-once');
    })
    ..unary(CredentialsService.startClaimEmail, (req, ctx) async {
      campus.write('startClaimEmail', req.email);
      return StartClaimEmailResponse(challengeId: id(64));
    })
    ..unary(CredentialsService.confirmClaimEmail, (req, ctx) async {
      campus.write('confirmClaimEmail', '${req.challengeId} ${req.email} ${req.code}');
      return ConfirmClaimEmailResponse(claimed: 1);
    })
    ..unary(CredentialsService.myCv, (req, ctx) async => MyCvResponse(json: jsonEncode(cv)))
    ..unary(CredentialsService.issueCv, (req, ctx) async {
      campus.write('issueCv', req.action);
      cv = cvDoc();
      return IssueCvResponse(status: 'issued', code: 'SAMPLECODE');
    })
    ..unary(CredentialsService.createCvShareLink, (req, ctx) async {
      campus.write('createCvShareLink', '${req.label} ${req.days}');
      return CreateCvShareLinkResponse(linkId: id(65), token: 'shown-once');
    })
    ..unary(CredentialsService.revokeCvShareLink, (req, ctx) async {
      campus.write('revokeCvShareLink', req.linkId);
      cv = cvDoc(more: {'links': <Json>[]});
      return RevokeCvShareLinkResponse();
    });
}

void main() {
  Future<FakeMe> open(WidgetTester tester, Widget screen, {FakeMe? as, double height = 4000}) async {
    final me = as ?? FakeMe();
    await pumpScreen(tester, screen, overrides: me.campus.overrides, size: Size(390, height));
    await tester.pumpAndSettle();
    return me;
  }

  group('Me', () {
    testWidgets('leads everywhere, and says what opens the website', (tester) async {
      final me = FakeMe();
      final app = me.campus.app();
      for (final (row, page) in const [('Skills', '/me/skills'), ('Tickets', '/me/tickets'), ('Profile', '/profile/ayeshakhan')]) {
        await app.start(tester, at: '/me');
        await press(tester, row);
        expect(app.location, page);
      }
      await app.start(tester, at: '/me');
      await tester.dragUntilVisible(find.text('GitHub'), find.text('Tickets'), const Offset(0, -300));
      expect(find.text('Opens the website'), findsWidgets);
      await press(tester, 'GitHub');
      expect(me.campus.web.opened, ['/settings/github']);
    });

    testWidgets('its rows are there with no connection', (tester) async {
      final me = FakeMe();
      me.campus.failures['getShell'] = noConnection;
      await open(tester, const MeScreen(), as: me);
      expect(find.text("You're offline"), findsOneWidget);
      expect(find.text('Tickets'), findsOneWidget);
      expect(find.text('Profile'), findsNothing, reason: 'whose is not known');
    });
  });

  group('skills', () {
    test('the next step counts from what is there', () {
      MySkill skill(int level, String category, {int days = 0, int lines = 0, int hits = 0}) => MySkill(
        name: 'x',
        category: category,
        level: SkillLevel(skillId: 'x', level: level, activeDays: days, lines: lines, hits: hits),
      );
      expect(skill(1, 'language', days: 1, lines: 149).nextStep, startsWith('To reach L2, commit it on 2 more days (1 of 3) and write 1 more line of code (149 of 150).'));
      expect(skill(1, 'tool', days: 3, hits: 1).nextStep, startsWith('To reach L2, use it in 2 more commits (1 of 3).'));
      expect(skill(1, 'library', days: 3, hits: 3).nextStep, "You've met L2's rules; it updates at your next sync.");
      expect(skill(4, 'language').nextStep, isNull);
    });

    testWidgets('a skill opens its levels, counts and evidence', (tester) async {
      final me = await open(tester, const SkillsScreen());
      expect(find.textContaining('Some of your activity is being reviewed (3 commits).'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel("TypeScript, level 2: You've written this"));
      await tester.pumpAndSettle();
      expect(find.text('5,200'), findsOneWidget);
      expect(find.textContaining('25% of these lines were written with an AI coding agent.'), findsOneWidget);
      expect(find.text('120 lines of code, imported · src/app.tsx'), findsOneWidget);
      expect(find.text('Showing your latest 1 of 31 commits.'), findsOneWidget);
      await tester.tap(find.byTooltip('Open Pull request on GitHub'));
      expect(me.campus.web.opened, ['https://github.com/org/app/pull/7']);
    });

    testWidgets('claimed skills are added, and one that fails to save goes back', (tester) async {
      final me = await open(tester, const SkillsScreen());
      me.campus.failures['setClaimedSkills'] = noConnection;
      await tester.tap(find.bySemanticsLabel('Remove Python'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Remove Python'), findsOneWidget);
      me.campus.failures.clear();
      await tester.tap(find.bySemanticsLabel('Remove Python'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Remove Python'), findsNothing);
      await press(tester, 'Choose');
      await press(tester, 'Python');
      expect(me.campus.calls, ['setClaimedSkills', 'setClaimedSkills', 'setClaimedSkills python']);
    });
  });

  group('score', () {
    test("reads ranking's document in web's words", () {
      final s = readScore(scoreDoc(), const ScoreNames());
      expect(s.summary, 'This week: +12 since 21 Dec 2026. Updated 28 Dec 2026.');
      expect(s.needs, ['716 more points (1,284 of 2,000)', 'A completed venture']);
      expect(s.parts.map((p) => p.points), [612, 210, 80, 0, 50, 220]);
      expect(s.parts.first.lines.map((l) => l.label), ['A completed venture', "2 merged pull requests to other people's repositories"]);
      expect(s.parts[4].lines.last.label, "One society's entries are capped at 50 points");
      expect(s.parts.last.lines.last.label, 'Citizenship: 1 join request answered within 72 hours, 4 teammate entries confirmed');
    });

    test('says what is slowing it down', () {
      final s = readScore(
        scoreDoc(
          more: {
            'ranked': false,
            'tier_met': 'spark',
            'below_since': '2026-12-20T00:00:00Z',
            'held': true,
            'held_total': 1900,
            'components': {
              'momentum': {
                'decay': {'weeks': 2, 'factor': 0.8, 'inactive_days': 24, 'exam_days': 0},
              },
            },
          },
        ),
        const ScoreNames(),
      );
      expect(s.heldTotal, 1900);
      expect(s.notices, [
        "Momentum is down 20% after 24 inactive days. Post, log work or confirm a teammate's entry to restart the clock.",
        "You've been below Flare since 20 Dec 2026. If you're still below on 3 Jan 2027, your tier drops to Spark.",
        'Not ranked yet: log a contribution on a venture and ask a teammate to confirm it.',
      ]);
    });

    testWidgets('names the evidence and opens it', (tester) async {
      final me = await open(tester, const ScoreScreen());
      expect(find.text('Bilal Ahmed for React'), findsOneWidget);
      expect(find.text('Office bearer: General Secretary · CS Society'), findsNothing);
      expect(find.text('General Secretary · CS Society'), findsOneWidget);
      await press(tester, 'Campus Timetable Planner');
      expect(me.campus.web.opened, ['/ventures/${id(90)}']);
    });
  });

  group('the Record', () {
    test('names an entry once', () {
      String title(String kind, String title) => RecordEntry({'kind': kind, 'title': title}).title;
      expect(title('attended', 'Spring Hackathon'), 'Attended: Spring Hackathon');
      expect(title('attended', 'Attended Spring Hackathon'), 'Attended Spring Hackathon');
      expect(academicYearLabel(2026), '2026–27');
      expect(academicYearLabel(2099), '2099–00');
    });

    testWidgets('an entry is hidden, and stays shown when that fails', (tester) async {
      final me = await open(tester, const RecordScreen());
      await press(tester, 'Attended: Spring Hackathon');
      me.campus.failures['setRecordDisplay'] = noConnection;
      await press(tester, 'Show on your profile');
      expect(tester.widgetList<Switch>(find.byType(Switch)).first.value, isTrue);
      me.campus.failures.clear();
      await press(tester, 'Show on your profile');
      expect(me.campus.calls.last, 'setRecordDisplay ${id(93)} pinned false, hidden true');
      expect(tester.widgetList<Switch>(find.byType(Switch)).first.value, isFalse);
      expect(find.text('Hidden from your profile'), findsOneWidget);
      expect(find.text('Show it on your profile first'), findsOneWidget);
    });

    testWidgets('a mistake is reported with a note', (tester) async {
      final me = await open(tester, const RecordScreen());
      await press(tester, 'Attended: Spring Hackathon');
      await press(tester, 'Report a mistake');
      await tester.enterText(field('What is wrong?'), 'Wrong');
      await press(tester, 'Send to the society');
      expect(find.text('Say what is wrong in at least 10 characters.'), findsOneWidget);
      await tester.enterText(field('What is wrong?'), 'I won second place, not third.');
      await press(tester, 'Send to the society');
      expect(me.campus.calls, ['reportRecordMistake I won second place, not third.']);
      expect(find.textContaining('Mistake reported.'), findsOneWidget);
    });

    testWidgets('a share link is shown once, to copy or share', (tester) async {
      final me = await open(tester, const RecordScreen());
      await tester.enterText(field('Label (optional)'), 'Scholarship');
      await press(tester, '7 days');
      await press(tester, 'Make a share link');
      expect(me.campus.calls, ['createRecordShareLink Scholarship 7']);
      await press(tester, 'Share');
      expect(me.campus.shared.single, endsWith('/record/ayeshakhan?t=shown-once'));
    });

    testWidgets('certificates waiting are claimed, here and for another email', (tester) async {
      final me = await open(tester, const RecordScreen(), as: FakeMe()..waiting = 2);
      expect(find.text('You have 2 certificates waiting'), findsOneWidget);
      await press(tester, 'Claim');
      expect(find.text('You have 2 certificates waiting'), findsNothing);

      await press(tester, 'Verify another email');
      await tester.enterText(field('Email used at the event'), 'ayesha');
      await press(tester, 'Send 6-digit code');
      expect(find.text('Enter a valid email address.'), findsOneWidget);
      await tester.enterText(field('Email used at the event'), ' Ayesha@Example.com');
      await press(tester, 'Send 6-digit code');
      me.campus.failures['confirmClaimEmail'] = fakeRefusal('credentials', 'claim_code_wrong');
      await tester.enterText(find.byType(TextField).last, '111111');
      await tester.pumpAndSettle();
      expect(find.text("That code doesn't match."), findsOneWidget);
      me.campus.failures.clear();
      await tester.enterText(find.byType(TextField).last, '222222');
      await tester.pumpAndSettle();
      expect(me.campus.calls, containsAllInOrder(['claimRecordEntries', 'startClaimEmail ayesha@example.com', 'confirmClaimEmail ${id(64)} ayesha@example.com 222222']));
      expect(find.textContaining('1 certificate added to your Record.'), findsOneWidget);
    });

    testWidgets('a revoked entry says why, and is appealed on the website', (tester) async {
      final me = await open(tester, const RecordScreen());
      await press(tester, 'Attended: Rust workshop');
      expect(find.text('Issued in error · 1 Dec 2026: Issued twice'), findsOneWidget);
      await press(tester, 'Appeal on the website');
      expect(me.campus.web.opened, ['/appeals']);
    });
  });

  group('the CV', () {
    test("reads as web's document does", () {
      final cv = MyCv(cvDoc());
      final paper = CvPaperText(cv.latest, Uri.parse('https://skilient.com'));
      expect(paper.about, 'Computer Science · National University of Technology · Batch of 2027');
      expect(paper.standing, 'Flare tier on Skilient · Top 18% of students');
      expect(paper.sections.map((s) => s.heading), ['Summary', 'Projects', 'Skills', 'Leadership and activities', 'Education']);
      expect(paper.sections[1].projects.single.meta, 'Creator, Team lead · Project · Team of 3');
      expect(paper.sections[1].projects.single.dates, 'Jun 2026 – Sep 2026');
      expect(paper.sections[2].lines, [(strong: 'Languages:', text: ' TypeScript'), (strong: 'Frameworks and libraries:', text: ' React')]);
      expect(paper.issued, 'Verified CV issued by Skilient on 1 Dec 2026. Code SAMPL-ECODE.');
      expect(paper.verifyUrl, 'https://skilient.com/verify/SAMPLECODE');
      expect(cvDate('2026-09-05'), '5 Sep 2026');
      expect(nextRefreshLabel(DateTime.utc(2026, 12, 31, 20)), '1 February', reason: 'already January in Pakistan');
    });

    testWidgets('the first visit issues it', (tester) async {
      final me = await open(tester, const CvScreen(), as: FakeMe()..cv = {'records': <Json>[], 'links': <Json>[]});
      expect(me.campus.calls, ['issueCv ensure']);
      expect(find.text('Ayesha Khan'), findsOneWidget);
    });

    testWidgets('someone who may not have one is told why', (tester) async {
      final me = FakeMe()..cv = const {};
      me.campus.failures['issueCv'] = fakeRefusal('credentials', 'cv_students_only');
      await open(tester, const CvScreen(), as: me);
      expect(find.text('Your CV starts after onboarding'), findsOneWidget);
    });

    testWidgets('a link with no expiry is made, and one is taken back', (tester) async {
      final me = await open(tester, const CvScreen());
      await press(tester, 'No expiry');
      await press(tester, 'Make a share link');
      expect(me.campus.calls, ['createCvShareLink  0']);
      expect(find.textContaining('/cv/ayeshakhan?t=shown-once'), findsOneWidget);
      await press(tester, 'Revoke');
      await press(tester, 'Revoke link');
      expect(me.campus.calls.last, 'revokeCvShareLink ${id(62)}');
      expect(find.text('No share links yet.'), findsOneWidget);
      expect(find.textContaining('shown-once'), findsNothing);
    });

    testWidgets('Raw has one link', (tester) async {
      await open(tester, const CvScreen(), as: FakeMe()..cv = cvDoc(more: {'tier': 'raw'}));
      expect(find.textContaining('You have 1 active share link, the limit at Raw.'), findsOneWidget);
      expect(find.text('Make a share link'), findsNothing);
    });

    testWidgets('one revoked by its owner is issued again', (tester) async {
      final me = await open(tester, const CvScreen(), as: FakeMe()..cv = cvDoc(newest: {'revoked_at': '2026-12-10T00:00:00Z', 'revoked_reason': 'owner', 'snapshot': null}));
      expect(find.textContaining('revoked by you 10 Dec 2026'), findsOneWidget);
      await press(tester, 'Issue under a new code');
      expect(me.campus.calls, ['issueCv reissue']);
      expect(find.text('Ayesha Khan'), findsOneWidget);
    });
  });

  pageTests('Me', 'me', () => const MeScreen(), campus: () => FakeMe().campus, height: 1500);
  pageTests('skills', 'skills', () => const SkillsScreen(), campus: () => FakeMe().campus, height: 1100);
  pageTests(
    'no skills yet',
    'skills_empty',
    () => const SkillsScreen(),
    campus: () =>
        (FakeMe()
              ..skills = []
              ..claimed = []
              ..github = false)
            .campus,
  );
  pageTests('a skill', 'skill', () => const SkillsScreen(), campus: () => FakeMe().campus, height: 1300, then: (tester) => tester.tap(find.text('React').first));
  pageTests('the score', 'score', () => const ScoreScreen(), campus: () => FakeMe().campus, height: 2900);
  pageTests('no score yet', 'score_empty', () => const ScoreScreen(), campus: () => (FakeMe()..score = {'scored': false}).campus);
  pageTests('the Record', 'record', () => const RecordScreen(), campus: () => FakeMe().campus, height: 1800);
  pageTests('an empty Record', 'record_empty', () => const RecordScreen(), campus: () => (FakeMe()..entries = []).campus);
  pageTests(
    'a Record entry',
    'record_entry',
    () => const RecordScreen(),
    campus: () => FakeMe().campus,
    height: 1000,
    then: (tester) => tester.tap(find.text('Attended: Spring Hackathon')),
  );
  pageTests('the CV', 'cv', () => const CvScreen(), campus: () => FakeMe().campus, height: 2200);
}
