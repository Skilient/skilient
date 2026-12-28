import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/auth/widgets/auth_fields.dart' show PickField, Submits;
import 'package:skilient/features/explore/explore_data.dart' show skillCatalogueProvider;
import 'package:skilient/features/me/shared/parts.dart';
import 'package:skilient/features/me/skills_data.dart';
import 'package:skilient/features/onboarding/onboarding_options.dart' show claimedSkillsMax;
import 'package:skilient/gen/skilient/work/v1/work.pb.dart';
import 'package:skilient/providers.dart';
import 'package:skilient/shared/time.dart';

/// /me/skills: every skill with its level, and what each one rests on.
class SkillsScreen extends ConsumerWidget {
  const SkillsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListPage(
    title: 'Your skills',
    onRefresh: () {
      ref
        ..invalidate(mySkillsProvider)
        ..invalidate(claimedSkillsProvider);
      return settled(ref.read(mySkillsProvider.future));
    },
    children: [
      Text('Levels come from your own work, never from what you say. Open a skill to see its evidence and next step.', style: context.skText.bodySm),
      const SizedBox(height: 6),
      Text('L1 in your repos · L2 authored code · L3 corroborated · L4 vouched for by a teammate', style: context.skText.caption),
      const SizedBox(height: 14),
      SkAsync(
        value: ref.watch(mySkillsProvider),
        onRetry: () => ref.invalidate(mySkillsProvider),
        loading: (_) => const BlocksLoading([56, 120, 120]),
        builder: (context, mine) => _Skills(mine),
      ),
      const _Claimed(),
    ],
  );
}

class _Skills extends StatelessWidget {
  const _Skills(this.mine);

  final MySkills mine;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (!mine.connected) ...[
        const Notice(
          "You haven't connected GitHub, so no skills can be detected from your code.",
          icon: Ph.githubLogo,
          action: WebButton('Connect GitHub', path: '/settings/github'),
        ),
        const SizedBox(height: 14),
      ],
      if (mine.held > 0) ...[
        Notice(
          "Some of your activity is being reviewed (${plural(mine.held, 'commit')}). It counts toward your skills once a reviewer has looked at it, usually within 72 hours. You don't need to do anything.",
          icon: Ph.clock,
        ),
        const SizedBox(height: 14),
      ],
      if (mine.skills.isEmpty)
        SkEmpty(
          icon: Ph.sparkle,
          title: mine.syncing ? 'Reading your repositories' : 'No verified skills yet',
          description: mine.syncing
              ? 'Your first skills usually appear within a few minutes. You can leave this page.'
              : mine.connected
              ? "Skills appear once your commits, merged pull requests or a teammate's confirmation show them."
              : 'Connect GitHub and Skilient reads your own commits to find your skills and their levels. Nobody sees your code.',
        ),
      for (final MapEntry(key: category, value: label) in skillCategories.entries)
        if ([
              for (final s in mine.skills)
                if (s.category == category) s,
            ]
            case final skills when skills.isNotEmpty) ...[
          Heading(label, top: 12),
          RowsCard(children: [for (final skill in skills) _SkillRow(skill)]),
          const SizedBox(height: 8),
        ],
    ],
  );
}

class _SkillRow extends StatelessWidget {
  const _SkillRow(this.skill);

  final MySkill skill;

  @override
  Widget build(BuildContext context) {
    final info = skillLevels[skill.at.clamp(1, 4)]!;
    return Semantics(
      container: true,
      button: true,
      label: '${skill.name}, level ${skill.at}: ${info.own}${skill.level.peerVerified ? ', peer-verified' : ''}',
      excludeSemantics: true,
      onTap: () => _open(context),
      child: InkWell(
        onTap: () => _open(context),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                LevelIcon(skill.at),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(skill.name, style: context.skText.h4.copyWith(fontSize: 16)),
                      Text(info.own, style: context.skText.bodySm.copyWith(height: 1.3)),
                    ],
                  ),
                ),
                if (skill.level.peerVerified) ...[Icon(Ph.checkCircleFill, size: 18, color: context.sk.verified), const SizedBox(width: 8)],
                Text('L${skill.at}', style: context.skText.mono.copyWith(fontSize: 15, color: context.sk.textPrimary)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _open(BuildContext context) => showSkSheet<void>(context, title: skill.name, builder: (context) => SkillDetails(skill));
}

/// One icon per level, so it never rests on colour alone.
class LevelIcon extends StatelessWidget {
  const LevelIcon(this.level, {super.key, this.size = 20});

  final int level;
  final double size;

  @override
  Widget build(BuildContext context) => Icon(
    switch (level) {
      <= 0 => Ph.lockSimple,
      1 => Ph.folderSimple,
      2 => Ph.code,
      3 => Ph.usersThreeFill,
      _ => Ph.sealCheckFill,
    },
    size: size,
    color: level >= 3 ? context.sk.verified : context.sk.textSecondary,
  );
}

/// The skill drawer: the four levels, the counts, the next step and the evidence.
class SkillDetails extends ConsumerWidget {
  const SkillDetails(this.skill, {super.key});

  final MySkill skill;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.skText;
    final l = skill.level;
    final used = parseTime(l.lastUsedAt);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('${skill.categoryName} · L${skill.at} ${skillLevels[skill.at.clamp(1, 4)]!.name}${used == null ? '' : ' · last used ${dayLabel(used)}'}', style: text.bodySm),
        const SizedBox(height: 14),
        for (final MapEntry(key: level, value: info) in skillLevels.entries) _LevelStep(level: level, info: info, at: skill.at),
        if (l.peerVerified) ...[const SizedBox(height: 8), Notice('Peer-verified: at least two teammates endorsed you for ${skill.name}.', icon: Ph.checkCircle)],
        const SizedBox(height: 12),
        TilePair(
          StatTile(label: 'Active days', value: grouped(l.activeDays)),
          skill.category == 'language'
              ? StatTile(label: 'Lines of code', value: grouped(l.lines))
              : StatTile(label: skill.category == 'framework' || skill.category == 'library' ? 'Imports' : 'Uses', value: grouped(l.hits)),
        ),
        const SizedBox(height: 8),
        Text(
          [
            'In ${plural(l.repos, 'repository', 'repositories')}.',
            if (l.aiLines > 0 && l.lines > 0) '${((l.aiLines < l.lines ? l.aiLines : l.lines) / l.lines * 100).round()}% of these lines were written with an AI coding agent.',
          ].join(' '),
          style: text.bodySm,
        ),
        if (skill.nextStep case final step?) ...[const SizedBox(height: 12), Notice(step, icon: Ph.arrowUp)],
        const Heading('Evidence'),
        SkAsync(
          value: ref.watch(skillEvidenceProvider(skill.id)),
          onRetry: () => ref.invalidate(skillEvidenceProvider(skill.id)),
          loading: (_) => const BlocksLoading([48, 48, 48]),
          builder: (context, evidence) => _Evidence(evidence),
        ),
      ],
    );
  }
}

class _LevelStep extends StatelessWidget {
  const _LevelStep({required this.level, required this.info, required this.at});

  final int level, at;
  final LevelInfo info;

  @override
  Widget build(BuildContext context) {
    final t = context.sk;
    final text = context.skText;
    final state = level == at ? 'Current' : (level < at ? 'Reached' : 'Not yet');
    return MergeSemantics(
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(SkRadii.md),
          color: level == at ? t.selectedBg : null,
          border: Border.all(color: level == at ? t.selectedBorder : t.borderDefault),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LevelIcon(level),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('L$level ${info.name}', style: text.label.copyWith(fontSize: 14)),
                  Text(info.rule, style: text.bodySm),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(state, style: text.caption),
          ],
        ),
      ),
    );
  }
}

class _Evidence extends ConsumerWidget {
  const _Evidence(this.evidence);

  final SkillEvidenceResponse evidence;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.skText;
    if (evidence.items.isEmpty && evidence.proofs.isEmpty) {
      return Text("Found in your repositories' languages; none of your own commits touch it yet.", style: text.bodySm);
    }
    void open(String url) => ref.read(webOpenerProvider).openExternal(Uri.parse(url));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final p in evidence.proofs)
          _EvidenceRow(
            title: proofLabels[p.kind] ?? p.kind,
            when: p.occurredAt,
            detail: [if (p.kind != 'code_check' && p.title.isNotEmpty) p.title, if (p.detail.isNotEmpty) p.detail].join(': '),
            onOpen: p.url.isEmpty ? null : () => open(p.url),
          ),
        if (evidence.items.isNotEmpty && evidence.proofs.isNotEmpty) const Heading('Your commits', top: 14),
        for (final i in evidence.items)
          _EvidenceRow(
            title: i.repoFullName.isEmpty ? 'A commit' : i.repoFullName,
            when: i.occurredAt,
            detail: [
              foundBy(i),
              if (i.paths.isNotEmpty) i.paths.take(3).join(', '),
              if (i.status == 'excluded' && i.exclusion.isNotEmpty) exclusions[i.exclusion] ?? i.exclusion,
            ].join(' · '),
            tags: [
              if (i.signed) const SkTag('Signed'),
              if (i.aiAgent.isNotEmpty) SkTag('AI-assisted (${agentName(i.aiAgent)})'),
              if (i.status == 'held') const ToneTag('Being reviewed', tone: Tone.warning),
              if (i.status == 'excluded') const SkTag('Not counted'),
            ],
            onOpen: i.repoFullName.isEmpty ? null : () => open('https://github.com/${i.repoFullName}/commit/${i.sha}'),
          ),
        if (evidence.total > evidence.items.length)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text('Showing your latest ${evidence.items.length} of ${evidence.total} commits.', style: text.bodySm),
          ),
      ],
    );
  }
}

class _EvidenceRow extends StatelessWidget {
  const _EvidenceRow({required this.title, required this.when, required this.detail, this.tags = const [], this.onOpen});

  final String title, when, detail;
  final List<Widget> tags;

  /// Opens it on GitHub.
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final text = context.skText;
    final at = parseTime(when);
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.sk.borderDefault)),
      ),
      constraints: const BoxConstraints(minHeight: 56),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.label.copyWith(fontSize: 14)),
                  if (at != null) Text(dayLabel(at), style: text.mono),
                  if (detail.isNotEmpty) Text(detail, style: text.bodySm),
                  if (tags.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Wrap(spacing: 6, runSpacing: 4, children: tags),
                    ),
                ],
              ),
            ),
          ),
          if (onOpen != null) SkIconButton(icon: Ph.arrowSquareOut, label: 'Open $title on GitHub', onPressed: onOpen),
        ],
      ),
    );
  }
}

/// What the student says they can do and hasn't proved yet, to change here.
class _Claimed extends ConsumerStatefulWidget {
  const _Claimed();

  @override
  ConsumerState<_Claimed> createState() => _ClaimedState();
}

class _ClaimedState extends ConsumerState<_Claimed> with Submits {
  /// Shown until the saved list arrives, and dropped when saving fails.
  List<SkillCatalogueResponse_Skill>? _next;

  Future<void> _save(List<SkillCatalogueResponse_Skill> skills) async {
    setState(() => _next = skills);
    final work = ref.read(apiClientProvider).work;
    final saved = await submit(() => work.setClaimedSkills(SetClaimedSkillsRequest(skillIds: skills.map((s) => s.id)), headers: UserAction().headers));
    if (!mounted) return;
    if (saved) {
      ref.invalidate(claimedSkillsProvider);
      await settled(ref.read(claimedSkillsProvider.future));
    } else if (problem != null) {
      showSkFailure(context, problem!, onRetry: () => _save(skills));
    }
    if (mounted) setState(() => _next = null);
  }

  @override
  Widget build(BuildContext context) {
    final claimed = ref.watch(claimedSkillsProvider);
    final skills = _next ?? claimed.value;
    if (skills == null) return const SizedBox.shrink();
    final proved = {for (final s in ref.watch(mySkillsProvider).value?.skills ?? const <MySkill>[]) s.id};
    final chosen = {for (final s in skills) s.id};
    final others = [
      for (final s in ref.watch(skillCatalogueProvider).value ?? const <SkillCatalogueResponse_Skill>[])
        if (!proved.contains(s.id) && !chosen.contains(s.id)) s,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Heading('Claimed, not yet proved'),
        Text('Only you see these. They earn no points until your work verifies them.', style: context.skText.bodySm),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          children: [
            for (final s in skills)
              Semantics(
                container: true,
                button: true,
                label: 'Remove ${s.name}',
                excludeSemantics: true,
                onTap: busy
                    ? null
                    : () => _save([
                        for (final o in skills)
                          if (o.id != s.id) o,
                      ]),
                child: SkChoice(
                  label: s.name,
                  icon: Ph.x,
                  selected: false,
                  onChanged: busy
                      ? null
                      : (_) => _save([
                          for (final o in skills)
                            if (o.id != s.id) o,
                        ]),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (skills.length >= claimedSkillsMax)
          Text('You can claim up to $claimedSkillsMax skills.', style: context.skText.bodySm)
        else if (others.isNotEmpty)
          PickField<SkillCatalogueResponse_Skill>(
            label: 'Add a skill you have',
            options: others,
            optionLabel: (s) => s.name,
            value: null,
            searchHint: 'React, Python',
            onChanged: (s) => _save([...skills, s]),
          ),
      ],
    );
  }
}
