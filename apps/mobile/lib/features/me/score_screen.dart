import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/me/score_data.dart';
import 'package:skilient/features/me/shared/parts.dart';

/// /me/score: the total from the last nightly run, what the next tier needs, and the evidence behind every point.
class ScoreScreen extends ConsumerWidget {
  const ScoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListPage(
    title: 'Your score',
    onRefresh: () {
      ref.invalidate(scoreProvider);
      return settled(ref.read(scoreProvider.future));
    },
    children: [
      Text("Proof never fades, while Momentum fades when you're inactive. Only you see your points. Scores update nightly at about 3 AM.", style: context.skText.bodySm),
      const SizedBox(height: 14),
      SkAsync(
        value: ref.watch(scoreProvider),
        onRetry: () => ref.invalidate(scoreProvider),
        loading: (_) => const BlocksLoading([170, 220, 140]),
        builder: (context, score) => _Score(score),
      ),
    ],
  );
}

class _Score extends StatelessWidget {
  const _Score(this.score);

  final Score score;

  @override
  Widget build(BuildContext context) {
    final s = score;
    final text = context.skText;
    if (!s.scored) {
      return const SkEmpty(
        icon: Ph.chartLineUp,
        title: 'No score yet',
        description: 'Your score appears after the next nightly run. Log a venture contribution and ask a teammate to confirm it.',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (s.heldTotal case final held?) ...[
          Notice(s.heldNote, title: 'Score under review: ${grouped(s.total)} published · ${grouped(held)} pending', icon: Ph.hourglass),
          const SizedBox(height: 14),
        ],
        SkCard(
          child: Row(
            children: [
              // The medallion is earned: the tier you hold, and never decoration elsewhere.
              Image.asset('assets/objects/medallion-${s.tier ?? 'raw'}.webp', width: 88, height: 88, excludeFromSemantics: true),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: grouped(s.total),
                            style: text.mono.copyWith(fontSize: 38, height: 1.1, color: context.sk.textPrimary),
                          ),
                          TextSpan(text: ' points', style: text.bodySm),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (s.tier case final tier?) TierBadge(tier) else Text('Not ranked yet', style: text.label),
                    const SizedBox(height: 8),
                    Text(s.summary, style: text.mono),
                  ],
                ),
              ),
            ],
          ),
        ),
        for (final notice in s.notices) ...[const SizedBox(height: 10), Notice(notice, icon: Ph.info)],
        Heading(s.nextTier == null ? "You're at the top tier" : 'What ${tierLabel(s.nextTier)} needs'),
        if (s.nextTier != null)
          SkCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (s.needs.isEmpty) Text('You meet everything; it shows after the next nightly run.', style: text.body),
                for (final (i, need) in s.needs.indexed)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(width: 24, child: Text('${i + 1}', style: text.mono.copyWith(height: 1.9))),
                        Expanded(child: Text(need, style: text.body)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 14),
        TierLadder(current: s.tier, next: s.nextTier),
        const Heading('Where your points come from'),
        for (final part in s.parts) ...[_Part(part), const SizedBox(height: 12)],
        if (s.adjustments.isNotEmpty)
          SkCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [_Total('Adjustments', grouped(s.adjustmentsTotal)), for (final line in s.adjustments) _Evidence(line)],
            ),
          ),
        const SizedBox(height: 8),
        const Notice(
          'Society offices, competition results (5+ entrants), volunteer hours and verified-host event certificates add up to 100 points, at most 50 per host. Paid tickets never buy extra rank.',
          title: 'The same rules for everyone',
          icon: Ph.scales,
        ),
        const SizedBox(height: 12),
        SkButton(label: 'See the leaderboard', icon: Ph.trophy, variant: SkButtonVariant.secondary, expand: true, onPressed: () => context.push('/leaderboard')),
      ],
    );
  }
}

/// The six tiers as steps, the top one first.
class TierLadder extends StatelessWidget {
  const TierLadder({super.key, required this.current, required this.next});

  final String? current, next;

  @override
  Widget build(BuildContext context) {
    final t = context.sk;
    final text = context.skText;
    final at = current == null ? -1 : tiers.indexOf(current!);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, tier) in tiers.indexed.toList().reversed)
          MergeSemantics(
            child: Container(
              margin: EdgeInsets.only(left: i * 10, bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(SkRadii.md),
                color: i == at ? t.selectedBg : (i < at ? null : t.bgSubtle),
                border: Border.all(color: i == at ? t.selectedBorder : t.borderDefault),
              ),
              child: Row(
                children: [
                  Icon(i <= at ? Ph.checkCircle : Ph.circle, size: 18, color: i <= at ? t.success : t.textSecondary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(tierLabel(tier), style: text.label.copyWith(fontSize: 14, color: i <= at || tier == next ? t.textPrimary : t.textSecondary)),
                  ),
                  Text(i == at ? 'you are here' : (tier == next ? 'next' : (i < at ? 'reached' : 'later')), style: text.mono),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Total extends StatelessWidget {
  const _Total(this.label, this.points, {this.note = ''});

  final String label, points, note;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.baseline,
    textBaseline: TextBaseline.alphabetic,
    children: [
      Expanded(
        child: Semantics(header: true, child: Text(label, style: context.skText.h4)),
      ),
      Text(points, style: context.skText.mono.copyWith(fontSize: 17, color: context.sk.textPrimary)),
      if (note.isNotEmpty) Text(' $note', style: context.skText.mono),
    ],
  );
}

class _Part extends StatelessWidget {
  const _Part(this.part);

  final ScorePart part;

  @override
  Widget build(BuildContext context) {
    final t = context.sk;
    final text = context.skText;
    final cells = (part.points / part.max * 10).round().clamp(0, 10);
    final delta = part.delta;
    return SkCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Total(part.label, grouped(part.points), note: 'of ${grouped(part.max)}'),
          const SizedBox(height: 10),
          // Ten cells to count, as on web, and the number above says the same.
          ExcludeSemantics(
            child: Row(
              children: [
                for (var i = 0; i < 10; i++)
                  Expanded(
                    child: Container(
                      height: 10,
                      margin: EdgeInsets.only(left: i == 0 ? 0 : 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(3),
                        color: i < cells ? t.selectedSolid : t.bgSubtle,
                        border: Border.all(color: i < cells ? t.selectedSolid : t.borderDefault),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text('${part.hint}${delta == null || delta.round() == 0 ? '' : ' This week: ${signed(delta)}.'}', style: text.bodySm),
          if (part.lines.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(part.empty, style: text.bodySm.copyWith(color: t.textPrimary)),
            ),
          const SizedBox(height: 10),
          for (final line in part.lines) _Evidence(line),
        ],
      ),
    );
  }
}

class _Evidence extends ConsumerWidget {
  const _Evidence(this.line);

  final Line line;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.skText;
    final row = Container(
      constraints: BoxConstraints(minHeight: line.path.isEmpty ? 0 : 48),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: context.sk.borderDefault)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line.label, style: text.label.copyWith(fontSize: 14)),
                if (line.detail.isNotEmpty) Text(line.detail, style: text.caption),
              ],
            ),
          ),
          if (line.points != 0) ...[const SizedBox(width: 10), Text(grouped(line.points), style: text.mono.copyWith(color: context.sk.textPrimary))],
          if (line.path.isNotEmpty) ...[const SizedBox(width: 6), Icon(line.web ? Ph.arrowSquareOut : Ph.caretRight, size: 16, color: context.sk.textSecondary)],
        ],
      ),
    );
    if (line.path.isEmpty) return row;
    return Semantics(
      container: true,
      button: true,
      hint: line.web ? 'Opens the website' : null,
      child: InkWell(onTap: () => line.web ? openWeb(context, ref, line.path) : context.push(line.path), child: row),
    );
  }
}
