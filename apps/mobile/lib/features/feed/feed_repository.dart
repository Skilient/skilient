import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/chat_models.dart';
import '../../core/models/feed_models.dart';
import '../../core/models/json_helpers.dart';
import '../../core/models/openings_models.dart';
import '../../core/models/profile_models.dart';
import '../../core/network/skilient_rpc_client.dart';
import '../../core/providers.dart';
import 'feed_models_ext.dart';

/// Repository encapsulating all Feed, Post, Comment, Survey, Share, and Leaderboard RPCs.
///
/// Every service name, PascalCase method name, and lowerCamelCase proto3 JSON field
/// matches `apps/web/lib/services/mobile-gateway.ts` and `packages/contracts/proto/`.
class FeedRepository {
  const FeedRepository(this._rpc);

  final SkilientRpcClient _rpc;

  static const int feedPageLimit = 20;
  static const int leaderboardPageSize = 50;

  /// Loads one ranked page from `content/FeedPage` and enriches with `ranking/TiersFor`
  /// and `content/SurveyForPosts`.
  Future<FeedEnrichedPage> fetchFeedPage({
    required FeedScope scope,
    required FeedFilter filter,
    String cursor = '',
    int limit = feedPageLimit,
  }) async {
    final res = await _rpc.mutate('content', 'FeedPage', {
      'audience': scope.apiValue,
      'filter': filter.apiValue,
      'cursor': cursor,
      'limit': limit,
      'withCards': true,
    });

    final nextCursor = readString(res, 'nextCursor', snake: 'next_cursor');
    final rawCards = readMapList(res, 'cards').map(PostCard.fromJson).toList();
    final rawItems = readMapList(res, 'items');

    // Preserve content's exact rank order when `items` is present.
    List<PostCard> orderedCards;
    if (rawItems.isNotEmpty) {
      final byId = <String, PostCard>{for (final c in rawCards) c.id: c};
      orderedCards = <PostCard>[];
      for (final item in rawItems) {
        final id = readString(item, 'postId', snake: 'post_id');
        final card = byId[id];
        if (card != null) orderedCards.add(card);
      }
      if (orderedCards.isEmpty) {
        orderedCards = rawCards;
      }
    } else {
      orderedCards = rawCards;
    }

    // Fetch pinned announcements on the first page of All or Announcements.
    if (cursor.isEmpty &&
        (filter == FeedFilter.all || filter == FeedFilter.announcements)) {
      final pinnedCards = await _fetchPinnedAnnouncements();
      if (pinnedCards.isNotEmpty) {
        final pinnedIds = pinnedCards.map((c) => c.id).toSet();
        orderedCards = [
          ...pinnedCards,
          ...orderedCards.where((c) => !pinnedIds.contains(c.id)),
        ];
      }
    }

    final enriched = await _enrichCards(orderedCards);
    return FeedEnrichedPage(
      cards: enriched.cards,
      surveys: enriched.surveys,
      nextCursor: nextCursor,
    );
  }

  Future<List<PostCard>> _fetchPinnedAnnouncements() async {
    try {
      final results = await Future.wait([
        _rpc
            .query('content', 'PinnedUniversityAnnouncement')
            .catchError((_) => const <String, dynamic>{}),
        _rpc
            .query('content', 'PinnedAnnouncement')
            .catchError((_) => const <String, dynamic>{}),
      ]);
      final ids = <String>[
        for (final r in results)
          if (readString(r, 'postId', snake: 'post_id').isNotEmpty)
            readString(r, 'postId', snake: 'post_id'),
      ];
      if (ids.isEmpty) return const [];
      final uniqueIds = ids.toSet().toList();
      final cardsRes = await _rpc.query('content', 'PostCards', {
        'postIds': uniqueIds,
      });
      return readMapList(cardsRes, 'cards').map(PostCard.fromJson).toList();
    } catch (_) {
      return const [];
    }
  }

  /// Hydrates a single post card via `content/PostCards` plus author tier.
  Future<PostCard?> fetchPostCard(String postId) async {
    final res = await _rpc.query('content', 'PostCards', {
      'postIds': [postId],
    });
    final cards = readMapList(res, 'cards').map(PostCard.fromJson).toList();
    if (cards.isEmpty) return null;
    final enriched = await _enrichCards(cards, includeSurveys: false);
    return enriched.cards.first;
  }

  /// Fetches full post card + 1-level comments + survey for `/post/:id`.
  Future<PostDetailPayload?> fetchPostDetail(String postId) async {
    final results = await Future.wait([
      _rpc.query('content', 'PostCards', {
        'postIds': [postId],
      }),
      _rpc.query('content', 'PostComments', {
        'postId': postId,
      }),
    ]);

    final cards =
        readMapList(results[0], 'cards').map(PostCard.fromJson).toList();
    if (cards.isEmpty) return null;

    final enriched = await _enrichCards(cards);
    final comments = readMapList(results[1], 'comments')
        .map(FeedCommentItem.fromJson)
        .toList();

    return PostDetailPayload(
      post: enriched.cards.first,
      comments: comments,
      survey: enriched.surveys[postId],
    );
  }

  /// Enriches cards in parallel with `ranking/TiersFor` and `content/SurveyForPosts`.
  Future<({List<PostCard> cards, Map<String, SurveyQuestion> surveys})>
      _enrichCards(
    List<PostCard> cards, {
    bool includeSurveys = true,
  }) async {
    if (cards.isEmpty) {
      return (cards: const <PostCard>[], surveys: const <String, SurveyQuestion>{});
    }

    final authorIds = cards
        .map((c) => c.authorId)
        .where((id) => id.isNotEmpty)
        .toSet()
        .toList();
    final postIds = cards.map((c) => c.id).where((id) => id.isNotEmpty).toList();

    final tierFuture = authorIds.isNotEmpty
        ? _rpc
            .query('ranking', 'TiersFor', {'userIds': authorIds})
            .catchError((_) => const <String, dynamic>{})
        : Future.value(const <String, dynamic>{});

    final surveyFuture = includeSurveys && postIds.isNotEmpty
        ? _rpc
            .mutate('content', 'SurveyForPosts', {'postIds': postIds})
            .catchError((_) => const <String, dynamic>{})
        : Future.value(const <String, dynamic>{});

    final results = await Future.wait([tierFuture, surveyFuture]);

    final tiersByUser = <String, String>{};
    for (final entry in readMapList(results[0], 'tiers')) {
      final uid = readString(entry, 'userId', snake: 'user_id');
      final tier = readString(entry, 'tier');
      if (uid.isNotEmpty && tier.isNotEmpty) {
        tiersByUser[uid] = tier;
      }
    }

    final surveysByPost = <String, SurveyQuestion>{};
    for (final entry in readMapList(results[1], 'entries')) {
      final parsed = parseSurveyEntry(entry);
      if (parsed != null) {
        surveysByPost[parsed.postId] = parsed;
      }
    }

    final updatedCards = cards.map((c) {
      final hydratedTier = tiersByUser[c.authorId];
      if (hydratedTier != null && hydratedTier.isNotEmpty) {
        return c.copyWith(authorTier: hydratedTier);
      }
      return c;
    }).toList();

    return (cards: updatedCards, surveys: surveysByPost);
  }

  /// Creates a new post via `content/CreatePost` with explicit idempotency key.
  Future<String> createPost({
    required String type,
    required String audience,
    required String body,
    required String idempotencyKey,
    List<MediaItem> media = const [],
    String ventureId = '',
    String societyId = '',
    Map<String, dynamic>? event,
    Map<String, dynamic>? poll,
    int pinDays = 0,
  }) async {
    final payload = <String, dynamic>{
      'type': type,
      'audience': audience,
      'body': body,
      if (media.isNotEmpty) 'media': media.map((m) => m.toJson()).toList(),
      if (ventureId.isNotEmpty) 'ventureId': ventureId,
      if (societyId.isNotEmpty) 'societyId': societyId,
      'event': ?event,
      'poll': ?poll,
      if (pinDays > 0) 'pinDays': pinDays,
    };
    final res = await _rpc.mutate(
      'content',
      'CreatePost',
      payload,
      idempotencyKey,
    );
    return readString(res, 'postId', snake: 'post_id');
  }

  Future<void> editPost({
    required String postId,
    required String body,
  }) async {
    await _rpc.mutate('content', 'EditPost', {
      'postId': postId,
      'body': body,
    });
  }

  Future<void> deletePost(String postId) async {
    await _rpc.mutate('content', 'DeletePost', {'postId': postId});
  }

  Future<void> hidePost(String postId, {bool hide = true}) async {
    await _rpc.mutate('content', 'HidePost', {
      'postId': postId,
      'hide': hide,
    });
  }

  Future<void> votePoll({
    required String postId,
    required int position,
  }) async {
    await _rpc.mutate('content', 'VotePoll', {
      'postId': postId,
      'position': position,
    });
  }

  Future<void> rsvpEvent({
    required String postId,
    required String status,
  }) async {
    await _rpc.mutate('content', 'RsvpEvent', {
      'postId': postId,
      'status': status,
    });
  }

  Future<void> answerSurvey({
    required String postId,
    required bool answer,
    required int latencyMs,
  }) async {
    await _rpc.mutate('content', 'AnswerSurvey', {
      'postId': postId,
      'answer': answer,
      'latencyMs': latencyMs.clamp(0, 86400000),
    });
  }

  Future<void> recordViews(List<String> postIds) async {
    if (postIds.isEmpty) return;
    await _rpc.mutate('content', 'RecordViews', {
      'postIds': postIds.take(100).toList(),
    });
  }

  Future<String> addComment({
    required String postId,
    required String body,
    String parentId = '',
  }) async {
    final res = await _rpc.mutate('content', 'AddComment', {
      'postId': postId,
      'parentId': parentId,
      'body': body,
    });
    return readString(res, 'commentId', snake: 'comment_id');
  }

  Future<void> deleteComment(String commentId) async {
    await _rpc.mutate('content', 'DeleteComment', {'commentId': commentId});
  }

  Future<void> pinComment({
    required String commentId,
    required bool pin,
  }) async {
    await _rpc.mutate('content', 'PinComment', {
      'commentId': commentId,
      'pin': pin,
    });
  }

  /// Lists owner's recruiting or in-progress ventures for linking in invite posts.
  Future<List<ComposerVentureOption>> fetchInvitableVentures(
    String userId,
  ) async {
    if (userId.isEmpty) return const [];
    final res = await _rpc.query('work', 'ProfileVentures', {
      'userId': userId,
    });
    return readMapList(res, 'ventures')
        .where((v) {
          final isOwner = readBool(v, 'isOwner', snake: 'is_owner');
          final status = readString(v, 'status');
          return isOwner && (status == 'recruiting' || status == 'in_progress');
        })
        .map(ComposerVentureOption.fromJson)
        .toList();
  }

  /// Lists chat threads available for Share-to-Chat (`messaging/ShareTargets`).
  Future<List<ShareTarget>> fetchShareTargets({String query = ''}) async {
    final res = await _rpc.query('messaging', 'ShareTargets', {
      'q': query,
    });
    return readMapList(res, 'targets').map(ShareTarget.fromJson).toList();
  }

  /// Shares a post into up to 5 chat threads (`messaging/SharePost`).
  Future<List<String>> sharePost({
    required String postId,
    required List<String> threadIds,
    String note = '',
  }) async {
    final res = await _rpc.mutate('messaging', 'SharePost', {
      'postId': postId,
      'threadIds': threadIds.take(5).toList(),
      'note': note,
    });
    return readStringList(res, 'messageIds', snake: 'message_ids');
  }

  /// Loads a page of the leaderboard + viewer standing, hydrating profiles via `people/ProfileCards`.
  Future<
      ({
        List<HydratedLeaderboardRow> rows,
        LeaderboardMeSummary? me,
        bool hasMore,
      })> fetchLeaderboard({
    required FeedScope scope,
    int? batch,
    int after = 0,
    bool includeMe = true,
  }) async {
    final boardReq = <String, dynamic>{
      'scope': scope.apiValue,
      if (scope == FeedScope.university && batch != null) 'batch': batch,
      'after': after,
    };

    final meReq = <String, dynamic>{
      'scope': scope.apiValue,
      if (scope == FeedScope.university && batch != null) 'batch': batch,
    };

    final boardFuture = _rpc.query('ranking', 'Leaderboard', boardReq);
    final meFuture = includeMe
        ? _rpc
            .query('ranking', 'LeaderboardMe', meReq)
            .catchError((_) => const <String, dynamic>{})
        : Future.value(const <String, dynamic>{});

    final results = await Future.wait([boardFuture, meFuture]);
    final rawRows =
        readMapList(results[0], 'rows').map(LeaderboardRow.fromJson).toList();

    final userIds = rawRows
        .map((r) => r.userId)
        .where((id) => id.isNotEmpty)
        .toSet()
        .toList();

    final peopleById = <String, PersonCard>{};
    if (userIds.isNotEmpty) {
      try {
        final cardsRes = await _rpc.query('people', 'ProfileCards', {
          'userIds': userIds,
        });
        for (final entry in readMapList(cardsRes, 'users')) {
          final person = PersonCard.fromJson(entry);
          if (person.userId.isNotEmpty) {
            peopleById[person.userId] = person;
          }
        }
      } catch (_) {
        // Degrade gracefully if ProfileCards is unavailable.
      }
    }

    final hydratedRows = rawRows
        .map(
          (row) => HydratedLeaderboardRow(
            row: row,
            person: peopleById[row.userId],
          ),
        )
        .toList();

    final me = includeMe && results[1].isNotEmpty
        ? LeaderboardMeSummary.fromJson(results[1])
        : null;

    return (
      rows: hydratedRows,
      me: me,
      hasMore: rawRows.length >= leaderboardPageSize,
    );
  }

  /// Loads available graduation-year batches for University leaderboard filtering.
  Future<List<int>> fetchLeaderboardBatches() async {
    try {
      final res = await _rpc.query('ranking', 'LeaderboardFilters');
      final raw = res['batches'];
      if (raw is! List) return const [];
      return raw
          .map((e) => e is num ? e.toInt() : int.tryParse(e.toString()))
          .whereType<int>()
          .toList()
        ..sort((a, b) => b.compareTo(a));
    } catch (_) {
      return const [];
    }
  }
}

final feedRepositoryProvider = Provider<FeedRepository>(
  (ref) => FeedRepository(ref.watch(rpcClientProvider)),
);
