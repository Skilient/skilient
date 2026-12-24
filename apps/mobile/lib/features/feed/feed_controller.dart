import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/feed_models.dart';
import '../../core/network/realtime_socket.dart';
import '../../core/network/skilient_exception.dart';
import '../../core/providers.dart';
import 'feed_models_ext.dart';
import 'feed_repository.dart';

@immutable
class FeedState {
  const FeedState({
    this.scope = FeedScope.university,
    this.filter = FeedFilter.all,
    this.posts = const [],
    this.surveys = const {},
    this.nextCursor = '',
    this.isLoadingInitial = false,
    this.isRefreshing = false,
    this.isLoadingMore = false,
    this.hasLoadedOnce = false,
    this.newPostsCount = 0,
    this.errorMessage,
  });

  final FeedScope scope;
  final FeedFilter filter;
  final List<PostCard> posts;
  final Map<String, SurveyQuestion> surveys;
  final String nextCursor;
  final bool isLoadingInitial;
  final bool isRefreshing;
  final bool isLoadingMore;
  final bool hasLoadedOnce;
  final int newPostsCount;
  final String? errorMessage;

  bool get hasMore => nextCursor.isNotEmpty;

  FeedState copyWith({
    FeedScope? scope,
    FeedFilter? filter,
    List<PostCard>? posts,
    Map<String, SurveyQuestion>? surveys,
    String? nextCursor,
    bool? isLoadingInitial,
    bool? isRefreshing,
    bool? isLoadingMore,
    bool? hasLoadedOnce,
    int? newPostsCount,
    String? errorMessage,
    bool clearError = false,
  }) =>
      FeedState(
        scope: scope ?? this.scope,
        filter: filter ?? this.filter,
        posts: posts ?? this.posts,
        surveys: surveys ?? this.surveys,
        nextCursor: nextCursor ?? this.nextCursor,
        isLoadingInitial: isLoadingInitial ?? this.isLoadingInitial,
        isRefreshing: isRefreshing ?? this.isRefreshing,
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
        hasLoadedOnce: hasLoadedOnce ?? this.hasLoadedOnce,
        newPostsCount: newPostsCount ?? this.newPostsCount,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      );
}

class FeedController extends Notifier<FeedState> {
  StreamSubscription<RealtimeEvent>? _realtimeSub;
  String? _subscribedFeedId;
  int _loadGeneration = 0;

  final Set<String> _recordedViewIds = <String>{};
  final Set<String> _pendingViewIds = <String>{};
  Timer? _viewFlushTimer;

  @override
  FeedState build() {
    final socket = ref.watch(realtimeSocketProvider);
    _realtimeSub?.cancel();
    _realtimeSub = socket.events.listen(_onRealtimeEvent);

    ref.listen(
      sessionProvider.select((s) => s.shell?.me.universityId),
      (prev, next) {
        if (prev != next && state.scope == FeedScope.university) {
          _syncFeedSubscription(FeedScope.university);
        }
      },
    );

    ref.onDispose(() {
      _realtimeSub?.cancel();
      _realtimeSub = null;
      _viewFlushTimer?.cancel();
      _viewFlushTimer = null;
      if (_subscribedFeedId != null) {
        socket.unsubscribeFeed(_subscribedFeedId!);
        _subscribedFeedId = null;
      }
    });

    Future.microtask(() {
      if (_loadGeneration == 0) {
        _syncFeedSubscription(state.scope);
        unawaited(loadInitial());
      }
    });

    return const FeedState(isLoadingInitial: true);
  }

  void _syncFeedSubscription(FeedScope scope) {
    final socket = ref.read(realtimeSocketProvider);
    final universityId = ref.read(sessionProvider).shell?.me.universityId ?? '';
    final targetFeedId = scope == FeedScope.global
        ? kGlobalFeedTopicId
        : (universityId.isNotEmpty ? universityId : null);

    if (_subscribedFeedId == targetFeedId) return;
    if (_subscribedFeedId != null) {
      socket.unsubscribeFeed(_subscribedFeedId!);
      _subscribedFeedId = null;
    }
    if (targetFeedId != null && targetFeedId.isNotEmpty) {
      socket.subscribeFeed(targetFeedId);
      _subscribedFeedId = targetFeedId;
    }
  }

  void _onRealtimeEvent(RealtimeEvent event) {
    if (event is! RealtimeMessageEvent) return;
    if (_subscribedFeedId == null) return;
    if (event.topic != 'feed:$_subscribedFeedId') return;
    if (event.event != 'post.created') return;

    final myUserId = ref.read(sessionProvider).shell?.me.userId ?? '';
    final authorId = (event.payload['author_id'] ??
            event.payload['authorId'] ??
            '')
        .toString();
    if (myUserId.isNotEmpty && authorId == myUserId) return;

    state = state.copyWith(newPostsCount: state.newPostsCount + 1);
  }

  Future<void> loadInitial() async {
    final gen = ++_loadGeneration;
    state = state.copyWith(
      isLoadingInitial: true,
      isRefreshing: false,
      newPostsCount: 0,
      clearError: true,
    );
    await _fetchPage(cursor: '', generation: gen, replace: true);
  }

  Future<void> refresh() async {
    final gen = ++_loadGeneration;
    state = state.copyWith(
      isRefreshing: true,
      newPostsCount: 0,
      clearError: true,
    );
    await _fetchPage(cursor: '', generation: gen, replace: true);
  }

  Future<void> loadMore() async {
    if (state.isLoadingInitial ||
        state.isRefreshing ||
        state.isLoadingMore ||
        !state.hasMore) {
      return;
    }
    final gen = _loadGeneration;
    state = state.copyWith(isLoadingMore: true, clearError: true);
    await _fetchPage(cursor: state.nextCursor, generation: gen, replace: false);
  }

  Future<void> setScope(FeedScope scope) async {
    if (state.scope == scope && state.hasLoadedOnce) return;
    _syncFeedSubscription(scope);
    state = state.copyWith(
      scope: scope,
      filter: FeedFilter.all,
      posts: const [],
      surveys: const {},
      nextCursor: '',
      newPostsCount: 0,
      clearError: true,
    );
    await loadInitial();
  }

  Future<void> setFilter(FeedFilter filter) async {
    if (state.filter == filter && state.hasLoadedOnce) return;
    state = state.copyWith(
      filter: filter,
      posts: const [],
      surveys: const {},
      nextCursor: '',
      newPostsCount: 0,
      clearError: true,
    );
    await loadInitial();
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  Future<void> _fetchPage({
    required String cursor,
    required int generation,
    required bool replace,
  }) async {
    try {
      final page = await ref.read(feedRepositoryProvider).fetchFeedPage(
            scope: state.scope,
            filter: state.filter,
            cursor: cursor,
          );
      if (generation != _loadGeneration) return;

      final mergedPosts = replace
          ? page.cards
          : _mergeUniquePosts(state.posts, page.cards);
      final mergedSurveys = replace
          ? page.surveys
          : <String, SurveyQuestion>{...state.surveys, ...page.surveys};

      state = state.copyWith(
        posts: mergedPosts,
        surveys: mergedSurveys,
        nextCursor: page.nextCursor,
        isLoadingInitial: false,
        isRefreshing: false,
        isLoadingMore: false,
        hasLoadedOnce: true,
        clearError: true,
      );
    } on SkilientRefusalException catch (err) {
      if (generation != _loadGeneration) return;
      state = state.copyWith(
        isLoadingInitial: false,
        isRefreshing: false,
        isLoadingMore: false,
        hasLoadedOnce: true,
        errorMessage: err.message,
      );
    } on SkilientNetworkException catch (err) {
      if (generation != _loadGeneration) return;
      state = state.copyWith(
        isLoadingInitial: false,
        isRefreshing: false,
        isLoadingMore: false,
        hasLoadedOnce: true,
        errorMessage: err.message,
      );
    } catch (_) {
      if (generation != _loadGeneration) return;
      state = state.copyWith(
        isLoadingInitial: false,
        isRefreshing: false,
        isLoadingMore: false,
        hasLoadedOnce: true,
        errorMessage: 'Could not load the feed. Try again.',
      );
    }
  }

  List<PostCard> _mergeUniquePosts(
    List<PostCard> existing,
    List<PostCard> incoming,
  ) {
    final seen = existing.map((p) => p.id).toSet();
    return [
      ...existing,
      ...incoming.where((p) => seen.add(p.id)),
    ];
  }

  /// Optimistically votes on a poll and reconciles with `content/VotePoll` + `PostCards`.
  Future<void> votePoll(String postId, int position) async {
    final index = state.posts.indexWhere((p) => p.id == postId);
    if (index == -1) return;
    final original = state.posts[index];
    final poll = original.poll;
    if (poll == null || poll.closed || poll.myVote > 0) return;

    final optimisticOptions = poll.options.map((o) {
      final baseVotes = o.votes < 0 ? 0 : o.votes;
      return PostPollOption(
        position: o.position,
        label: o.label,
        votes: o.position == position ? baseVotes + 1 : baseVotes,
      );
    }).toList();
    final optimisticPost = original.copyWith(
      poll: PostPoll(
        closesAt: poll.closesAt,
        closed: poll.closed,
        myVote: position,
        total: poll.total + 1,
        options: optimisticOptions,
      ),
    );
    _replacePost(optimisticPost);

    try {
      final repo = ref.read(feedRepositoryProvider);
      await repo.votePoll(postId: postId, position: position);
      final refreshed = await repo.fetchPostCard(postId);
      if (refreshed != null) {
        _replacePost(refreshed);
      }
    } on SkilientRefusalException catch (err) {
      _replacePost(original);
      state = state.copyWith(errorMessage: err.message);
    } catch (_) {
      _replacePost(original);
      state = state.copyWith(errorMessage: 'Could not record your vote.');
    }
  }

  /// Optimistically toggles Going / Interested RSVP on an event post.
  Future<void> rsvpEvent(String postId, String status) async {
    final index = state.posts.indexWhere((p) => p.id == postId);
    if (index == -1) return;
    final original = state.posts[index];
    final event = original.event;
    if (event == null) return;

    var going = event.going;
    var interested = event.interested;
    if (event.mine == 'going') going = (going - 1).clamp(0, 1 << 30);
    if (event.mine == 'interested') {
      interested = (interested - 1).clamp(0, 1 << 30);
    }
    if (status == 'going') going++;
    if (status == 'interested') interested++;

    final optimistic = original.copyWith(
      event: PostEventDetails(
        startsAt: event.startsAt,
        place: event.place,
        url: event.url,
        going: going,
        interested: interested,
        mine: status,
      ),
    );
    _replacePost(optimistic);

    try {
      await ref
          .read(feedRepositoryProvider)
          .rsvpEvent(postId: postId, status: status);
    } on SkilientRefusalException catch (err) {
      _replacePost(original);
      state = state.copyWith(errorMessage: err.message);
    } catch (_) {
      _replacePost(original);
      state = state.copyWith(errorMessage: 'Could not update RSVP.');
    }
  }

  /// Submits a micro-survey tick or cross via `content/AnswerSurvey`.
  Future<void> answerSurvey(
    String postId,
    bool positive, {
    int latencyMs = 1500,
  }) async {
    final current = state.surveys[postId];
    if (current == null || !current.canChange) return;

    final optimistic = SurveyQuestion(
      postId: current.postId,
      dimension: current.dimension,
      prompt: current.prompt,
      answer: positive,
      canChange: current.canChange,
      publicLines: current.publicLines,
    );
    state = state.copyWith(
      surveys: {...state.surveys, postId: optimistic},
      clearError: true,
    );

    try {
      await ref.read(feedRepositoryProvider).answerSurvey(
            postId: postId,
            answer: positive,
            latencyMs: latencyMs,
          );
    } on SkilientRefusalException catch (err) {
      state = state.copyWith(
        surveys: {...state.surveys, postId: current},
        errorMessage: err.message,
      );
    } catch (_) {
      state = state.copyWith(
        surveys: {...state.surveys, postId: current},
        errorMessage: 'Could not save your feedback.',
      );
    }
  }

  /// Hides a post from the feed via `content/HidePost`.
  Future<void> hidePost(String postId) async {
    final previous = state.posts;
    state = state.copyWith(
      posts: previous.where((p) => p.id != postId).toList(),
      clearError: true,
    );
    try {
      await ref.read(feedRepositoryProvider).hidePost(postId, hide: true);
    } on SkilientRefusalException catch (err) {
      state = state.copyWith(posts: previous, errorMessage: err.message);
    } catch (_) {
      state = state.copyWith(
        posts: previous,
        errorMessage: 'Could not hide post.',
      );
    }
  }

  /// Deletes the viewer's own post via `content/DeletePost`.
  Future<bool> deletePost(String postId) async {
    final previous = state.posts;
    state = state.copyWith(
      posts: previous.where((p) => p.id != postId).toList(),
      clearError: true,
    );
    try {
      await ref.read(feedRepositoryProvider).deletePost(postId);
      return true;
    } on SkilientRefusalException catch (err) {
      state = state.copyWith(posts: previous, errorMessage: err.message);
      return false;
    } catch (_) {
      state = state.copyWith(
        posts: previous,
        errorMessage: 'Could not delete post.',
      );
      return false;
    }
  }

  /// Synchronizes an updated post (e.g. after commenting or voting on detail screen).
  void syncPost(PostCard updated) {
    _replacePost(updated);
  }

  /// Removes a deleted post when deleted from the detail screen.
  void removePostLocally(String postId) {
    state = state.copyWith(
      posts: state.posts.where((p) => p.id != postId).toList(),
    );
  }

  /// Sends a batch of qualified post views to `content/RecordViews` immediately.
  Future<void> recordViewsNow(List<String> postIds) async {
    final fresh = postIds
        .where((id) => id.isNotEmpty && _recordedViewIds.add(id))
        .toList();
    if (fresh.isEmpty) return;
    try {
      await ref.read(feedRepositoryProvider).recordViews(fresh);
    } catch (_) {
      // Non-critical view telemetry; ignore failures silently.
    }
  }

  /// Queues a post ID for batched `content/RecordViews` reporting.
  void trackQualifiedView(String postId) {
    if (postId.isEmpty || _recordedViewIds.contains(postId)) return;
    _recordedViewIds.add(postId);
    _pendingViewIds.add(postId);
    _viewFlushTimer ??= Timer(const Duration(seconds: 5), _flushViews);
  }

  Future<void> _flushViews() async {
    _viewFlushTimer?.cancel();
    _viewFlushTimer = null;
    if (_pendingViewIds.isEmpty) return;
    final batch = _pendingViewIds.toList();
    _pendingViewIds.clear();
    try {
      await ref.read(feedRepositoryProvider).recordViews(batch);
    } catch (_) {
      // Non-critical telemetry batch; ignore failures silently.
    }
  }

  void _replacePost(PostCard updated) {
    final idx = state.posts.indexWhere((p) => p.id == updated.id);
    if (idx == -1) return;
    final next = List<PostCard>.of(state.posts);
    next[idx] = updated;
    state = state.copyWith(posts: next);
  }
}

final feedControllerProvider = NotifierProvider<FeedController, FeedState>(
  FeedController.new,
);
