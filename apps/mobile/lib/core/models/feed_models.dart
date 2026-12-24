import 'package:flutter/foundation.dart';

import 'json_helpers.dart';

@immutable
class MediaItem {
  const MediaItem({
    required this.path,
    this.width = 0,
    this.height = 0,
    this.url,
  });

  final String path;
  final int width;
  final int height;
  final String? url;

  factory MediaItem.fromJson(Map<String, dynamic> json) => MediaItem(
        path: readString(json, 'path'),
        width: readInt(json, 'width'),
        height: readInt(json, 'height'),
        url: readNullableString(json, 'url'),
      );

  Map<String, dynamic> toJson() => {
        'path': path,
        'width': width,
        'height': height,
      };
}

@immutable
class PostEventDetails {
  const PostEventDetails({
    required this.startsAt,
    required this.place,
    this.url = '',
    this.going = 0,
    this.interested = 0,
    this.mine = '',
  });

  final String startsAt;
  final String place;
  final String url;
  final int going;
  final int interested;

  /// `going` | `interested` | `""`
  final String mine;

  factory PostEventDetails.fromJson(Map<String, dynamic> json) =>
      PostEventDetails(
        startsAt: readString(json, 'startsAt', snake: 'starts_at'),
        place: readString(json, 'place'),
        url: readString(json, 'url'),
        going: readInt(json, 'going'),
        interested: readInt(json, 'interested'),
        mine: readString(json, 'mine'),
      );

  Map<String, dynamic> toJson() => {
        'startsAt': startsAt,
        'place': place,
        'url': url,
        'going': going,
        'interested': interested,
        'mine': mine,
      };
}

@immutable
class PostPollOption {
  const PostPollOption({
    required this.position,
    required this.label,
    required this.votes,
  });

  final int position;
  final String label;

  /// `-1` while hidden (viewer has not voted on an open poll they do not own).
  final int votes;

  factory PostPollOption.fromJson(Map<String, dynamic> json) => PostPollOption(
        position: readInt(json, 'position'),
        label: readString(json, 'label'),
        votes: readInt(json, 'votes', fallback: -1),
      );

  Map<String, dynamic> toJson() => {
        'position': position,
        'label': label,
        'votes': votes,
      };
}

@immutable
class PostPoll {
  const PostPoll({
    required this.closesAt,
    required this.closed,
    required this.myVote,
    required this.total,
    required this.options,
  });

  final String closesAt;
  final bool closed;
  final int myVote;
  final int total;
  final List<PostPollOption> options;

  factory PostPoll.fromJson(Map<String, dynamic> json) => PostPoll(
        closesAt: readString(json, 'closesAt', snake: 'closes_at'),
        closed: readBool(json, 'closed'),
        myVote: readInt(json, 'myVote', snake: 'my_vote'),
        total: readInt(json, 'total'),
        options:
            readMapList(json, 'options').map(PostPollOption.fromJson).toList(),
      );

  Map<String, dynamic> toJson() => {
        'closesAt': closesAt,
        'closed': closed,
        'myVote': myVote,
        'total': total,
        'options': options.map((o) => o.toJson()).toList(),
      };
}

@immutable
class PostLinkPreview {
  const PostLinkPreview({
    required this.url,
    this.title = '',
    this.description = '',
    this.imageUrl = '',
    this.siteName = '',
  });

  final String url;
  final String title;
  final String description;
  final String imageUrl;
  final String siteName;

  factory PostLinkPreview.fromJson(Map<String, dynamic> json) =>
      PostLinkPreview(
        url: readString(json, 'url'),
        title: readString(json, 'title'),
        description: readString(json, 'description'),
        imageUrl: readString(json, 'imageUrl', snake: 'image_url'),
        siteName: readString(json, 'siteName', snake: 'site_name'),
      );
}

@immutable
class PostCard {
  const PostCard({
    required this.id,
    required this.type,
    required this.audience,
    required this.body,
    required this.createdAt,
    required this.authorId,
    required this.authorUsername,
    required this.authorName,
    this.editedAt = '',
    this.pinnedUntil = '',
    this.stage = '',
    this.authorAvatarPath = '',
    this.authorTier = '',
    this.isMine = false,
    this.canEdit = false,
    this.media = const [],
    this.event,
    this.poll,
    this.ventureId = '',
    this.ventureSummary,
    this.commentCount = 0,
    this.link,
    this.authorMuted = false,
    this.societyId = '',
    this.societySummary,
  });

  final String id;

  /// `general` | `invite` | `announcement` | `event` | `poll` | `shipped`
  final String type;

  /// `university` | `global`
  final String audience;
  final String body;
  final String createdAt;
  final String editedAt;
  final String pinnedUntil;
  final String stage;
  final String authorId;
  final String authorUsername;
  final String authorName;
  final String authorAvatarPath;
  final String authorTier;
  final bool isMine;
  final bool canEdit;
  final List<MediaItem> media;
  final PostEventDetails? event;
  final PostPoll? poll;
  final String ventureId;
  final Map<String, dynamic>? ventureSummary;
  final int commentCount;
  final PostLinkPreview? link;
  final bool authorMuted;
  final String societyId;
  final Map<String, dynamic>? societySummary;

  factory PostCard.fromJson(Map<String, dynamic> json) {
    final eventMap = readMap(json, 'event');
    final pollMap = readMap(json, 'poll');
    final linkMap = readMap(json, 'link');
    return PostCard(
      id: readString(json, 'id'),
      type: readString(json, 'type', fallback: 'general'),
      audience: readString(json, 'audience', fallback: 'university'),
      body: readString(json, 'body'),
      createdAt: readString(json, 'createdAt', snake: 'created_at'),
      editedAt: readString(json, 'editedAt', snake: 'edited_at'),
      pinnedUntil: readString(json, 'pinnedUntil', snake: 'pinned_until'),
      stage: readString(json, 'stage'),
      authorId: readString(json, 'authorId', snake: 'author_id'),
      authorUsername: readString(
        json,
        'authorUsername',
        snake: 'author_username',
      ),
      authorName: readString(json, 'authorName', snake: 'author_name'),
      authorAvatarPath: readString(
        json,
        'authorAvatarPath',
        snake: 'author_avatar_path',
      ),
      authorTier: readString(json, 'authorTier', snake: 'author_tier'),
      isMine: readBool(json, 'isMine', snake: 'is_mine'),
      canEdit: readBool(json, 'canEdit', snake: 'can_edit'),
      media: readMapList(json, 'media').map(MediaItem.fromJson).toList(),
      event: eventMap != null ? PostEventDetails.fromJson(eventMap) : null,
      poll: pollMap != null ? PostPoll.fromJson(pollMap) : null,
      ventureId: readString(json, 'ventureId', snake: 'venture_id'),
      ventureSummary: decodeJsonString(
        readNullableString(json, 'ventureJson', snake: 'venture_json'),
      ),
      commentCount: readInt(json, 'commentCount', snake: 'comment_count'),
      link: linkMap != null ? PostLinkPreview.fromJson(linkMap) : null,
      authorMuted: readBool(json, 'authorMuted', snake: 'author_muted'),
      societyId: readString(json, 'societyId', snake: 'society_id'),
      societySummary: decodeJsonString(
        readNullableString(json, 'societyJson', snake: 'society_json'),
      ),
    );
  }

  PostCard copyWith({
    String? body,
    String? authorTier,
    PostPoll? poll,
    PostEventDetails? event,
    int? commentCount,
  }) =>
      PostCard(
        id: id,
        type: type,
        audience: audience,
        body: body ?? this.body,
        createdAt: createdAt,
        editedAt: editedAt,
        pinnedUntil: pinnedUntil,
        stage: stage,
        authorId: authorId,
        authorUsername: authorUsername,
        authorName: authorName,
        authorAvatarPath: authorAvatarPath,
        authorTier: authorTier ?? this.authorTier,
        isMine: isMine,
        canEdit: canEdit,
        media: media,
        event: event ?? this.event,
        poll: poll ?? this.poll,
        ventureId: ventureId,
        ventureSummary: ventureSummary,
        commentCount: commentCount ?? this.commentCount,
        link: link,
        authorMuted: authorMuted,
        societyId: societyId,
        societySummary: societySummary,
      );
}

@immutable
class PostComment {
  const PostComment({
    required this.id,
    required this.body,
    required this.createdAt,
    required this.authorId,
    required this.authorName,
    this.authorUsername = '',
    this.authorAvatarPath = '',
    this.parentId = '',
    this.pinned = false,
    this.deleted = false,
    this.canDelete = false,
  });

  final String id;
  final String body;
  final String createdAt;
  final String authorId;
  final String authorName;
  final String authorUsername;
  final String authorAvatarPath;
  final String parentId;
  final bool pinned;
  final bool deleted;
  final bool canDelete;

  factory PostComment.fromJson(Map<String, dynamic> json) => PostComment(
        id: readString(json, 'id'),
        body: readString(json, 'body'),
        createdAt: readString(json, 'createdAt', snake: 'created_at'),
        authorId: readString(json, 'authorId', snake: 'author_id'),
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
        canDelete: readBool(json, 'canDelete', snake: 'can_delete'),
      );
}

@immutable
class SurveyPublicLine {
  const SurveyPublicLine({
    required this.dimension,
    required this.label,
    required this.count,
  });

  final String dimension;
  final String label;
  final int count;

  factory SurveyPublicLine.fromJson(Map<String, dynamic> json) =>
      SurveyPublicLine(
        dimension: readString(json, 'dimension'),
        label: readString(json, 'label'),
        count: readInt(json, 'count'),
      );
}

@immutable
class SurveyQuestion {
  const SurveyQuestion({
    required this.postId,
    required this.dimension,
    required this.prompt,
    this.answer,
    this.canChange = true,
    this.publicLines = const [],
  });

  final String postId;
  final String dimension;
  final String prompt;

  /// `true` for tick, `false` for cross, `null` when unanswered.
  final bool? answer;
  final bool canChange;
  final List<SurveyPublicLine> publicLines;

  factory SurveyQuestion.fromJson(Map<String, dynamic> json) {
    final rawAns = readField(json, 'answer');
    bool? parsedAnswer;
    if (rawAns is bool) {
      parsedAnswer = rawAns;
    } else if (rawAns is String && rawAns.isNotEmpty) {
      parsedAnswer = rawAns == 'yes' || rawAns == 'true' || rawAns == 'tick';
    }
    return SurveyQuestion(
      postId: readString(json, 'postId', snake: 'post_id'),
      dimension: readString(json, 'dimension'),
      prompt: readString(json, 'prompt', snake: 'question'),
      answer: parsedAnswer,
      canChange: readBool(json, 'canChange', snake: 'can_change', fallback: true),
      publicLines: readMapList(json, 'publicLine', snake: 'public_line')
          .map(SurveyPublicLine.fromJson)
          .toList(),
    );
  }
}

@immutable
class FeedPageResult {
  const FeedPageResult({
    required this.sessionId,
    required this.cards,
    required this.hasMore,
    this.nextCursor = '',
  });

  final String sessionId;
  final List<PostCard> cards;
  final bool hasMore;
  final String nextCursor;

  factory FeedPageResult.fromJson(Map<String, dynamic> json) => FeedPageResult(
        sessionId: readString(json, 'sessionId', snake: 'session_id'),
        cards: readMapList(json, 'cards').map(PostCard.fromJson).toList(),
        hasMore: readBool(json, 'hasMore', snake: 'has_more'),
        nextCursor: readString(json, 'nextCursor', snake: 'next_cursor'),
      );
}
