import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/post/comments.dart';
import 'package:skilient/features/post/post_list.dart';
import 'package:skilient/features/post/posts.dart';
import 'package:skilient/features/post/widgets/post_card.dart';

/// Whether this reader may see a post; reading it puts it in [postsProvider].
final postLoadProvider = FutureProvider.autoDispose.family<bool, String>((ref, id) async => (await ref.read(postsProvider.notifier).load([id])).isNotEmpty);

/// One post with its comments, and the box to write one that stays above the keyboard.
class PostScreen extends ConsumerStatefulWidget {
  const PostScreen({super.key, required this.postId, this.toComments = false});

  final String postId;

  /// Opened for its comments (`#comments`): starts there.
  final bool toComments;

  @override
  ConsumerState<PostScreen> createState() => _PostScreenState();
}

class _PostScreenState extends ConsumerState<PostScreen> {
  final _focus = FocusNode();
  final _comments = GlobalKey();
  Comment? _replyTo;
  late bool _toComments = widget.toComments;

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    ref.invalidate(postLoadProvider(widget.postId));
    ref.invalidate(commentsProvider(widget.postId));
    try {
      await Future.wait<Object?>([ref.read(postLoadProvider(widget.postId).future), ref.read(commentsProvider(widget.postId).future)]);
    } catch (error) {
      if (mounted) showSkFailure(context, error);
    }
  }

  /// Once, when the comments are there to be seen.
  void _showComments() {
    if (!_toComments) return;
    _toComments = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_comments.currentContext case final place? when place.mounted) {
        unawaited(Scrollable.ensureVisible(place, duration: context.reducedMotion ? Duration.zero : SkDurations.slow, curve: Curves.easeOut));
      }
    });
  }

  void _reply(Comment comment) {
    setState(() => _replyTo = comment);
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.postId;
    final post = ref.watch(postsProvider.select((posts) => posts[id]));
    final load = ref.watch(postLoadProvider(id));
    if (post != null && ref.watch(commentsProvider(id).select((comments) => comments.hasValue))) _showComments();
    final Widget body;
    if (post == null) {
      body = load.isLoading || (load.value ?? false)
          ? Semantics(
              label: 'Loading',
              liveRegion: true,
              child: const Padding(padding: EdgeInsets.all(12), child: PostSkeleton(height: 260)),
            )
          : load.hasError
          ? SkError(error: load.error!, onRetry: () => ref.invalidate(postLoadProvider(id)))
          : SkEmpty(
              icon: Ph.eyeSlash,
              title: "This post isn't available",
              description: "It was deleted, or it's shared with another university's feed.",
              actionLabel: 'Back to your feed',
              onAction: () => context.go('/feed'),
            );
    } else {
      body = Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refresh,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 20),
                    sliver: SliverToBoxAdapter(
                      child: PostCardView(postId: id, onItsPage: true, onDeleted: _deleted),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    sliver: SliverToBoxAdapter(
                      key: _comments,
                      child: CommentList(post: post, onReply: _reply),
                    ),
                  ),
                ],
              ),
            ),
          ),
          CommentBox(post: post, focusNode: _focus, replyTo: _replyTo, onReplyClosed: () => setState(() => _replyTo = null), onSent: _sent),
        ],
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Post')),
      body: body,
    );
  }

  void _sent() {
    setState(() => _replyTo = null);
    _focus.unfocus();
    showSkToast(context, 'Comment added.');
  }

  /// The post is gone: back to where it was opened from.
  void _deleted() {
    showSkToast(context, 'Post deleted.');
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/feed');
    }
  }
}
