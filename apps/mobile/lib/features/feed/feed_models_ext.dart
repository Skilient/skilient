import 'package:flutter/foundation.dart';

import '../../core/models/feed_models.dart';
import '../../core/models/json_helpers.dart';
import '../../core/models/openings_models.dart';
import '../../core/models/profile_models.dart';

/// Feed scope: campus-only or across all Pakistani universities on Skilient.
enum FeedScope {
  university('university', 'University', 'Posts from your university'),
  global('global', 'Global', 'Posts from students across Pakistan');

  const FeedScope(this.apiValue, this.label, this.description);

  final String apiValue;
  final String label;
  final String description;
}

/// Content filter values matching `content.proto` (`FeedPageRequest.filter`).
enum FeedFilter {
  all('all', 'All'),
  ventures('ventures', 'Ventures'),
  events('events', 'Events'),
  societies('societies', 'Societies'),
  announcements('announcements', 'Announcements'),
  shipped('shipped', 'Shipped');

  const FeedFilter(this.apiValue, this.label);

  final String apiValue;
  final String label;
}

/// All-zero UUID topic for the Global Feed on `services/realtime`.
const String kGlobalFeedTopicId = '00000000-0000-0000-0000-000000000000';

/// One comment item parsed from `content/PostComments`.
@immutable
class FeedCommentItem {
  const FeedCommentItem({
    required this.id,
    required this.body,
    required this.createdAt,
    required this.authorName,
    this.authorUsername = '',
    this.authorAvatarPath = '',
    this.parentId = '',
    this.pinned = false,
    this.deleted = false,
    this.isMine = false,
    this.canDelete = false,
  });

  final String id;
  final String body;
  final String createdAt;
  final String authorName;
  final String authorUsername;
  final String authorAvatarPath;
  final String parentId;
  final bool pinned;
  final bool deleted;
  final bool isMine;
  final bool canDelete;

  bool get isTopLevel => parentId.isEmpty;

  factory FeedCommentItem.fromJson(Map<String, dynamic> json) =>
      FeedCommentItem(
        id: readString(json, 'id'),
        body: readString(json, 'body'),
        createdAt: readString(json, 'createdAt', snake: 'created_at'),
        authorName: readString(json, 'authorName', snake: 'author_name'),
        authorUsername: readString(
          json,
          'authorUsername',
          snake: 'author_username',
        ),
        authorAvatarPath: readString(
          json,
          'authorAvatarPath',
          snake: 'author_avatar_path',
        ),
        parentId: readString(json, 'parentId', snake: 'parent_id'),
        pinned: readBool(json, 'pinned'),
        deleted: readBool(json, 'deleted'),
        isMine: readBool(json, 'isMine', snake: 'is_mine'),
        canDelete: readBool(json, 'canDelete', snake: 'can_delete'),
      );

  FeedCommentItem copyWith({
    String? body,
    bool? pinned,
    bool? deleted,
  }) =>
      FeedCommentItem(
        id: id,
        body: body ?? this.body,
        createdAt: createdAt,
        authorName: authorName,
        authorUsername: authorUsername,
        authorAvatarPath: authorAvatarPath,
        parentId: parentId,
        pinned: pinned ?? this.pinned,
        deleted: deleted ?? this.deleted,
        isMine: isMine,
        canDelete: canDelete,
      );
}

/// Page payload returned by [FeedRepository.fetchFeedPage].
@immutable
class FeedEnrichedPage {
  const FeedEnrichedPage({
    required this.cards,
    required this.surveys,
    required this.nextCursor,
  });

  final List<PostCard> cards;
  final Map<String, SurveyQuestion> surveys;
  final String nextCursor;

  bool get hasMore => nextCursor.isNotEmpty;
}

/// Full post detail payload returned by [FeedRepository.fetchPostDetail].
@immutable
class PostDetailPayload {
  const PostDetailPayload({
    required this.post,
    required this.comments,
    this.survey,
  });

  final PostCard post;
  final List<FeedCommentItem> comments;
  final SurveyQuestion? survey;
}

/// Venture option owned by the user that can be linked in an invite post.
@immutable
class ComposerVentureOption {
  const ComposerVentureOption({
    required this.id,
    required this.title,
    required this.status,
  });

  final String id;
  final String title;
  final String status;

  factory ComposerVentureOption.fromJson(Map<String, dynamic> json) =>
      ComposerVentureOption(
        id: readString(json, 'id'),
        title: readString(json, 'title'),
        status: readString(json, 'status'),
      );
}

/// Viewer's own standing returned by `ranking/LeaderboardMe`.
@immutable
class LeaderboardMeSummary {
  const LeaderboardMeSummary({
    this.optedOut = false,
    this.ranked = false,
    this.scored = false,
    this.total,
    this.tier = '',
    this.held = false,
    this.rank,
    this.place,
    this.weeklyChange,
    this.size = 0,
  });

  final bool optedOut;
  final bool ranked;
  final bool scored;
  final double? total;
  final String tier;
  final bool held;
  final int? rank;
  final int? place;
  final int? weeklyChange;
  final int size;

  factory LeaderboardMeSummary.fromJson(Map<String, dynamic> json) =>
      LeaderboardMeSummary(
        optedOut: readBool(json, 'optedOut', snake: 'opted_out'),
        ranked: readBool(json, 'ranked'),
        scored: readBool(json, 'scored'),
        total: readNullableDouble(json, 'total'),
        tier: readString(json, 'tier'),
        held: readBool(json, 'held'),
        rank: readNullableInt(json, 'rank'),
        place: readNullableInt(json, 'place'),
        weeklyChange: readNullableInt(
          json,
          'weeklyChange',
          snake: 'weekly_change',
        ),
        size: readInt(json, 'size'),
      );
}

/// Ranked leaderboard entry hydrated with person profile details.
@immutable
class HydratedLeaderboardRow {
  const HydratedLeaderboardRow({
    required this.row,
    this.person,
  });

  final LeaderboardRow row;
  final PersonCard? person;

  String get displayName {
    final name = person?.fullName.trim() ?? '';
    if (name.isNotEmpty) return name;
    final username = person?.username.trim() ?? '';
    if (username.isNotEmpty) return '@$username';
    return 'A student';
  }

  String get username => person?.username ?? '';
  String get avatarPath => person?.avatarPath ?? '';
  String get universityName => person?.universityName ?? '';
  String get department => person?.department ?? '';
  int get graduationYear => person?.graduationYear ?? 0;
}

/// Parses a `SurveyForPostsResponse.Entry` proto3 JSON object accurately.
///
/// `content.proto` emits `myAnswer` (`yes` | `no` | `""`), `questionId`,
/// `question`, `dimension`, `canChange`, and `publicLine` (`phrase`, `count`).
SurveyQuestion? parseSurveyEntry(Map<String, dynamic> json) {
  final postId = readString(json, 'postId', snake: 'post_id');
  final questionId = readInt(json, 'questionId', snake: 'question_id');
  final prompt = readString(json, 'question', snake: 'prompt');
  if (postId.isEmpty || prompt.isEmpty) return null;
  if (json.containsKey('questionId') && questionId == 0) return null;

  final rawAnswer = readField(json, 'myAnswer', 'my_answer') ??
      readField(json, 'answer');
  bool? parsedAnswer;
  if (rawAnswer is bool) {
    parsedAnswer = rawAnswer;
  } else if (rawAnswer is String && rawAnswer.isNotEmpty) {
    final lower = rawAnswer.toLowerCase();
    if (lower == 'yes' || lower == 'true' || lower == 'tick') {
      parsedAnswer = true;
    } else if (lower == 'no' || lower == 'false' || lower == 'cross') {
      parsedAnswer = false;
    }
  }

  final rawPublicLines =
      readMapList(json, 'publicLine', snake: 'public_line');
  final publicLines = rawPublicLines
      .map(
        (line) => SurveyPublicLine(
          dimension: readString(line, 'dimension'),
          label: readString(line, 'phrase', snake: 'label'),
          count: readInt(line, 'count'),
        ),
      )
      .where((line) => line.label.isNotEmpty && line.count > 0)
      .toList();

  return SurveyQuestion(
    postId: postId,
    dimension: readString(json, 'dimension'),
    prompt: prompt,
    answer: parsedAnswer,
    canChange: readBool(json, 'canChange', snake: 'can_change', fallback: true),
    publicLines: publicLines,
  );
}

/// Empty-state copy tailored to scope and filter (no em-dashes, no emoji).
({String title, String body}) emptyCopyForFeed(
  FeedScope scope,
  FeedFilter filter,
) {
  if (filter != FeedFilter.all) {
    return (
      title: 'No ${filter.label.toLowerCase()} posts yet',
      body:
          'Nothing matches ${filter.label} in the ${scope.label} feed right now. Clear the filter or share an update.',
    );
  }
  if (scope == FeedScope.university) {
    return (
      title: 'Your campus feed is quiet',
      body:
          'Share what you are building, start a poll, or switch to Global to see work across Pakistan.',
    );
  }
  return (
    title: 'Nothing in the Global feed yet',
    body: 'Be the first to share a shipped milestone, question, or campus event.',
  );
}
