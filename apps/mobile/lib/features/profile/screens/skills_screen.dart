import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/skilient_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../controllers/profile_controllers.dart';
import '../data/profile_models.dart';

/// Skills & Evidence screen at `/skills`.
class SkillsScreen extends ConsumerWidget {
  const SkillsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.skl;
    final state = ref.watch(skillsControllerProvider);
    final controller = ref.read(skillsControllerProvider.notifier);
    final data = state.data;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Skills & Evidence'),
        actions: [
          if (data != null)
            TextButton.icon(
              onPressed: () => _openClaimedSkillsSheet(
                context,
                data,
                controller.saveClaimedSkills,
              ),
              icon: const Icon(SkilientIcons.add, size: 18),
              label: const Text('Add skill'),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: controller.load,
        child: _buildBody(context, ref, state, controller, c),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    SkillsState state,
    SkillsController controller,
    SkilientColors c,
  ) {
    if (state.loading && state.data == null) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          SkeletonLoader(height: 110, radius: SkilientRadii.card),
          SizedBox(height: 14),
          SkeletonLoader(height: 140, radius: SkilientRadii.card),
        ],
      );
    }

    if (state.error != null && state.data == null) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          RefusalBanner(message: state.error!, onRetry: controller.load),
        ],
      );
    }

    final data = state.data;
    if (data == null) return const SizedBox.shrink();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        if (state.error != null) ...[
          RefusalBanner(message: state.error!),
          const SizedBox(height: 12),
        ],

        // GitHub connection prompt / status
        SkilientCard(
          variant: SkilientCardVariant.subtle,
          onTap: () => context.push('/settings/github'),
          child: Row(
            children: [
              Icon(SkilientIcons.link, color: c.accentFill, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.githubLogin.isNotEmpty
                          ? 'GitHub connected: @${data.githubLogin}'
                          : 'Connect GitHub to verify coding skills',
                      style: context.sklText.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      data.heldCommits > 0
                          ? '${data.heldCommits} commits are currently under Trust review.'
                          : 'Verified skills (L1 to L4) come from real repos, ventures, and endorsements.',
                      style: context.sklText.bodySmall,
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: c.muted),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Verified skills (L1-L4)
        Row(
          children: [
            Expanded(
              child: Text(
                'Verified Skills (${data.verified.length})',
                style: context.sklText.titleMedium,
              ),
            ),
            if (data.verified.isNotEmpty)
              const VerifiedChip(label: 'Evidence-backed', compact: true),
          ],
        ),
        const SizedBox(height: 10),

        if (data.verified.isEmpty)
          SkilientCard(
            variant: SkilientCardVariant.subtle,
            child: Text(
              'No verified skills yet. Connect GitHub or log verified venture contributions to earn L1 to L4 proof.',
              style: context.sklText.bodyMedium?.copyWith(color: c.muted),
            ),
          )
        else
          for (final skill in data.verified) ...[
            _VerifiedSkillCard(
              skill: skill,
              onInspect: () => _openEvidenceDrawer(context, skill),
            ),
            const SizedBox(height: 10),
          ],

        const SizedBox(height: 16),

        // Self-claimed skills (L0)
        Row(
          children: [
            Expanded(
              child: Text(
                'Self-Claimed Skills (${data.claimed.length})',
                style: context.sklText.titleMedium,
              ),
            ),
            TextButton(
              onPressed: () => _openClaimedSkillsSheet(
                context,
                data,
                controller.saveClaimedSkills,
              ),
              child: const Text('Manage'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        SkilientCard(
          child: data.claimed.isEmpty
              ? Text(
                  'Add skills you are building right now. Self-claimed skills show as L0 until backed by GitHub or venture evidence.',
                  style: context.sklText.bodySmall,
                )
              : Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final s in data.claimed)
                      SkillChip(label: s.name, level: 0),
                  ],
                ),
        ),
      ],
    );
  }

  Future<void> _openEvidenceDrawer(
    BuildContext context,
    MySkillDetail skill,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _SkillEvidenceSheet(skill: skill),
    );
  }

  Future<void> _openClaimedSkillsSheet(
    BuildContext context,
    SkillsPageData data,
    Future<bool> Function(List<String> skillIds) onSave,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ManageClaimedSkillsSheet(data: data, onSave: onSave),
    );
  }
}

class _VerifiedSkillCard extends StatelessWidget {
  const _VerifiedSkillCard({
    required this.skill,
    required this.onInspect,
  });

  final MySkillDetail skill;
  final VoidCallback onInspect;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final stats = <String>[
      if (skill.repos > 0) '${skill.repos} ${skill.repos == 1 ? 'repo' : 'repos'}',
      if (skill.activeDays > 0) '${skill.activeDays} active days',
      if (skill.lines > 0) '${skill.lines} lines',
      if (skill.peerVerified) 'Peer verified',
    ];

    return SkilientCard(
      onTap: onInspect,
      borderColor: c.verifiedInk.withValues(alpha: 0.35),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        skill.name,
                        style: context.sklText.titleMedium,
                      ),
                    ),
                    const SizedBox(width: 8),
                    VerifiedChip(label: 'L${skill.level}', compact: true),
                  ],
                ),
                if (stats.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    stats.join(' · '),
                    style: SkilientTypography.mono(
                      fontSize: 11.5,
                      color: c.muted,
                    ),
                  ),
                ],
                if (skill.lastUsedAt.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    'Last seen ${formatCompactDate(skill.lastUsedAt)}',
                    style: context.sklText.bodySmall,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'Evidence',
            style: SkilientTypography.ui(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: c.verifiedInk,
            ),
          ),
          Icon(Icons.chevron_right_rounded, size: 18, color: c.verifiedInk),
        ],
      ),
    );
  }
}

class _SkillEvidenceSheet extends ConsumerWidget {
  const _SkillEvidenceSheet({required this.skill});

  final MySkillDetail skill;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.skl;
    final evidenceAsync = ref.watch(skillEvidenceProvider(skill.skillId));

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      builder: (_, scrollController) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      skill.name,
                      style: context.sklText.headlineSmall,
                    ),
                  ),
                  VerifiedChip(label: 'Level L${skill.level}'),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Backing GitHub repositories, venture contributions, and peer endorsements.',
                style: context.sklText.bodySmall,
              ),
              const SizedBox(height: 16),
              Expanded(
                child: evidenceAsync.when(
                  loading: () => ListView(
                    controller: scrollController,
                    children: const [
                      SkeletonLoader(height: 70),
                      SizedBox(height: 10),
                      SkeletonLoader(height: 70),
                    ],
                  ),
                  error: (err, _) => RefusalBanner(
                    message: formatProfileError(err),
                    onRetry: () =>
                        ref.invalidate(skillEvidenceProvider(skill.skillId)),
                  ),
                  data: (evidence) {
                    if (evidence.proofs.isEmpty && evidence.items.isEmpty) {
                      return const EmptyStateView(
                        icon: SkilientIcons.verified,
                        title: 'No detailed evidence yet',
                        body:
                            'Evidence appears here after GitHub syncs or teammates confirm your contributions.',
                      );
                    }
                    return ListView(
                      controller: scrollController,
                      children: [
                        if (evidence.proofs.isNotEmpty) ...[
                          Text(
                            'Venture & Endorsement Proof (${evidence.proofs.length})',
                            style: context.sklText.titleSmall,
                          ),
                          const SizedBox(height: 8),
                          for (final proof in evidence.proofs) ...[
                            SkilientCard(
                              variant: SkilientCardVariant.subtle,
                              padding: const EdgeInsets.all(12),
                              onTap: proof.ventureId.isNotEmpty
                                  ? () {
                                      Navigator.of(context).pop();
                                      context.push(
                                        '/ventures/${proof.ventureId}',
                                      );
                                    }
                                  : null,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          proof.title.isNotEmpty
                                              ? proof.title
                                              : proof.kind.replaceAll('_', ' '),
                                          style: context.sklText.titleSmall,
                                        ),
                                      ),
                                      VerifiedChip(
                                        label: 'L${proof.level}',
                                        compact: true,
                                      ),
                                    ],
                                  ),
                                  if (proof.detail.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      proof.detail,
                                      style: context.sklText.bodySmall,
                                    ),
                                  ],
                                  if (proof.endorserName.isNotEmpty ||
                                      proof.occurredAt.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      [
                                        if (proof.endorserName.isNotEmpty)
                                          'Endorsed by ${proof.endorserName}',
                                        if (proof.occurredAt.isNotEmpty)
                                          formatCompactDate(proof.occurredAt),
                                      ].join(' · '),
                                      style: SkilientTypography.mono(
                                        fontSize: 11,
                                        color: c.muted,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                          const SizedBox(height: 12),
                        ],
                        if (evidence.items.isNotEmpty) ...[
                          Text(
                            'GitHub Commits (${evidence.total})',
                            style: context.sklText.titleSmall,
                          ),
                          const SizedBox(height: 8),
                          for (final item in evidence.items) ...[
                            SkilientCard(
                              variant: SkilientCardVariant.subtle,
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          item.repoFullName,
                                          style: SkilientTypography.mono(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                            color: c.ink,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        item.sha.length > 7
                                            ? item.sha.substring(0, 7)
                                            : item.sha,
                                        style: SkilientTypography.mono(
                                          fontSize: 11.5,
                                          color: c.verifiedInk,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${item.lines} lines · ${item.status}'
                                    '${item.occurredAt.isNotEmpty ? ' · ${formatCompactDate(item.occurredAt)}' : ''}',
                                    style: context.sklText.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                        ],
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ManageClaimedSkillsSheet extends StatefulWidget {
  const _ManageClaimedSkillsSheet({
    required this.data,
    required this.onSave,
  });

  final SkillsPageData data;
  final Future<bool> Function(List<String> skillIds) onSave;

  @override
  State<_ManageClaimedSkillsSheet> createState() =>
      _ManageClaimedSkillsSheetState();
}

class _ManageClaimedSkillsSheetState extends State<_ManageClaimedSkillsSheet> {
  late final Set<String> _selected =
      widget.data.claimed.map((s) => s.id).toSet();
  late final Set<String> _verifiedIds =
      widget.data.verified.map((s) => s.skillId).toSet();
  String _query = '';
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    final filtered = widget.data.catalogue.where((s) {
      if (_verifiedIds.contains(s.id)) return false;
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return s.name.toLowerCase().contains(q) ||
          s.category.toLowerCase().contains(q);
    }).toList();

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + inset),
      child: SizedBox(
        height: 460,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Manage self-claimed skills',
                style: context.sklText.headlineSmall),
            const SizedBox(height: 6),
            Text(
              'Select skills you are practicing. Verified L1 to L4 skills stay untouched.',
              style: context.sklText.bodySmall,
            ),
            const SizedBox(height: 12),
            TextField(
              onChanged: (v) => setState(() => _query = v.trim()),
              decoration: const InputDecoration(
                prefixIcon: Icon(SkilientIcons.search),
                hintText: 'Search skills',
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: SingleChildScrollView(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final skill in filtered.take(80))
                      SkilientPill(
                        label: skill.name,
                        selected: _selected.contains(skill.id),
                        onTap: () {
                          setState(() {
                            if (_selected.contains(skill.id)) {
                              _selected.remove(skill.id);
                            } else {
                              _selected.add(skill.id);
                            }
                          });
                        },
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            SkilientButton(
              label: 'Save skills (${_selected.length})',
              loading: _saving,
              expand: true,
              onPressed: () async {
                setState(() => _saving = true);
                final ok = await widget.onSave(_selected.toList());
                if (!mounted) return;
                setState(() => _saving = false);
                if (ok && context.mounted) Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}
