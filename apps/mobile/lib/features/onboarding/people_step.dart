import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/auth/widgets/auth_fields.dart';
import 'package:skilient/features/onboarding/onboarding_state.dart';
import 'package:skilient/features/onboarding/widgets/wizard_frame.dart';
import 'package:skilient/gen/skilient/people/v1/people.pb.dart' show ClassmatesRequest, CompleteOnboardingRequest, PersonCard, SendFriendRequestRequest;
import 'package:skilient/gen/skilient/work/v1/work.pb.dart' show BrowseVenturesRequest, SkillCatalogueRequest, VentureSummary;
import 'package:skilient/providers.dart';

/// People in the student's department and batch (web's `getClassmates`).
final classmatesProvider = FutureProvider.autoDispose<List<PersonCard>>((ref) async => (await ref.watch(apiClientProvider).people.classmates(ClassmatesRequest(limit: 12))).people);

typedef OpenVenture = ({String title, bool startup, String summary, int openSlots, List<String> skills});

/// Up to four ventures with open places, at the student's university or, when it has none, anywhere.
final openVenturesProvider = FutureProvider.autoDispose<List<OpenVenture>>((ref) async {
  final api = ref.watch(apiClientProvider);
  Future<List<VentureSummary>> browse(String type, {required bool mine}) async {
    try {
      return (await api.work.browseVentures(BrowseVenturesRequest(type: type, status: 'recruiting', openRoles: true, myUniversity: mine, limit: 20))).ventures;
    } on Object {
      // This list is a preview: without it the step still works.
      return const [];
    }
  }

  Future<List<VentureSummary>> both({required bool mine}) async => [
    for (final list in await Future.wait([browse('project', mine: mine), browse('startup', mine: mine)])) ...list,
  ];
  var ventures = await both(mine: true);
  if (ventures.isEmpty) ventures = await both(mine: false);
  ventures.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  final shown = ventures.take(4).toList();
  if (shown.isEmpty) return const [];
  final skills = await api.work.skillCatalogue(SkillCatalogueRequest(skillIds: {for (final v in shown) ...v.skillIds}));
  final skillNames = {for (final s in skills.skills) s.id: s.name};
  return [
    for (final v in shown)
      (title: v.title, startup: v.type == 'startup', summary: v.summary, openSlots: v.openSlots, skills: [for (final id in v.skillIds.take(4)) ?skillNames[id]]),
  ];
});

/// Step 6: classmates to add and ventures to look at, then Finish.
class PeopleStep extends ConsumerStatefulWidget {
  const PeopleStep({super.key, required this.data});

  final OnboardingData data;

  @override
  ConsumerState<PeopleStep> createState() => _PeopleStepState();
}

class _PeopleStepState extends ConsumerState<PeopleStep> with Submits, SavesStep {
  static const _incomplete = ApiFailure(
    kind: FailureKind.refused,
    service: 'people',
    reason: 'incomplete',
    message: 'A few details are still missing: your username, department and batch. Go back and fill them in.',
  );

  Future<void> _finish() async {
    final api = ref.read(apiClientProvider);
    final auth = ref.read(authRepositoryProvider);
    final router = GoRouter.of(context);
    final action = UserAction();
    await submit(() async {
      try {
        if (!(await api.people.completeOnboarding(CompleteOnboardingRequest(), headers: action.headers)).completed) throw _incomplete;
      } catch (error) {
        if (ApiFailure.from(error).reason != 'already_onboarded') rethrow;
      }
      // The router leaves this page by itself once the gate opens; `next` makes it the welcome, not Home.
      router.go('/onboarding/people?next=%2Fonboarding%2Fdone');
      await auth.refreshGate();
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = context.skText;
    final university = widget.data.universities.where((u) => u.id == widget.data.form.universityId).firstOrNull?.name;
    return WizardFrame(
      step: 6,
      title: 'Find your people',
      why: "So your feed isn't empty.",
      problem: problem,
      busy: busy,
      actions: [
        Text('Nothing here is required: you can add people any time from Friends.', textAlign: TextAlign.center, style: text.bodySm),
        const SizedBox(height: 10),
        SkButton(label: 'Finish', expand: true, loading: busy, onPressed: _finish),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: Text('Classmates on Skilient', style: text.h3)),
          const SizedBox(height: 12),
          SkAsync(
            value: ref.watch(classmatesProvider),
            onRetry: () => ref.invalidate(classmatesProvider),
            loading: (_) => const SkSkeleton(height: 160, radius: SkRadii.card),
            builder: (context, people) => people.isEmpty
                ? const SkCard(
                    child: SkEmpty(
                      icon: Ph.usersThree,
                      title: "You're early",
                      description: 'Nobody from your department and batch has joined yet. Invite them: the more of you here, the better your feed.',
                    ),
                  )
                : SkCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: Column(
                      children: [
                        for (final (i, person) in people.indexed) ...[if (i > 0) const Divider(), _Classmate(person)],
                      ],
                    ),
                  ),
          ),
          const SizedBox(height: 28),
          Semantics(header: true, child: Text('Open ventures${university == null ? '' : ' at $university'}', style: text.h3)),
          const SizedBox(height: 12),
          SkAsync(
            value: ref.watch(openVenturesProvider),
            onRetry: () => ref.invalidate(openVenturesProvider),
            loading: (_) => const SkSkeleton(height: 110, radius: SkRadii.card),
            builder: (context, ventures) => ventures.isEmpty
                ? Text('No open ventures yet. Ventures are projects you build with others, and finished ones count most toward your rank.', style: text.bodySm)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, v) in ventures.indexed) ...[if (i > 0) const SizedBox(height: 10), _VentureTile(v)],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _Classmate extends ConsumerStatefulWidget {
  const _Classmate(this.person);

  final PersonCard person;

  @override
  ConsumerState<_Classmate> createState() => _ClassmateState();
}

class _ClassmateState extends ConsumerState<_Classmate> with Submits {
  /// What the request came to: pending, or accepted when they had already asked.
  String? _status;
  final _action = UserAction();

  static String _whyNot(Object error) {
    final failure = ApiFailure.from(error);
    return failure.reason == 'gate' ? 'Finish setting up first, then add them from Friends.' : failure.message;
  }

  Future<void> _add() async {
    final people = ref.read(apiClientProvider).people;
    String? status;
    if (await submit(() async => status = (await people.sendFriendRequest(SendFriendRequestRequest(username: widget.person.username), headers: _action.headers)).status)) {
      setState(() => _status = status == 'accepted' ? 'accepted' : 'pending');
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.person;
    final text = context.skText;
    final study = [if (p.department.isNotEmpty) p.department, if (p.graduationYear > 0) 'Batch of ${p.graduationYear}'].join(' · ');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SkAvatar(name: p.fullName, imageUrl: ref.watch(appConfigProvider)?.imageUrl('avatars', p.avatarPath), decorative: true),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.fullName, style: text.h4),
                    if (study.isNotEmpty) Text(study, style: text.bodySm),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (_status == null)
                SkIconButton(icon: Ph.userPlus, label: 'Add friend: ${p.fullName}', onPressed: busy ? null : _add)
              else
                Semantics(liveRegion: true, child: SkTag(_status == 'accepted' ? 'Friends' : 'Requested', icon: Ph.check)),
            ],
          ),
          if (problem != null)
            Semantics(
              liveRegion: true,
              child: Text(_whyNot(problem!), style: text.bodySm.copyWith(color: context.sk.textError)),
            ),
        ],
      ),
    );
  }
}

class _VentureTile extends StatelessWidget {
  const _VentureTile(this.venture);

  final OpenVenture venture;

  @override
  Widget build(BuildContext context) {
    final v = venture;
    final text = context.skText;
    return SkCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(v.title, style: text.h4),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              SkTag(v.startup ? 'Startup' : 'Project'),
              SkTag('${v.openSlots} open ${v.openSlots == 1 ? 'place' : 'places'}', color: context.sk.textPrimary),
            ],
          ),
          if (v.summary.isNotEmpty) ...[const SizedBox(height: 8), Text(v.summary, maxLines: 2, overflow: TextOverflow.ellipsis, style: text.bodySm)],
          if (v.skills.isNotEmpty) ...[const SizedBox(height: 6), Text(v.skills.join(' · '), style: text.caption)],
        ],
      ),
    );
  }
}
