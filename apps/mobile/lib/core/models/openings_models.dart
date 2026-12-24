import 'package:flutter/foundation.dart';

import 'json_helpers.dart';

@immutable
class PersonCard {
  const PersonCard({
    required this.userId,
    required this.username,
    required this.fullName,
    this.avatarPath = '',
    this.department = '',
    this.graduationYear = 0,
    this.universityName = '',
    this.tier = '',
    this.reason = '',
  });

  final String userId;
  final String username;
  final String fullName;
  final String avatarPath;
  final String department;
  final int graduationYear;
  final String universityName;
  final String tier;
  final String reason;

  factory PersonCard.fromJson(Map<String, dynamic> json) => PersonCard(
        userId: readString(json, 'userId', snake: 'user_id'),
        username: readString(json, 'username'),
        fullName: readString(json, 'fullName', snake: 'full_name'),
        avatarPath: readString(json, 'avatarPath', snake: 'avatar_path'),
        department: readString(json, 'department'),
        graduationYear: readInt(
          json,
          'graduationYear',
          snake: 'graduation_year',
        ),
        universityName: readString(
          json,
          'universityName',
          snake: 'university_name',
        ),
        tier: readString(json, 'tier'),
        reason: readString(json, 'reason'),
      );

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'username': username,
        'fullName': fullName,
        'avatarPath': avatarPath,
        'department': department,
        'graduationYear': graduationYear,
        'universityName': universityName,
        'tier': tier,
      };
}

@immutable
class ProjectIdea {
  const ProjectIdea({
    required this.id,
    required this.title,
    required this.body,
    required this.status,
    required this.authorId,
    required this.authorName,
    this.authorUsername = '',
    this.authorAvatarPath = '',
    this.universityName = '',
    this.skillLabels = const [],
    this.score = 0,
    this.myVote = 0,
    this.commentCount = 0,
    this.ventureCount = 0,
    this.isMine = false,
    this.createdAt = '',
  });

  final String id;
  final String title;
  final String body;

  /// `open` | `closed`
  final String status;
  final String authorId;
  final String authorName;
  final String authorUsername;
  final String authorAvatarPath;
  final String universityName;
  final List<String> skillLabels;

  /// Net up/down vote count (sole voting exception on Skilient; never affects rank/feed/billing).
  final int score;

  /// `+1`, `-1`, or `0`.
  final int myVote;
  final int commentCount;
  final int ventureCount;
  final bool isMine;
  final String createdAt;

  factory ProjectIdea.fromJson(Map<String, dynamic> json) => ProjectIdea(
        id: readString(json, 'id'),
        title: readString(json, 'title'),
        body: readString(json, 'body', snake: 'description'),
        status: readString(json, 'status', fallback: 'open'),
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
        universityName: readString(
          json,
          'universityName',
          snake: 'university_name',
        ),
        skillLabels: readStringList(json, 'skillLabels', snake: 'skill_labels'),
        score: readInt(json, 'score', snake: 'vote_score'),
        myVote: readInt(json, 'myVote', snake: 'my_vote'),
        commentCount: readInt(json, 'commentCount', snake: 'comment_count'),
        ventureCount: readInt(json, 'ventureCount', snake: 'venture_count'),
        isMine: readBool(json, 'isMine', snake: 'is_mine'),
        createdAt: readString(json, 'createdAt', snake: 'created_at'),
      );

  ProjectIdea copyWith({int? score, int? myVote, String? status}) =>
      ProjectIdea(
        id: id,
        title: title,
        body: body,
        status: status ?? this.status,
        authorId: authorId,
        authorName: authorName,
        authorUsername: authorUsername,
        authorAvatarPath: authorAvatarPath,
        universityName: universityName,
        skillLabels: skillLabels,
        score: score ?? this.score,
        myVote: myVote ?? this.myVote,
        commentCount: commentCount,
        ventureCount: ventureCount,
        isMine: isMine,
        createdAt: createdAt,
      );
}

@immutable
class IdeaComment {
  const IdeaComment({
    required this.id,
    required this.body,
    required this.authorId,
    required this.authorName,
    this.authorUsername = '',
    this.parentId = '',
    this.createdAt = '',
    this.canDelete = false,
  });

  final String id;
  final String body;
  final String authorId;
  final String authorName;
  final String authorUsername;
  final String parentId;
  final String createdAt;
  final bool canDelete;

  factory IdeaComment.fromJson(Map<String, dynamic> json) => IdeaComment(
        id: readString(json, 'id'),
        body: readString(json, 'body'),
        authorId: readString(json, 'authorId', snake: 'author_id'),
        authorName: readString(json, 'authorName', snake: 'author_name'),
        authorUsername: readString(
          json,
          'authorUsername',
          snake: 'author_username',
        ),
        parentId: readString(json, 'parentId', snake: 'parent_id'),
        createdAt: readString(json, 'createdAt', snake: 'created_at'),
        canDelete: readBool(json, 'canDelete', snake: 'can_delete'),
      );
}

@immutable
class OpeningItem {
  const OpeningItem({
    required this.id,
    required this.category,
    required this.title,
    this.subtitle = '',
    this.badge = '',
    this.deadline = '',
    this.href = '',
    this.entityId = '',
  });

  /// `venture_roles` | `ideas` | `inductions` | `events`
  final String category;
  final String id;
  final String title;
  final String subtitle;
  final String badge;
  final String deadline;
  final String href;
  final String entityId;

  factory OpeningItem.fromJson(Map<String, dynamic> json) => OpeningItem(
        id: readString(json, 'id'),
        category: readString(json, 'category', snake: 'kind'),
        title: readString(json, 'title'),
        subtitle: readString(json, 'subtitle', snake: 'summary'),
        badge: readString(json, 'badge'),
        deadline: readString(json, 'deadline', snake: 'closes_at'),
        href: readString(json, 'href'),
        entityId: readString(json, 'entityId', snake: 'entity_id'),
      );
}
