import 'package:flutter/foundation.dart';

import 'feed_models.dart';
import 'json_helpers.dart';

@immutable
class VentureRole {
  const VentureRole({
    required this.id,
    required this.title,
    this.skillIds = const [],
    this.skillLabels = const [],
    this.slots = 1,
    this.filled = 0,
  });

  final String id;
  final String title;
  final List<String> skillIds;
  final List<String> skillLabels;
  final int slots;
  final int filled;

  factory VentureRole.fromJson(Map<String, dynamic> json) => VentureRole(
        id: readString(json, 'id'),
        title: readString(json, 'title'),
        skillIds: readStringList(json, 'skillIds', snake: 'skill_ids'),
        skillLabels: readStringList(json, 'skillLabels', snake: 'skill_labels'),
        slots: readInt(json, 'slots', fallback: 1),
        filled: readInt(json, 'filled'),
      );
}

@immutable
class VentureMember {
  const VentureMember({
    required this.userId,
    required this.role,
    this.fullName = '',
    this.username = '',
    this.avatarPath = '',
    this.tier = '',
    this.isOwner = false,
    this.verifiedContributions = 0,
  });

  final String userId;

  /// `lead` | `developer` | `designer` | `researcher` | `other`
  final String role;
  final String fullName;
  final String username;
  final String avatarPath;
  final String tier;
  final bool isOwner;
  final int verifiedContributions;

  factory VentureMember.fromJson(Map<String, dynamic> json) => VentureMember(
        userId: readString(json, 'userId', snake: 'user_id'),
        role: readString(json, 'role', fallback: 'other'),
        fullName: readString(json, 'fullName', snake: 'full_name'),
        username: readString(json, 'username'),
        avatarPath: readString(json, 'avatarPath', snake: 'avatar_path'),
        tier: readString(json, 'tier'),
        isOwner: readBool(json, 'isOwner', snake: 'is_owner'),
        verifiedContributions: readInt(
          json,
          'verifiedContributions',
          snake: 'verified_contributions',
        ),
      );
}

@immutable
class VentureSummary {
  const VentureSummary({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.status,
    required this.visibility,
    this.stage = '',
    this.ownerId = '',
    this.memberCount = 0,
    this.teamSize = 4,
    this.openRolesCount = 0,
    this.skillLabels = const [],
    this.createdAt = '',
    this.ideaId = '',
  });

  final String id;

  /// `project` | `startup`
  final String type;
  final String title;
  final String description;

  /// `recruiting` | `in_progress` | `completed` | `abandoned`
  final String status;

  /// `public` | `university` | `unlisted`
  final String visibility;

  /// `idea` | `prototype` | `launched` | `revenue`
  final String stage;
  final String ownerId;
  final int memberCount;
  final int teamSize;
  final int openRolesCount;
  final List<String> skillLabels;
  final String createdAt;
  final String ideaId;

  factory VentureSummary.fromJson(Map<String, dynamic> json) => VentureSummary(
        id: readString(json, 'id'),
        type: readString(json, 'type', fallback: 'project'),
        title: readString(json, 'title'),
        description: readString(json, 'description'),
        status: readString(json, 'status', fallback: 'recruiting'),
        visibility: readString(json, 'visibility', fallback: 'public'),
        stage: readString(json, 'stage'),
        ownerId: readString(json, 'ownerId', snake: 'owner_id'),
        memberCount: readInt(json, 'memberCount', snake: 'member_count'),
        teamSize: readInt(json, 'teamSize', snake: 'team_size', fallback: 4),
        openRolesCount: readInt(
          json,
          'openRolesCount',
          snake: 'open_roles_count',
        ),
        skillLabels: readStringList(json, 'skillLabels', snake: 'skill_labels'),
        createdAt: readString(json, 'createdAt', snake: 'created_at'),
        ideaId: readString(json, 'ideaId', snake: 'idea_id'),
      );
}

@immutable
class VentureContribution {
  const VentureContribution({
    required this.id,
    required this.ventureId,
    required this.authorId,
    required this.summary,
    required this.status,
    required this.createdAt,
    this.authorName = '',
    this.ventureTitle = '',
    this.evidenceUrl = '',
    this.confirmCount = 0,
    this.iConfirmed = false,
  });

  final String id;
  final String ventureId;
  final String authorId;
  final String summary;

  /// `pending` | `verified` | `corrected`
  final String status;
  final String createdAt;
  final String authorName;
  final String ventureTitle;
  final String evidenceUrl;
  final int confirmCount;
  final bool iConfirmed;

  factory VentureContribution.fromJson(Map<String, dynamic> json) =>
      VentureContribution(
        id: readString(json, 'id'),
        ventureId: readString(json, 'ventureId', snake: 'venture_id'),
        authorId: readString(json, 'authorId', snake: 'author_id'),
        summary: readString(json, 'summary', snake: 'description'),
        status: readString(json, 'status', fallback: 'pending'),
        createdAt: readString(json, 'createdAt', snake: 'created_at'),
        authorName: readString(json, 'authorName', snake: 'author_name'),
        ventureTitle: readString(json, 'ventureTitle', snake: 'venture_title'),
        evidenceUrl: readString(json, 'evidenceUrl', snake: 'evidence_url'),
        confirmCount: readInt(json, 'confirmCount', snake: 'confirm_count'),
        iConfirmed: readBool(json, 'iConfirmed', snake: 'i_confirmed'),
      );
}

@immutable
class VentureDeliverable {
  const VentureDeliverable({
    required this.id,
    required this.title,
    required this.url,
    this.kind = '',
    this.createdAt = '',
  });

  final String id;
  final String title;
  final String url;
  final String kind;
  final String createdAt;

  factory VentureDeliverable.fromJson(Map<String, dynamic> json) =>
      VentureDeliverable(
        id: readString(json, 'id'),
        title: readString(json, 'title', snake: 'label'),
        url: readString(json, 'url'),
        kind: readString(json, 'kind'),
        createdAt: readString(json, 'createdAt', snake: 'created_at'),
      );
}

@immutable
class VentureUpdate {
  const VentureUpdate({
    required this.id,
    required this.ventureId,
    required this.authorId,
    required this.body,
    required this.createdAt,
    this.authorName = '',
    this.media = const [],
  });

  final String id;
  final String ventureId;
  final String authorId;
  final String body;
  final String createdAt;
  final String authorName;
  final List<MediaItem> media;

  factory VentureUpdate.fromJson(Map<String, dynamic> json) => VentureUpdate(
        id: readString(json, 'id'),
        ventureId: readString(json, 'ventureId', snake: 'venture_id'),
        authorId: readString(json, 'authorId', snake: 'author_id'),
        body: readString(json, 'body'),
        createdAt: readString(json, 'createdAt', snake: 'created_at'),
        authorName: readString(json, 'authorName', snake: 'author_name'),
        media: readMapList(json, 'media').map(MediaItem.fromJson).toList(),
      );
}

@immutable
class VentureApplication {
  const VentureApplication({
    required this.id,
    required this.ventureId,
    required this.ventureTitle,
    required this.applicantId,
    required this.status,
    required this.createdAt,
    this.roleTitle = '',
    this.applicantName = '',
    this.note = '',
  });

  final String id;
  final String ventureId;
  final String ventureTitle;
  final String applicantId;
  final String status;
  final String createdAt;
  final String roleTitle;
  final String applicantName;
  final String note;

  factory VentureApplication.fromJson(Map<String, dynamic> json) =>
      VentureApplication(
        id: readString(json, 'id'),
        ventureId: readString(json, 'ventureId', snake: 'venture_id'),
        ventureTitle: readString(json, 'ventureTitle', snake: 'venture_title'),
        applicantId: readString(json, 'applicantId', snake: 'applicant_id'),
        status: readString(json, 'status'),
        createdAt: readString(json, 'createdAt', snake: 'created_at'),
        roleTitle: readString(json, 'roleTitle', snake: 'role_title'),
        applicantName: readString(
          json,
          'applicantName',
          snake: 'applicant_name',
        ),
        note: readString(json, 'note', snake: 'message'),
      );
}

@immutable
class VentureInvite {
  const VentureInvite({
    required this.id,
    required this.ventureId,
    required this.ventureTitle,
    required this.inviteeId,
    required this.status,
    required this.createdAt,
    this.roleTitle = '',
    this.message = '',
  });

  final String id;
  final String ventureId;
  final String ventureTitle;
  final String inviteeId;
  final String status;
  final String createdAt;
  final String roleTitle;
  final String message;

  factory VentureInvite.fromJson(Map<String, dynamic> json) => VentureInvite(
        id: readString(json, 'id'),
        ventureId: readString(json, 'ventureId', snake: 'venture_id'),
        ventureTitle: readString(json, 'ventureTitle', snake: 'venture_title'),
        inviteeId: readString(json, 'inviteeId', snake: 'invitee_id'),
        status: readString(json, 'status'),
        createdAt: readString(json, 'createdAt', snake: 'created_at'),
        roleTitle: readString(json, 'roleTitle', snake: 'role_title'),
        message: readString(json, 'message'),
      );
}
