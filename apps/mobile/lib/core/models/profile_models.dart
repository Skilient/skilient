import 'package:flutter/foundation.dart';

import 'json_helpers.dart';

@immutable
class MyProfile {
  const MyProfile({
    required this.userId,
    required this.role,
    required this.universityId,
    required this.universityName,
    required this.fullName,
    required this.username,
    this.department = '',
    this.departmentId = '',
    this.programme = '',
    this.graduationYear = 0,
    this.campus = '',
    this.bio = '',
    this.avatarPath = '',
    this.coverPath = '',
    this.visibility = 'university',
    this.recruiterVisible = false,
    this.lookingFor = const [],
    this.onboardingComplete = false,
    this.readReceipts = true,
    this.leaderboardOptOut = false,
    this.status = 'active',
    this.deleteAfter = '',
    this.dmPolicy = 'university',
    this.showActive = true,
  });

  final String userId;
  final String role;
  final String universityId;
  final String universityName;
  final String fullName;
  final String username;
  final String department;
  final String departmentId;
  final String programme;
  final int graduationYear;
  final String campus;
  final String bio;
  final String avatarPath;
  final String coverPath;
  final String visibility;
  final bool recruiterVisible;
  final List<String> lookingFor;
  final bool onboardingComplete;
  final bool readReceipts;
  final bool leaderboardOptOut;
  final String status;
  final String deleteAfter;
  final String dmPolicy;
  final bool showActive;

  factory MyProfile.fromJson(Map<String, dynamic> json) => MyProfile(
        userId: readString(json, 'userId', snake: 'user_id'),
        role: readString(json, 'role'),
        universityId: readString(json, 'universityId', snake: 'university_id'),
        universityName: readString(
          json,
          'universityName',
          snake: 'university_name',
        ),
        fullName: readString(json, 'fullName', snake: 'full_name'),
        username: readString(json, 'username'),
        department: readString(json, 'department'),
        departmentId: readString(json, 'departmentId', snake: 'department_id'),
        programme: readString(json, 'programme'),
        graduationYear: readInt(
          json,
          'graduationYear',
          snake: 'graduation_year',
        ),
        campus: readString(json, 'campus'),
        bio: readString(json, 'bio'),
        avatarPath: readString(json, 'avatarPath', snake: 'avatar_path'),
        coverPath: readString(json, 'coverPath', snake: 'cover_path'),
        visibility: readString(json, 'visibility', fallback: 'university'),
        recruiterVisible: readBool(
          json,
          'recruiterVisible',
          snake: 'recruiter_visible',
        ),
        lookingFor: readStringList(json, 'lookingFor', snake: 'looking_for'),
        onboardingComplete: readBool(
          json,
          'onboardingComplete',
          snake: 'onboarding_complete',
        ),
        readReceipts: readBool(
          json,
          'readReceipts',
          snake: 'read_receipts',
          fallback: true,
        ),
        leaderboardOptOut: readBool(
          json,
          'leaderboardOptOut',
          snake: 'leaderboard_opt_out',
        ),
        status: readString(json, 'status', fallback: 'active'),
        deleteAfter: readString(json, 'deleteAfter', snake: 'delete_after'),
        dmPolicy: readString(
          json,
          'dmPolicy',
          snake: 'dm_policy',
          fallback: 'university',
        ),
        showActive: readBool(
          json,
          'showActive',
          snake: 'show_active',
          fallback: true,
        ),
      );
}

@immutable
class SkillItem {
  const SkillItem({
    required this.id,
    required this.label,
    required this.level,
    this.category = '',
    this.evidenceCount = 0,
    this.verified = false,
  });

  final String id;
  final String label;

  /// `0` (claimed) through `4` (L4 verified).
  final int level;
  final String category;
  final int evidenceCount;
  final bool verified;

  factory SkillItem.fromJson(Map<String, dynamic> json) {
    final lvl = readInt(json, 'level');
    return SkillItem(
      id: readString(json, 'skillId', snake: 'skill_id').isNotEmpty
          ? readString(json, 'skillId', snake: 'skill_id')
          : readString(json, 'id'),
      label: readString(json, 'label', snake: 'name'),
      level: lvl,
      category: readString(json, 'category'),
      evidenceCount: readInt(json, 'evidenceCount', snake: 'evidence_count'),
      verified: readBool(json, 'verified', fallback: lvl >= 1),
    );
  }
}

@immutable
class RecordEntry {
  const RecordEntry({
    required this.id,
    required this.kind,
    required this.title,
    required this.issuerName,
    required this.status,
    required this.occurredOn,
    this.line = '',
    this.code = '',
    this.hidden = false,
    this.pinned = false,
    this.academicYear = 0,
  });

  final String id;
  final String kind;
  final String title;
  final String issuerName;

  /// `sealed` | `pending` | `revoked`
  final String status;
  final String occurredOn;
  final String line;
  final String code;
  final bool hidden;
  final bool pinned;
  final int academicYear;

  bool get isSealed => status == 'sealed' && code.isNotEmpty;

  factory RecordEntry.fromJson(Map<String, dynamic> json) => RecordEntry(
        id: readString(json, 'id'),
        kind: readString(json, 'kind'),
        title: readString(json, 'title'),
        issuerName: readString(json, 'issuerName', snake: 'issuer_name'),
        status: readString(json, 'status'),
        occurredOn: readString(json, 'occurredOn', snake: 'occurred_on'),
        line: readString(json, 'line'),
        code: readString(json, 'code'),
        hidden: readBool(json, 'hidden'),
        pinned: readBool(json, 'pinned'),
        academicYear: readInt(json, 'academicYear', snake: 'academic_year'),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind,
        'title': title,
        'issuerName': issuerName,
        'status': status,
        'occurredOn': occurredOn,
        'line': line,
        'code': code,
        'hidden': hidden,
        'pinned': pinned,
        'academicYear': academicYear,
      };
}

@immutable
class CredentialItem {
  const CredentialItem({
    required this.id,
    required this.title,
    required this.issuer,
    required this.status,
    this.issuedOn = '',
    this.filePath = '',
    this.verificationUrl = '',
    this.reviewNote = '',
  });

  final String id;
  final String title;
  final String issuer;
  final String status;
  final String issuedOn;
  final String filePath;
  final String verificationUrl;
  final String reviewNote;

  factory CredentialItem.fromJson(Map<String, dynamic> json) => CredentialItem(
        id: readString(json, 'id'),
        title: readString(json, 'title'),
        issuer: readString(json, 'issuer', snake: 'issuer_name'),
        status: readString(json, 'status'),
        issuedOn: readString(json, 'issuedOn', snake: 'issued_on'),
        filePath: readString(json, 'filePath', snake: 'file_path'),
        verificationUrl: readString(
          json,
          'verificationUrl',
          snake: 'verification_url',
        ),
        reviewNote: readString(json, 'reviewNote', snake: 'review_note'),
      );
}

@immutable
class ScoreOverview {
  const ScoreOverview({
    required this.scored,
    required this.tier,
    this.total = 0,
    this.proof = 0,
    this.momentum = 0,
    this.ranked = false,
    this.percentile,
    this.held = false,
    this.publishedAt = '',
    this.rawJson = const {},
  });

  final bool scored;
  final String tier;
  final double total;
  final double proof;
  final double momentum;
  final bool ranked;
  final double? percentile;
  final bool held;
  final String publishedAt;
  final Map<String, dynamic> rawJson;

  factory ScoreOverview.fromJson(Map<String, dynamic> json) {
    final inner = decodeJsonString(
          readNullableString(json, 'scoreJson', snake: 'score_json'),
        ) ??
        json;
    return ScoreOverview(
      scored: readBool(inner, 'scored'),
      tier: readString(inner, 'tier'),
      total: readDouble(inner, 'total'),
      proof: readDouble(inner, 'proof'),
      momentum: readDouble(inner, 'momentum'),
      ranked: readBool(inner, 'ranked'),
      percentile: readNullableDouble(inner, 'percentile'),
      held: readBool(inner, 'held'),
      publishedAt: readString(inner, 'publishedAt', snake: 'published_at'),
      rawJson: inner,
    );
  }
}

@immutable
class LeaderboardRow {
  const LeaderboardRow({
    required this.place,
    required this.rank,
    required this.userId,
    required this.universityId,
    required this.tier,
    required this.isMe,
    this.weeklyChange,
  });

  final int place;
  final int rank;
  final String userId;
  final String universityId;
  final String tier;
  final bool isMe;
  final int? weeklyChange;

  factory LeaderboardRow.fromJson(Map<String, dynamic> json) => LeaderboardRow(
        place: readInt(json, 'place'),
        rank: readInt(json, 'rank'),
        userId: readString(json, 'userId', snake: 'user_id'),
        universityId: readString(json, 'universityId', snake: 'university_id'),
        tier: readString(json, 'tier'),
        isMe: readBool(json, 'isMe', snake: 'is_me'),
        weeklyChange: readNullableInt(
          json,
          'weeklyChange',
          snake: 'weekly_change',
        ),
      );
}

@immutable
class VerifiedCvSummary {
  const VerifiedCvSummary({
    required this.recordId,
    required this.code,
    required this.issuedAt,
    this.expiresAt = '',
    this.revokedAt = '',
    this.visibility = 'private',
    this.snapshot = const {},
  });

  final String recordId;
  final String code;
  final String issuedAt;
  final String expiresAt;
  final String revokedAt;
  final String visibility;
  final Map<String, dynamic> snapshot;

  bool get isValid => code.isNotEmpty && revokedAt.isEmpty;

  factory VerifiedCvSummary.fromJson(Map<String, dynamic> json) =>
      VerifiedCvSummary(
        recordId: readString(json, 'recordId', snake: 'id'),
        code: readString(json, 'code'),
        issuedAt: readString(json, 'issuedAt', snake: 'issued_at'),
        expiresAt: readString(json, 'expiresAt', snake: 'expires_at'),
        revokedAt: readString(json, 'revokedAt', snake: 'revoked_at'),
        visibility: readString(json, 'visibility', fallback: 'private'),
        snapshot: readMap(json, 'snapshot') ?? const {},
      );

  Map<String, dynamic> toJson() => {
        'recordId': recordId,
        'code': code,
        'issuedAt': issuedAt,
        'expiresAt': expiresAt,
        'revokedAt': revokedAt,
        'visibility': visibility,
        'snapshot': snapshot,
      };
}

@immutable
class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.category,
    required this.createdAt,
    this.actorUsername = '',
    this.actorName = '',
    this.actorAvatarPath = '',
    this.entityType = '',
    this.entityId = '',
    this.data = const {},
    this.readAt = '',
  });

  final String id;
  final String type;
  final String category;
  final String createdAt;
  final String actorUsername;
  final String actorName;
  final String actorAvatarPath;
  final String entityType;
  final String entityId;
  final Map<String, dynamic> data;
  final String readAt;

  bool get isUnread => readAt.isEmpty;

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      AppNotification(
        id: readString(json, 'id'),
        type: readString(json, 'type'),
        category: readString(json, 'category'),
        createdAt: readString(json, 'createdAt', snake: 'created_at'),
        actorUsername: readString(
          json,
          'actorUsername',
          snake: 'actor_username',
        ),
        actorName: readString(json, 'actorName', snake: 'actor_name'),
        actorAvatarPath: readString(
          json,
          'actorAvatarPath',
          snake: 'actor_avatar_path',
        ),
        entityType: readString(json, 'entityType', snake: 'entity_type'),
        entityId: readString(json, 'entityId', snake: 'entity_id'),
        data: decodeJsonString(
              readNullableString(json, 'dataJson', snake: 'data_json'),
            ) ??
            const {},
        readAt: readString(json, 'readAt', snake: 'read_at'),
      );
}

@immutable
class MobileHealth {
  const MobileHealth({
    required this.ok,
    required this.apiVersion,
    this.realtimeUrl,
    this.mediaConfigured = false,
    this.mediaUrl,
    this.turnstileSiteKey,
    this.googleClientId,
  });

  final bool ok;
  final int apiVersion;
  final String? realtimeUrl;
  final bool mediaConfigured;
  final String? mediaUrl;
  final String? turnstileSiteKey;
  final String? googleClientId;

  factory MobileHealth.fromJson(Map<String, dynamic> json) => MobileHealth(
        ok: readBool(json, 'ok'),
        apiVersion: readInt(json, 'apiVersion', fallback: 1),
        realtimeUrl: readNullableString(json, 'realtimeUrl'),
        mediaConfigured: readBool(json, 'mediaConfigured'),
        mediaUrl: readNullableString(json, 'mediaUrl'),
        turnstileSiteKey: readNullableString(
          json,
          'turnstileSiteKey',
          snake: 'turnstile_site_key',
        ),
        googleClientId: readNullableString(
          json,
          'googleClientId',
          snake: 'google_client_id',
        ),
      );
}
