import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/features/feed/feed_cache.dart';
import 'package:skilient/features/post/post_list.dart';
import 'package:skilient/features/post/posts.dart';
import 'package:skilient/gen/skilient/content/v1/content.pb.dart';
import 'package:skilient/gen/skilient/work/v1/work.pb.dart' show FollowedVentureUpdatesRequest, VentureUpdate;
import 'package:skilient/providers.dart';
import 'package:skilient/shared/people_cards.dart';

/// Whose posts: the reader's university's, or everyone's.
enum FeedScope {
  university('University'),
  global('Global');

  const FeedScope(this.label);

  final String label;
}

enum FeedFilter {
  all('All'),
  ventures('Ventures'),
  events('Events'),
  societies('Societies'),
  announcements('Announcements'),
  shipped('Shipped');

  const FeedFilter(this.label);

  final String label;
}

typedef FeedKey = ({FeedScope scope, FeedFilter filter});

/// One ranked feed. Kept while the app runs, so coming back to it shows it as it was.
final feedProvider = NotifierProvider.family<FeedController, PostListState, FeedKey>(FeedController.new);

class FeedController extends PostListController {
  FeedController(this.key);

  final FeedKey key;

  /// The one kept for the next start.
  bool get _isHome => key.scope == FeedScope.university && key.filter == FeedFilter.all;

  @override
  PostListState build() {
    final state = super.build();
    if (_isHome) unawaited(_showSaved());
    return state;
  }

  /// The last visit's posts, until the new ones are here.
  Future<void> _showSaved() async {
    final viewer = ref.read(viewerIdProvider);
    if (viewer == null) return;
    final saved = await ref.read(feedCacheProvider).read(viewer);
    if (!ref.mounted || saved == null || state.loaded || state.ids.isNotEmpty || viewer != ref.read(viewerIdProvider)) return;
    ref.read(postsProvider.notifier).addSaved(saved.cards);
    state = state.copyWith(ids: _ranked(saved), refreshing: state.refreshing, error: state.error);
  }

  /// The posts in rank order; a card can be missing for one removed in between.
  static List<String> _ranked(FeedPageResponse page) {
    final cards = {for (final card in page.cards) card.id};
    return [
      for (final item in page.items)
        if (cards.contains(item.postId)) item.postId,
    ];
  }

  @override
  Future<PostPage> fetch(String cursor) async {
    final content = ref.read(apiClientProvider).content;
    final viewer = ref.read(viewerIdProvider);
    final first = cursor.isEmpty;
    final results = await Future.wait([
      content.feedPage(FeedPageRequest(audience: key.scope.name, filter: key.filter.name, cursor: cursor, limit: postPageSize, withCards: true)),
      if (first && (key.filter == FeedFilter.all || key.filter == FeedFilter.announcements)) _pins(content.postCards),
    ]);
    final page = results.first as FeedPageResponse;
    final pins = results.length > 1 ? (results[1] as PostCardsResponse).cards : const <PostCard>[];
    // Signed out, or someone else in, while it was on its way: nothing of it is shown or kept.
    if (!ref.mounted || viewer != ref.read(viewerIdProvider)) return (ids: const <String>[], next: '', pinned: const <String>[]);
    // Tiers and surveys for the whole page in one call each.
    await ref.read(postsProvider.notifier).add([...pins, ...page.cards]);
    if (first) {
      if (ref.mounted) ref.read(newPostsProvider(key.scope).notifier).clear();
      if (_isHome && viewer != null) unawaited(ref.read(feedCacheProvider).write(viewer, page));
    }
    return (ids: _ranked(page), next: page.nextCursor, pinned: [for (final card in pins) card.id]);
  }

  /// The university's pinned announcement, then Skilient's. The feed does without them when they can't be read.
  Future<PostCardsResponse> _pins(Future<PostCardsResponse> Function(PostCardsRequest) cards) async {
    final content = ref.read(apiClientProvider).content;
    Future<String> ask(Future<String> Function() id) async {
      try {
        return await id();
      } on Object {
        return '';
      }
    }

    final ids = await Future.wait([
      ask(() async => (await content.pinnedUniversityAnnouncement(PinnedUniversityAnnouncementRequest())).postId),
      ask(() async => (await content.pinnedAnnouncement(PinnedAnnouncementRequest())).postId),
    ]);
    final pinned = ids.where((id) => id.isNotEmpty).toSet();
    if (pinned.isEmpty) return PostCardsResponse();
    try {
      return await cards(PostCardsRequest(postIds: pinned));
    } on Object {
      return PostCardsResponse();
    }
  }
}

/// How many posts others made in a feed since it was read. They never jump in; a pill offers them.
final newPostsProvider = NotifierProvider.family<NewPosts, int, FeedScope>(NewPosts.new);

class NewPosts extends Notifier<int> {
  NewPosts(this.scope);

  final FeedScope scope;

  /// The Global Feed's topic; a university's feed uses its own id (packages/platform/src/realtime.ts).
  static const _globalFeed = '00000000-0000-0000-0000-000000000000';

  @override
  int build() {
    final viewer = ref.watch(viewerIdProvider);
    final university = ref.watch(sessionProvider.select((s) => s?.claims?.gate?['university_id']));
    final feed = scope == FeedScope.global ? _globalFeed : university;
    if (viewer == null || feed is! String || feed.isEmpty) return 0;
    final sub = ref.watch(realtimeClientProvider).subscribe('feed:$feed').listen((message) {
      if (message.event == 'post.created' && message.payload['author_id'] != viewer) state++;
    });
    ref.onDispose(sub.cancel);
    return 0;
  }

  void clear() {
    if (state != 0) state = 0;
  }
}

typedef FollowedUpdate = ({VentureUpdate update, String author});

/// The last week's updates from ventures this person follows, unranked, after the feed's end (web's
/// `getFollowedUpdates`). Read only when someone gets that far.
final followedUpdatesProvider = FutureProvider.autoDispose<List<FollowedUpdate>>((ref) async {
  final people = ref.watch(peopleCardsProvider);
  final reply = await ref.watch(apiClientProvider).work.followedVentureUpdates(FollowedVentureUpdatesRequest());
  final updates = reply.updates.take(10).toList();
  final authors = await people.cards(updates.map((u) => u.authorId));
  return [for (final u in updates) (update: u, author: authors[u.authorId]?.name ?? '')];
});
