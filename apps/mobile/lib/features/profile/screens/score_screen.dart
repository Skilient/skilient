import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/skilient_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../controllers/profile_controllers.dart';
import '../data/profile_models.dart';

/// Score & 6-Tier Ladder screen at `/score`.
class ScoreScreen extends ConsumerWidget {
  const ScoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.skl;
    final scoreAsync = ref.watch(scoreProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Score & Tier'),
        actions: [
          TextButton(
            onPressed: () => context.push('/leaderboard'),
            child: const Text('Leaderboard'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(scoreProvider);
          await ref.read(scoreProvider.future);
        },
        child: scoreAsync.when(
          loading: () => ListView(
            padding: const EdgeInsets.all(16),
            children: const [
              SkeletonLoader(height: 160, radius: SkilientRadii.card),
              SizedBox(height: 14),
              SkeletonLoader(height: 220, radius: SkilientRadii.card),
              SizedBox(height: 14),
              SkeletonLoader(height: 140, radius: SkilientRadii.card),
            ],
          ),
          error: (err, _) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              RefusalBanner(
                message: formatProfileError(err),
                onRetry: () => ref.invalidate(scoreProvider),
              ),
            ],
          ),
          data: (detail) => _ScoreBody(detail: detail, c: c),
        ),
      ),
    );
  }
}

class _ScoreBody extends StatelessWidget {
  const _ScoreBody({required this.detail, required this.c});

  final ScoreDetailData detail;
  final SkilientColors c;

  @override
  Widget build(BuildContext context) {
    final overview = detail.overview;
    final currentTier = SkilientTier.tryParse(overview.tier);
    final nextTier = SkilientTier.tryParse(detail.nextTier);

    if (!overview.scored) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          EmptyStateView(
            icon: SkilientIcons.arrowUp,
            title: 'No score yet',
            body:
                'Your score appears after the next nightly run. Log a venture contribution and ask a teammate to confirm it.',
            actionLabel: 'View Leaderboard',
            onAction: () => context.push('/leaderboard'),
          ),
        ],
      );
    }

    final deltaLabel = detail.weekDelta == null
        ? 'Weekly delta shows after your first Sunday.'
        : detail.weekDelta!.round() == 0
            ? 'No change this week'
            : '${detail.weekDelta! > 0 ? '+' : '-'}${detail.weekDelta!.abs().round()} pts this week';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
      children: [
        // Held review notice
        if (overview.held && detail.heldTotal != null) ...[
          SkilientCard(
            variant: SkilientCardVariant.sunk,
            borderColor: c.warningInk.withValues(alpha: 0.45),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Score under review: ${overview.total.round()} published · ${detail.heldTotal!.round()} pending',
                  style: context.sklText.titleSmall?.copyWith(color: c.ink),
                ),
                const SizedBox(height: 4),
                Text(
                  'Your score rose quickly so a reviewer is checking it. Reviews usually finish within 3 days.',
                  style: context.sklText.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],

        // Hero total & Spectral tier celebration
        SkilientCard(
          variant: SkilientCardVariant.elevated,
          borderColor: currentTier != null
              ? c.tierColor(currentTier).withValues(alpha: 0.5)
              : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (currentTier != null)
                    TierBadge(tier: currentTier)
                  else
                    const SkilientPill(label: 'Not ranked yet'),
                  const Spacer(),
                  if (overview.percentile != null && overview.ranked)
                    Text(
                      'Top ${((1 - overview.percentile!) * 100).clamp(1, 99).round()}%',
                      style: SkilientTypography.mono(
                        fontSize: 12,
                        color: c.muted,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '${overview.total.round()}',
                    style: SkilientTypography.mono(
                      fontSize: 44,
                      fontWeight: FontWeight.w700,
                      color: c.ink,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'points',
                    style: context.sklText.bodyMedium?.copyWith(color: c.muted),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                currentTier != null
                    ? 'Standing at ${currentTier.label}'
                    : 'Building verified proof',
                style: SkilientTypography.belief(
                  fontSize: 22,
                  fontWeight: FontWeight.w500,
                  color: currentTier != null
                      ? c.tierTextColor(currentTier)
                      : c.ink,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Proof ${overview.proof.round()} · Momentum ${overview.momentum.round()} · $deltaLabel',
                style: SkilientTypography.mono(fontSize: 12, color: c.muted),
              ),
              if (detail.examWindow.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'Exam pause active: ${detail.examWindow}',
                  style: context.sklText.bodySmall?.copyWith(color: c.infoInk),
                ),
              ] else if (detail.decayPercent > 0) ...[
                const SizedBox(height: 8),
                Text(
                  'Momentum decay active (-${detail.decayPercent}%). Proof never fades.',
                  style: context.sklText.bodySmall
                      ?.copyWith(color: c.warningInk),
                ),
              ],
              const SizedBox(height: 14),
              SkilientButton(
                label: 'Open Leaderboard',
                variant: SkilientButtonVariant.secondary,
                size: SkilientButtonSize.compact,
                icon: SkilientIcons.arrowUp,
                onPressed: () => context.push('/leaderboard'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 6-Tier Progression Ladder (Raw -> Luminary)
        SkilientCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tier Progression Ladder',
                style: SkilientTypography.belief(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: c.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Proof never fades while Momentum tracks recent activity.',
                style: context.sklText.bodySmall,
              ),
              const SizedBox(height: 14),
              _TierLadderView(
                current: currentTier,
                next: nextTier,
                nextCount: detail.nextRequirements.length,
              ),
              if (nextTier != null && detail.nextRequirements.isNotEmpty) ...[
                const SizedBox(height: 16),
                Divider(color: c.hairline),
                const SizedBox(height: 12),
                Text(
                  'What ${nextTier.label} needs',
                  style: context.sklText.titleSmall,
                ),
                const SizedBox(height: 8),
                for (int i = 0; i < detail.nextRequirements.length; i++) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: c.surfaceSunk,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${i + 1}',
                            style: SkilientTypography.mono(
                              fontSize: 11,
                              color: c.muted,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            detail.nextRequirements[i].readableLabel,
                            style: context.sklText.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Breakdown by category
        Text('Score Breakdown', style: context.sklText.titleMedium),
        const SizedBox(height: 10),
        for (final comp in detail.components) ...[
          SkilientCard(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(comp.label, style: context.sklText.titleMedium),
                      const SizedBox(height: 2),
                      Text(comp.hint, style: context.sklText.bodySmall),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${comp.points.round()} pts',
                      style: SkilientTypography.mono(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: c.ink,
                      ),
                    ),
                    if (comp.delta != null && comp.delta!.round() != 0)
                      Text(
                        '${comp.delta! > 0 ? '+' : '-'}${comp.delta!.abs().round()}',
                        style: SkilientTypography.mono(
                          fontSize: 11.5,
                          color: comp.delta! > 0 ? c.successInk : c.errorInk,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _TierLadderView extends StatelessWidget {
  const _TierLadderView({
    required this.current,
    required this.next,
    required this.nextCount,
  });

  final SkilientTier? current;
  final SkilientTier? next;
  final int nextCount;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final currentIndex =
        current != null ? SkilientTier.values.indexOf(current!) : -1;

    return Column(
      children: [
        for (int i = 0; i < SkilientTier.values.length; i++) ...[
          Builder(
            builder: (_) {
              final tier = SkilientTier.values[i];
              final reached = i < currentIndex;
              final isCurrent = i == currentIndex;
              final isNext = tier == next;
              final accent = c.tierColor(tier);
              final textCol = c.tierTextColor(tier);

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: isCurrent
                      ? accent.withValues(alpha: c.isDark ? 0.18 : 0.14)
                      : c.surfaceSunk.withValues(alpha: 0.65),
                  borderRadius: SkilientRadii.wellBorder,
                  border: Border.all(
                    color: isCurrent
                        ? accent
                        : reached
                            ? accent.withValues(alpha: 0.4)
                            : c.glassBorder,
                    width: isCurrent ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: reached || isCurrent ? accent : c.hairlineStrong,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      tier.label,
                      style: SkilientTypography.mono(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: reached || isCurrent ? textCol : c.muted,
                      ),
                    ),
                    const Spacer(),
                    if (isCurrent)
                      Text(
                        'Current tier',
                        style: SkilientTypography.mono(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: textCol,
                        ),
                      )
                    else if (reached)
                      Icon(SkilientIcons.check, size: 16, color: accent)
                    else if (isNext && nextCount > 0)
                      Text(
                        '$nextCount ${nextCount == 1 ? 'step' : 'steps'} to go',
                        style: SkilientTypography.mono(
                          fontSize: 11.5,
                          color: c.muted,
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ],
    );
  }
}
