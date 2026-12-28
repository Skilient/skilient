import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/post/posts.dart';
import 'package:skilient/features/post/widgets/post_card.dart';
import 'package:skilient/providers.dart';

/// Posts asked for at a time.
const postPageSize = 20;

/// One page of a list. [pinned] is what stands above the list, on its first page.
typedef PostPage = ({List<String> ids, String next, List<String> pinned});

/// A list of posts that grows as it is scrolled: a feed, or someone's own posts.
@immutable
class PostListState {
  const PostListState({
    this.pinned = const [],
    this.ids = const [],
    this.next = '',
    this.loaded = false,
    this.refreshing = false,
    this.loadingMore = false,
    this.error,
    this.moreError,
  });

  final List<String> pinned, ids;

  /// The cursor of the page after these; empty at the end.
  final String next;

  /// False until the server has answered: posts shown before that are the last visit's.
  final bool loaded;
  final bool refreshing, loadingMore;

  /// Why the newest posts couldn't be read, and why the next page couldn't.
  final Object? error, moreError;

  bool get atEnd => loaded && next.isEmpty;
  bool get isEmpty => ids.isEmpty && pinned.isEmpty;

  /// The two errors are for the last attempt only, so they are dropped unless given again.
  PostListState copyWith({List<String>? ids, String? next, bool? refreshing, bool? loadingMore, Object? error, Object? moreError}) => PostListState(
    pinned: pinned,
    ids: ids ?? this.ids,
    next: next ?? this.next,
    loaded: loaded,
    refreshing: refreshing ?? this.refreshing,
    loadingMore: loadingMore ?? this.loadingMore,
    error: error,
    moreError: moreError,
  );
}

abstract class PostListController extends Notifier<PostListState> {
  /// Reads the page after [cursor] (empty for the first) and puts its posts in [postsProvider].
  Future<PostPage> fetch(String cursor);

  /// Counts the reads of a first page: an answer to an older one is dropped.
  int _run = 0;

  @override
  PostListState build() {
    ref.watch(viewerIdProvider);
    // After build, so the state it starts from is set.
    unawaited(Future.microtask(refresh));
    return const PostListState(refreshing: true);
  }

  /// Reads the first page again. What is shown stays until the answer, and when there is none.
  Future<void> refresh() async {
    if (!ref.mounted) return;
    final run = ++_run;
    state = state.copyWith(refreshing: true);
    try {
      final page = await fetch('');
      if (!ref.mounted || run != _run) return;
      state = PostListState(
        pinned: page.pinned,
        ids: _once(page.ids, but: page.pinned),
        next: page.next,
        loaded: true,
      );
    } catch (error) {
      if (ref.mounted && run == _run) state = state.copyWith(refreshing: false, loadingMore: false, error: error);
    }
  }

  Future<void> more() async {
    if (state.loadingMore || state.refreshing || !state.loaded || state.next.isEmpty) return;
    final run = _run;
    state = state.copyWith(loadingMore: true);
    try {
      final page = await fetch(state.next);
      if (!ref.mounted || run != _run) return;
      state = state.copyWith(
        ids: _once([...state.ids, ...page.ids], but: state.pinned),
        next: page.next,
        loadingMore: false,
      );
    } catch (error) {
      if (ref.mounted && run == _run) state = state.copyWith(loadingMore: false, moreError: error);
    }
  }

  /// Puts a post this person just made at the top, where they look for it.
  void prepend(String id) => state = state.copyWith(ids: _once([id, ...state.ids], but: const []));

  /// Ranking moves between pages, so a post can come twice.
  static List<String> _once(List<String> ids, {required List<String> but}) => ids.toSet().difference(but.toSet()).toList();
}

/// [PostListState] as slivers: cards, then the next page's progress, its failure, or [footer] at the end.
class PostListSliver extends StatelessWidget {
  const PostListSliver({super.key, required this.list, required this.onMore, required this.onRetry, required this.empty, this.footer});

  final PostListState list;
  final VoidCallback onMore, onRetry;

  /// Shown when the list has no posts.
  final Widget empty;
  final Widget? footer;

  static const _gutter = EdgeInsets.fromLTRB(12, 0, 12, 12);

  @override
  Widget build(BuildContext context) {
    if (list.isEmpty && !list.loaded) {
      return list.error != null
          ? SliverToBoxAdapter(
              child: SkError(error: list.error!, onRetry: onRetry),
            )
          : SliverToBoxAdapter(
              child: Semantics(
                label: 'Loading posts',
                liveRegion: true,
                child: Column(
                  children: [
                    for (final height in [190.0, 300.0, 160.0])
                      Padding(
                        padding: _gutter,
                        child: PostSkeleton(height: height),
                      ),
                  ],
                ),
              ),
            );
    }
    final ids = [...list.pinned, ...list.ids];
    return SliverMainAxisGroup(
      slivers: [
        if (list.error != null)
          SliverToBoxAdapter(
            child: Padding(
              padding: _gutter,
              child: _Notice(error: list.error!, onRetry: onRetry),
            ),
          ),
        SliverList.builder(
          itemCount: ids.length,
          // A card keeps its state when others arrive above it.
          findChildIndexCallback: (key) => switch (ids.indexOf((key as ValueKey<String>).value)) {
            -1 => null,
            final i => i,
          },
          itemBuilder: (context, i) => _Item(ids[i], key: ValueKey(ids[i])),
        ),
        if (list.loaded && list.ids.isEmpty) SliverToBoxAdapter(child: empty),
        // A list of one, because a list builds only what is near the screen: a plain sliver would ask for every page at
        // once, and for the footer's updates before anyone gets that far.
        SliverList.builder(itemCount: 1, itemBuilder: (context, _) => _end(context)),
      ],
    );
  }

  Widget _end(BuildContext context) {
    if (list.moreError case final error?) {
      return Padding(
        padding: _gutter,
        child: _Notice(error: error, onRetry: onMore),
      );
    }
    if (!list.loaded) return const SizedBox.shrink();
    if (!list.atEnd) return _MoreMark(onMore: onMore);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (list.ids.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text("You're all caught up.", textAlign: TextAlign.center, style: context.skText.bodySm),
          ),
        ?footer,
      ],
    );
  }
}

/// A card and the space under it; nothing for a post that has gone since the list was read.
class _Item extends ConsumerWidget {
  const _Item(this.id, {super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref.watch(postsProvider.select((posts) => posts.containsKey(id)))
      ? Padding(
          padding: PostListSliver._gutter,
          child: PostCardView(postId: id, onDeleted: () => showSkToast(context, 'Post deleted.')),
        )
      : const SizedBox.shrink();
}

/// Asks for the next page as soon as it is built, which the list does a little before it is on screen.
class _MoreMark extends StatefulWidget {
  const _MoreMark({required this.onMore});

  final VoidCallback onMore;

  @override
  State<_MoreMark> createState() => _MoreMarkState();
}

class _MoreMarkState extends State<_MoreMark> {
  @override
  void initState() {
    super.initState();
    _ask();
  }

  @override
  void didUpdateWidget(_MoreMark old) {
    super.didUpdateWidget(old);
    _ask();
  }

  void _ask() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) widget.onMore();
  });

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Loading more posts',
    child: const Padding(padding: PostListSliver._gutter, child: PostSkeleton(height: 160)),
  );
}

class _Notice extends StatelessWidget {
  const _Notice({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
    decoration: BoxDecoration(color: context.sk.bgSubtle, borderRadius: BorderRadius.circular(SkRadii.md)),
    child: Row(
      children: [
        Expanded(
          child: Semantics(liveRegion: true, child: Text(ApiFailure.from(error).message, style: context.skText.bodySm)),
        ),
        TextButton(onPressed: onRetry, child: const Text('Try again')),
      ],
    ),
  );
}

/// A card that is still loading.
class PostSkeleton extends StatelessWidget {
  const PostSkeleton({super.key, required this.height});

  final double height;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SkCard(
      child: SizedBox(
        height: height - 32,
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SkSkeleton(width: 40, height: 40, radius: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [SkSkeleton(width: 140), SizedBox(height: 6), SkSkeleton(width: 90, height: 11)]),
                ),
              ],
            ),
            SizedBox(height: 14),
            Expanded(
              child: SkSkeleton(width: double.infinity, height: double.infinity, radius: SkRadii.md),
            ),
          ],
        ),
      ),
    ),
  );
}
