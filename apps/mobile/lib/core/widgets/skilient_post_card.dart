import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/feed_models.dart';
import '../theme/skilient_theme.dart';
import 'skilient_avatar.dart';
import 'skilient_card.dart';
import 'skilient_pill.dart';

/// Shared Skilient post card.
///
/// Strict product constraint: posts NEVER have likes, reactions, or saves.
/// Allowed actions are Comment, Share to chat, Poll vote (on poll posts),
/// Event RSVP (on event posts), and overflow actions (Hide / Report / Edit / Delete).
class SkilientPostCard extends StatelessWidget {
  const SkilientPostCard({
    super.key,
    required this.post,
    this.avatarUrl,
    this.mediaUrls = const [],
    this.onTap,
    this.onAuthorTap,
    this.onCommentTap,
    this.onShareTap,
    this.onPhotoTap,
    this.onVotePoll,
    this.onRsvpEvent,
    this.onReportTap,
    this.onHideTap,
    this.onDeleteTap,
  });

  final PostCard post;
  final String? avatarUrl;
  final List<String> mediaUrls;
  final VoidCallback? onTap;
  final VoidCallback? onAuthorTap;
  final VoidCallback? onCommentTap;
  final VoidCallback? onShareTap;
  final void Function(int index)? onPhotoTap;
  final void Function(int position)? onVotePoll;
  final void Function(String status)? onRsvpEvent;
  final VoidCallback? onReportTap;
  final VoidCallback? onHideTap;
  final VoidCallback? onDeleteTap;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final tier = SkilientTier.tryParse(post.authorTier);

    return SkilientCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SkilientAvatar(
                name: post.authorName.isNotEmpty
                    ? post.authorName
                    : post.authorUsername,
                imageUrl: avatarUrl,
                tier: tier,
                size: 40,
                onTap: onAuthorTap,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: onAuthorTap,
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              post.authorName.isNotEmpty
                                  ? post.authorName
                                  : '@${post.authorUsername}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.sklText.titleMedium,
                            ),
                          ),
                          if (tier != null) ...[
                            const SizedBox(width: 6),
                            TierBadge(tier: tier, compact: true),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          if (post.authorUsername.isNotEmpty)
                            Text(
                              '@${post.authorUsername}',
                              style: context.sklText.bodySmall,
                            ),
                          if (post.authorUsername.isNotEmpty &&
                              post.createdAt.isNotEmpty)
                            Text(' · ', style: context.sklText.bodySmall),
                          if (post.createdAt.isNotEmpty)
                            Text(
                              _formatRelativeTime(post.createdAt),
                              style: SkilientTypography.mono(
                                fontSize: 11,
                                color: c.faint,
                              ),
                            ),
                          if (post.audience == 'global') ...[
                            Text(' · ', style: context.sklText.bodySmall),
                            Icon(
                              SkilientIcons.globe,
                              size: 12,
                              color: c.faint,
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (_typeBadgeLabel(post.type) != null) ...[
                const SizedBox(width: 6),
                SkilientPill(
                  label: _typeBadgeLabel(post.type)!,
                  backgroundColor: post.type == 'shipped'
                      ? c.verifiedInk.withValues(alpha: c.isDark ? 0.16 : 0.10)
                      : c.surfaceSunk,
                  foregroundColor:
                      post.type == 'shipped' ? c.verifiedInk : c.muted,
                  borderColor: post.type == 'shipped'
                      ? c.verifiedInk.withValues(alpha: 0.35)
                      : c.glassBorder,
                ),
              ],
              _OverflowMenu(
                isMine: post.isMine,
                onHideTap: onHideTap,
                onReportTap: onReportTap,
                onDeleteTap: onDeleteTap,
              ),
            ],
          ),

          if (post.body.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(post.body, style: context.sklText.bodyLarge),
          ],

          // Media thumbnails (up to 4 WebP images; never video)
          if (mediaUrls.isNotEmpty) ...[
            const SizedBox(height: 12),
            _MediaGrid(urls: mediaUrls, onPhotoTap: onPhotoTap),
          ],

          // Poll block
          if (post.poll != null) ...[
            const SizedBox(height: 12),
            _PollBlock(poll: post.poll!, onVote: onVotePoll),
          ],

          // Event RSVP block
          if (post.event != null) ...[
            const SizedBox(height: 12),
            _EventBlock(event: post.event!, onRsvp: onRsvpEvent),
          ],

          // Footer: strictly Comment and Share to chat (NO likes/reactions/saves)
          const SizedBox(height: 12),
          Divider(color: c.hairline, height: 1),
          const SizedBox(height: 8),
          Row(
            children: [
              _FooterAction(
                icon: SkilientIcons.comment,
                label: post.commentCount > 0 ? '${post.commentCount}' : 'Comment',
                onTap: onCommentTap,
              ),
              const SizedBox(width: 12),
              _FooterAction(
                icon: SkilientIcons.share,
                label: 'Share to chat',
                onTap: onShareTap,
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String? _typeBadgeLabel(String type) {
    switch (type) {
      case 'shipped':
        return 'Shipped';
      case 'invite':
        return 'Invite';
      case 'announcement':
        return 'Announcement';
      case 'event':
        return 'Event';
      case 'poll':
        return 'Poll';
      default:
        return null;
    }
  }

  static String _formatRelativeTime(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;
    final diff = DateTime.now().toUtc().difference(dt.toUtc());
    if (diff.inMinutes < 1) return 'now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    if (diff.inDays < 7) return '${diff.inDays}d';
    return DateFormat('d MMM').format(dt.toLocal());
  }
}

class _OverflowMenu extends StatelessWidget {
  const _OverflowMenu({
    required this.isMine,
    this.onHideTap,
    this.onReportTap,
    this.onDeleteTap,
  });

  final bool isMine;
  final VoidCallback? onHideTap;
  final VoidCallback? onReportTap;
  final VoidCallback? onDeleteTap;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final items = <PopupMenuEntry<String>>[];
    if (isMine && onDeleteTap != null) {
      items.add(const PopupMenuItem(value: 'delete', child: Text('Delete post')));
    }
    if (!isMine && onHideTap != null) {
      items.add(const PopupMenuItem(value: 'hide', child: Text('Hide post')));
    }
    if (!isMine && onReportTap != null) {
      items.add(const PopupMenuItem(value: 'report', child: Text('Report post')));
    }
    if (items.isEmpty) return const SizedBox.shrink();

    return PopupMenuButton<String>(
      icon: Icon(SkilientIcons.more, size: 20, color: c.muted),
      onSelected: (value) {
        switch (value) {
          case 'delete':
            onDeleteTap?.call();
          case 'hide':
            onHideTap?.call();
          case 'report':
            onReportTap?.call();
        }
      },
      itemBuilder: (_) => items,
    );
  }
}

class _MediaGrid extends StatelessWidget {
  const _MediaGrid({required this.urls, this.onPhotoTap});

  final List<String> urls;
  final void Function(int index)? onPhotoTap;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final count = urls.length.clamp(1, 4);
    if (count == 1) {
      return GestureDetector(
        onTap: () => onPhotoTap?.call(0),
        child: ClipRRect(
          borderRadius: SkilientRadii.wellBorder,
          child: AspectRatio(
            aspectRatio: 16 / 10,
            child: CachedNetworkImage(
              imageUrl: urls.first,
              fit: BoxFit.cover,
              placeholder: (_, _) => Container(color: c.surfaceSunk),
              errorWidget: (_, _, _) => Container(
                color: c.surfaceSunk,
                alignment: Alignment.center,
                child: Icon(SkilientIcons.imageBroken, color: c.muted),
              ),
            ),
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 6,
        mainAxisSpacing: 6,
        childAspectRatio: 1.25,
      ),
      itemCount: count,
      itemBuilder: (_, index) => GestureDetector(
        onTap: () => onPhotoTap?.call(index),
        child: ClipRRect(
          borderRadius: SkilientRadii.wellBorder,
          child: CachedNetworkImage(
            imageUrl: urls[index],
            fit: BoxFit.cover,
            placeholder: (_, _) => Container(color: c.surfaceSunk),
            errorWidget: (_, _, _) => Container(
              color: c.surfaceSunk,
              alignment: Alignment.center,
              child: Icon(SkilientIcons.imageBroken, color: c.muted),
            ),
          ),
        ),
      ),
    );
  }
}

class _PollBlock extends StatelessWidget {
  const _PollBlock({required this.poll, this.onVote});

  final PostPoll poll;
  final void Function(int position)? onVote;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final showResults = poll.closed || poll.myVote > 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final opt in poll.options) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              onTap: poll.closed || poll.myVote > 0 || onVote == null
                  ? null
                  : () => onVote!(opt.position),
              borderRadius: SkilientRadii.wellBorder,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: poll.myVote == opt.position
                      ? c.selectedBg
                      : c.surfaceSunk,
                  borderRadius: SkilientRadii.wellBorder,
                  border: Border.all(
                    color: poll.myVote == opt.position
                        ? c.selectedBorder
                        : c.glassBorder,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        opt.label,
                        style: context.sklText.bodyMedium?.copyWith(
                          fontWeight: poll.myVote == opt.position
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                    if (showResults && opt.votes >= 0)
                      Text(
                        poll.total > 0
                            ? '${((opt.votes / poll.total) * 100).round()}%'
                            : '0%',
                        style: SkilientTypography.mono(
                          fontSize: 12,
                          color: c.muted,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
        Text(
          poll.closed
              ? 'Poll closed · ${poll.total} votes'
              : '${poll.total} votes',
          style: SkilientTypography.mono(fontSize: 11, color: c.faint),
        ),
      ],
    );
  }
}

class _EventBlock extends StatelessWidget {
  const _EventBlock({required this.event, this.onRsvp});

  final PostEventDetails event;
  final void Function(String status)? onRsvp;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.surfaceSunk,
        borderRadius: SkilientRadii.wellBorder,
        border: Border.all(color: c.glassBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(SkilientIcons.calendar, size: 15, color: c.muted),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  event.place.isNotEmpty
                      ? '${event.startsAt} · ${event.place}'
                      : event.startsAt,
                  style: context.sklText.bodySmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              SkilientPill(
                label: 'Going (${event.going})',
                selected: event.mine == 'going',
                onTap: onRsvp == null
                    ? null
                    : () => onRsvp!(event.mine == 'going' ? '' : 'going'),
              ),
              const SizedBox(width: 8),
              SkilientPill(
                label: 'Interested (${event.interested})',
                selected: event.mine == 'interested',
                onTap: onRsvp == null
                    ? null
                    : () => onRsvp!(
                          event.mine == 'interested' ? '' : 'interested',
                        ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FooterAction extends StatelessWidget {
  const _FooterAction({
    required this.icon,
    required this.label,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return InkWell(
      onTap: onTap,
      borderRadius: SkilientRadii.pillBorder,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 17, color: c.muted),
            const SizedBox(width: 6),
            Text(
              label,
              style: SkilientTypography.ui(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: c.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
