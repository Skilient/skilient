import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/post/links.dart';
import 'package:skilient/features/post/post.dart';
import 'package:skilient/features/post/post_views.dart';
import 'package:skilient/features/post/posts.dart';
import 'package:skilient/features/post/share_sheet.dart';
import 'package:skilient/features/post/widgets/face.dart';
import 'package:skilient/features/post/widgets/post_menu.dart';
import 'package:skilient/features/post/widgets/post_parts.dart';
import 'package:skilient/features/post/widgets/survey_strip.dart';
import 'package:skilient/features/post/widgets/tier_badge.dart';
import 'package:skilient/providers.dart';
import 'package:skilient/shared/linked_text.dart';
import 'package:skilient/shared/time.dart';

/// One post, of any kind (apps/web/components/posts/post-card.tsx). There are no likes, reactions or saves, and
/// nothing counts views or shares.
class PostCardView extends ConsumerWidget {
  const PostCardView({super.key, required this.postId, this.onItsPage = false, this.onDeleted});

  final String postId;

  /// On the post's own page the comments are right under it, so nothing leads there.
  final bool onItsPage;
  final VoidCallback? onDeleted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final post = ref.watch(postsProvider.select((posts) => posts[postId]));
    // Deleted, or its author was just blocked.
    if (post == null) return const SizedBox.shrink();
    if (post.folded != null) return _FoldedPost(post);
    return QualifiedView(
      postId: postId,
      track: !post.card.isMine,
      builder: (context, qualified) => SkCard(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        child: _Content(post: post, qualified: qualified, onItsPage: onItsPage, onDeleted: onDeleted),
      ),
    );
  }
}

class _Content extends ConsumerWidget {
  const _Content({required this.post, required this.qualified, required this.onItsPage, required this.onDeleted});

  final Post post;
  final bool qualified, onItsPage;
  final VoidCallback? onDeleted;

  /// The content's right edge; the menu's touch area reaches further out.
  static const _inset = EdgeInsets.only(right: 8);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final card = post.card;
    final text = context.skText;
    final now = ref.watch(nowProvider)();
    final label = postTypeLabels[card.type];
    final pinned = post.pinnedAt(now);
    void openPost() => openPath(context, '/post/${post.id}');

    final parts = <Widget>[
      if (label != null || pinned)
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            if (label != null)
              SkTag(
                label,
                icon: switch (card.type) {
                  'shipped' => Ph.rocketLaunch,
                  'announcement' => Ph.megaphone,
                  'event' => Ph.calendarBlank,
                  'poll' => Ph.chartBarHorizontal,
                  _ => Ph.usersThree,
                },
                color: context.sk.textPrimary,
              ),
            if (pinned) const SkTag('Pinned', icon: Ph.pushPin),
          ],
        ),
      if (card.body.isNotEmpty)
        if (onItsPage) LinkedText(card.body) else _TapHeight(onTap: openPost, child: LinkedText(card.body)),
      if (card.media.isNotEmpty) PostImages(images: card.media, onOpen: (n) => openPath(context, '/post/${post.id}/photo/$n${onItsPage ? '?from=post' : ''}')),
      if (card.hasEvent()) EventBlock(postId: post.id, event: card.event),
      if (card.hasPoll()) PollBlock(postId: post.id, poll: card.poll, isMine: card.isMine),
      if (card.type == 'invite' || card.type == 'shipped') VentureBlock(post: post),
      if (card.hasLink() && card.media.isEmpty) LinkPreview(link: card.link),
      if (post.survey == null)
        if (post.publicLine.isNotEmpty)
          Text(publicLineText(post.publicLine), style: text.bodySm)
        else if (card.isMine && onItsPage && post.surveyed)
          Text('Public summary appears after 3 answers.', style: text.bodySm),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _Byline(post: post, now: now),
            ),
            PostMenu(post: post, onDeleted: onDeleted),
          ],
        ),
        for (final part in parts) Padding(padding: _inset.copyWith(top: 10), child: part),
        const SizedBox(height: 6),
        Padding(
          padding: _inset,
          child: Wrap(
            spacing: 4,
            children: [
              if (!onItsPage)
                _Action(
                  icon: Ph.chatCircle,
                  label: card.commentCount == 0 ? 'Comment' : '${card.commentCount} ${card.commentCount == 1 ? 'comment' : 'comments'}',
                  onPressed: () => openPath(context, '/post/${post.id}#comments'),
                ),
              _Action(icon: Ph.paperPlaneTilt, label: 'Share', onPressed: () => unawaited(showShareSheet(context, post.id))),
            ],
          ),
        ),
        if (post.survey != null)
          Padding(
            padding: _inset.copyWith(bottom: 6),
            child: SurveyStrip(post: post, qualified: qualified),
          ),
      ],
    );
  }
}

/// Words that open the post, with room for a finger over even one line of them.
class _TapHeight extends StatelessWidget {
  const _TapHeight({required this.onTap, required this.child});

  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    // TalkBack reads the words, and any link in them, on their own; the comments button leads to the same page.
    excludeFromSemantics: true,
    borderRadius: BorderRadius.circular(SkRadii.sm),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Align(alignment: Alignment.centerLeft, heightFactor: 1, child: child),
      ),
    ),
  );
}

class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.label, required this.onPressed});

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: onPressed,
    style: TextButton.styleFrom(foregroundColor: context.sk.textPrimary, padding: const EdgeInsets.only(left: 8, right: 12)),
    icon: Icon(icon, size: 20),
    label: Text(label),
  );
}

/// Whose post, their tier, when, and who sees it. It opens their profile, or the society's page.
class _Byline extends ConsumerWidget {
  const _Byline({required this.post, required this.now});

  final Post post;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final card = post.card;
    final society = post.society;
    final config = ref.watch(appConfigProvider);
    final text = context.skText;
    final made = parseTime(card.createdAt);
    final page = society != null
        ? '/societies/${society.slug}'
        : card.authorUsername.isEmpty
        ? null
        : '/profile/${card.authorUsername}';
    return MergeSemantics(
      child: Semantics(
        button: page != null,
        child: InkWell(
          onTap: page == null ? null : () => openPath(context, page),
          borderRadius: BorderRadius.circular(SkRadii.sm),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(
              children: [
                Face(name: post.byline, url: society == null ? config?.imageUrl('avatars', card.authorAvatarPath) : config?.imageUrl('society-media', society.logoPath)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(post.byline, style: text.h4.copyWith(fontSize: 16)),
                          if (society != null) Text('by ${card.authorName}', style: text.caption) else if (post.tier != null) TierBadge(post.tier!),
                        ],
                      ),
                      Text(
                        [if (made != null) shortTime(made, now: now), if (card.editedAt.isNotEmpty) 'edited', post.isGlobal ? 'Global' : 'University'].join(' · '),
                        style: text.caption,
                      ),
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

/// What is left of a card after hiding it or muting its author.
class _FoldedPost extends ConsumerStatefulWidget {
  const _FoldedPost(this.post);

  final Post post;

  @override
  ConsumerState<_FoldedPost> createState() => _FoldedPostState();
}

class _FoldedPostState extends ConsumerState<_FoldedPost> {
  bool _busy = false;
  Object? _problem;

  Future<void> _undo() async {
    setState(() {
      _busy = true;
      _problem = null;
    });
    final posts = ref.read(postsProvider.notifier);
    try {
      await (widget.post.folded == Folded.hidden ? posts.hide(widget.post.id, hide: false) : posts.mute(widget.post, mute: false));
    } catch (error) {
      if (mounted) setState(() => _problem = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => PostPanel(
    padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: Text(
              _problem != null
                  ? ApiFailure.from(_problem!).message
                  : widget.post.folded == Folded.hidden
                  ? "Hidden. You'll see fewer posts like this."
                  : "You muted ${widget.post.card.authorName}. Their posts won't appear in your feeds.",
              style: context.skText.bodySm,
            ),
          ),
        ),
        TextButton(onPressed: _busy ? null : _undo, child: const Text('Undo')),
      ],
    ),
  );
}
