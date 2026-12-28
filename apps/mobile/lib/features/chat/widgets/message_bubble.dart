import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skilient/core/ui/image_source.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/chat/data/batches.dart';
import 'package:skilient/features/chat/data/chat_disk.dart';
import 'package:skilient/features/chat/data/models.dart';
import 'package:skilient/features/chat/data/rules.dart';
import 'package:skilient/features/chat/widgets/chat_parts.dart';
import 'package:skilient/features/chat/widgets/photo_screen.dart';
import 'package:skilient/shared/linked_text.dart';
import 'package:skilient/shared/time.dart';

/// What can be done to a message, from the conversation around it. A null one can't be done to this message.
class MessageActions {
  const MessageActions({required this.onMenu, this.onReply, this.onReact, this.onJump, this.onRetry});

  final VoidCallback onMenu;
  final VoidCallback? onReply;
  final void Function(String emoji)? onReact;

  /// To the message this one replies to.
  final VoidCallback? onJump;
  final VoidCallback? onRetry;
}

/// One message with everything around its bubble. The whole row answers a long press, a double tap and a swipe, and
/// TalkBack reads it as one thing with its actions.
class MessageBubble extends ConsumerWidget {
  const MessageBubble(this.row, {super.key, required this.threadId, required this.actions, this.sender, this.showSender = false, this.quoted = '', this.tick, this.newestMine = false, this.highlighted = false});

  final MessageRow row;
  final String threadId;
  final MessageActions actions;

  /// Who wrote it, in a room; null for someone who has left.
  final ChatPerson? sender;
  final bool showSender;

  /// Who wrote the message it replies to.
  final String quoted;

  /// How far this person's own message got; null for someone else's.
  final Tick? tick;

  /// Their last one says how far in words.
  final bool newestMine;

  /// Just jumped to.
  final bool highlighted;

  ChatMessage get _m => row.message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.sk, text = context.skText, m = _m;
    final mine = row.mine, out = row.outgoing;
    final name = sender?.name ?? 'Former member';
    final failed = tick == Tick.failed;
    final photo = _photoAction(context, ref);
    final link = m.deleted ? null : RegExp(r'https?://[^\s<>"]+', caseSensitive: false).firstMatch(m.body)?.group(0);
    final open = failed ? actions.onRetry : photo ?? (m.sharedPostId.isEmpty ? null : () => context.push('/post/${m.sharedPostId}').ignore());

    final bubble = ConstrainedBox(
      constraints: BoxConstraints(minHeight: 44, minWidth: 44, maxWidth: MediaQuery.sizeOf(context).width * 0.78),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: m.deleted ? t.bgSubtle : (mine ? t.interactivePrimarySubtle : t.surfaceHi),
          border: Border.all(color: failed ? t.error : (highlighted ? t.focusRing : t.cardBorder), width: highlighted ? 2 : 1),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(!mine && !row.first ? 6 : 18),
            topRight: Radius.circular(mine && !row.first ? 6 : 18),
            bottomLeft: Radius.circular(!mine ? 6 : 18),
            bottomRight: Radius.circular(mine ? 6 : 18),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
          child: m.deleted
              ? Text(ChatMessage.deletedExcerpt, style: text.body.copyWith(height: 1.4, color: t.textSecondary, fontStyle: FontStyle.italic))
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (m.replyTo case final reply?) _Quote(name: quoted, excerpt: reply.excerpt, onTap: actions.onJump),
                    if (m.image case final image?) Padding(padding: EdgeInsets.only(bottom: m.body.isEmpty ? 0 : 6), child: _Photo(image, threadId: threadId, progress: out?.progress, uploading: tick == Tick.sending, onTap: photo)),
                    if (m.body.isNotEmpty) LinkedText(m.body, style: text.body.copyWith(height: 1.4), linkColor: t.infoInk),
                    if (m.shared) _Shared(m.sharedPostId),
                    if (m.link case final link? when m.image == null && !m.shared) _LinkCard(link),
                  ],
                ),
        ),
      ),
    );

    final meta = <InlineSpan>[
      if (failed)
        TextSpan(text: out?.problem == null ? 'Not sent. Tap to try again.' : 'Not sent. ${out!.problem} Tap to try again.', style: TextStyle(color: t.textError))
      else if (tick == Tick.sending)
        const TextSpan(text: 'Sending…')
      else if (row.last || m.edited || m.pinned) ...[
        TextSpan(text: clockTime(m.createdAt)),
        if (m.edited && !m.deleted) const TextSpan(text: ' · edited'),
        if (m.pinned) const TextSpan(text: ' · pinned'),
        if (newestMine && tick != null) TextSpan(text: ' · ${TickIcon.label(tick!)}'),
      ],
    ];

    final content = Column(
      crossAxisAlignment: mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        if (showSender && row.first)
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 2),
            child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.caption.copyWith(fontWeight: FontWeight.w600)),
          ),
        bubble,
        if (m.reactions.isNotEmpty) _Reactions(m.reactions, onReact: actions.onReact),
        if (meta.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 4, right: 4, top: 2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(child: Text.rich(TextSpan(children: meta), style: text.caption.copyWith(fontSize: 12, height: 1.35))),
                if (tick != null && !m.deleted) ...[const SizedBox(width: 4), TickIcon(tick!, size: 14)],
              ],
            ),
          ),
      ],
    );

    return Semantics(
      container: true,
      label: [
        mine ? 'You' : name,
        if (m.replyTo != null) 'replying to $quoted, ${m.replyTo!.excerpt}',
        if (m.deleted) ChatMessage.deletedExcerpt else ...[if (m.image != null) 'Photo', if (m.body.isNotEmpty) m.body, if (m.shared) 'Shared post'],
        clockTime(m.createdAt),
        if (m.edited && !m.deleted) 'edited',
        if (m.pinned) 'pinned',
        for (final r in m.reactions) '${r.emoji} ${r.count}${r.mine ? ', including you' : ''}',
        if (tick != null) TickIcon.label(tick!),
        if (failed && out?.problem != null) out!.problem!,
      ].join('. '),
      excludeSemantics: true,
      onTap: open,
      onLongPress: m.deleted ? null : actions.onMenu,
      customSemanticsActions: {
        const CustomSemanticsAction(label: 'Reply'): ?actions.onReply,
        if (actions.onReact case final react?) const CustomSemanticsAction(label: 'React with a heart'): () => react(heart),
        const CustomSemanticsAction(label: 'Go to the message it replies to'): ?actions.onJump,
        if (link != null) const CustomSemanticsAction(label: 'Open the link'): () => openAddress(context, ref, Uri.parse(link)),
        const CustomSemanticsAction(label: 'Try again'): ?actions.onRetry,
      },
      child: _Swipe(
        onReply: actions.onReply,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: failed ? actions.onRetry : null,
          onLongPress: m.deleted
              ? null
              : () {
                  HapticFeedback.mediumImpact().ignore();
                  actions.onMenu();
                },
          onDoubleTap: actions.onReact == null
              ? null
              : () {
                  HapticFeedback.lightImpact().ignore();
                  actions.onReact!(heart);
                },
          child: Padding(
            padding: EdgeInsets.fromLTRB(12, row.first ? 6 : 2, 12, 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: mine ? MainAxisAlignment.end : MainAxisAlignment.start,
              children: [
                if (showSender) ...[
                  SizedBox(
                    width: 28,
                    child: row.last ? SkAvatar(name: name, imageUrl: sender?.blocked ?? true ? null : sender!.avatarUrl, size: 28, decorative: true) : null,
                  ),
                  const SizedBox(width: 8),
                ],
                Flexible(child: content),
              ],
            ),
          ),
        ),
      ),
    );
  }

  VoidCallback? _photoAction(BuildContext context, WidgetRef ref) {
    final image = _m.image;
    if (image == null || row.outgoing != null) return null;
    return () {
      final provider = photoOf(ref, threadId, image);
      if (provider != null) showPhoto(context, provider);
    };
  }
}

/// The photo from this phone, or by its signed link; null until there is one, and for one that is gone.
ImageProvider? photoOf(WidgetRef ref, String threadId, ChatImage image) {
  if (image.file case final file?) return ref.read(chatDiskProvider).imageAt(file);
  final url = ref.read(chatImagesProvider(threadId))[image.path];
  return url == null ? null : SkImages.provider(url);
}

class _Photo extends ConsumerWidget {
  const _Photo(this.image, {required this.threadId, required this.uploading, this.progress, this.onTap});

  final ChatImage image;
  final String threadId;
  final bool uploading;
  final double? progress;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.sk;
    // Tall screenshots are cut to a sensible height; the whole of it opens on a tap.
    final shape = image.aspectRatio.clamp(0.7, 2.2);
    final Widget photo;
    if (image.file == null && image.path.isNotEmpty) {
      ref.read(chatImagesProvider(threadId).notifier).want(image.path);
      final links = ref.watch(chatImagesProvider(threadId).select((all) => (all.containsKey(image.path), all[image.path])));
      photo = switch (links) {
        (_, final String url) => SkPhoto(url: url, label: 'Photo', aspectRatio: shape, onTap: onTap),
        (true, _) => AspectRatio(
          aspectRatio: shape,
          child: ColoredBox(color: t.borderMuted, child: Icon(Ph.imageBroken, size: 28, color: t.textSecondary)),
        ),
        _ => AspectRatio(aspectRatio: shape, child: const SkSkeleton(radius: SkRadii.md)),
      };
    } else if (image.file case final file?) {
      photo = SkPhoto(url: '', label: 'Photo', aspectRatio: shape, image: ref.watch(chatDiskProvider).imageAt(file), onTap: onTap);
    } else {
      photo = AspectRatio(aspectRatio: shape, child: const SkSkeleton(radius: SkRadii.md));
    }
    return SizedBox(
      width: 240,
      child: Stack(
        alignment: Alignment.center,
        children: [
          photo,
          if (uploading)
            Container(
              width: 52,
              height: 52,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(shape: BoxShape.circle, color: t.ink.withValues(alpha: 0.72)),
              child: CircularProgressIndicator(value: progress ?? (context.reducedMotion ? 0 : null), strokeWidth: 3, color: t.onInk, backgroundColor: t.onInk.withValues(alpha: 0.3)),
            ),
        ],
      ),
    );
  }
}

class _Quote extends StatelessWidget {
  const _Quote({required this.name, required this.excerpt, this.onTap});

  final String name, excerpt;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(SkRadii.sm),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.only(left: 8, right: 4),
          decoration: BoxDecoration(border: Border(left: BorderSide(color: context.sk.borderStrong, width: 2))),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.skText.label.copyWith(color: context.sk.textSecondary)),
              Text(excerpt, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.skText.bodySm.copyWith(height: 1.35)),
            ],
          ),
        ),
      ),
    ),
  );
}

/// A shared post, as this reader may see it (web's `SharedPostCard`). No counts of any kind.
class _Shared extends ConsumerWidget {
  const _Shared(this.postId);

  final String postId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.sk, text = context.skText;
    if (postId.isNotEmpty) ref.read(sharedPostsProvider.notifier).want(postId);
    final (known, post) = ref.watch(sharedPostsProvider.select((all) => (postId.isEmpty || all.containsKey(postId), all[postId])));
    if (!known) return const Padding(padding: EdgeInsets.only(top: 4), child: SkSkeleton(width: 220, height: 72, radius: SkRadii.md));
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Material(
        color: t.bgSubtle,
        borderRadius: BorderRadius.circular(SkRadii.md),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: post == null ? null : () => context.push('/post/${post.id}').ignore(),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: post == null
                ? Text("This post isn't available", style: text.bodySm.copyWith(fontStyle: FontStyle.italic))
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text.rich(
                        TextSpan(
                          children: [
                            const TextSpan(text: 'Post by '),
                            TextSpan(text: post.author, style: TextStyle(color: t.textPrimary, fontWeight: FontWeight.w600)),
                            if (post.when.isNotEmpty) TextSpan(text: ' · ${post.when}'),
                          ],
                        ),
                        style: text.caption,
                      ),
                      const SizedBox(height: 2),
                      Text(post.excerpt, maxLines: 4, overflow: TextOverflow.ellipsis, style: text.bodySm.copyWith(color: t.textPrimary)),
                      if (post.images > 0) Text(post.images == 1 ? '1 image' : '${post.images} images', style: text.caption),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _LinkCard extends ConsumerWidget {
  const _LinkCard(this.link);

  final ChatLink link;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.sk, text = context.skText;
    final url = Uri.tryParse(link.url);
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Material(
        color: t.bgSubtle,
        borderRadius: BorderRadius.circular(SkRadii.md),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: url == null ? null : () => openAddress(context, ref, url),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (link.siteName.isNotEmpty) Text(link.siteName, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.caption),
                Text(link.title.isEmpty ? link.url : link.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: text.label),
                if (link.description.isNotEmpty) Text(link.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: text.bodySm),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Reactions extends StatelessWidget {
  const _Reactions(this.reactions, {this.onReact});

  final List<ChatReaction> reactions;
  final void Function(String emoji)? onReact;

  @override
  Widget build(BuildContext context) {
    final t = context.sk;
    return Wrap(
      children: [
        for (final r in reactions)
          // Drawn small, with the full 48 dp to press.
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onReact == null ? null : () => onReact!(r.emoji),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              child: Align(
                alignment: Alignment.topCenter,
                widthFactor: 1,
                heightFactor: 1,
                child: Container(
                  margin: const EdgeInsets.fromLTRB(2, 3, 2, 0),
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: r.mine ? t.selectedBg : t.surfaceHi,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: r.mine ? t.selectedBorder : t.borderDefault),
                  ),
                  child: Text('${r.emoji} ${r.count}', style: context.skText.caption.copyWith(height: 1.4, color: t.textPrimary)),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Drags a message to the right to reply to it.
class _Swipe extends StatefulWidget {
  const _Swipe({required this.child, this.onReply});

  final Widget child;
  final VoidCallback? onReply;

  @override
  State<_Swipe> createState() => _SwipeState();
}

class _SwipeState extends State<_Swipe> with SingleTickerProviderStateMixin {
  /// Letting go past this replies.
  static const _enough = 56.0, _most = 80.0;

  late final AnimationController _back = AnimationController(vsync: this, duration: SkDurations.base)..addListener(() => setState(() => _by = _from * (1 - Curves.easeOut.transform(_back.value))));
  double _by = 0, _from = 0;
  bool _armed = false;

  @override
  void dispose() {
    _back.dispose();
    super.dispose();
  }

  void _drag(DragUpdateDetails details) {
    final by = (_by + details.delta.dx).clamp(0.0, _most);
    final armed = by >= _enough;
    if (armed && !_armed) HapticFeedback.selectionClick().ignore();
    setState(() {
      _by = by;
      _armed = armed;
    });
  }

  void _release() {
    if (_armed) widget.onReply?.call();
    _armed = false;
    _from = _by;
    if (context.reducedMotion) {
      setState(() => _by = 0);
    } else {
      _back.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.onReply == null) return widget.child;
    return GestureDetector(
      excludeFromSemantics: true,
      onHorizontalDragStart: (_) => _back.stop(),
      onHorizontalDragUpdate: _drag,
      onHorizontalDragEnd: (_) => _release(),
      onHorizontalDragCancel: _release,
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          if (_by > 0)
            Positioned(
              left: 16,
              child: Opacity(
                opacity: (_by / _enough).clamp(0.0, 1.0),
                child: Icon(_armed ? Ph.arrowBendUpLeftFill : Ph.arrowBendUpLeft, color: _armed ? context.sk.accentFill : context.sk.textSecondary),
              ),
            ),
          Transform.translate(offset: Offset(_by, 0), child: widget.child),
        ],
      ),
    );
  }
}
