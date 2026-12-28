import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/post/links.dart';
import 'package:skilient/features/post/mentions.dart';
import 'package:skilient/features/post/post.dart';
import 'package:skilient/features/post/posts.dart';
import 'package:skilient/features/post/retry.dart';
import 'package:skilient/gen/skilient/content/v1/content.connect.client.dart' show ContentServiceClient;
import 'package:skilient/gen/skilient/content/v1/content.pb.dart';
import 'package:skilient/gen/skilient/people/v1/people.pb.dart' show ListFriendsRequest;
import 'package:skilient/providers.dart';
import 'package:skilient/shared/linked_text.dart';
import 'package:skilient/shared/report_sheet.dart';
import 'package:skilient/shared/time.dart';

typedef Comment = PostCommentsResponse_Comment;

/// A post's comments in the order they are shown: pinned first, then oldest first, replies after their parent.
final commentsProvider = FutureProvider.autoDispose.family<List<Comment>, String>((ref, postId) async {
  final reply = await ref.watch(apiClientProvider).content.postComments(PostCommentsRequest(postId: postId));
  if (ref.mounted) ref.read(postsProvider.notifier).setCommentCount(postId, reply.comments.where((c) => !c.deleted).length);
  return reply.comments;
});

/// Friends to suggest after "@", read the first time one is typed.
final mentionFriendsProvider = FutureProvider.autoDispose<List<MentionCandidate>>((ref) async {
  final config = ref.watch(appConfigProvider);
  final reply = await ref.watch(apiClientProvider).people.listFriends(ListFriendsRequest());
  return [for (final f in reply.friends) (username: f.person.username, name: f.person.fullName, avatarUrl: config?.imageUrl('avatars', f.person.avatarPath), inThread: false)];
});

/// The comments under a post, one level of replies deep.
class CommentList extends ConsumerWidget {
  const CommentList({super.key, required this.post, required this.onReply});

  final Post post;
  final ValueChanged<Comment> onReply;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.skText;
    return SkAsync(
      value: ref.watch(commentsProvider(post.id)),
      onRetry: () => ref.invalidate(commentsProvider(post.id)),
      loading: (_) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SkSkeleton(width: 120, height: 18),
          const SizedBox(height: 16),
          for (var i = 0; i < 3; i++)
            const Padding(
              padding: EdgeInsets.only(bottom: 14),
              child: SkSkeleton(height: 52, radius: SkRadii.md),
            ),
        ],
      ),
      builder: (context, comments) {
        final live = comments.where((c) => !c.deleted).length;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(header: true, child: Text(live == 0 ? 'Comments' : '$live ${live == 1 ? 'comment' : 'comments'}', style: text.h4)),
            const SizedBox(height: 8),
            if (comments.isEmpty) Text('No comments yet. Start the conversation.', style: text.bodySm),
            for (final comment in comments)
              if (comment.parentId.isEmpty) ...[
                _CommentRow(key: ValueKey(comment.id), post: post, comment: comment, onReply: () => onReply(comment)),
                for (final reply in comments)
                  if (reply.parentId == comment.id)
                    Container(
                      margin: const EdgeInsets.only(left: 20),
                      padding: const EdgeInsets.only(left: 12),
                      decoration: BoxDecoration(
                        border: Border(left: BorderSide(color: context.sk.borderDefault)),
                      ),
                      child: _CommentRow(key: ValueKey(reply.id), post: post, comment: reply),
                    ),
              ],
          ],
        );
      },
    );
  }
}

class _CommentRow extends ConsumerStatefulWidget {
  const _CommentRow({super.key, required this.post, required this.comment, this.onReply});

  final Post post;
  final Comment comment;

  /// Null on a reply: replies go one level deep.
  final VoidCallback? onReply;

  @override
  ConsumerState<_CommentRow> createState() => _CommentRowState();
}

class _CommentRowState extends ConsumerState<_CommentRow> {
  bool _busy = false;
  Object? _problem;

  Future<void> _run(Future<void> Function(ContentServiceClient content) call, {String? done}) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _problem = null;
    });
    final id = widget.post.id;
    try {
      await call(ref.read(apiClientProvider).content);
      if (!mounted) return;
      if (done != null) showSkToast(context, done);
      ref.invalidate(commentsProvider(id));
    } catch (error) {
      if (mounted) setState(() => _problem = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final sure = await confirmSk(
      context,
      title: 'Delete this comment?',
      message: "It will be replaced with 'Comment deleted' and can't be restored.",
      confirmLabel: 'Delete comment',
      destructive: true,
    );
    if (!sure || !mounted) return;
    await _run(
      (content) => content.deleteComment(DeleteCommentRequest(commentId: widget.comment.id), headers: UserAction().headers),
      done: 'Comment deleted',
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.comment;
    final t = context.sk;
    final text = context.skText;
    if (c.deleted) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text('Comment deleted', style: text.bodySm.copyWith(fontStyle: FontStyle.italic)),
      );
    }
    final made = parseTime(c.createdAt);
    final reply = widget.onReply;
    final small = TextButton.styleFrom(foregroundColor: t.textSecondary, padding: const EdgeInsets.symmetric(horizontal: 8), textStyle: text.label);
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MergeSemantics(
          child: InkWell(
            onTap: c.authorUsername.isEmpty ? null : () => openPath(context, '/profile/${c.authorUsername}'),
            borderRadius: BorderRadius.circular(SkRadii.sm),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                children: [
                  SkAvatar(name: c.authorName, imageUrl: ref.watch(appConfigProvider)?.imageUrl('avatars', c.authorAvatarPath), size: 32, decorative: true),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(c.authorName, style: text.label.copyWith(fontSize: 14)),
                        if (made != null) Text(shortTime(made, now: ref.watch(nowProvider)()), style: text.caption),
                        if (c.pinned) const SkTag('Pinned by the author', icon: Ph.pushPin),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 42),
          child: LinkedText(c.body, style: text.body.copyWith(fontSize: 15)),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 34),
          child: Wrap(
            children: [
              if (reply != null) TextButton(onPressed: reply, style: small, child: const Text('Reply')),
              if (reply != null && widget.post.card.isMine)
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => _run(
                          (content) => content.pinComment(
                            PinCommentRequest(commentId: c.id, pin: !c.pinned),
                            headers: UserAction().headers,
                          ),
                        ),
                  style: small,
                  child: Text(c.pinned ? 'Unpin' : 'Pin'),
                ),
              if (c.canDelete) TextButton(onPressed: _busy ? null : _delete, style: small, child: const Text('Delete')),
              if (!c.isMine)
                TextButton(
                  onPressed: () => showReportSheet(context, target: ReportTarget.comment, id: c.id),
                  style: small,
                  child: const Text('Report'),
                ),
            ],
          ),
        ),
        if (_problem != null)
          Padding(
            padding: const EdgeInsets.only(left: 42, bottom: 8),
            child: Semantics(
              liveRegion: true,
              child: Text(ApiFailure.from(_problem!).message, style: text.caption.copyWith(color: t.textError)),
            ),
          ),
      ],
    );
    if (!c.pinned) return body;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: t.borderDefault),
        borderRadius: BorderRadius.circular(SkRadii.md),
      ),
      child: body,
    );
  }
}

/// Where a comment or a reply is written, at the bottom of the screen above the keyboard.
class CommentBox extends ConsumerStatefulWidget {
  const CommentBox({super.key, required this.post, required this.focusNode, this.replyTo, required this.onReplyClosed, required this.onSent});

  final Post post;
  final FocusNode focusNode;

  /// The comment being answered; null for a new one.
  final Comment? replyTo;
  final VoidCallback onReplyClosed;
  final VoidCallback onSent;

  @override
  ConsumerState<CommentBox> createState() => _CommentBoxState();
}

class _CommentBoxState extends ConsumerState<CommentBox> {
  final _text = TextEditingController();
  final _key = RetryKey();
  bool _busy = false;
  Object? _problem;

  @override
  void initState() {
    super.initState();
    // The cursor moves without the text changing, and either can start or end an "@name".
    _text.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final body = _text.text.trim();
    if (body.isEmpty || _busy) return;
    setState(() {
      _busy = true;
      _problem = null;
    });
    final parent = widget.replyTo?.id ?? '';
    try {
      await ref
          .read(apiClientProvider)
          .content
          .addComment(
            AddCommentRequest(postId: widget.post.id, parentId: parent, body: body),
            headers: _key.of('$parent $body').headers,
          );
      _key.done();
      if (!mounted) return;
      _text.clear();
      ref.invalidate(commentsProvider(widget.post.id));
      widget.onSent();
    } catch (error) {
      if (mounted) setState(() => _problem = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  List<MentionCandidate> _suggestions(ActiveMention active) {
    final config = ref.watch(appConfigProvider);
    final card = widget.post.card;
    final inThread = <MentionCandidate>[
      if (!card.isMine) (username: card.authorUsername, name: card.authorName, avatarUrl: config?.imageUrl('avatars', card.authorAvatarPath), inThread: true),
      for (final c in ref.watch(commentsProvider(widget.post.id)).value ?? const <Comment>[])
        if (!c.deleted && !c.isMine) (username: c.authorUsername, name: c.authorName, avatarUrl: config?.imageUrl('avatars', c.authorAvatarPath), inThread: true),
    ];
    return filterMentions(mergeMentions([...inThread, ...ref.watch(mentionFriendsProvider).value ?? const []]), active.query);
  }

  void _mention(ActiveMention active, MentionCandidate person) {
    final next = applyMention(_text.text, active, person.username);
    _text.value = TextEditingValue(
      text: next.text,
      selection: TextSelection.collapsed(offset: next.caret),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sk;
    final text = context.skText;
    final caret = _text.selection.isCollapsed ? _text.selection.baseOffset : -1;
    final active = widget.focusNode.hasFocus && caret >= 0 ? findActiveMention(_text.text, caret) : null;
    final people = active == null ? const <MentionCandidate>[] : _suggestions(active);
    final replyTo = widget.replyTo;
    final label = replyTo == null ? 'Add a comment' : 'Reply to ${replyTo.authorName}';
    final left = commentMax - _text.text.length;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.bgElevated,
        border: Border(top: BorderSide(color: t.borderDefault)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (people.isNotEmpty)
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 200),
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  children: [
                    for (final person in people)
                      ListTile(
                        dense: true,
                        minTileHeight: 48,
                        leading: SkAvatar(name: person.name, imageUrl: person.avatarUrl, size: 28, decorative: true),
                        title: Text(person.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.label.copyWith(fontSize: 14)),
                        subtitle: Text('@${person.username} · ${person.inThread ? 'In thread' : 'Friend'}', maxLines: 1, overflow: TextOverflow.ellipsis, style: text.caption),
                        onTap: () => _mention(active!, person),
                      ),
                  ],
                ),
              ),
            if (replyTo != null)
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Text('Replying to ${replyTo.authorName}', maxLines: 1, overflow: TextOverflow.ellipsis, style: text.caption),
                    ),
                    SkIconButton(icon: Ph.x, label: 'Stop replying', onPressed: widget.onReplyClosed),
                  ],
                ),
              ),
            if (_problem != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Semantics(
                  liveRegion: true,
                  child: Text(ApiFailure.from(_problem!).message, style: text.bodySm.copyWith(color: t.textError)),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Semantics(
                      label: label,
                      child: TextField(
                        controller: _text,
                        focusNode: widget.focusNode,
                        minLines: 1,
                        maxLines: 5,
                        inputFormatters: [LengthLimitingTextInputFormatter(commentMax)],
                        textCapitalization: TextCapitalization.sentences,
                        keyboardType: TextInputType.multiline,
                        style: text.body,
                        decoration: InputDecoration(
                          hintText: replyTo == null ? 'Write a comment' : 'Write a reply',
                          hintStyle: text.body.copyWith(color: t.textSecondary),
                          filled: true,
                          fillColor: t.surfaceLo,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(SkRadii.xl), borderSide: BorderSide.none),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(SkRadii.xl),
                            borderSide: BorderSide(color: t.focusRing, width: 2),
                          ),
                          counterText: left <= 100 ? '$left left' : null,
                        ),
                      ),
                    ),
                  ),
                  if (_busy)
                    const SizedBox.square(
                      dimension: 48,
                      child: Padding(
                        padding: EdgeInsets.all(14),
                        child: CircularProgressIndicator(strokeWidth: 2.5, semanticsLabel: 'Sending'),
                      ),
                    )
                  else
                    SkIconButton(
                      icon: Ph.paperPlaneRight,
                      label: replyTo == null ? 'Comment' : 'Reply',
                      selected: _text.text.trim().isNotEmpty,
                      onPressed: _text.text.trim().isEmpty ? null : _send,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
