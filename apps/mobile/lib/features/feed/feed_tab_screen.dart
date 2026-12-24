import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/feed_models.dart';
import '../../core/providers.dart';
import '../../core/theme/skilient_theme.dart';
import '../../core/widgets/widgets.dart';
import 'feed_controller.dart';
import 'feed_models_ext.dart';
import 'share_to_chat_sheet.dart';

/// Home tab screen (`/feed`) owned exclusively by `feat-feed`.
///
/// Renders the ranked University / Global feed with category filter chips,
/// live `feed:` Realtime new-posts pill, pull-to-refresh, cursor pagination,
/// interactive polls, event RSVPs, fullscreen photos, share-to-chat, reports,
/// and unboxed micro-survey strips. Strictly ZERO likes, reactions, or saves.
class FeedTabScreen extends ConsumerStatefulWidget {
  const FeedTabScreen({super.key});

  @override
  ConsumerState<FeedTabScreen> createState() => _FeedTabScreenState();
}

class _FeedTabScreenState extends ConsumerState<FeedTabScreen> {
  final ScrollController _scrollController = ScrollController();
  final Map<String, DateTime> _firstSeenAt = <String, DateTime>{};
  final Set<String> _viewedPostIds = <String>{};

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 320) {
      unawaited(ref.read(feedControllerProvider.notifier).loadMore());
    }
  }

  void _recordVisibleViews(List<PostCard> posts) {
    final newlyViewed = <String>[];
    final now = DateTime.now();
    for (final post in posts) {
      final seen = _firstSeenAt[post.id];
      if (seen != null &&
          !_viewedPostIds.contains(post.id) &&
          now.difference(seen).inMilliseconds >= 1500) {
        _viewedPostIds.add(post.id);
        newlyViewed.add(post.id);
      }
    }
    if (newlyViewed.isNotEmpty) {
      unawaited(
        ref.read(feedControllerProvider.notifier).recordViewsNow(newlyViewed),
      );
    }
  }

  Future<void> _openComposer() async {
    final created = await context.push<bool>('/post/new');
    if (created == true && mounted) {
      await ref.read(feedControllerProvider.notifier).refresh();
    }
  }

  Future<void> _confirmDelete(PostCard post) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete post'),
        content: const Text(
          'This permanently removes your post and its comments. This cannot be undone.',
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
    if (confirmed == true && mounted) {
      await ref.read(feedControllerProvider.notifier).deletePost(post.id);
    }
  }

  Future<void> _reportPost(PostCard post) async {
    final submitted = await ReportSheet.show(
      context,
      targetType: 'post',
      targetId: post.id,
    );
    if (submitted == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Report submitted for moderator review.')),
      );
    }
  }

  Future<void> _sharePost(PostCard post) async {
    final shared = await ShareToChatSheet.show(
      context,
      postId: post.id,
    );
    if (shared == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Post shared to chat.')),
      );
    }
  }

  Future<void> _scrollToTopAndRefresh() async {
    if (_scrollController.hasClients) {
      await _scrollController.animateTo(
        0,
        duration: SkilientMotion.slow,
        curve: SkilientMotion.standard,
      );
    }
    await ref.read(feedControllerProvider.notifier).refresh();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final state = ref.watch(feedControllerProvider);
    final controller = ref.read(feedControllerProvider.notifier);
    final apiConfig = ref.watch(apiConfigProvider);

    return Scaffold(
      appBar: AppBar(
        title: const SkilientLogo(height: 24),
        actions: [
          IconButton(
            key: const Key('feed-leaderboard-button'),
            tooltip: 'Leaderboard',
            icon: Icon(SkilientIcons.certificate, color: c.ink),
            onPressed: () => context.push('/leaderboard'),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: SkilientButton(
              key: const Key('feed-header-compose-button'),
              label: 'Post',
              icon: SkilientIcons.add,
              size: SkilientButtonSize.compact,
              onPressed: _openComposer,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        key: const Key('feed-compose-fab'),
        tooltip: 'New post',
        backgroundColor: c.accentFill,
        foregroundColor: Colors.white,
        onPressed: _openComposer,
        child: const Icon(SkilientIcons.add),
      ),
      body: NotificationListener<ScrollEndNotification>(
        onNotification: (_) {
          _recordVisibleViews(state.posts);
          return false;
        },
        child: RefreshIndicator(
          color: c.accentFill,
          onRefresh: controller.refresh,
          child: CustomScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // University / Global scope toggle + audience description
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          for (final scope in FeedScope.values) ...[
                            SkilientPill(
                              key: Key('feed-scope-${scope.apiValue}'),
                              label: scope.label,
                              selected: state.scope == scope,
                              icon: scope == FeedScope.global
                                  ? SkilientIcons.globe
                                  : SkilientIcons.home,
                              onTap: () => controller.setScope(scope),
                            ),
                            if (scope == FeedScope.university)
                              const SizedBox(width: 8),
                          ],
                          const Spacer(),
                          TextButton.icon(
                            key: const Key('feed-leaderboard-link'),
                            onPressed: () => context.push('/leaderboard'),
                            icon: Icon(
                              SkilientIcons.certificate,
                              size: 16,
                              color: c.accentFill,
                            ),
                            label: Text(
                              'Leaderboard',
                              style: SkilientTypography.ui(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: c.accentFill,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        state.scope.description,
                        style: context.sklText.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),

              // Filter chips row
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 48,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    scrollDirection: Axis.horizontal,
                    itemCount: FeedFilter.values.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, index) {
                      final filter = FeedFilter.values[index];
                      return SkilientPill(
                        key: Key('feed-filter-${filter.apiValue}'),
                        label: filter.label,
                        selected: state.filter == filter,
                        onTap: () => controller.setFilter(filter),
                      );
                    },
                  ),
                ),
              ),

              // Live Realtime "New posts available" pill
              if (state.newPostsCount > 0)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
                    child: Center(
                      child: SkilientButton(
                        key: const Key('feed-new-posts-pill'),
                        label: state.newPostsCount == 1
                            ? '1 new post available'
                            : '${state.newPostsCount} new posts available',
                        icon: SkilientIcons.arrowUp,
                        size: SkilientButtonSize.compact,
                        onPressed: _scrollToTopAndRefresh,
                      ),
                    ),
                  ),
                ),

              // Refusal / Network error banner
              if (state.errorMessage != null)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                    child: RefusalBanner(
                      message: state.errorMessage!,
                      onRetry: controller.refresh,
                      onDismiss: controller.clearError,
                    ),
                  ),
                ),

              // Initial skeleton loading
              if (state.isLoadingInitial && state.posts.isEmpty)
                const SliverPadding(
                  padding: EdgeInsets.fromLTRB(16, 8, 16, 24),
                  sliver: SliverToBoxAdapter(
                    child: _FeedSkeletonList(),
                  ),
                )
              else if (state.posts.isEmpty && state.hasLoadedOnce)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _buildEmptyState(state, controller),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                  sliver: SliverList.separated(
                    itemCount:
                        state.posts.length + (state.isLoadingMore ? 1 : 0),
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, index) {
                      if (index >= state.posts.length) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(
                            child: SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(strokeWidth: 2.2),
                            ),
                          ),
                        );
                      }

                      final post = state.posts[index];
                      _firstSeenAt.putIfAbsent(post.id, DateTime.now);
                      final survey = state.surveys[post.id];
                      final avatarUrl = apiConfig.resolveMediaUrl(
                        post.authorAvatarPath,
                        bucket: 'avatars',
                      );
                      final mediaUrls = post.media
                          .map(
                            (m) => apiConfig.resolveMediaUrl(
                              m.url ?? m.path,
                              bucket: 'post-media',
                            ),
                          )
                          .whereType<String>()
                          .toList();

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SkilientPostCard(
                            key: Key('post-card-${post.id}'),
                            post: post,
                            avatarUrl: avatarUrl,
                            mediaUrls: mediaUrls,
                            onTap: () => context.push('/post/${post.id}'),
                            onCommentTap: () => context.push('/post/${post.id}'),
                            onAuthorTap: post.authorUsername.isNotEmpty
                                ? () => context.push('/u/${post.authorUsername}')
                                : null,
                            onShareTap: () => _sharePost(post),
                            onPhotoTap: mediaUrls.isNotEmpty
                                ? (photoIndex) => FullscreenPhotoViewer.show(
                                      context,
                                      urls: mediaUrls,
                                      initialIndex: photoIndex,
                                    )
                                : null,
                            onVotePoll: (position) =>
                                controller.votePoll(post.id, position),
                            onRsvpEvent: (status) =>
                                controller.rsvpEvent(post.id, status),
                            onReportTap: () => _reportPost(post),
                            onHideTap: () => controller.hidePost(post.id),
                            onDeleteTap: post.isMine
                                ? () => _confirmDelete(post)
                                : null,
                          ),
                          if (survey != null) ...[
                            const SizedBox(height: 2),
                            SurveyStrip(
                              key: Key('survey-strip-${post.id}'),
                              question: survey,
                              onAnswer: (positive) {
                                final seenAt = _firstSeenAt[post.id];
                                final latencyMs = seenAt == null
                                    ? 1500
                                    : DateTime.now()
                                        .difference(seenAt)
                                        .inMilliseconds;
                                controller.answerSurvey(
                                  post.id,
                                  positive,
                                  latencyMs: latencyMs,
                                );
                              },
                            ),
                            if (survey.publicLines.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
                                child: Text(
                                  survey.publicLines
                                      .map((l) => '${l.count} ${l.label}')
                                      .join(' · '),
                                  style: context.sklText.bodySmall,
                                ),
                              ),
                          ],
                        ],
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(FeedState state, FeedController controller) {
    final copy = emptyCopyForFeed(state.scope, state.filter);
    final isFiltered = state.filter != FeedFilter.all;
    return EmptyStateView(
      icon: SkilientIcons.article,
      title: copy.title,
      body: copy.body,
      actionLabel: isFiltered ? 'Show all posts' : 'Create a post',
      onAction: isFiltered
          ? () => controller.setFilter(FeedFilter.all)
          : _openComposer,
    );
  }
}

class _FeedSkeletonList extends StatelessWidget {
  const _FeedSkeletonList();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < 3; i++) ...[
          SkilientCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Row(
                  children: [
                    SkeletonLoader(width: 40, height: 40, radius: 999),
                    SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SkeletonLoader(width: 140, height: 14),
                          SizedBox(height: 6),
                          SkeletonLoader(width: 90, height: 11),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 14),
                SkeletonLoader(height: 14),
                SizedBox(height: 8),
                SkeletonLoader(width: 240, height: 14),
                SizedBox(height: 14),
                SkeletonLoader(width: 160, height: 12),
              ],
            ),
          ),
          if (i < 2) const SizedBox(height: 12),
        ],
      ],
    );
  }
}
