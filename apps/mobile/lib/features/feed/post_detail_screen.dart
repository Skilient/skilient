import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/models/feed_models.dart';
import '../../core/network/skilient_exception.dart';
import '../../core/providers.dart';
import '../../core/theme/skilient_theme.dart';
import '../../core/widgets/widgets.dart';
import 'feed_controller.dart';
import 'feed_models_ext.dart';
import 'feed_repository.dart';
import 'share_to_chat_sheet.dart';

/// Post detail and 1-level comments screen (`/post/:id`).
class PostDetailScreen extends ConsumerStatefulWidget {
  const PostDetailScreen({
    super.key,
    required this.postId,
  });

  final String postId;

  @override
  ConsumerState<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends ConsumerState<PostDetailScreen> {
  final _commentController = TextEditingController();
  final _commentFocus = FocusNode();
  final _scrollController = ScrollController();
  final DateTime _openedAt = DateTime.now();

  PostCard? _post;
  SurveyQuestion? _survey;
  List<FeedCommentItem> _comments = const [];
  FeedCommentItem? _replyTarget;

  bool _loading = true;
  bool _submittingComment = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _commentController.dispose();
    _commentFocus.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final detail = await ref
          .read(feedRepositoryProvider)
          .fetchPostDetail(widget.postId);
      if (!mounted) return;
      if (detail == null) {
        setState(() {
          _post = null;
          _loading = false;
          _error = 'This post could not be found.';
        });
        return;
      }
      setState(() {
        _post = detail.post;
        _comments = detail.comments;
        _survey = detail.survey;
        _loading = false;
      });
    } on SkilientRefusalException catch (err) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = err.message;
      });
    } on SkilientNetworkException catch (err) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = err.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Could not load this post. Try again.';
      });
    }
  }

  Future<void> _submitComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty || _submittingComment) return;
    final parentId = _replyTarget?.id ?? '';

    setState(() {
      _submittingComment = true;
      _error = null;
    });

    try {
      final repo = ref.read(feedRepositoryProvider);
      await repo.addComment(
        postId: widget.postId,
        parentId: parentId,
        body: text,
      );
      _commentController.clear();
      setState(() => _replyTarget = null);
      final refreshed = await repo.fetchPostDetail(widget.postId);
      if (!mounted) return;
      if (refreshed != null) {
        setState(() {
          _post = refreshed.post;
          _comments = refreshed.comments;
          _survey = refreshed.survey;
          _submittingComment = false;
        });
        ref.read(feedControllerProvider.notifier).syncPost(refreshed.post);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scrollController.hasClients) {
            _scrollController.animateTo(
              _scrollController.position.maxScrollExtent,
              duration: SkilientMotion.base,
              curve: SkilientMotion.standard,
            );
          }
        });
      } else {
        setState(() => _submittingComment = false);
      }
    } on SkilientRefusalException catch (err) {
      if (!mounted) return;
      setState(() {
        _submittingComment = false;
        _error = err.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _submittingComment = false;
        _error = 'Could not post your comment. Try again.';
      });
    }
  }

  Future<void> _deleteComment(FeedCommentItem comment) async {
    final previous = _comments;
    setState(() {
      _comments = _comments
          .map(
            (c) => c.id == comment.id
                ? c.copyWith(deleted: true, body: '')
                : c,
          )
          .toList();
    });
    try {
      await ref.read(feedRepositoryProvider).deleteComment(comment.id);
    } on SkilientRefusalException catch (err) {
      if (!mounted) return;
      setState(() {
        _comments = previous;
        _error = err.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _comments = previous;
        _error = 'Could not delete comment.';
      });
    }
  }

  Future<void> _togglePinComment(FeedCommentItem comment) async {
    final nextPin = !comment.pinned;
    final previous = _comments;
    setState(() {
      _comments = _comments
          .map(
            (c) => c.id == comment.id
                ? c.copyWith(pinned: nextPin)
                : (nextPin && c.pinned ? c.copyWith(pinned: false) : c),
          )
          .toList();
    });
    try {
      await ref
          .read(feedRepositoryProvider)
          .pinComment(commentId: comment.id, pin: nextPin);
    } on SkilientRefusalException catch (err) {
      if (!mounted) return;
      setState(() {
        _comments = previous;
        _error = err.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _comments = previous;
        _error = 'Could not update pinned comment.';
      });
    }
  }

  Future<void> _votePoll(int position) async {
    final post = _post;
    if (post == null || post.poll == null) return;
    try {
      final repo = ref.read(feedRepositoryProvider);
      await repo.votePoll(postId: post.id, position: position);
      final refreshed = await repo.fetchPostCard(post.id);
      if (!mounted) return;
      if (refreshed != null) {
        setState(() => _post = refreshed);
        ref.read(feedControllerProvider.notifier).syncPost(refreshed);
      }
    } on SkilientRefusalException catch (err) {
      if (!mounted) return;
      setState(() => _error = err.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Could not record your vote.');
    }
  }

  Future<void> _rsvpEvent(String status) async {
    final post = _post;
    final event = post?.event;
    if (post == null || event == null) return;
    var going = event.going;
    var interested = event.interested;
    if (event.mine == 'going') going = (going - 1).clamp(0, 1 << 30);
    if (event.mine == 'interested') {
      interested = (interested - 1).clamp(0, 1 << 30);
    }
    if (status == 'going') going++;
    if (status == 'interested') interested++;

    final updated = post.copyWith(
      event: PostEventDetails(
        startsAt: event.startsAt,
        place: event.place,
        url: event.url,
        going: going,
        interested: interested,
        mine: status,
      ),
    );
    setState(() => _post = updated);
    try {
      await ref
          .read(feedRepositoryProvider)
          .rsvpEvent(postId: post.id, status: status);
      ref.read(feedControllerProvider.notifier).syncPost(updated);
    } on SkilientRefusalException catch (err) {
      if (!mounted) return;
      setState(() {
        _post = post;
        _error = err.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _post = post;
        _error = 'Could not update RSVP.';
      });
    }
  }

  Future<void> _answerSurvey(bool positive) async {
    final current = _survey;
    if (current == null || !current.canChange) return;
    setState(() {
      _survey = SurveyQuestion(
        postId: current.postId,
        dimension: current.dimension,
        prompt: current.prompt,
        answer: positive,
        canChange: current.canChange,
        publicLines: current.publicLines,
      );
    });
    try {
      await ref.read(feedRepositoryProvider).answerSurvey(
            postId: current.postId,
            answer: positive,
            latencyMs: DateTime.now().difference(_openedAt).inMilliseconds,
          );
    } on SkilientRefusalException catch (err) {
      if (!mounted) return;
      setState(() {
        _survey = current;
        _error = err.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _survey = current;
        _error = 'Could not save your feedback.';
      });
    }
  }

  Future<void> _deletePost() async {
    final post = _post;
    if (post == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete post'),
        content: const Text(
          'This permanently removes your post and its comments.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              'Delete',
              style: TextStyle(color: context.skl.errorInk),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await ref.read(feedRepositoryProvider).deletePost(post.id);
      ref.read(feedControllerProvider.notifier).removePostLocally(post.id);
      if (mounted) context.pop(true);
    } on SkilientRefusalException catch (err) {
      if (!mounted) return;
      setState(() => _error = err.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Could not delete post.');
    }
  }

  void _startReply(FeedCommentItem comment) {
    setState(() => _replyTarget = comment);
    _commentFocus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final apiConfig = ref.watch(apiConfigProvider);
    final post = _post;

    // Group comments into 1-level hierarchy: top-level parents and direct replies.
    final topLevel = _comments.where((item) => item.isTopLevel).toList();
    final repliesByParent = <String, List<FeedCommentItem>>{};
    for (final item in _comments) {
      if (!item.isTopLevel) {
        repliesByParent.putIfAbsent(item.parentId, () => []).add(item);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Post'),
      ),
      body: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              color: c.accentFill,
              onRefresh: _load,
              child: _loading
                  ? ListView(
                      padding: const EdgeInsets.all(16),
                      children: const [
                        SkeletonLoader(height: 180),
                        SizedBox(height: 16),
                        SkeletonLoader(height: 64),
                        SizedBox(height: 10),
                        SkeletonLoader(height: 64),
                      ],
                    )
                  : post == null
                      ? ListView(
                          padding: const EdgeInsets.all(16),
                          children: [
                            if (_error != null)
                              RefusalBanner(
                                message: _error!,
                                onRetry: _load,
                              )
                            else
                              const EmptyStateView(
                                icon: SkilientIcons.article,
                                title: 'Post unavailable',
                                body:
                                    'This post may have been removed or is outside your campus visibility.',
                              ),
                          ],
                        )
                      : ListView(
                          controller: _scrollController,
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                          children: [
                            if (_error != null) ...[
                              RefusalBanner(
                                message: _error!,
                                onDismiss: () => setState(() => _error = null),
                              ),
                              const SizedBox(height: 12),
                            ],
                            SkilientPostCard(
                              post: post,
                              avatarUrl: apiConfig.resolveMediaUrl(
                                post.authorAvatarPath,
                                bucket: 'avatars',
                              ),
                              mediaUrls: post.media
                                  .map(
                                    (m) => apiConfig.resolveMediaUrl(
                                      m.url ?? m.path,
                                      bucket: 'post-media',
                                    ),
                                  )
                                  .whereType<String>()
                                  .toList(),
                              onAuthorTap: post.authorUsername.isNotEmpty
                                  ? () => context.push('/u/${post.authorUsername}')
                                  : null,
                              onCommentTap: () => _commentFocus.requestFocus(),
                              onShareTap: () => ShareToChatSheet.show(
                                context,
                                postId: post.id,
                              ),
                              onPhotoTap: (index) {
                                final urls = post.media
                                    .map(
                                      (m) => apiConfig.resolveMediaUrl(
                                        m.url ?? m.path,
                                        bucket: 'post-media',
                                      ),
                                    )
                                    .whereType<String>()
                                    .toList();
                                if (urls.isNotEmpty) {
                                  FullscreenPhotoViewer.show(
                                    context,
                                    urls: urls,
                                    initialIndex: index,
                                  );
                                }
                              },
                              onVotePoll: _votePoll,
                              onRsvpEvent: _rsvpEvent,
                              onReportTap: () => ReportSheet.show(
                                context,
                                targetType: 'post',
                                targetId: post.id,
                              ),
                              onDeleteTap: post.isMine ? _deletePost : null,
                            ),
                            if (_survey != null) ...[
                              const SizedBox(height: 4),
                              SurveyStrip(
                                question: _survey!,
                                onAnswer: _answerSurvey,
                              ),
                            ],
                            const SizedBox(height: 20),
                            Row(
                              children: [
                                Text(
                                  'Comments',
                                  style: context.sklText.titleMedium,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${_comments.length}',
                                  style: SkilientTypography.mono(
                                    fontSize: 12,
                                    color: c.muted,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            if (topLevel.isEmpty)
                              SkilientCard(
                                variant: SkilientCardVariant.subtle,
                                padding: const EdgeInsets.all(20),
                                child: Text(
                                  'No comments yet. Start the discussion below.',
                                  style: context.sklText.bodyMedium
                                      ?.copyWith(color: c.muted),
                                ),
                              )
                            else
                              for (final parent in topLevel) ...[
                                _CommentTile(
                                  comment: parent,
                                  avatarUrl: apiConfig.resolveMediaUrl(
                                    parent.authorAvatarPath,
                                    bucket: 'avatars',
                                  ),
                                  canPin: post.isMine && !parent.deleted,
                                  onAuthorTap: parent.authorUsername.isNotEmpty
                                      ? () => context
                                          .push('/u/${parent.authorUsername}')
                                      : null,
                                  onReplyTap: !parent.deleted
                                      ? () => _startReply(parent)
                                      : null,
                                  onPinTap: post.isMine && !parent.deleted
                                      ? () => _togglePinComment(parent)
                                      : null,
                                  onDeleteTap: parent.canDelete && !parent.deleted
                                      ? () => _deleteComment(parent)
                                      : null,
                                  onReportTap: !parent.isMine && !parent.deleted
                                      ? () => ReportSheet.show(
                                            context,
                                            targetType: 'comment',
                                            targetId: parent.id,
                                          )
                                      : null,
                                ),
                                for (final reply
                                    in repliesByParent[parent.id] ?? const [])
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      left: 28,
                                      top: 8,
                                    ),
                                    child: _CommentTile(
                                      comment: reply,
                                      avatarUrl: apiConfig.resolveMediaUrl(
                                        reply.authorAvatarPath,
                                        bucket: 'avatars',
                                      ),
                                      isReply: true,
                                      onAuthorTap: reply.authorUsername.isNotEmpty
                                          ? () => context
                                              .push('/u/${reply.authorUsername}')
                                          : null,
                                      onDeleteTap:
                                          reply.canDelete && !reply.deleted
                                              ? () => _deleteComment(reply)
                                              : null,
                                      onReportTap: !reply.isMine && !reply.deleted
                                          ? () => ReportSheet.show(
                                                context,
                                                targetType: 'comment',
                                                targetId: reply.id,
                                              )
                                          : null,
                                    ),
                                  ),
                                const SizedBox(height: 12),
                              ],
                          ],
                        ),
            ),
          ),
          if (post != null) _buildComposerBar(context),
        ],
      ),
    );
  }

  Widget _buildComposerBar(BuildContext context) {
    final c = context.skl;
    return SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          color: c.surfaceHi,
          border: Border(top: BorderSide(color: c.hairline)),
        ),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_replyTarget != null) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Replying to ${_replyTarget!.authorName.isNotEmpty ? _replyTarget!.authorName : '@${_replyTarget!.authorUsername}'}',
                      style: context.sklText.bodySmall
                          ?.copyWith(color: c.accentFill),
                    ),
                  ),
                  IconButton(
                    icon: Icon(SkilientIcons.close, size: 16, color: c.muted),
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Cancel reply',
                    onPressed: () => setState(() => _replyTarget = null),
                  ),
                ],
              ),
              const SizedBox(height: 4),
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('comment-input'),
                    controller: _commentController,
                    focusNode: _commentFocus,
                    minLines: 1,
                    maxLines: 4,
                    maxLength: 1000,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _submitComment(),
                    decoration: const InputDecoration(
                      hintText: 'Add a comment',
                      counterText: '',
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SkilientButton(
                  key: const Key('comment-submit-button'),
                  label: 'Send',
                  size: SkilientButtonSize.compact,
                  loading: _submittingComment,
                  onPressed: _submitComment,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CommentTile extends StatelessWidget {
  const _CommentTile({
    required this.comment,
    this.avatarUrl,
    this.isReply = false,
    this.canPin = false,
    this.onAuthorTap,
    this.onReplyTap,
    this.onPinTap,
    this.onDeleteTap,
    this.onReportTap,
  });

  final FeedCommentItem comment;
  final String? avatarUrl;
  final bool isReply;
  final bool canPin;
  final VoidCallback? onAuthorTap;
  final VoidCallback? onReplyTap;
  final VoidCallback? onPinTap;
  final VoidCallback? onDeleteTap;
  final VoidCallback? onReportTap;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final displayName = comment.authorName.isNotEmpty
        ? comment.authorName
        : (comment.authorUsername.isNotEmpty
            ? '@${comment.authorUsername}'
            : 'Student');

    return SkilientCard(
      variant: isReply ? SkilientCardVariant.subtle : SkilientCardVariant.glass,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SkilientAvatar(
                name: displayName,
                imageUrl: avatarUrl,
                size: isReply ? 28 : 32,
                onTap: onAuthorTap,
              ),
              const SizedBox(width: 8),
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
                              displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.sklText.titleSmall,
                            ),
                          ),
                          if (comment.pinned) ...[
                            const SizedBox(width: 6),
                            SkilientPill(
                              label: 'Pinned',
                              icon: SkilientIcons.pin,
                              backgroundColor: c.selectedBg,
                              foregroundColor: c.accentFill,
                              borderColor: c.selectedBorder,
                            ),
                          ],
                        ],
                      ),
                      Row(
                        children: [
                          if (comment.authorUsername.isNotEmpty)
                            Text(
                              '@${comment.authorUsername}',
                              style: context.sklText.bodySmall,
                            ),
                          if (comment.authorUsername.isNotEmpty &&
                              comment.createdAt.isNotEmpty)
                            Text(' · ', style: context.sklText.bodySmall),
                          if (comment.createdAt.isNotEmpty)
                            Text(
                              _formatRelativeTime(comment.createdAt),
                              style: SkilientTypography.mono(
                                fontSize: 11,
                                color: c.faint,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (onDeleteTap != null || onReportTap != null || onPinTap != null)
                PopupMenuButton<String>(
                  icon: Icon(SkilientIcons.more, size: 18, color: c.muted),
                  onSelected: (value) {
                    switch (value) {
                      case 'pin':
                        onPinTap?.call();
                      case 'delete':
                        onDeleteTap?.call();
                      case 'report':
                        onReportTap?.call();
                    }
                  },
                  itemBuilder: (_) => [
                    if (canPin && onPinTap != null)
                      PopupMenuItem(
                        value: 'pin',
                        child: Text(
                          comment.pinned ? 'Unpin comment' : 'Pin comment',
                        ),
                      ),
                    if (onDeleteTap != null)
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text('Delete comment'),
                      ),
                    if (onReportTap != null)
                      const PopupMenuItem(
                        value: 'report',
                        child: Text('Report comment'),
                      ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            comment.deleted ? 'This comment was removed.' : comment.body,
            style: comment.deleted
                ? context.sklText.bodyMedium?.copyWith(
                    color: c.muted,
                    fontStyle: FontStyle.italic,
                  )
                : context.sklText.bodyMedium,
          ),
          if (onReplyTap != null) ...[
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: onReplyTap,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  minimumSize: const Size(0, 28),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Reply',
                  style: SkilientTypography.ui(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: c.muted,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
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
