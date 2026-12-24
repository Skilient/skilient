import 'package:flutter/foundation.dart';

import '../../../core/models/json_helpers.dart';

/// Supported primary categories on the Openings hub.
abstract final class OpeningCategoryKey {
  static const String thisWeek = 'this_week';
  static const String ventureRoles = 'venture_roles';
  static const String ideas = 'ideas';
  static const String inductions = 'inductions';
  static const String events = 'events';

  static const List<String> bentoCategories = [
    ventureRoles,
    ideas,
    inductions,
    events,
  ];
}

/// Maps a web/backend opening href into a mobile GoRouter path.
String mapOpeningHrefToMobileRoute(
  String href, {
  String category = '',
  String id = '',
}) {
  final trimmed = href.trim();
  if (trimmed.isNotEmpty) {
    final uri = Uri.tryParse(trimmed);
    final path = uri?.path ?? trimmed;
    if (path.startsWith('/profile/')) {
      final username = path.substring('/profile/'.length);
      if (username.isNotEmpty) return '/u/$username';
    }
    if (path.startsWith('/u/') ||
        path.startsWith('/ventures') ||
        path.startsWith('/ideas') ||
        path.startsWith('/events') ||
        path.startsWith('/societies') ||
        path.startsWith('/explore') ||
        path.startsWith('/pymk')) {
      return path;
    }
  }
  switch (category) {
    case OpeningCategoryKey.ventureRoles:
      return id.isNotEmpty ? '/ventures/$id' : '/ventures';
    case OpeningCategoryKey.ideas:
      return id.isNotEmpty ? '/ideas/$id' : '/ideas';
    case OpeningCategoryKey.inductions:
      return id.isNotEmpty ? '/societies/$id' : '/societies';
    case OpeningCategoryKey.events:
      return id.isNotEmpty ? '/events/$id' : '/events';
    default:
      return '/explore';
  }
}

/// Formats an ISO-8601 timestamp into a concise label without em-dashes.
String formatShortDate(String iso) {
  final dt = DateTime.tryParse(iso)?.toLocal();
  if (dt == null) return iso;
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${dt.day} ${months[dt.month - 1]}';
}

/// Formats an ISO-8601 timestamp into a concise relative age string.
String formatRelativeAge(String iso, {DateTime? now}) {
  final dt = DateTime.tryParse(iso)?.toUtc();
  if (dt == null) return '';
  final ref = (now ?? DateTime.now()).toUtc();
  final diff = ref.difference(dt);
  if (diff.isNegative) {
    return formatShortDate(iso);
  }
  if (diff.inMinutes < 1) return 'just now';
  if (diff.inHours < 1) return '${diff.inMinutes}m ago';
  if (diff.inDays < 1) return '${diff.inHours}h ago';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  return formatShortDate(iso);
}

@immutable
class OpeningLatestPreview {
  const OpeningLatestPreview({
    required this.title,
    this.host = '',
    this.deadline = '',
    this.href = '',
    this.detail = '',
  });

  final String title;
  final String host;
  final String deadline;
  final String href;
  final String detail;

  factory OpeningLatestPreview.fromJson(Map<String, dynamic> json) =>
      OpeningLatestPreview(
        title: readString(json, 'title'),
        host: readString(json, 'host'),
        deadline: readString(json, 'deadline'),
        href: readString(json, 'href'),
        detail: readString(json, 'detail'),
      );
}

@immutable
class OpeningCategoryCard {
  const OpeningCategoryCard({
    required this.category,
    required this.count,
    this.updatedAt = '',
    this.isNew = false,
    this.latest,
  });

  final String category;
  final int count;
  final String updatedAt;
  final bool isNew;
  final OpeningLatestPreview? latest;

  factory OpeningCategoryCard.fromJson(Map<String, dynamic> json) {
    final latestMap = readMap(json, 'latest');
    return OpeningCategoryCard(
      category: readString(json, 'category'),
      count: readInt(json, 'count'),
      updatedAt: readString(json, 'updatedAt', snake: 'updated_at'),
      isNew: readBool(json, 'new', snake: 'is_new'),
      latest:
          latestMap != null ? OpeningLatestPreview.fromJson(latestMap) : null,
    );
  }
}

@immutable
class OpeningsOverviewData {
  const OpeningsOverviewData({
    required this.university,
    required this.cards,
  });

  final String university;
  final List<OpeningCategoryCard> cards;

  OpeningCategoryCard? cardFor(String category) {
    for (final c in cards) {
      if (c.category == category) return c;
    }
    return null;
  }

  factory OpeningsOverviewData.fromRpcResponse(Map<String, dynamic> raw) {
    final doc = decodeJsonString(readNullableString(raw, 'json')) ?? raw;
    return OpeningsOverviewData(
      university: readString(doc, 'university', fallback: 'your university'),
      cards: readMapList(doc, 'cards')
          .map(OpeningCategoryCard.fromJson)
          .toList(),
    );
  }
}

@immutable
class OpeningFeedItem {
  const OpeningFeedItem({
    required this.id,
    required this.kind,
    required this.category,
    required this.title,
    this.host = '',
    this.detail = '',
    this.href = '',
    this.deadline = '',
    this.createdAt = '',
    this.matched = false,
  });

  final String id;
  final String kind;
  final String category;
  final String title;
  final String host;
  final String detail;
  final String href;
  final String deadline;
  final String createdAt;
  final bool matched;

  String get mobileRoute =>
      mapOpeningHrefToMobileRoute(href, category: category, id: id);

  factory OpeningFeedItem.fromJson(
    Map<String, dynamic> json, {
    required String category,
  }) =>
      OpeningFeedItem(
        id: readString(json, 'id'),
        kind: readString(json, 'kind', fallback: category),
        category: category,
        title: readString(json, 'title'),
        host: readString(json, 'host'),
        detail: readString(json, 'detail', snake: 'subtitle'),
        href: readString(json, 'href'),
        deadline: readString(json, 'deadline', snake: 'closes_at'),
        createdAt: readString(json, 'createdAt', snake: 'created_at'),
        matched: readBool(json, 'matched'),
      );
}

@immutable
class OpeningsFeedPage {
  const OpeningsFeedPage({
    required this.category,
    required this.total,
    required this.items,
    this.next,
  });

  final String category;
  final int total;
  final List<OpeningFeedItem> items;
  final int? next;

  factory OpeningsFeedPage.fromRpcResponse(
    Map<String, dynamic> raw, {
    required String category,
  }) {
    final doc = decodeJsonString(readNullableString(raw, 'json')) ?? raw;
    final items = readMapList(doc, 'items')
        .map((m) => OpeningFeedItem.fromJson(m, category: category))
        .toList();
    return OpeningsFeedPage(
      category: category,
      total: readInt(doc, 'total', fallback: items.length),
      items: items,
      next: readNullableInt(doc, 'next'),
    );
  }
}

@immutable
class ThisWeekEntry {
  const ThisWeekEntry({
    required this.id,
    required this.title,
    this.host = '',
    this.when = '',
    this.href = '',
    this.kind = '',
  });

  final String id;
  final String title;
  final String host;
  final String when;
  final String href;
  final String kind;

  factory ThisWeekEntry.fromEventJson(Map<String, dynamic> json) =>
      ThisWeekEntry(
        id: readString(json, 'id'),
        title: readString(json, 'title'),
        host: readString(json, 'host'),
        when: readString(json, 'startsAt', snake: 'starts_at'),
        href: readString(json, 'href'),
        kind: OpeningCategoryKey.events,
      );

  factory ThisWeekEntry.fromInductionJson(Map<String, dynamic> json) =>
      ThisWeekEntry(
        id: readString(json, 'id'),
        title: readString(json, 'title'),
        host: readString(json, 'host'),
        when: readString(json, 'deadline'),
        href: readString(json, 'href'),
        kind: OpeningCategoryKey.inductions,
      );

  factory ThisWeekEntry.fromVentureJson(Map<String, dynamic> json) =>
      ThisWeekEntry(
        id: readString(json, 'id'),
        title: readString(json, 'title'),
        host: readString(json, 'type'),
        href: readString(json, 'href'),
        kind: OpeningCategoryKey.ventureRoles,
      );
}

@immutable
class ThisWeekDigest {
  const ThisWeekDigest({
    this.builtAt = '',
    this.events = const [],
    this.inductions = const [],
    this.ventures = const [],
    this.informativePostCount = 0,
  });

  final String builtAt;
  final List<ThisWeekEntry> events;
  final List<ThisWeekEntry> inductions;
  final List<ThisWeekEntry> ventures;
  final int informativePostCount;

  int get totalHighlights =>
      events.length + inductions.length + ventures.length;

  factory ThisWeekDigest.fromRpcResponse(Map<String, dynamic> raw) {
    final doc = decodeJsonString(readNullableString(raw, 'json')) ?? raw;
    return ThisWeekDigest(
      builtAt: readString(doc, 'builtAt', snake: 'built_at'),
      events: readMapList(doc, 'events')
          .map(ThisWeekEntry.fromEventJson)
          .toList(),
      inductions: readMapList(doc, 'inductions')
          .map(ThisWeekEntry.fromInductionJson)
          .toList(),
      ventures: readMapList(doc, 'ventures')
          .map(ThisWeekEntry.fromVentureJson)
          .toList(),
      informativePostCount: readMapList(doc, 'posts').length,
    );
  }
}

@immutable
class SkillCatalogueItem {
  const SkillCatalogueItem({
    required this.id,
    required this.name,
    this.category = '',
    this.parentId = '',
  });

  final String id;
  final String name;
  final String category;
  final String parentId;

  factory SkillCatalogueItem.fromJson(Map<String, dynamic> json) =>
      SkillCatalogueItem(
        id: readString(json, 'id'),
        name: readString(json, 'name', snake: 'label'),
        category: readString(json, 'category'),
        parentId: readString(json, 'parentId', snake: 'parent_id'),
      );
}

@immutable
class UniversityItem {
  const UniversityItem({
    required this.id,
    required this.name,
    required this.slug,
    this.live = true,
  });

  final String id;
  final String name;
  final String slug;
  final bool live;

  factory UniversityItem.fromJson(Map<String, dynamic> json) => UniversityItem(
        id: readString(json, 'id'),
        name: readString(json, 'name'),
        slug: readString(json, 'slug'),
        live: readBool(json, 'live', fallback: true),
      );
}

@immutable
class IdeaSkillTag {
  const IdeaSkillTag({required this.id, required this.name});

  final String id;
  final String name;
}

/// Hydrated Project Idea matching `work.v1.IdeaSummary` proto3 JSON.
@immutable
class IdeaSummaryItem {
  const IdeaSummaryItem({
    required this.id,
    required this.authorId,
    required this.title,
    required this.problem,
    this.universityId = '',
    this.universityName = '',
    this.authorName = 'A Skilient student',
    this.authorUsername = '',
    this.authorAvatarUrl,
    this.skillIds = const [],
    this.skills = const [],
    this.teamSize = 4,
    this.link = '',
    this.imagePath = '',
    this.status = 'open',
    this.score = 0,
    this.myVote = 0,
    this.teamsCount = 0,
    this.commentsCount = 0,
    this.createdAt = '',
  });

  final String id;
  final String authorId;
  final String universityId;
  final String universityName;
  final String authorName;
  final String authorUsername;
  final String? authorAvatarUrl;
  final String title;
  final String problem;
  final List<String> skillIds;
  final List<IdeaSkillTag> skills;
  final int teamSize;
  final String link;
  final String imagePath;

  /// `open` | `closed`
  final String status;

  /// Net up/down vote count (sole voting exception on Skilient).
  final int score;

  /// `-1`, `0`, or `1`.
  final int myVote;
  final int teamsCount;
  final int commentsCount;
  final String createdAt;

  bool get isOpen => status != 'closed';

  factory IdeaSummaryItem.fromProtoJson(Map<String, dynamic> json) {
    final skillIds = readStringList(json, 'skillIds', snake: 'skill_ids');
    return IdeaSummaryItem(
      id: readString(json, 'id'),
      authorId: readString(json, 'authorId', snake: 'author_id'),
      universityId: readString(json, 'universityId', snake: 'university_id'),
      universityName: readString(
        json,
        'universityName',
        snake: 'university_name',
      ),
      authorName: readString(
        json,
        'authorName',
        snake: 'author_name',
        fallback: 'A Skilient student',
      ),
      authorUsername: readString(
        json,
        'authorUsername',
        snake: 'author_username',
      ),
      title: readString(json, 'title'),
      problem: readString(json, 'problem', snake: 'body'),
      skillIds: skillIds,
      skills: skillIds.map((id) => IdeaSkillTag(id: id, name: id)).toList(),
      teamSize: readInt(json, 'teamSize', snake: 'team_size', fallback: 4),
      link: readString(json, 'link'),
      imagePath: readString(json, 'imagePath', snake: 'image_path'),
      status: readString(json, 'status', fallback: 'open'),
      score: readInt(json, 'score'),
      myVote: readInt(json, 'myVote', snake: 'my_vote'),
      teamsCount: readInt(json, 'teamsCount', snake: 'teams_count'),
      commentsCount: readInt(json, 'commentsCount', snake: 'comments_count'),
      createdAt: readString(json, 'createdAt', snake: 'created_at'),
    );
  }

  IdeaSummaryItem copyWith({
    String? universityName,
    String? authorName,
    String? authorUsername,
    String? authorAvatarUrl,
    List<IdeaSkillTag>? skills,
    String? status,
    int? score,
    int? myVote,
    int? teamsCount,
    int? commentsCount,
  }) {
    return IdeaSummaryItem(
      id: id,
      authorId: authorId,
      universityId: universityId,
      universityName: universityName ?? this.universityName,
      authorName: authorName ?? this.authorName,
      authorUsername: authorUsername ?? this.authorUsername,
      authorAvatarUrl: authorAvatarUrl ?? this.authorAvatarUrl,
      title: title,
      problem: problem,
      skillIds: skillIds,
      skills: skills ?? this.skills,
      teamSize: teamSize,
      link: link,
      imagePath: imagePath,
      status: status ?? this.status,
      score: score ?? this.score,
      myVote: myVote ?? this.myVote,
      teamsCount: teamsCount ?? this.teamsCount,
      commentsCount: commentsCount ?? this.commentsCount,
      createdAt: createdAt,
    );
  }
}

@immutable
class IdeaTeamItem {
  const IdeaTeamItem({
    required this.ventureId,
    required this.title,
    required this.status,
  });

  final String ventureId;
  final String title;
  final String status;

  factory IdeaTeamItem.fromJson(Map<String, dynamic> json) => IdeaTeamItem(
        ventureId: readString(json, 'ventureId', snake: 'venture_id'),
        title: readString(json, 'title'),
        status: readString(json, 'status'),
      );
}

@immutable
class IdeaCommentItem {
  const IdeaCommentItem({
    required this.id,
    required this.ideaId,
    required this.authorId,
    required this.body,
    this.parentId = '',
    this.createdAt = '',
    this.authorName = 'A Skilient student',
    this.authorUsername = '',
    this.authorAvatarUrl,
  });

  final String id;
  final String ideaId;
  final String authorId;
  final String parentId;
  final String body;
  final String createdAt;
  final String authorName;
  final String authorUsername;
  final String? authorAvatarUrl;

  factory IdeaCommentItem.fromProtoJson(Map<String, dynamic> json) =>
      IdeaCommentItem(
        id: readString(json, 'id'),
        ideaId: readString(json, 'ideaId', snake: 'idea_id'),
        authorId: readString(json, 'authorId', snake: 'author_id'),
        parentId: readString(json, 'parentId', snake: 'parent_id'),
        body: readString(json, 'body'),
        createdAt: readString(json, 'createdAt', snake: 'created_at'),
        authorName: readString(
          json,
          'authorName',
          snake: 'author_name',
          fallback: 'A Skilient student',
        ),
        authorUsername: readString(
          json,
          'authorUsername',
          snake: 'author_username',
        ),
      );

  IdeaCommentItem copyWith({
    String? authorName,
    String? authorUsername,
    String? authorAvatarUrl,
  }) =>
      IdeaCommentItem(
        id: id,
        ideaId: ideaId,
        authorId: authorId,
        parentId: parentId,
        body: body,
        createdAt: createdAt,
        authorName: authorName ?? this.authorName,
        authorUsername: authorUsername ?? this.authorUsername,
        authorAvatarUrl: authorAvatarUrl ?? this.authorAvatarUrl,
      );
}

@immutable
class IdeaDetailData {
  const IdeaDetailData({
    required this.idea,
    required this.comments,
    required this.teams,
  });

  final IdeaSummaryItem idea;
  final List<IdeaCommentItem> comments;
  final List<IdeaTeamItem> teams;

  IdeaDetailData copyWith({
    IdeaSummaryItem? idea,
    List<IdeaCommentItem>? comments,
    List<IdeaTeamItem>? teams,
  }) =>
      IdeaDetailData(
        idea: idea ?? this.idea,
        comments: comments ?? this.comments,
        teams: teams ?? this.teams,
      );
}

/// Explore People result matching `people.v1.SearchPeopleResponse.Result`.
@immutable
class ExplorePersonResult {
  const ExplorePersonResult({
    required this.userId,
    required this.username,
    required this.fullName,
    this.avatarUrl,
    this.department = '',
    this.graduationYear = 0,
    this.university = '',
    this.skills = const [],
    this.friendship = 'none',
    this.tier = '',
  });

  final String userId;
  final String username;
  final String fullName;
  final String? avatarUrl;
  final String department;
  final int graduationYear;
  final String university;
  final List<String> skills;

  /// `friends` | `request_sent` | `request_received` | `none`
  final String friendship;
  final String tier;

  ExplorePersonResult copyWith({String? friendship, String? tier}) =>
      ExplorePersonResult(
        userId: userId,
        username: username,
        fullName: fullName,
        avatarUrl: avatarUrl,
        department: department,
        graduationYear: graduationYear,
        university: university,
        skills: skills,
        friendship: friendship ?? this.friendship,
        tier: tier ?? this.tier,
      );
}

/// Explore Venture result matching `work.v1.VentureSummary`.
@immutable
class ExploreVentureResult {
  const ExploreVentureResult({
    required this.id,
    required this.type,
    required this.title,
    required this.summary,
    required this.status,
    this.stage = '',
    this.skillIds = const [],
    this.skillLabels = const [],
    this.universityName = '',
    this.members = 0,
    this.teamSize = 4,
    this.openSlots = 0,
    this.createdAt = '',
  });

  final String id;

  /// `project` | `startup`
  final String type;
  final String title;
  final String summary;
  final String status;
  final String stage;
  final List<String> skillIds;
  final List<String> skillLabels;
  final String universityName;
  final int members;
  final int teamSize;
  final int openSlots;
  final String createdAt;

  factory ExploreVentureResult.fromProtoJson(
    Map<String, dynamic> json, {
    Map<String, String> skillNames = const {},
    Map<String, String> universityNames = const {},
  }) {
    final skillIds = readStringList(json, 'skillIds', snake: 'skill_ids');
    final uniId = readString(json, 'universityId', snake: 'university_id');
    return ExploreVentureResult(
      id: readString(json, 'id'),
      type: readString(json, 'type', fallback: 'project'),
      title: readString(json, 'title'),
      summary: readString(json, 'summary', snake: 'description'),
      status: readString(json, 'status', fallback: 'recruiting'),
      stage: readString(json, 'stage'),
      skillIds: skillIds,
      skillLabels: skillIds.map((id) => skillNames[id] ?? id).toList(),
      universityName: universityNames[uniId] ??
          readString(json, 'universityName', snake: 'university_name'),
      members: readInt(json, 'members', snake: 'member_count'),
      teamSize: readInt(json, 'teamSize', snake: 'team_size', fallback: 4),
      openSlots: readInt(json, 'openSlots', snake: 'open_roles_count'),
      createdAt: readString(json, 'createdAt', snake: 'created_at'),
    );
  }
}

/// Suggestion item matching `people.v1.PeopleYouMayKnowResponse.Suggestion`.
@immutable
class PymkSuggestion {
  const PymkSuggestion({
    required this.username,
    required this.fullName,
    this.avatarUrl,
    this.department = '',
    this.graduationYear = 0,
    this.university = '',
    this.reason = '',
    this.skills = const [],
    this.requestStatus = 'none',
  });

  final String username;
  final String fullName;
  final String? avatarUrl;
  final String department;
  final int graduationYear;
  final String university;
  final String reason;
  final List<String> skills;

  /// `none` | `sending` | `pending` | `accepted`
  final String requestStatus;

  PymkSuggestion copyWith({String? requestStatus}) => PymkSuggestion(
        username: username,
        fullName: fullName,
        avatarUrl: avatarUrl,
        department: department,
        graduationYear: graduationYear,
        university: university,
        reason: reason,
        skills: skills,
        requestStatus: requestStatus ?? this.requestStatus,
      );
}
