import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/feed/progress.dart' show grouped;
import 'package:skilient/features/post/links.dart';
import 'package:skilient/features/profile/profile_state.dart';
import 'package:skilient/features/profile/skill_levels.dart';
import 'package:skilient/features/profile/widgets.dart';
import 'package:skilient/gen/skilient/work/v1/work.pb.dart'
    show GithubOverviewRequest, GithubOverviewResponse, SkillEvidenceResponse, SkillEvidenceResponse_Item, SkillEvidenceResponse_Proof;
import 'package:skilient/providers.dart';
import 'package:skilient/shared/linked_text.dart';
import 'package:skilient/shared/time.dart';

/// Skills as chips, in one run or by category. Each opens what its level rests on.
class SkillChips extends StatelessWidget {
  const SkillChips({super.key, required this.skills, required this.isOwner, required this.ownerName, this.byCategory = false});

  final List<ProfileSkill> skills;
  final bool isOwner;

  /// Their first name.
  final String ownerName;
  final bool byCategory;

  @override
  Widget build(BuildContext context) {
    Widget chips(Iterable<ProfileSkill> skills) => Wrap(
      spacing: 8,
      children: [for (final skill in skills) _Chip(skill: skill, isOwner: isOwner, ownerName: ownerName)],
    );
    if (!byCategory) return chips(skills);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final MapEntry(key: category, value: names) in skillCategories.entries)
          if (skills.any((s) => s.category == category)) ...[
            Semantics(header: true, child: Text(names.many, style: context.skText.label)),
            chips(skills.where((s) => s.category == category)),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.skill, required this.isOwner, required this.ownerName});

  final ProfileSkill skill;
  final bool isOwner;
  final String ownerName;

  @override
  Widget build(BuildContext context) {
    final t = context.sk;
    final text = context.skText;
    final level = skillLevels[skill.level];
    // Confirmed by other people from L3 up: a stronger edge.
    final proven = skill.level >= 3;
    void open() => unawaited(
      showSkSheet<void>(
        context,
        title: skill.name,
        builder: (_) => SkillDetails(skill: skill, isOwner: isOwner, ownerName: ownerName),
      ),
    );
    return Semantics(
      button: true,
      label: '${skill.name}, level ${skill.level}${level == null ? '' : ': ${isOwner ? level.own : level.other}'}${skill.peerVerified ? ', peer-verified' : ''}',
      excludeSemantics: true,
      onTap: open,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Material(
            color: t.surfaceHi,
            shape: StadiumBorder(side: BorderSide(color: proven ? t.verified : t.borderStrong)),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: open,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(skillLevelIcon(skill.level), size: 16, color: proven ? t.verified : t.textSecondary),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(skill.name, style: text.label.copyWith(fontSize: 14, fontWeight: proven ? FontWeight.w600 : FontWeight.w500)),
                    ),
                    const SizedBox(width: 6),
                    Text('L${skill.level}', style: text.mono),
                    if (skill.peerVerified) ...[const SizedBox(width: 4), Icon(Ph.checkCircleFill, size: 16, color: t.verified)],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One skill: the ladder of levels and, for its owner, the evidence and how to reach the next one.
class SkillDetails extends StatelessWidget {
  const SkillDetails({super.key, required this.skill, required this.isOwner, required this.ownerName});

  final ProfileSkill skill;
  final bool isOwner;
  final String ownerName;

  @override
  Widget build(BuildContext context) {
    final text = context.skText;
    final t = context.sk;
    final counts = skill.counts;
    final used = skill.lastUsed;
    final step = counts == null ? null : nextSkillStep(skill.level, skill.category, activeDays: counts.activeDays, lines: counts.lines, hits: counts.hits);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          [skillCategories[skill.category]?.one ?? 'Skill', 'L${skill.level} ${skillLevels[skill.level]?.name ?? ''}', if (used != null) 'last used ${dayLabel(used)}'].join(' · '),
          style: text.bodySm,
        ),
        const SizedBox(height: 14),
        for (final level in skillLevels.keys) _Rung(level: level, reached: skill.level, isOwner: isOwner),
        if (skill.peerVerified) ...[
          const SizedBox(height: 8),
          _Note(icon: Ph.checkCircleFill, color: t.verified, text: 'Peer-verified: at least two teammates endorsed ${isOwner ? 'you' : ownerName} for ${skill.name}.'),
        ],
        const SizedBox(height: 8),
        if (counts == null)
          _Note(icon: Ph.lockSimple, color: t.textSecondary, text: 'The commits behind this level are private to $ownerName. Skilient checked that each one is their own work.')
        else ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Count('Active days', counts.activeDays),
              const SizedBox(width: 8),
              switch (skill.category) {
                'language' => _Count('Lines of code', counts.lines),
                'framework' || 'library' => _Count('Imports', counts.hits),
                _ => _Count('Uses', counts.hits),
              },
              const SizedBox(width: 8),
              _Count('Repositories', counts.repos),
            ],
          ),
          if (counts.aiLines > 0 && counts.lines > 0) ...[
            const SizedBox(height: 10),
            Text('${(counts.aiLines.clamp(0, counts.lines) / counts.lines * 100).round()}% of these lines were written with an AI coding agent.', style: text.bodySm),
          ],
          if (step != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: t.bgSubtle, borderRadius: BorderRadius.circular(SkRadii.md)),
              child: Text(step, style: text.bodySm.copyWith(color: t.textPrimary)),
            ),
          ],
          const SizedBox(height: 18),
          Semantics(header: true, child: Text('Evidence', style: text.h4)),
          const SizedBox(height: 6),
          _Evidence(skill.id),
        ],
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.color, required this.text});

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Icon(icon, size: 18, color: color),
      ),
      const SizedBox(width: 8),
      Expanded(child: Text(text, style: context.skText.bodySm)),
    ],
  );
}

class _Rung extends StatelessWidget {
  const _Rung({required this.level, required this.reached, required this.isOwner});

  final int level, reached;
  final bool isOwner;

  @override
  Widget build(BuildContext context) {
    final info = skillLevels[level]!;
    final t = context.sk;
    final text = context.skText;
    final current = level == reached, done = level <= reached;
    return MergeSemantics(
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: current ? t.surfaceHi : null,
          borderRadius: BorderRadius.circular(SkRadii.md),
          border: Border.all(color: current ? t.borderStrong : t.borderMuted, width: current ? 1.5 : 1),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(skillLevelIcon(level), size: 20, color: level >= 3 ? t.verified : t.textSecondary),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    children: [
                      Text('L$level ${info.name}', style: text.label.copyWith(fontSize: 14)),
                      Text(
                        current
                            ? 'Current'
                            : done
                            ? 'Reached'
                            : 'Not yet',
                        style: text.caption,
                      ),
                    ],
                  ),
                  Text(isOwner ? info.own : info.other, style: text.bodySm.copyWith(color: t.textPrimary)),
                  Text(isOwner ? info.ownRule : info.rule, style: text.caption),
                ],
              ),
            ),
            if (done) Icon(Ph.checkCircle, size: 18, color: t.success),
          ],
        ),
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count(this.label, this.value);

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) => Expanded(
    child: MergeSemantics(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          border: Border.all(color: context.sk.borderMuted),
          borderRadius: BorderRadius.circular(SkRadii.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: context.skText.caption),
            Text(grouped(value), style: context.skText.mono.copyWith(fontSize: 17, color: context.sk.textPrimary)),
          ],
        ),
      ),
    ),
  );
}

class _Evidence extends ConsumerWidget {
  const _Evidence(this.skillId);

  final String skillId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => SkAsync(
    value: ref.watch(skillEvidenceProvider(skillId)),
    onRetry: () => ref.invalidate(skillEvidenceProvider(skillId)),
    loading: (_) => Column(
      children: [
        for (var i = 0; i < 4; i++)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 6),
            child: SkSkeleton(height: 36, radius: SkRadii.md),
          ),
      ],
    ),
    builder: _list,
  );

  Widget _list(BuildContext context, SkillEvidenceResponse evidence) {
    final text = context.skText;
    if (evidence.items.isEmpty && evidence.proofs.isEmpty) {
      return Text("Found in your repositories' languages; none of your own commits touch it yet.", style: text.bodySm);
    }
    final vouched = evidence.proofs.where((p) => p.kind != 'ai_pull_request'), assisted = evidence.proofs.where((p) => p.kind == 'ai_pull_request');
    Widget title(String title) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Semantics(header: true, child: Text(title, style: text.caption)),
    );
    final total = evidence.total == 0 ? evidence.items.length : evidence.total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (vouched.isNotEmpty) title('Accepted and vouched for'),
        for (final p in vouched) _Proof(p),
        if (assisted.isNotEmpty) title('Written with an AI agent'),
        for (final p in assisted) _Proof(p),
        if (evidence.proofs.isNotEmpty && evidence.items.isNotEmpty) title('Your commits'),
        for (final item in evidence.items) _Commit(item),
        if (total > evidence.items.length)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text('Showing your latest ${evidence.items.length} of $total commits.', style: text.bodySm),
          ),
      ],
    );
  }
}

class _Proof extends ConsumerWidget {
  const _Proof(this.proof);

  final SkillEvidenceResponse_Proof proof;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = proof;
    final text = context.skText;
    final when = parseTime(p.occurredAt);
    final url = Uri.tryParse(p.url);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text([proofLabels[p.kind] ?? 'Proof', 'L${p.level}', if (when != null) dayLabel(when)].join(' · '), style: text.label),
          if (p.url.isNotEmpty && url != null)
            LinkRow(icon: Ph.arrowSquareOut, label: p.title, semanticsLabel: '${p.title}, opens GitHub', onTap: () => openAddress(context, ref, url))
          else if (p.kind != 'code_check')
            Text([p.title, if (p.detail.isNotEmpty) p.detail].join(p.kind == 'endorsement' ? ' on ' : ': '), style: text.bodySm),
          if (p.url.isNotEmpty && p.detail.isNotEmpty) Text(p.detail, style: text.bodySm),
        ],
      ),
    );
  }
}

class _Commit extends ConsumerWidget {
  const _Commit(this.item);

  final SkillEvidenceResponse_Item item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.skText;
    final when = parseTime(item.occurredAt);
    final sha = item.sha.length > 7 ? item.sha.substring(0, 7) : item.sha;
    final what = [for (final d in item.detectors) d == 'lines' ? '${item.lines} ${item.lines == 1 ? 'line' : 'lines'} of code' : detectorLabels[d] ?? d].join(', ');
    final tags = [
      if (item.signed) 'Signed',
      if (item.aiAgent.isNotEmpty) 'AI-assisted (${agentName(item.aiAgent)})',
      if (item.status == 'held') 'Being reviewed',
      if (item.status == 'excluded') 'Not counted',
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text([if (when != null) dayLabel(when), if (what.isNotEmpty) what].join(' · '), style: text.bodySm.copyWith(color: context.sk.textPrimary)),
          if (item.repoFullName.isNotEmpty)
            LinkRow(
              icon: Ph.gitCommit,
              label: '${item.repoFullName} $sha',
              semanticsLabel: 'Commit $sha in ${item.repoFullName}, opens GitHub',
              onTap: () => openAddress(context, ref, Uri.https('github.com', '/${item.repoFullName}/commit/${item.sha}')),
            )
          else
            Text(sha, style: text.mono),
          if (item.paths.isNotEmpty) Text(item.paths.take(3).join(', '), style: text.caption),
          if (tags.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Wrap(spacing: 6, runSpacing: 6, children: [for (final tag in tags) SkTag(tag)]),
            ),
          if (item.status == 'excluded' && item.exclusion.isNotEmpty) Text(exclusionLabels[item.exclusion] ?? item.exclusion, style: text.caption),
        ],
      ),
    );
  }
}

/// The Skills tab: every skill by category.
class SkillsTab extends ConsumerWidget {
  const SkillsTab({super.key, required this.of, required this.fullName});

  final ProfileOf of;
  final String fullName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final firstName = fullName.split(RegExp(r'\s+')).first;
    return SkAsync(
      value: ref.watch(profileSkillsProvider(of)),
      onRetry: () => ref.invalidate(profileSkillsProvider(of)),
      loading: (_) => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 12),
        child: SkSkeleton(height: 220, radius: SkRadii.card),
      ),
      builder: (context, data) {
        final (:skills, :held) = data;
        if (skills.isEmpty) {
          return Column(
            children: [
              if (held > 0) _Held(held),
              if (of.isOwner)
                const _NoSkills()
              else
                SkEmpty(icon: Ph.sparkle, title: 'No verified skills yet', description: "$fullName's skills will show here once their own work proves them."),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (of.isOwner)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Text('Only the level shows to others. Open a skill to see the commits behind it and how to reach the next level.', style: context.skText.bodySm),
              ),
            if (held > 0) _Held(held),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SkillChips(skills: skills, isOwner: of.isOwner, ownerName: firstName, byCategory: true),
            ),
          ],
        );
      },
    );
  }
}

/// Some of the owner's commits wait for a person to look at them.
class _Held extends StatelessWidget {
  const _Held(this.count);

  final int count;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
    child: _Note(
      icon: Ph.clock,
      color: context.sk.warning,
      text:
          'Some of your activity is being reviewed ($count ${count == 1 ? 'commit' : 'commits'}). It counts toward your skills once a reviewer has looked at it, '
          "usually within 72 hours. You don't need to do anything.",
    ),
  );
}

final _githubProvider = FutureProvider.autoDispose<GithubOverviewResponse>((ref) => ref.watch(apiClientProvider).work.githubOverview(GithubOverviewRequest()));

/// Why your own list is empty: nothing connected, still reading, or nothing found.
class _NoSkills extends ConsumerWidget {
  const _NoSkills();

  @override
  Widget build(BuildContext context, WidgetRef ref) => SkAsync(
    value: ref.watch(_githubProvider),
    onRetry: () => ref.invalidate(_githubProvider),
    loading: (_) => const Padding(
      padding: EdgeInsets.symmetric(horizontal: 12),
      child: SkSkeleton(height: 160, radius: SkRadii.card),
    ),
    builder: (context, github) {
      void settings() => openPath(context, '/settings/github');
      if (!github.connected) {
        return SkEmpty(
          icon: Ph.githubLogo,
          title: 'Show what you can do',
          description: 'Connect GitHub and Skilient reads your own commits to find your skills and their levels. Nobody sees your code.',
          actionLabel: 'Connect GitHub',
          onAction: settings,
        );
      }
      if (const {'queued', 'running'}.contains(github.sync.status)) {
        return const SkEmpty(
          icon: Ph.hourglass,
          title: 'Reading your repositories',
          description: 'Your first skills usually appear within a few minutes. You can leave this page.',
        );
      }
      return SkEmpty(
        icon: Ph.sparkle,
        title: 'No skills found yet',
        description: 'Skills appear when your own commits in the repositories you shared show them. Check which repositories you shared in Settings, GitHub.',
        actionLabel: 'Open GitHub settings',
        onAction: settings,
      );
    },
  );
}
