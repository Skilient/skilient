import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/json_helpers.dart';
import '../../../core/network/api_config.dart';
import '../../../core/network/skilient_rpc_client.dart';
import '../../../core/providers.dart';
import 'openings_dto.dart';

/// Repository encapsulating all Openings, Project Ideas, Explore, and PYMK RPCs.
/// Every service/method name and proto3 JSON field matches `mobile-gateway.ts`
/// and `packages/contracts/proto/skilient/{market,work,people,ranking}/v1/`.
class OpeningsRepository {
  OpeningsRepository({
    required this.rpc,
    required this.config,
  });

  final SkilientRpcClient rpc;
  final ApiConfig config;

  SkilientRpcClient get _rpc => rpc;
  ApiConfig get _config => config;

  List<SkillCatalogueItem>? _cachedSkills;
  List<UniversityItem>? _cachedUniversities;

  // ---------------------------------------------------------------------------
  // Openings (`market` service)
  // ---------------------------------------------------------------------------

  Future<OpeningsOverviewData> fetchOpeningsOverview() async {
    final res = await _rpc.query('market', 'OpeningsOverview');
    return OpeningsOverviewData.fromRpcResponse(res);
  }

  Future<OpeningsFeedPage> fetchOpenings({
    required String category,
    String sort = 'newest',
    bool matchedOnly = false,
    String query = '',
    int after = 0,
  }) async {
    final res = await _rpc.query('market', 'Openings', {
      'category': category,
      'sort': sort,
      'matchedOnly': matchedOnly,
      'query': query,
      'after': after,
    });
    return OpeningsFeedPage.fromRpcResponse(res, category: category);
  }

  Future<ThisWeekDigest> fetchThisWeek() async {
    final res = await _rpc.query('market', 'OpeningsThisWeek');
    return ThisWeekDigest.fromRpcResponse(res);
  }

  Future<void> markOpeningsSeen(String category) async {
    try {
      await _rpc.mutate('market', 'MarkOpeningsSeen', {'category': category});
    } catch (_) {
      // Non-critical telemetry; never disrupt browsing.
    }
  }

  // ---------------------------------------------------------------------------
  // Reference lookups (cached per session)
  // ---------------------------------------------------------------------------

  Future<List<SkillCatalogueItem>> fetchSkillCatalogue({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _cachedSkills != null) return _cachedSkills!;
    final res = await _rpc.query('work', 'SkillCatalogue');
    final items = readMapList(res, 'skills')
        .map(SkillCatalogueItem.fromJson)
        .where((s) => s.id.isNotEmpty)
        .toList();
    _cachedSkills = items;
    return items;
  }

  Future<List<UniversityItem>> fetchUniversities({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _cachedUniversities != null) {
      return _cachedUniversities!;
    }
    final res = await _rpc.publicCall('people', 'ListUniversities', {
      'domain': '',
    });
    final items = readMapList(res, 'universities')
        .map(UniversityItem.fromJson)
        .where((u) => u.id.isNotEmpty)
        .toList();
    _cachedUniversities = items;
    return items;
  }

  Future<Map<String, _AuthorCard>> _fetchProfileCards(
    Iterable<String> userIds,
  ) async {
    final ids = userIds.where((id) => id.isNotEmpty).toSet().toList();
    if (ids.isEmpty) return const {};
    try {
      final res = await _rpc.query('people', 'ProfileCards', {'userIds': ids});
      final map = <String, _AuthorCard>{};
      for (final u in readMapList(res, 'users')) {
        final uid = readString(u, 'userId', snake: 'user_id');
        if (uid.isEmpty) continue;
        map[uid] = _AuthorCard(
          fullName: readString(u, 'fullName', snake: 'full_name'),
          username: readString(u, 'username'),
          avatarUrl: _config.resolveMediaUrl(
            readString(u, 'avatarPath', snake: 'avatar_path'),
            bucket: 'avatars',
          ),
          universityName: readString(
            u,
            'universityName',
            snake: 'university_name',
          ),
        );
      }
      return map;
    } catch (_) {
      return const {};
    }
  }

  Future<Map<String, String>> _fetchTiers(Iterable<String> userIds) async {
    final ids = userIds.where((id) => id.isNotEmpty).toSet().toList();
    if (ids.isEmpty) return const {};
    try {
      final res = await _rpc.query('ranking', 'TiersFor', {'userIds': ids});
      final map = <String, String>{};
      for (final entry in readMapList(res, 'tiers')) {
        final uid = readString(entry, 'userId', snake: 'user_id');
        final tier = readString(entry, 'tier');
        if (uid.isNotEmpty && tier.isNotEmpty) map[uid] = tier;
      }
      return map;
    } catch (_) {
      return const {};
    }
  }

  // ---------------------------------------------------------------------------
  // Project Ideas (`work` service)
  // ---------------------------------------------------------------------------

  Future<List<IdeaSummaryItem>> listIdeas({
    String sort = 'top_week',
    String skillId = '',
    String query = '',
    int limit = 50,
    int offset = 0,
  }) async {
    final res = await _rpc.query('work', 'ListIdeas', {
      'sort': sort,
      'skillId': skillId,
      'q': query,
      'limit': limit,
      'offset': offset,
    });
    final rawIdeas = readMapList(res, 'ideas')
        .map(IdeaSummaryItem.fromProtoJson)
        .toList();
    final hydrated = await _hydrateIdeasWithCards(rawIdeas);
    return hydrated.ideas;
  }

  Future<IdeaDetailData?> getIdea(String ideaId) async {
    final res = await _rpc.query('work', 'GetIdea', {'ideaId': ideaId});
    final ideaMap = readMap(res, 'idea');
    if (ideaMap == null) return null;

    final rawIdea = IdeaSummaryItem.fromProtoJson(ideaMap);
    final rawComments = readMapList(res, 'comments')
        .map(IdeaCommentItem.fromProtoJson)
        .toList();
    final teams = readMapList(res, 'teams').map(IdeaTeamItem.fromJson).toList();

    final authorIds = <String>{
      rawIdea.authorId,
      ...rawComments.map((c) => c.authorId),
    };

    final hydrated = await _hydrateIdeasWithCards(
      [rawIdea],
      extraUserIds: authorIds,
    );
    final hydratedIdea = hydrated.ideas.first;
    final commentCards = hydrated.cards;

    final comments = rawComments.map((c) {
      final card = commentCards[c.authorId];
      if (card == null) return c;
      return c.copyWith(
        authorName: card.fullName.isNotEmpty ? card.fullName : c.authorName,
        authorUsername: card.username.isNotEmpty
            ? card.username
            : c.authorUsername,
        authorAvatarUrl: card.avatarUrl,
      );
    }).toList();

    return IdeaDetailData(
      idea: hydratedIdea,
      comments: comments,
      teams: teams,
    );
  }

  Future<({List<IdeaSummaryItem> ideas, Map<String, _AuthorCard> cards})>
      _hydrateIdeasWithCards(
    List<IdeaSummaryItem> ideas, {
    Set<String> extraUserIds = const {},
  }) async {
    if (ideas.isEmpty) {
      return (
        ideas: const <IdeaSummaryItem>[],
        cards: const <String, _AuthorCard>{},
      );
    }
    final authorIds = {
      ...ideas.map((i) => i.authorId),
      ...extraUserIds,
    };
    final needsSkillLookup = ideas.any((i) => i.skillIds.isNotEmpty);

    final cardsFuture = _fetchProfileCards(authorIds);
    final unisFuture = fetchUniversities().catchError((_) => <UniversityItem>[]);
    final skillsFuture = needsSkillLookup
        ? fetchSkillCatalogue().catchError((_) => <SkillCatalogueItem>[])
        : Future.value(<SkillCatalogueItem>[]);

    final cards = await cardsFuture;
    final unis = await unisFuture;
    final skills = await skillsFuture;

    final uniNames = {for (final u in unis) u.id: u.name};
    final skillNames = {for (final s in skills) s.id: s.name};

    final hydratedIdeas = ideas.map((idea) {
      final card = cards[idea.authorId];
      final uniName = uniNames[idea.universityId] ??
          card?.universityName ??
          idea.universityName;
      final resolvedSkills = idea.skillIds
          .map((id) => IdeaSkillTag(id: id, name: skillNames[id] ?? id))
          .toList();
      return idea.copyWith(
        universityName: uniName,
        authorName: (card != null && card.fullName.isNotEmpty)
            ? card.fullName
            : idea.authorName,
        authorUsername: (card != null && card.username.isNotEmpty)
            ? card.username
            : idea.authorUsername,
        authorAvatarUrl: card?.avatarUrl,
        skills: resolvedSkills,
      );
    }).toList();

    return (ideas: hydratedIdeas, cards: cards);
  }

  Future<String> createIdea({
    required String title,
    required String problem,
    required List<String> skillIds,
    int teamSize = 4,
    String link = '',
  }) async {
    final res = await _rpc.mutate('work', 'CreateIdea', {
      'title': title.trim(),
      'problem': problem.trim(),
      'skillIds': skillIds,
      'teamSize': teamSize,
      'link': link.trim(),
      'imagePath': '',
    });
    return readString(res, 'ideaId', snake: 'idea_id');
  }

  Future<void> updateIdeaStatus({
    required String ideaId,
    required String status,
  }) async {
    await _rpc.mutate('work', 'UpdateIdeaStatus', {
      'ideaId': ideaId,
      'status': status,
    });
  }

  /// Casts an up (+1), down (-1), or clear (0) vote on a project idea.
  /// Returns `(score, myVote)` from server.
  Future<({int score, int myVote})> voteIdea({
    required String ideaId,
    required int value,
  }) async {
    final res = await _rpc.mutate('work', 'VoteIdea', {
      'ideaId': ideaId,
      'value': value,
    });
    return (
      score: readInt(res, 'score'),
      myVote: readInt(res, 'myVote', snake: 'my_vote'),
    );
  }

  Future<String> addIdeaComment({
    required String ideaId,
    required String body,
    String parentId = '',
  }) async {
    final res = await _rpc.mutate('work', 'AddIdeaComment', {
      'ideaId': ideaId,
      'parentId': parentId,
      'body': body.trim(),
    });
    return readString(res, 'commentId', snake: 'comment_id');
  }

  Future<void> deleteIdeaComment(String commentId) async {
    await _rpc.mutate('work', 'DeleteIdeaComment', {'commentId': commentId});
  }

  // ---------------------------------------------------------------------------
  // Explore (`people` + `work` services)
  // ---------------------------------------------------------------------------

  Future<List<ExplorePersonResult>> searchPeople({
    String query = '',
    String department = '',
    String skill = '',
    String universitySlug = '',
    int offset = 0,
    int batch = 0,
  }) async {
    final res = await _rpc.query('people', 'SearchPeople', {
      'q': query.trim(),
      'department': department.trim(),
      'skill': skill.trim(),
      'university': universitySlug.trim(),
      'offset': offset,
      'batch': batch,
    });
    final rawResults = readMapList(res, 'results');
    final userIds = <String>[];
    final items = <ExplorePersonResult>[];

    for (final row in rawResults) {
      final person = readMap(row, 'person') ?? const <String, dynamic>{};
      final userId = readString(person, 'userId', snake: 'user_id');
      if (userId.isNotEmpty) userIds.add(userId);
      items.add(
        ExplorePersonResult(
          userId: userId,
          username: readString(person, 'username'),
          fullName: readString(person, 'fullName', snake: 'full_name'),
          avatarUrl: _config.resolveMediaUrl(
            readString(person, 'avatarPath', snake: 'avatar_path'),
            bucket: 'avatars',
          ),
          department: readString(person, 'department'),
          graduationYear: readInt(
            person,
            'graduationYear',
            snake: 'graduation_year',
          ),
          university: readString(row, 'university'),
          skills: readStringList(row, 'skills'),
          friendship: readString(row, 'friendship', fallback: 'none'),
        ),
      );
    }

    if (userIds.isEmpty) return items;
    final tiers = await _fetchTiers(userIds);
    if (tiers.isEmpty) return items;
    return items
        .map((p) => tiers.containsKey(p.userId)
            ? p.copyWith(tier: tiers[p.userId])
            : p)
        .toList();
  }

  Future<List<ExploreVentureResult>> searchVentures({
    String query = '',
    String type = '',
    String skillId = '',
    String universityId = '',
    int offset = 0,
  }) async {
    final res = await _rpc.query('work', 'SearchVentures', {
      'q': query.trim(),
      'type': type,
      'skillId': skillId,
      'universityId': universityId,
      'offset': offset,
    });
    final raw = readMapList(res, 'ventures');
    if (raw.isEmpty) return const [];

    final skills = await fetchSkillCatalogue().catchError(
      (_) => <SkillCatalogueItem>[],
    );
    final unis = await fetchUniversities().catchError(
      (_) => <UniversityItem>[],
    );
    final skillNames = {for (final s in skills) s.id: s.name};
    final uniNames = {for (final u in unis) u.id: u.name};

    return raw
        .map(
          (v) => ExploreVentureResult.fromProtoJson(
            v,
            skillNames: skillNames,
            universityNames: uniNames,
          ),
        )
        .toList();
  }

  // ---------------------------------------------------------------------------
  // People You May Know (`people` service)
  // ---------------------------------------------------------------------------

  Future<List<PymkSuggestion>> fetchPeopleYouMayKnow({int limit = 24}) async {
    final res = await _rpc.query('people', 'PeopleYouMayKnow', {
      'limit': limit,
    });
    return readMapList(res, 'suggestions').map((s) {
      return PymkSuggestion(
        username: readString(s, 'username'),
        fullName: readString(s, 'fullName', snake: 'full_name'),
        avatarUrl: _config.resolveMediaUrl(
          readString(s, 'avatarPath', snake: 'avatar_path'),
          bucket: 'avatars',
        ),
        department: readString(s, 'department'),
        graduationYear: readInt(
          s,
          'graduationYear',
          snake: 'graduation_year',
        ),
        university: readString(s, 'universityName', snake: 'university'),
        reason: readString(s, 'reason'),
        skills: readStringList(s, 'skills'),
      );
    }).where((s) => s.username.isNotEmpty).toList();
  }

  /// Sends a friend request (`people/SendFriendRequest`). Returns `'pending'` or `'accepted'`.
  Future<String> sendFriendRequest(String username) async {
    final res = await _rpc.mutate('people', 'SendFriendRequest', {
      'username': username,
    });
    return readString(res, 'status', fallback: 'pending');
  }

  Future<void> dismissSuggestion(String username) async {
    await _rpc.mutate('people', 'DismissSuggestion', {'username': username});
  }
}

class _AuthorCard {
  const _AuthorCard({
    required this.fullName,
    required this.username,
    required this.avatarUrl,
    required this.universityName,
  });

  final String fullName;
  final String username;
  final String? avatarUrl;
  final String universityName;
}

final openingsRepositoryProvider = Provider<OpeningsRepository>((ref) {
  return OpeningsRepository(
    rpc: ref.watch(rpcClientProvider),
    config: ref.watch(apiConfigProvider),
  );
});
