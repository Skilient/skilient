import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/post/links.dart';
import 'package:skilient/features/post/post.dart';
import 'package:skilient/features/post/posts.dart';
import 'package:skilient/features/post/retry.dart';
import 'package:skilient/gen/skilient/content/v1/content.pb.dart' show PostInsightsRequest, PostInsightsResponse_Row;
import 'package:skilient/providers.dart';
import 'package:skilient/shared/report_sheet.dart';

/// What blocking someone does, asked before it is done (web's wording).
Future<bool> confirmBlock(BuildContext context, String name) => confirmSk(
  context,
  title: 'Block $name?',
  message:
      "You'll stop seeing each other's profiles, posts and ventures, and any friendship or request between you ends. "
      "${firstName(name)} isn't told. In a venture you share, you'll see each other only as \"Blocked member\".",
  confirmLabel: 'Block',
  destructive: true,
);

String firstName(String name) => name.trim().split(RegExp(r'\s+')).first;

enum _Choice { edit, insights, delete, hide, mute, block, report }

/// The `⋯` on a post: your own can be edited for 15 minutes and deleted; anyone else's hidden, muted, blocked or
/// reported.
class PostMenu extends ConsumerWidget {
  const PostMenu({super.key, required this.post, this.onDeleted});

  final Post post;
  final VoidCallback? onDeleted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final card = post.card;
    final name = firstName(card.authorName);
    final known = card.authorUsername.isNotEmpty;
    final choices = card.isMine
        ? [
            if (card.canEdit && card.type != 'shipped') (_Choice.edit, Ph.pencilSimple, 'Edit'),
            if (post.surveyed) (_Choice.insights, Ph.chartBar, 'Insights'),
            if (card.type != 'shipped') (_Choice.delete, Ph.trash, 'Delete'),
          ]
        : [
            (_Choice.hide, Ph.eyeSlash, 'Not for me'),
            if (known) (_Choice.mute, Ph.speakerSlash, 'Mute $name'),
            if (known) (_Choice.block, Ph.prohibit, 'Block $name'),
            (_Choice.report, Ph.flag, 'Report'),
          ];
    if (choices.isEmpty) return const SizedBox.square(dimension: 48);
    return PopupMenuButton<_Choice>(
      tooltip: 'More for this post',
      icon: const Icon(Ph.dotsThree),
      onSelected: (choice) => unawaited(_run(context, ref, choice)),
      itemBuilder: (context) => [
        for (final (choice, icon, label) in choices)
          PopupMenuItem(
            value: choice,
            child: Row(
              children: [
                Icon(icon, size: 20, color: choice == _Choice.delete || choice == _Choice.block ? context.sk.textError : context.sk.textSecondary),
                const SizedBox(width: 12),
                Flexible(child: Text(label)),
              ],
            ),
          ),
      ],
    );
  }

  Future<void> _run(BuildContext context, WidgetRef ref, _Choice choice) async {
    final posts = ref.read(postsProvider.notifier);
    // The card this menu is on may be gone by the time an answer comes.
    final lasting = lastingContext(context);
    try {
      switch (choice) {
        case _Choice.hide:
          await posts.hide(post.id, hide: true);
        case _Choice.mute:
          await posts.mute(post, mute: true);
        case _Choice.block:
          if (!await confirmBlock(context, post.card.authorName)) return;
          await posts.block(post);
          if (lasting.mounted) showSkToast(lasting, 'You blocked ${firstName(post.card.authorName)}.');
        case _Choice.report:
          await showReportSheet(context, target: ReportTarget.post, id: post.id);
        case _Choice.edit:
          await showSkSheet<void>(context, title: 'Edit post', builder: (_) => _EditForm(post));
        case _Choice.insights:
          await showSkSheet<void>(context, title: 'Post insights', builder: (_) => _Insights(post));
        case _Choice.delete:
          await showSkSheet<void>(
            context,
            title: 'Delete this post?',
            builder: (_) => _DeleteForm(post, onDeleted: onDeleted),
          );
      }
    } catch (error) {
      if (lasting.mounted) showSkFailure(lasting, error);
    }
  }
}

class _EditForm extends ConsumerStatefulWidget {
  const _EditForm(this.post);

  final Post post;

  @override
  ConsumerState<_EditForm> createState() => _EditFormState();
}

class _EditFormState extends ConsumerState<_EditForm> {
  late final _body = TextEditingController(text: widget.post.card.body);
  final _key = RetryKey();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _body.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final body = _body.text.trim();
    if (body.isEmpty) return setState(() => _error = 'Posts are 1 to 2,000 characters.');
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(postsProvider.notifier).edit(widget.post.id, body, action: _key.of(body));
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = ApiFailure.from(error).message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('You can edit a post for 15 minutes after posting. It will show as edited.', style: context.skText.bodySm),
      const SizedBox(height: 14),
      SkField(
        label: 'Post',
        controller: _body,
        minLines: 4,
        maxLines: 10,
        error: _error,
        textCapitalization: TextCapitalization.sentences,
        keyboardType: TextInputType.multiline,
        inputFormatters: [LengthLimitingTextInputFormatter(postMax)],
      ),
      const SizedBox(height: 16),
      SkButton(label: 'Save', loading: _busy, onPressed: _save),
    ],
  );
}

class _DeleteForm extends ConsumerStatefulWidget {
  const _DeleteForm(this.post, {required this.onDeleted});

  final Post post;
  final VoidCallback? onDeleted;

  @override
  ConsumerState<_DeleteForm> createState() => _DeleteFormState();
}

class _DeleteFormState extends ConsumerState<_DeleteForm> {
  final _action = UserAction();
  bool _busy = false;
  Object? _problem;

  Future<void> _delete() async {
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      await ref.read(postsProvider.notifier).delete(widget.post.id, action: _action);
      if (!mounted) return;
      Navigator.pop(context);
      widget.onDeleted?.call();
    } catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _problem = error;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text("It's removed for everyone, with its images, votes and RSVPs. This can't be undone.", style: context.skText.body),
      if (_problem != null)
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Semantics(
            liveRegion: true,
            child: Text(ApiFailure.from(_problem!).message, style: context.skText.bodySm.copyWith(color: context.sk.textError)),
          ),
        ),
      const SizedBox(height: 16),
      SkButton(label: 'Delete', variant: SkButtonVariant.danger, loading: _busy, onPressed: _delete),
      const SizedBox(height: 8),
      SkButton(label: 'Cancel', variant: SkButtonVariant.ghost, onPressed: _busy ? null : () => Navigator.pop(context)),
    ],
  );
}

final _insightsProvider = FutureProvider.autoDispose.family<List<PostInsightsResponse_Row>, String>(
  (ref, postId) async => (await ref.watch(apiClientProvider).content.postInsights(PostInsightsRequest(postId: postId))).rows,
);

/// How readers answered each question on your post. The breakdown is part of Student Pro; the public line is everyone's.
class _Insights extends ConsumerWidget {
  const _Insights(this.post);

  final Post post;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.skText;
    final rows = ref.watch(_insightsProvider(post.id));
    final paid = rows.hasError && ApiFailure.from(rows.error!).reason == 'insights_paid';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Public summary', style: text.label),
        Text(post.publicLine.isEmpty ? 'Public summary appears after 3 answers.' : publicLineText(post.publicLine), style: text.bodySm),
        const SizedBox(height: 16),
        if (paid) ...[
          Text(
            'See how readers answered every question on your posts: informative, interesting, credible, clear and more, with views and commenters. '
            'Everyone sees the public line; the full breakdown is part of Student Pro.',
            style: text.bodySm,
          ),
          const SizedBox(height: 8),
          Text('Post insights come with Student Pro.', style: text.label.copyWith(fontSize: 14)),
        ] else
          SkAsync(
            value: rows,
            onRetry: () => ref.invalidate(_insightsProvider(post.id)),
            loading: (_) => const SkSkeleton(height: 120, radius: SkRadii.md),
            builder: (context, rows) => Table(
              columnWidths: const {0: FlexColumnWidth(), 1: IntrinsicColumnWidth(), 2: IntrinsicColumnWidth()},
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              children: [
                TableRow(children: [_cell('Question', text.caption), _cell('Yes', text.caption, end: true), _cell('No', text.caption, end: true)]),
                for (final row in rows)
                  TableRow(
                    decoration: BoxDecoration(
                      border: Border(top: BorderSide(color: context.sk.borderMuted)),
                    ),
                    children: [_cell(row.label, text.bodySm), _cell('${row.ticks}', text.mono, end: true), _cell('${row.crosses}', text.mono, end: true)],
                  ),
              ],
            ),
          ),
      ],
    );
  }

  static Widget _cell(String value, TextStyle style, {bool end = false}) => Padding(
    padding: EdgeInsets.fromLTRB(end ? 16 : 0, 8, 0, 8),
    child: Text(value, style: style, textAlign: end ? TextAlign.end : TextAlign.start),
  );
}
