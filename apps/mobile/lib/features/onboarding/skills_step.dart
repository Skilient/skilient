import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/auth/widgets/auth_fields.dart';
import 'package:skilient/features/onboarding/onboarding_options.dart';
import 'package:skilient/features/onboarding/widgets/wizard_frame.dart';
import 'package:skilient/gen/skilient/people/v1/people.pb.dart' show SaveSkillsStepRequest;
import 'package:skilient/gen/skilient/work/v1/work.pb.dart' show ClaimedSkillsRequest, MySkillsRequest, SetClaimedSkillsRequest, SkillCatalogueRequest;
import 'package:skilient/providers.dart';

typedef SkillName = ({String id, String name});
typedef SkillsData = ({List<({String name, int level})> verified, bool githubConnected, List<SkillName> options});

/// What GitHub has shown so far, strongest first, and the skills a student may add themself.
final onboardingSkillsProvider = FutureProvider.autoDispose<SkillsData>((ref) async {
  final work = ref.watch(apiClientProvider).work;
  final (mine, catalogue) = await (work.mySkills(MySkillsRequest()), work.skillCatalogue(SkillCatalogueRequest())).wait;
  final names = {for (final s in catalogue.skills) s.id: s.name};
  final verified = [
    for (final s in mine.skills)
      if (names[s.skillId] case final name?) (name: name, level: s.level),
  ]..sort((a, b) => a.level != b.level ? b.level - a.level : a.name.compareTo(b.name));
  final held = {for (final s in mine.skills) s.skillId};
  return (
    verified: verified,
    githubConnected: mine.githubLogin.isNotEmpty,
    options: [
      for (final MapEntry(key: id, value: name) in names.entries)
        if (!held.contains(id)) (id: id, name: name),
    ]..sort((a, b) => a.name.compareTo(b.name)),
  );
});

/// The skills the student has added themself. Kept while the wizard is open, so Back loses nothing.
final claimedSkillsProvider = AsyncNotifierProvider<ClaimedSkills, List<String>>(ClaimedSkills.new);

class ClaimedSkills extends AsyncNotifier<List<String>> {
  @override
  Future<List<String>> build() async {
    ref.watch(viewerIdProvider);
    return [...(await ref.watch(apiClientProvider).work.claimedSkills(ClaimedSkillsRequest())).skillIds];
  }

  void set(List<String> ids) => state = AsyncData(ids);
}

/// Step 4: what the code already shows, and up to ten skills to claim.
class SkillsStep extends ConsumerStatefulWidget {
  const SkillsStep({super.key});

  @override
  ConsumerState<SkillsStep> createState() => _SkillsStepState();
}

class _SkillsStepState extends ConsumerState<SkillsStep> with Submits, SavesStep {
  Future<void> _save() {
    final api = ref.read(apiClientProvider);
    final claimed = ref.read(claimedSkillsProvider).value;
    final (claim, step) = (UserAction(), UserAction());
    return saveStep(4, () async {
      // Unknown means the list never loaded: leave what is saved alone.
      if (claimed != null) await api.work.setClaimedSkills(SetClaimedSkillsRequest(skillIds: claimed), headers: claim.headers);
      await api.people.saveSkillsStep(SaveSkillsStepRequest(), headers: step.headers);
    });
  }

  @override
  Widget build(BuildContext context) {
    final skills = ref.watch(onboardingSkillsProvider);
    final claimed = ref.watch(claimedSkillsProvider);
    return WizardFrame(
      step: 4,
      title: 'See how proof works',
      why: 'Every skill here carries a level and the evidence behind it, from day one.',
      problem: problem,
      busy: busy,
      actions: [SkButton(label: 'Continue', expand: true, loading: busy, onPressed: _save)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Every skill on Skilient comes with proof (L1 in repos up to L4 vouched for). Teammates can raise your level by confirming your work. Self-added skills stay private and earn no points until verified.',
            style: context.skText.body.copyWith(color: context.sk.textSecondary),
          ),
          const SizedBox(height: 20),
          SkAsync(
            value: skills,
            onRetry: () {
              ref.invalidate(onboardingSkillsProvider);
              if (claimed.hasError) ref.invalidate(claimedSkillsProvider);
            },
            loading: (_) => const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkSkeleton(height: 120, radius: SkRadii.card),
                SizedBox(height: 20),
                SkSkeleton(width: 220),
                SizedBox(height: 10),
                SkSkeleton(height: 52, radius: SkRadii.md),
              ],
            ),
            builder: (context, data) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Found(data),
                if (claimed.value case final ids?) ...[
                  const SizedBox(height: 24),
                  _ClaimPicker(options: data.options, value: ids, onChanged: ref.read(claimedSkillsProvider.notifier).set),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Found extends StatelessWidget {
  const _Found(this.data);

  final SkillsData data;

  @override
  Widget build(BuildContext context) {
    final text = context.skText;
    // Web shows the twelve strongest.
    final shown = data.verified.take(12).toList();
    if (shown.isEmpty) {
      return SkCard(
        child: SkEmpty(
          icon: Ph.sparkle,
          title: data.githubConnected ? 'Reading your repositories' : 'No skills detected yet',
          description: data.githubConnected
              ? 'Your code is being read now. Verified skills appear on your profile with their level, usually within a few minutes.'
              : 'Connect GitHub and your verified skills appear here with their level and how to improve them.',
        ),
      );
    }
    return SkCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Found in your code so far: ${shown.length} ${shown.length == 1 ? 'skill' : 'skills'}', style: text.h4),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final s in shown) SkTag('${s.name} · L${s.level}', icon: Ph.sealCheck, color: context.sk.textPrimary)],
          ),
          const SizedBox(height: 12),
          Text('More appear as the rest of your repositories are read. Each one shows how to raise its level.', style: text.bodySm),
        ],
      ),
    );
  }
}

/// Type to filter, press a match to add it, press an added one to take it off (web's `SkillPicker`).
class _ClaimPicker extends StatefulWidget {
  const _ClaimPicker({required this.options, required this.value, required this.onChanged});

  final List<SkillName> options;
  final List<String> value;
  final ValueChanged<List<String>> onChanged;

  @override
  State<_ClaimPicker> createState() => _ClaimPickerState();
}

class _ClaimPickerState extends State<_ClaimPicker> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _add(String id) {
    _query.clear();
    widget.onChanged([...widget.value, id]);
  }

  @override
  Widget build(BuildContext context) {
    final names = {for (final o in widget.options) o.id: o.name};
    final q = _query.text.trim().toLowerCase();
    final full = widget.value.length >= claimedSkillsMax;
    final matches = q.isEmpty || full ? const <SkillName>[] : widget.options.where((o) => !widget.value.contains(o.id) && o.name.toLowerCase().contains(q)).take(8).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SkField(
          label: 'Add a skill you have (optional, shown as claimed)',
          controller: _query,
          enabled: !full,
          hint: full ? 'Up to $claimedSkillsMax' : 'Type a skill, e.g. React',
          help: full ? "You've picked the most ($claimedSkillsMax). Remove one to change." : 'Pick up to $claimedSkillsMax.',
          onChanged: (_) => setState(() {}),
        ),
        if (matches.isNotEmpty)
          Wrap(
            spacing: 8,
            children: [for (final m in matches) SkChoice(label: 'Add ${m.name}', icon: Ph.plus, selected: false, onChanged: (_) => _add(m.id))],
          )
        else if (q.isNotEmpty && !full)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text('No skill matches "${_query.text.trim()}".', style: context.skText.bodySm),
          ),
        if (widget.value.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final id in widget.value)
                Semantics(
                  hint: 'Removes it',
                  child: SkChoice(
                    label: names[id] ?? id,
                    icon: Ph.x,
                    selected: true,
                    onChanged: (_) => widget.onChanged([
                      for (final v in widget.value)
                        if (v != id) v,
                    ]),
                  ),
                ),
            ],
          ),
        ],
        const SizedBox(height: 8),
        Text('Private to you until verified by GitHub or a teammate.', style: context.skText.caption),
      ],
    );
  }
}
