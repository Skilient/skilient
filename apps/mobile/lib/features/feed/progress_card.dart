import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/feed/progress.dart';
import 'package:skilient/features/post/links.dart';
import 'package:skilient/features/post/widgets/tier_badge.dart';
import 'package:skilient/gen/skilient/people/v1/people.pb.dart' show GettingStartedResponse_Item;

/// The next step as one row above the feed; pressing it opens the whole card (web's `ProgressChip`).
class ProgressRow extends ConsumerWidget {
  const ProgressRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Nothing while it loads or when it can't: the feed is what people came for.
    final progress = ref.watch(progressProvider).value;
    if (progress == null || progress.dismissed) return const SizedBox.shrink();
    final text = context.skText;
    final waiting = progress.todo?.total ?? 0;
    void open() => unawaited(
      showSkSheet<void>(
        context,
        title: 'Your progress',
        builder: (sheet) => ProgressDetails(
          onOpen: (path) {
            Navigator.pop(sheet);
            openPath(context, path);
          },
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: MergeSemantics(
        child: Semantics(
          button: true,
          child: SkCard(
            radius: SkRadii.tile,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            onTap: open,
            child: Row(
              children: [
                if (progress.tier.isNotEmpty) TierBadge(progress.tier) else Icon(Ph.target, size: 22, color: context.sk.signalInk),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(waiting > 0 ? 'Next step · $waiting to do' : 'Next step', style: text.caption),
                      Text(progress.action.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: text.label.copyWith(fontSize: 15)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Ph.caretRight, size: 18, color: context.sk.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tier and points, the next step, what is waiting, and the getting-started list until it is done or hidden.
class ProgressDetails extends ConsumerStatefulWidget {
  const ProgressDetails({super.key, required this.onOpen});

  final ValueChanged<String> onOpen;

  @override
  ConsumerState<ProgressDetails> createState() => _ProgressDetailsState();
}

class _ProgressDetailsState extends ConsumerState<ProgressDetails> {
  bool _busy = false;

  Future<void> _run(Future<void> Function(ProgressController progress) call, {bool close = false}) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await call(ref.read(progressProvider.notifier));
      if (mounted && close) Navigator.pop(context);
    } catch (error) {
      if (mounted) showSkFailure(context, error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = ref.watch(progressProvider).value;
    if (progress == null) return const SizedBox.shrink();
    final text = context.skText;
    final t = context.sk;
    final action = progress.action;
    final todo = progress.todo;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (progress.tier.isEmpty) Text('Not ranked yet', style: text.h4) else TierBadge(progress.tier),
            if (progress.scored) Text('${grouped(progress.points)} points, only you see this', style: text.bodySm),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: t.bgSubtle, borderRadius: BorderRadius.circular(SkRadii.tile)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Next step', style: text.caption),
              const SizedBox(height: 2),
              Text(action.title, style: text.h4),
              const SizedBox(height: 4),
              Text(action.body, style: text.bodySm),
              const SizedBox(height: 14),
              SkButton(label: action.key == 'waiting' ? 'View your score' : 'Take this step', onPressed: () => widget.onOpen(progress.actionPath)),
              if (const {'points', 'keep_going', 'top'}.contains(action.key)) TextButton(onPressed: () => widget.onOpen('/me/score'), child: const Text('Score breakdown')),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (todo != null && todo.total > 0)
          MergeSemantics(
            child: InkWell(
              onTap: () => widget.onOpen('/requests'),
              borderRadius: BorderRadius.circular(SkRadii.sm),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Align(
                  alignment: Alignment.centerLeft,
                  heightFactor: 1,
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '${todo.total} to do',
                          style: TextStyle(fontWeight: FontWeight.w600, color: t.infoInk),
                        ),
                        TextSpan(text: ': ${todoLine(todo)}'),
                      ],
                    ),
                    style: text.bodySm,
                  ),
                ),
              ),
            ),
          )
        else if (todo != null)
          Text("You're all caught up: nothing is waiting on you.", style: text.bodySm),
        if (progress.showsChecklist) ..._checklist(context, progress),
        const SizedBox(height: 8),
        TextButton(onPressed: _busy ? null : () => _run((p) => p.hideForToday(), close: true), child: const Text('Hide until tomorrow')),
      ],
    );
  }

  List<Widget> _checklist(BuildContext context, Progress progress) {
    final list = progress.checklist!;
    return [
      const SizedBox(height: 18),
      Semantics(header: true, child: Text('Getting started: ${list.done} of ${list.total}', style: context.skText.label.copyWith(fontSize: 15))),
      const SizedBox(height: 8),
      ExcludeSemantics(
        child: LinearProgressIndicator(
          value: list.done / (list.total == 0 ? 1 : list.total),
          minHeight: 8,
          color: context.sk.accentFill,
          backgroundColor: context.sk.bgSubtle,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
      const SizedBox(height: 6),
      for (final item in list.items) _Step(item, onOpen: () => widget.onOpen(item.href)),
      TextButton(
        onPressed: _busy
            ? null
            : () {
                final messenger = ScaffoldMessenger.of(context);
                final notifier = ref.read(progressProvider.notifier);
                unawaited(
                  _run((p) async {
                    await p.showChecklist(show: false);
                    if (!messenger.mounted) return;
                    showSkToast(
                      messenger.context,
                      'Getting started checklist hidden. You can turn it back on any time in Settings.',
                      actionLabel: 'Undo',
                      onAction: () => unawaited(notifier.showChecklist(show: true).catchError((Object _) {})),
                    );
                  }, close: true),
                );
              },
        child: const Text('Hide checklist'),
      ),
    ];
  }
}

class _Step extends StatelessWidget {
  const _Step(this.item, {required this.onOpen});

  final GettingStartedResponse_Item item;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final t = context.sk;
    final text = context.skText;
    return MergeSemantics(
      child: Semantics(
        button: true,
        checked: item.done,
        child: InkWell(
          onTap: onOpen,
          borderRadius: BorderRadius.circular(SkRadii.sm),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(
              children: [
                Icon(item.done ? Ph.checkCircleFill : Ph.circle, size: 22, color: item.done ? t.success : t.textSecondary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        item.label,
                        style: item.done ? text.body.copyWith(fontSize: 15, color: t.textSecondary, decoration: TextDecoration.lineThrough) : text.body.copyWith(fontSize: 15),
                      ),
                      if (item.hasPoints_5 && !item.done) Text('+${grouped(item.points)}${item.note.isEmpty ? '' : ' ${item.note}'}', style: text.mono),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
