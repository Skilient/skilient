import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/feed/feed_copy.dart';
import 'package:skilient/features/feed/feed_state.dart';
import 'package:skilient/features/feed/followed_updates.dart';
import 'package:skilient/features/feed/progress.dart';
import 'package:skilient/features/feed/progress_card.dart';
import 'package:skilient/features/post/links.dart';
import 'package:skilient/features/post/post_list.dart';
import 'package:skilient/shared/top_bar.dart';

/// Home (apps/web/app/(app)/feed/page.tsx): the University and Global feeds, each with its filters.
class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({super.key, this.scope = FeedScope.university, this.filter = FeedFilter.all});

  /// What the address asks for (`?tab=global&filter=events`).
  final FeedScope scope;
  final FeedFilter filter;

  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen> with SingleTickerProviderStateMixin {
  late final _tabs = TabController(length: FeedScope.values.length, initialIndex: widget.scope.index, vsync: this)..addListener(_tabChanged);

  /// Each feed remembers its own filter.
  late final _filters = {for (final scope in FeedScope.values) scope: scope == widget.scope ? widget.filter : FeedFilter.all};
  late FeedScope _scope = widget.scope;

  @override
  void didUpdateWidget(FeedScreen old) {
    super.didUpdateWidget(old);
    if (old.scope == widget.scope && old.filter == widget.filter) return;
    _filters[widget.scope] = widget.filter;
    _scope = widget.scope;
    _tabs.index = widget.scope.index;
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _tabChanged() {
    final scope = FeedScope.values[_tabs.index];
    if (scope != _scope) setState(() => _scope = scope);
  }

  @override
  Widget build(BuildContext context) {
    final key = (scope: _scope, filter: _filters[_scope]!);
    return Scaffold(
      appBar: TabBarTop(
        title: 'Home',
        bottom: TabBar(
          controller: _tabs,
          tabs: [for (final scope in FeedScope.values) Tab(child: Text(scope.label, semanticsLabel: '${scope.label} Feed'))],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openPath(context, '/post/new'),
        tooltip: 'Write a post',
        backgroundColor: context.sk.accentFill,
        foregroundColor: context.sk.textOnPrimary,
        icon: const Icon(Ph.pencilSimple, size: 22),
        label: Text('Post', style: context.skText.label.copyWith(fontSize: 15, color: context.sk.textOnPrimary)),
      ),
      body: _FeedPane(key: ValueKey(key), feed: key, onFilter: (filter) => setState(() => _filters[_scope] = filter)),
    );
  }
}

class _FeedPane extends ConsumerStatefulWidget {
  const _FeedPane({super.key, required this.feed, required this.onFilter});

  final FeedKey feed;
  final ValueChanged<FeedFilter> onFilter;

  @override
  ConsumerState<_FeedPane> createState() => _FeedPaneState();
}

class _FeedPaneState extends ConsumerState<_FeedPane> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    ref
      ..invalidate(progressProvider)
      ..invalidate(followedUpdatesProvider);
    await ref.read(feedProvider(widget.feed).notifier).refresh();
  }

  void _showNew() {
    if (_scroll.hasClients) {
      if (context.reducedMotion) {
        _scroll.jumpTo(0);
      } else {
        unawaited(_scroll.animateTo(0, duration: SkDurations.slow, curve: Curves.easeOut));
      }
    }
    unawaited(ref.read(feedProvider(widget.feed).notifier).refresh());
  }

  @override
  Widget build(BuildContext context) {
    final feed = widget.feed;
    final list = ref.watch(feedProvider(feed));
    final controller = ref.read(feedProvider(feed).notifier);
    final fresh = ref.watch(newPostsProvider(feed.scope));
    final empty = feedEmpty(feed);
    return Stack(
      children: [
        RefreshIndicator(
          onRefresh: _refresh,
          child: CustomScrollView(
            // Its place is kept while another filter or feed is open.
            key: PageStorageKey('feed-${feed.scope.name}-${feed.filter.name}'),
            controller: _scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                      child: Row(
                        children: [
                          for (final filter in FeedFilter.values)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: SkChoice(label: filter.label, selected: filter == feed.filter, onChanged: (_) => widget.onFilter(filter)),
                            ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                      child: Text(feedAudienceNote(feed.scope), style: context.skText.caption),
                    ),
                    const ProgressRow(),
                  ],
                ),
              ),
              PostListSliver(
                list: list,
                onMore: controller.more,
                onRetry: controller.refresh,
                empty: SkEmpty(
                  icon: Ph.newspaper,
                  title: empty.title,
                  description: empty.description,
                  actionLabel: empty.action,
                  onAction: () => empty.path.isEmpty ? widget.onFilter(FeedFilter.all) : openPath(context, empty.path),
                ),
                footer: feed.filter == FeedFilter.all ? const FollowedUpdates() : null,
              ),
              // Room to read the last card beside the button.
              const SliverToBoxAdapter(child: SizedBox(height: 88)),
            ],
          ),
        ),
        // Saved posts are on screen while the new ones load.
        if (list.refreshing && !list.loaded && list.ids.isNotEmpty)
          const Positioned(top: 0, left: 0, right: 0, child: LinearProgressIndicator(minHeight: 2, semanticsLabel: 'Loading new posts')),
        if (fresh > 0)
          Positioned(
            top: 8,
            left: 0,
            right: 0,
            child: Center(
              child: Semantics(
                liveRegion: true,
                child: SkButton(label: fresh == 1 ? '1 new post' : '$fresh new posts', icon: Ph.arrowUp, loading: list.refreshing, onPressed: _showNew),
              ),
            ),
          ),
      ],
    );
  }
}
