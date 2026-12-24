import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../core/models/json_helpers.dart';
import '../../../core/models/profile_models.dart';

/// Academic year grouping label (e.g. "2026-27").
String formatAcademicYearLabel(int year) {
  if (year <= 0) return 'Other';
  final nextTwo = (year + 1) % 100;
  return '$year-${nextTwo.toString().padLeft(2, '0')}';
}

/// Normalizes a verification code by stripping whitespace/hyphens and uppercasing.
String normalizeVerificationCode(String raw) =>
    raw.trim().toUpperCase().replaceAll(RegExp(r'[\s-]+'), '');

/// Formats an ISO-8601 date/time string into a compact readable date.
String formatCompactDate(String raw) {
  if (raw.trim().isEmpty) return '';
  final dt = DateTime.tryParse(raw.trim());
  if (dt == null) return raw;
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
  final local = dt.toLocal();
  return '${local.day} ${months[local.month - 1]} ${local.year}';
}

/// Formats an ISO-8601 timestamp into a concise relative/compact label.
String formatRelativeTime(String raw, {DateTime? now}) {
  if (raw.trim().isEmpty) return '';
  final dt = DateTime.tryParse(raw.trim());
  if (dt == null) return raw;
  final current = (now ?? DateTime.now()).toLocal();
  final local = dt.toLocal();
  final diff = current.difference(local);
  if (diff.inSeconds < 60) return 'Just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24 && local.day == current.day) {
    return '${diff.inHours}h ago';
  }
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  return formatCompactDate(raw);
}

/// Converts a raw list or JSON-encoded list string into a list of maps.
List<Map<String, dynamic>> decodeJsonListPayload(Object? raw) {
  if (raw is List) {
    return raw
        .whereType<Map>()
        .map((m) => Map<String, dynamic>.from(m))
        .toList();
  }
  if (raw is String && raw.trim().isNotEmpty) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map((m) => Map<String, dynamic>.from(m))
            .toList();
      }
    } catch (_) {}
  }
  return const [];
}

// ---------------------------------------------------------------------------
// Student Profile (/u/:username)
// ---------------------------------------------------------------------------

enum ProfileAccessState { full, restrictedCard, notFound }

@immutable
class ProfileVentureItem {
  const ProfileVentureItem({
    required this.id,
    required this.type,
    required this.title,
    required this.status,
    required this.teamRole,
    required this.isOwner,
    this.joinedAt = '',
  });

  final String id;
  final String type;
  final String title;
  final String status;
  final String teamRole;
  final bool isOwner;
  final String joinedAt;

  factory ProfileVentureItem.fromJson(Map<String, dynamic> json) =>
      ProfileVentureItem(
        id: readString(json, 'id'),
        type: readString(json, 'type'),
        title: readString(json, 'title'),
        status: readString(json, 'status'),
        teamRole: readString(json, 'teamRole', snake: 'team_role'),
        isOwner: readBool(json, 'isOwner', snake: 'is_owner'),
        joinedAt: readString(json, 'joinedAt', snake: 'joined_at'),
      );
}

@immutable
class ProfileEndorsementItem {
  const ProfileEndorsementItem({
    required this.id,
    required this.skillId,
    required this.skillName,
    required this.endorserId,
    required this.endorserVisible,
    this.endorserName = '',
    this.endorserUsername = '',
    this.ventureId = '',
    this.ventureTitle = '',
    this.note = '',
    this.hasEvidence = false,
    this.hidden = false,
    this.createdAt = '',
  });

  final String id;
  final String skillId;
  final String skillName;
  final String endorserId;
  final bool endorserVisible;
  final String endorserName;
  final String endorserUsername;
  final String ventureId;
  final String ventureTitle;
  final String note;
  final bool hasEvidence;
  final bool hidden;
  final String createdAt;

  factory ProfileEndorsementItem.fromJson(
    Map<String, dynamic> json, {
    String endorserName = '',
    String endorserUsername = '',
  }) =>
      ProfileEndorsementItem(
        id: readString(json, 'id'),
        skillId: readString(json, 'skillId', snake: 'skill_id'),
        skillName: readString(json, 'skillName', snake: 'skill_name'),
        endorserId: readString(json, 'endorserId', snake: 'endorser_id'),
        endorserVisible: readBool(
          json,
          'endorserVisible',
          snake: 'endorser_visible',
        ),
        endorserName: endorserName,
        endorserUsername: endorserUsername,
        ventureId: readString(json, 'ventureId', snake: 'venture_id'),
        ventureTitle: readString(json, 'ventureTitle', snake: 'venture_title'),
        note: readString(json, 'note'),
        hasEvidence: readBool(json, 'hasEvidence', snake: 'has_evidence'),
        hidden: readBool(json, 'hidden'),
        createdAt: readString(json, 'createdAt', snake: 'created_at'),
      );
}

@immutable
class ProfileSkillItem {
  const ProfileSkillItem({
    required this.skillId,
    required this.label,
    required this.level,
    this.peerVerified = false,
  });

  final String skillId;
  final String label;
  final int level;
  final bool peerVerified;
}

@immutable
class ProfileViewData {
  const ProfileViewData({
    required this.accessState,
    this.userId = '',
    this.username = '',
    this.fullName = '',
    this.universityName = '',
    this.department = '',
    this.programme = '',
    this.graduationYear = 0,
    this.campus = '',
    this.bio = '',
    this.avatarPath = '',
    this.coverPath = '',
    this.visibility = 'university',
    this.lookingFor = const [],
    this.isOwner = false,
    this.tier = '',
    this.githubLogin = '',
    this.friendshipState = 'none',
    this.friendRequestId = '',
    this.skills = const [],
    this.ventures = const [],
    this.endorsements = const [],
    this.highlights = const [],
    this.certificates = const [],
    this.credentials = const [],
  });

  final ProfileAccessState accessState;
  final String userId;
  final String username;
  final String fullName;
  final String universityName;
  final String department;
  final String programme;
  final int graduationYear;
  final String campus;
  final String bio;
  final String avatarPath;
  final String coverPath;
  final String visibility;
  final List<String> lookingFor;
  final bool isOwner;
  final String tier;
  final String githubLogin;

  /// `self` | `friends` | `sent` | `received` | `blocked` | `none`
  final String friendshipState;
  final String friendRequestId;
  final List<ProfileSkillItem> skills;
  final List<ProfileVentureItem> ventures;
  final List<ProfileEndorsementItem> endorsements;
  final List<ProofRecordEntry> highlights;
  final List<EventCertificateItem> certificates;
  final List<WorkCredential> credentials;

  ProfileViewData copyWith({
    String? friendshipState,
    String? friendRequestId,
    String? fullName,
    String? username,
    String? department,
    String? programme,
    int? graduationYear,
    String? campus,
    String? bio,
    String? avatarPath,
    String? visibility,
    List<String>? lookingFor,
  }) {
    return ProfileViewData(
      accessState: accessState,
      userId: userId,
      username: username ?? this.username,
      fullName: fullName ?? this.fullName,
      universityName: universityName,
      department: department ?? this.department,
      programme: programme ?? this.programme,
      graduationYear: graduationYear ?? this.graduationYear,
      campus: campus ?? this.campus,
      bio: bio ?? this.bio,
      avatarPath: avatarPath ?? this.avatarPath,
      coverPath: coverPath,
      visibility: visibility ?? this.visibility,
      lookingFor: lookingFor ?? this.lookingFor,
      isOwner: isOwner,
      tier: tier,
      githubLogin: githubLogin,
      friendshipState: friendshipState ?? this.friendshipState,
      friendRequestId: friendRequestId ?? this.friendRequestId,
      skills: skills,
      ventures: ventures,
      endorsements: endorsements,
      highlights: highlights,
      certificates: certificates,
      credentials: credentials,
    );
  }
}

// ---------------------------------------------------------------------------
// Skills & Evidence (/skills)
// ---------------------------------------------------------------------------

@immutable
class SkillCatalogueEntry {
  const SkillCatalogueEntry({
    required this.id,
    required this.name,
    this.category = '',
    this.parentId = '',
  });

  final String id;
  final String name;
  final String category;
  final String parentId;

  factory SkillCatalogueEntry.fromJson(Map<String, dynamic> json) =>
      SkillCatalogueEntry(
        id: readString(json, 'id'),
        name: readString(json, 'name'),
        category: readString(json, 'category'),
        parentId: readString(json, 'parentId', snake: 'parent_id'),
      );
}

@immutable
class MySkillDetail {
  const MySkillDetail({
    required this.skillId,
    required this.name,
    required this.category,
    required this.level,
    this.activeDays = 0,
    this.lines = 0,
    this.hits = 0,
    this.repos = 0,
    this.lastUsedAt = '',
    this.peerVerified = false,
  });

  final String skillId;
  final String name;
  final String category;
  final int level;
  final int activeDays;
  final int lines;
  final int hits;
  final int repos;
  final String lastUsedAt;
  final bool peerVerified;

  bool get isVerified => level >= 1;
}

@immutable
class SkillEvidenceItem {
  const SkillEvidenceItem({
    required this.repoId,
    required this.repoFullName,
    required this.sha,
    required this.lines,
    required this.occurredAt,
    required this.status,
    this.detectors = const [],
    this.paths = const [],
    this.signed = false,
  });

  final int repoId;
  final String repoFullName;
  final String sha;
  final int lines;
  final String occurredAt;
  final String status;
  final List<String> detectors;
  final List<String> paths;
  final bool signed;

  factory SkillEvidenceItem.fromJson(Map<String, dynamic> json) =>
      SkillEvidenceItem(
        repoId: readInt(json, 'repoId', snake: 'repo_id'),
        repoFullName: readString(json, 'repoFullName', snake: 'repo_full_name'),
        sha: readString(json, 'sha'),
        lines: readInt(json, 'lines'),
        occurredAt: readString(json, 'occurredAt', snake: 'occurred_at'),
        status: readString(json, 'status'),
        detectors: readStringList(json, 'detectors'),
        paths: readStringList(json, 'paths'),
        signed: readBool(json, 'signed'),
      );
}

@immutable
class SkillProofItem {
  const SkillProofItem({
    required this.kind,
    required this.level,
    required this.title,
    this.detail = '',
    this.url = '',
    this.ventureId = '',
    this.endorserId = '',
    this.endorserName = '',
    this.occurredAt = '',
  });

  final String kind;
  final int level;
  final String title;
  final String detail;
  final String url;
  final String ventureId;
  final String endorserId;
  final String endorserName;
  final String occurredAt;

  factory SkillProofItem.fromJson(
    Map<String, dynamic> json, {
    String endorserName = '',
  }) =>
      SkillProofItem(
        kind: readString(json, 'kind'),
        level: readInt(json, 'level'),
        title: readString(json, 'title'),
        detail: readString(json, 'detail'),
        url: readString(json, 'url'),
        ventureId: readString(json, 'ventureId', snake: 'venture_id'),
        endorserId: readString(json, 'endorserId', snake: 'endorser_id'),
        endorserName: endorserName,
        occurredAt: readString(json, 'occurredAt', snake: 'occurred_at'),
      );
}

@immutable
class SkillEvidenceData {
  const SkillEvidenceData({
    required this.skillId,
    required this.items,
    required this.total,
    required this.proofs,
  });

  final String skillId;
  final List<SkillEvidenceItem> items;
  final int total;
  final List<SkillProofItem> proofs;
}

@immutable
class SkillsPageData {
  const SkillsPageData({
    required this.verified,
    required this.claimed,
    required this.catalogue,
    this.heldCommits = 0,
    this.githubLogin = '',
  });

  final List<MySkillDetail> verified;
  final List<SkillCatalogueEntry> claimed;
  final List<SkillCatalogueEntry> catalogue;
  final int heldCommits;
  final String githubLogin;

  SkillsPageData copyWith({
    List<MySkillDetail>? verified,
    List<SkillCatalogueEntry>? claimed,
    List<SkillCatalogueEntry>? catalogue,
    int? heldCommits,
    String? githubLogin,
  }) {
    return SkillsPageData(
      verified: verified ?? this.verified,
      claimed: claimed ?? this.claimed,
      catalogue: catalogue ?? this.catalogue,
      heldCommits: heldCommits ?? this.heldCommits,
      githubLogin: githubLogin ?? this.githubLogin,
    );
  }
}

// ---------------------------------------------------------------------------
// The Record (/record) & Credentials (/credentials)
// ---------------------------------------------------------------------------

@immutable
class ProofRecordEntry {
  const ProofRecordEntry({
    required this.entry,
    this.issuerType = 'society',
    this.signedAt = '',
    this.revokedAt = '',
    this.revokedReason = '',
    this.revokedCategory = '',
    this.supersededByCode = '',
    this.mistakeOpen = false,
  });

  final RecordEntry entry;
  final String issuerType;
  final String signedAt;
  final String revokedAt;
  final String revokedReason;
  final String revokedCategory;
  final String supersededByCode;
  final bool mistakeOpen;

  String get id => entry.id;
  String get kind => entry.kind;
  String get title => entry.title;
  String get issuerName => entry.issuerName;
  String get status => entry.status;
  String get occurredOn => entry.occurredOn;
  String get line => entry.line;
  String get code => entry.code;
  bool get hidden => entry.hidden;
  bool get pinned => entry.pinned;
  int get academicYear => entry.academicYear;
  bool get isSealed => entry.isSealed;
  bool get canReportMistake =>
      isSealed && issuerType == 'society' && !mistakeOpen;

  ProofRecordEntry copyWith({
    bool? hidden,
    bool? pinned,
    bool? mistakeOpen,
  }) {
    return ProofRecordEntry(
      entry: RecordEntry(
        id: entry.id,
        kind: entry.kind,
        title: entry.title,
        issuerName: entry.issuerName,
        status: entry.status,
        occurredOn: entry.occurredOn,
        line: entry.line,
        code: entry.code,
        hidden: hidden ?? entry.hidden,
        pinned: pinned ?? entry.pinned,
        academicYear: entry.academicYear,
      ),
      issuerType: issuerType,
      signedAt: signedAt,
      revokedAt: revokedAt,
      revokedReason: revokedReason,
      revokedCategory: revokedCategory,
      supersededByCode: supersededByCode,
      mistakeOpen: mistakeOpen ?? this.mistakeOpen,
    );
  }

  factory ProofRecordEntry.fromRecordEntry(RecordEntry e) =>
      ProofRecordEntry(entry: e);

  factory ProofRecordEntry.fromJson(Map<String, dynamic> json) {
    final entry = RecordEntry.fromJson(json);
    return ProofRecordEntry(
      entry: entry,
      issuerType: readString(
        json,
        'issuerType',
        snake: 'issuer_type',
        fallback: 'society',
      ),
      signedAt: readString(json, 'signedAt', snake: 'signed_at'),
      revokedAt: readString(json, 'revokedAt', snake: 'revoked_at'),
      revokedReason: readString(json, 'revokedReason', snake: 'revoked_reason'),
      revokedCategory: readString(
        json,
        'revokedCategory',
        snake: 'revoked_category',
      ),
      supersededByCode: readString(
        json,
        'supersededByCode',
        snake: 'superseded_by_code',
      ),
      mistakeOpen: readBool(json, 'mistakeOpen', snake: 'mistake_open'),
    );
  }
}

@immutable
class ProofShareLink {
  const ProofShareLink({
    required this.id,
    required this.label,
    required this.expiresAt,
    required this.viewCount,
    required this.createdAt,
  });

  final String id;
  final String label;
  final String expiresAt;
  final int viewCount;
  final String createdAt;

  bool get isExpired {
    if (expiresAt.isEmpty) return false;
    final dt = DateTime.tryParse(expiresAt);
    return dt != null && dt.isBefore(DateTime.now().toUtc());
  }

  factory ProofShareLink.fromJson(Map<String, dynamic> json) => ProofShareLink(
        id: readString(json, 'id'),
        label: readString(json, 'label'),
        expiresAt: readString(json, 'expiresAt', snake: 'expires_at'),
        viewCount: readInt(json, 'viewCount', snake: 'view_count'),
        createdAt: readString(json, 'createdAt', snake: 'created_at'),
      );
}

@immutable
class RecordPageData {
  const RecordPageData({
    required this.entries,
    this.superseded = const [],
    this.links = const [],
    this.waitingCount = 0,
    this.maxPins = 3,
    this.fromOfflineCache = false,
  });

  final List<ProofRecordEntry> entries;
  final List<ProofRecordEntry> superseded;
  final List<ProofShareLink> links;
  final int waitingCount;
  final int maxPins;
  final bool fromOfflineCache;

  int get sealedCount => entries.where((e) => e.isSealed).length;
  int get pinnedCount => entries.where((e) => e.pinned).length;

  RecordPageData copyWith({
    List<ProofRecordEntry>? entries,
    List<ProofRecordEntry>? superseded,
    List<ProofShareLink>? links,
    int? waitingCount,
    int? maxPins,
    bool? fromOfflineCache,
  }) {
    return RecordPageData(
      entries: entries ?? this.entries,
      superseded: superseded ?? this.superseded,
      links: links ?? this.links,
      waitingCount: waitingCount ?? this.waitingCount,
      maxPins: maxPins ?? this.maxPins,
      fromOfflineCache: fromOfflineCache ?? this.fromOfflineCache,
    );
  }
}

@immutable
class EventCertificateItem {
  const EventCertificateItem({
    required this.id,
    required this.kind,
    required this.title,
    required this.issuerName,
    required this.occurredOn,
    required this.code,
    this.line = '',
    this.signedAt = '',
    this.pinned = false,
  });

  final String id;
  final String kind;
  final String title;
  final String issuerName;
  final String occurredOn;
  final String code;
  final String line;
  final String signedAt;
  final bool pinned;

  factory EventCertificateItem.fromJson(Map<String, dynamic> json) =>
      EventCertificateItem(
        id: readString(json, 'id'),
        kind: readString(json, 'kind'),
        title: readString(json, 'title'),
        issuerName: readString(json, 'issuerName', snake: 'issuer_name'),
        occurredOn: readString(json, 'occurredOn', snake: 'occurred_on'),
        code: readString(json, 'code'),
        line: readString(json, 'line'),
        signedAt: readString(json, 'signedAt', snake: 'signed_at'),
        pinned: readBool(json, 'pinned'),
      );
}

@immutable
class WorkCredential {
  const WorkCredential({
    required this.id,
    required this.title,
    required this.issuer,
    required this.status,
    this.issuedOn = '',
    this.expiresOn = '',
    this.verifyUrl = '',
    this.fileType = '',
    this.reviewReason = '',
    this.recognised = false,
    this.createdAt = '',
  });

  final String id;
  final String title;
  final String issuer;

  /// `pending` | `approved` | `rejected` | `expired`
  final String status;
  final String issuedOn;
  final String expiresOn;
  final String verifyUrl;
  final String fileType;
  final String reviewReason;
  final bool recognised;
  final String createdAt;

  bool get isApproved => status == 'approved';

  factory WorkCredential.fromJson(Map<String, dynamic> json) => WorkCredential(
        id: readString(json, 'id'),
        title: readString(json, 'title'),
        issuer: readString(json, 'issuer', snake: 'issuer_name'),
        status: readString(json, 'status', fallback: 'pending'),
        issuedOn: readString(json, 'issuedOn', snake: 'issued_on'),
        expiresOn: readString(json, 'expiresOn', snake: 'expires_on'),
        verifyUrl: readString(json, 'verifyUrl', snake: 'verify_url'),
        fileType: readString(json, 'fileType', snake: 'file_type'),
        reviewReason: readString(json, 'reviewReason', snake: 'review_reason'),
        recognised: readBool(json, 'recognised'),
        createdAt: readString(json, 'createdAt', snake: 'created_at'),
      );
}

@immutable
class CredentialsPageData {
  const CredentialsPageData({
    required this.uploaded,
    required this.certificates,
  });

  final List<WorkCredential> uploaded;
  final List<EventCertificateItem> certificates;
}

// ---------------------------------------------------------------------------
// Score & Tier Ladder (/score)
// ---------------------------------------------------------------------------

@immutable
class ScoreComponentItem {
  const ScoreComponentItem({
    required this.key,
    required this.label,
    required this.points,
    required this.hint,
    this.delta,
  });

  final String key;
  final String label;
  final double points;
  final String hint;
  final double? delta;
}

@immutable
class ScoreNextRequirement {
  const ScoreNextRequirement({
    required this.key,
    required this.have,
    required this.need,
  });

  final String key;
  final double have;
  final double need;

  String get readableLabel {
    switch (key) {
      case 'proof':
        return 'Proof score: ${have.toStringAsFixed(0)} / ${need.toStringAsFixed(0)}';
      case 'total':
        return 'Total score: ${have.toStringAsFixed(0)} / ${need.toStringAsFixed(0)}';
      case 'completed_ventures':
        return 'Completed ventures: ${have.toInt()} / ${need.toInt()}';
      case 'skills_l2':
        return 'Verified skills (L2+): ${have.toInt()} / ${need.toInt()}';
      case 'endorsements':
        return 'Peer endorsements: ${have.toInt()} / ${need.toInt()}';
      default:
        return '$key: ${have.toStringAsFixed(0)} / ${need.toStringAsFixed(0)}';
    }
  }
}

@immutable
class ScoreDetailData {
  const ScoreDetailData({
    required this.overview,
    this.tierMet = '',
    this.weekDelta,
    this.heldTotal,
    this.components = const [],
    this.nextTier = '',
    this.nextRequirements = const [],
    this.examWindow = '',
    this.decayPercent = 0,
    this.formulaVersion = 2,
  });

  final ScoreOverview overview;
  final String tierMet;
  final double? weekDelta;
  final double? heldTotal;
  final List<ScoreComponentItem> components;
  final String nextTier;
  final List<ScoreNextRequirement> nextRequirements;
  final String examWindow;
  final int decayPercent;
  final int formulaVersion;

  factory ScoreDetailData.fromOverview(ScoreOverview overview) {
    final raw = overview.rawJson;
    final compMap = readMap(raw, 'components') ?? const {};
    final lastWeek = readMap(raw, 'lastWeek', snake: 'last_week');
    final lastComp = lastWeek != null
        ? (readMap(lastWeek, 'components') ?? const <String, dynamic>{})
        : const <String, dynamic>{};

    const meta = <String, (String, String)>{
      'work': (
        'Verified Work & PRs',
        'Completed ventures and merged pull requests.',
      ),
      'skills': (
        'Skill Levels',
        'Verified skills at L2 and above across categories.',
      ),
      'endorsements': (
        'Teammate Endorsements',
        'Evidence-backed endorsements from venture teammates.',
      ),
      'credentials': (
        'Credentials',
        'Approved certificates and verified credentials.',
      ),
      'record': (
        'The Record',
        'Sealed co-curricular entries from verified hosts.',
      ),
      'momentum': (
        'Momentum',
        'Consistency, citizenship, and scored posts.',
      ),
    };

    final items = <ScoreComponentItem>[];
    for (final entry in meta.entries) {
      final section = readMap(compMap, entry.key);
      final pts = section != null ? readDouble(section, 'points') : 0.0;
      double? delta;
      if (lastWeek != null) {
        final prevPts = readDouble(lastComp, entry.key);
        delta = pts - prevPts;
      }
      items.add(
        ScoreComponentItem(
          key: entry.key,
          label: entry.value.$1,
          hint: entry.value.$2,
          points: pts,
          delta: delta,
        ),
      );
    }

    final nextMap = readMap(raw, 'next') ?? const {};
    final needsList = readMapList(nextMap, 'needs')
        .map(
          (n) => ScoreNextRequirement(
            key: readString(n, 'key'),
            have: readDouble(n, 'have'),
            need: readDouble(n, 'need'),
          ),
        )
        .where((n) => n.key.isNotEmpty)
        .toList();

    final examMap = readMap(raw, 'exam');
    final examWindow = examMap != null
        ? '${formatCompactDate(readString(examMap, 'startsOn', snake: 'starts_on'))} to ${formatCompactDate(readString(examMap, 'endsOn', snake: 'ends_on'))}'
        : '';

    final momentumMap = readMap(compMap, 'momentum') ?? const {};
    final decayMap = readMap(momentumMap, 'decay');
    final decayWeeks = decayMap != null ? readInt(decayMap, 'weeks') : 0;
    final decayFactor =
        decayMap != null ? readDouble(decayMap, 'factor', fallback: 1.0) : 1.0;
    final decayPct =
        decayWeeks > 0 ? ((1.0 - decayFactor) * 100).round().clamp(0, 100) : 0;

    final weekDelta = lastWeek != null
        ? overview.total - readDouble(lastWeek, 'total')
        : null;

    return ScoreDetailData(
      overview: overview,
      tierMet: readString(raw, 'tierMet', snake: 'tier_met'),
      weekDelta: weekDelta,
      heldTotal: readNullableDouble(raw, 'heldTotal', snake: 'held_total'),
      components: items,
      nextTier: readString(nextMap, 'next'),
      nextRequirements: needsList,
      examWindow: examWindow.trim(),
      decayPercent: decayPct,
      formulaVersion: readInt(
        raw,
        'formulaVersion',
        snake: 'formula_version',
        fallback: 2,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Verified CV (/cv) & Public Verification Checker (/verify, /verify/:code)
// ---------------------------------------------------------------------------

@immutable
class CvVersionItem {
  const CvVersionItem({
    required this.id,
    required this.code,
    required this.version,
    required this.issuedAt,
    this.expiresAt = '',
    this.revokedAt = '',
    this.revokedReason = '',
    this.superseded = false,
    this.source = '',
    this.snapshot = const {},
  });

  final String id;
  final String code;
  final int version;
  final String issuedAt;
  final String expiresAt;
  final String revokedAt;
  final String revokedReason;
  final bool superseded;
  final String source;
  final Map<String, dynamic> snapshot;

  bool get isRevoked => revokedAt.isNotEmpty;
  bool get isActive => !isRevoked && !superseded && code.isNotEmpty;

  factory CvVersionItem.fromJson(Map<String, dynamic> json) => CvVersionItem(
        id: readString(json, 'id', snake: 'recordId'),
        code: readString(json, 'code'),
        version: readInt(json, 'version', fallback: 1),
        issuedAt: readString(json, 'issuedAt', snake: 'issued_at'),
        expiresAt: readString(json, 'expiresAt', snake: 'expires_at'),
        revokedAt: readString(json, 'revokedAt', snake: 'revoked_at'),
        revokedReason: readString(json, 'revokedReason', snake: 'revoked_reason'),
        superseded: readBool(json, 'superseded'),
        source: readString(json, 'source'),
        snapshot: readMap(json, 'snapshot') ?? const {},
      );
}

@immutable
class CvSettings {
  const CvSettings({
    this.sections = const [
      'summary',
      'skills',
      'projects',
      'open_source',
      'endorsements',
      'credentials',
      'activities',
    ],
    this.showPercentile = true,
    this.showEmail = false,
    this.visibility = 'link',
  });

  final List<String> sections;
  final bool showPercentile;
  final bool showEmail;

  /// `private` | `link` | `recruiters`
  final String visibility;

  CvSettings copyWith({
    List<String>? sections,
    bool? showPercentile,
    bool? showEmail,
    String? visibility,
  }) {
    return CvSettings(
      sections: sections ?? this.sections,
      showPercentile: showPercentile ?? this.showPercentile,
      showEmail: showEmail ?? this.showEmail,
      visibility: visibility ?? this.visibility,
    );
  }
}

@immutable
class CvExportRights {
  const CvExportRights({
    this.pdfExport = false,
    this.templates = false,
    this.refreshOnDemand = false,
  });

  final bool pdfExport;
  final bool templates;
  final bool refreshOnDemand;

  factory CvExportRights.fromJson(Map<String, dynamic> json) => CvExportRights(
        pdfExport: readBool(json, 'pdfExport', snake: 'pdf_export'),
        templates: readBool(json, 'templates'),
        refreshOnDemand:
            readBool(json, 'refreshOnDemand', snake: 'refresh_on_demand'),
      );
}

@immutable
class VerifiedCvPageData {
  const VerifiedCvPageData({
    required this.latest,
    this.versions = const [],
    this.settings = const CvSettings(),
    this.links = const [],
    this.viewsLast30 = 0,
    this.viewsTotal = 0,
    this.tier = '',
    this.username = '',
    this.rights = const CvExportRights(),
    this.fromOfflineCache = false,
  });

  final VerifiedCvSummary? latest;
  final List<CvVersionItem> versions;
  final CvSettings settings;
  final List<ProofShareLink> links;
  final int viewsLast30;
  final int viewsTotal;
  final String tier;
  final String username;
  final CvExportRights rights;
  final bool fromOfflineCache;

  VerifiedCvPageData copyWith({
    VerifiedCvSummary? latest,
    List<CvVersionItem>? versions,
    CvSettings? settings,
    List<ProofShareLink>? links,
    int? viewsLast30,
    int? viewsTotal,
    String? tier,
    String? username,
    CvExportRights? rights,
    bool? fromOfflineCache,
  }) {
    return VerifiedCvPageData(
      latest: latest ?? this.latest,
      versions: versions ?? this.versions,
      settings: settings ?? this.settings,
      links: links ?? this.links,
      viewsLast30: viewsLast30 ?? this.viewsLast30,
      viewsTotal: viewsTotal ?? this.viewsTotal,
      tier: tier ?? this.tier,
      username: username ?? this.username,
      rights: rights ?? this.rights,
      fromOfflineCache: fromOfflineCache ?? this.fromOfflineCache,
    );
  }
}

enum VerificationKind { cv, recordEntry, notFound }

enum VerificationState { valid, revoked, superseded, notFound }

@immutable
class VerificationResult {
  const VerificationResult({
    required this.kind,
    required this.state,
    required this.code,
    this.holderName = '',
    this.holderUsername = '',
    this.university = '',
    this.title = '',
    this.issuerName = '',
    this.detailLine = '',
    this.issuedAt = '',
    this.expiresAt = '',
    this.revokedAt = '',
    this.revokedCategory = '',
    this.supersededAt = '',
    this.supersededByCode = '',
    this.keyId = '',
    this.publicKey = '',
    this.digestHash = '',
    this.signature = '',
    this.hasEd25519Proof = false,
  });

  final VerificationKind kind;
  final VerificationState state;
  final String code;
  final String holderName;
  final String holderUsername;
  final String university;
  final String title;
  final String issuerName;
  final String detailLine;
  final String issuedAt;
  final String expiresAt;
  final String revokedAt;
  final String revokedCategory;
  final String supersededAt;
  final String supersededByCode;
  final String keyId;
  final String publicKey;
  final String digestHash;
  final String signature;
  final bool hasEd25519Proof;

  bool get isValid => state == VerificationState.valid;

  factory VerificationResult.fromVerifyCvJson(
    Map<String, dynamic> json,
    String fallbackCode,
  ) {
    final found = readBool(json, 'found');
    final code = readString(json, 'code', fallback: fallbackCode);
    if (!found) {
      return VerificationResult(
        kind: VerificationKind.notFound,
        state: VerificationState.notFound,
        code: code,
      );
    }

    final issuedAt = readString(json, 'issuedAt', snake: 'issued_at');
    final expiresAt = readString(json, 'expiresAt', snake: 'expires_at');
    final revokedAt = readString(json, 'revokedAt', snake: 'revoked_at');
    final supersededAt =
        readString(json, 'supersededAt', snake: 'superseded_at');
    final keyId = readString(json, 'keyId', snake: 'key_id');
    final publicKey = readString(json, 'publicKey', snake: 'public_key');
    final snapshotHash =
        readString(json, 'snapshotHash', snake: 'snapshot_hash');
    final signature = readString(json, 'signature');
    final snapshotRaw =
        readNullableString(json, 'snapshotJson', snake: 'snapshot_json');
    final snapshot = decodeJsonString(snapshotRaw) ?? const {};
    final student = readMap(snapshot, 'student') ?? const {};

    final holderName = readString(snapshot, 'name', snake: 'full_name').isNotEmpty
        ? readString(snapshot, 'name', snake: 'full_name')
        : readString(student, 'name', snake: 'full_name');
    final holderUsername = readString(snapshot, 'username').isNotEmpty
        ? readString(snapshot, 'username')
        : readString(student, 'username');
    final university = readString(snapshot, 'university').isNotEmpty
        ? readString(snapshot, 'university')
        : readString(student, 'university');

    final state = revokedAt.isNotEmpty
        ? VerificationState.revoked
        : supersededAt.isNotEmpty
            ? VerificationState.superseded
            : VerificationState.valid;

    final hasEd25519 = keyId.isNotEmpty &&
        publicKey.isNotEmpty &&
        snapshotHash.isNotEmpty &&
        signature.isNotEmpty;

    return VerificationResult(
      kind: VerificationKind.cv,
      state: state,
      code: code,
      holderName: holderName,
      holderUsername: holderUsername,
      university: university,
      title: 'Verified CV',
      issuerName: 'Skilient',
      issuedAt: issuedAt,
      expiresAt: expiresAt,
      revokedAt: revokedAt,
      supersededAt: supersededAt,
      keyId: keyId,
      publicKey: publicKey,
      digestHash: snapshotHash,
      signature: signature,
      hasEd25519Proof: hasEd25519,
    );
  }

  factory VerificationResult.fromVerifyRecordJson(
    Map<String, dynamic> response,
    String fallbackCode,
  ) {
    final raw = readNullableString(response, 'json');
    final doc = decodeJsonString(raw) ??
        (response.containsKey('status') ? response : null);
    if (doc == null || doc.isEmpty) {
      return VerificationResult(
        kind: VerificationKind.notFound,
        state: VerificationState.notFound,
        code: fallbackCode,
      );
    }

    final code = readString(doc, 'code', fallback: fallbackCode);
    final status = readString(doc, 'status');
    final signedAt = readString(doc, 'signedAt', snake: 'signed_at');
    final revokedAt = readString(doc, 'revokedAt', snake: 'revoked_at');
    final revokedCat =
        readString(doc, 'revokedCategory', snake: 'revoked_category');
    final keyId = readString(doc, 'keyId', snake: 'key_id');
    final publicKey = readString(doc, 'publicKey', snake: 'public_key');
    final envelopeHash =
        readString(doc, 'envelopeHash', snake: 'envelope_hash');
    final signature = readString(doc, 'signature');
    final supersededBy =
        readString(doc, 'supersededByCode', snake: 'superseded_by_code');

    // RecordEntryV1 carries nested issuer {type, name}, holder {name, university}, evidence {line}.
    final payload = readMap(doc, 'payload') ?? const {};
    final issuerMap = readMap(payload, 'issuer') ?? const {};
    final holderMap = readMap(payload, 'holder') ?? const {};
    final evidenceMap = readMap(payload, 'evidence') ?? const {};

    final title = readString(payload, 'title');
    final issuer = readString(issuerMap, 'name').isNotEmpty
        ? readString(issuerMap, 'name')
        : readString(payload, 'issuerName', snake: 'issuer_name');
    final holder = readString(holderMap, 'name').isNotEmpty
        ? readString(holderMap, 'name')
        : readString(payload, 'holderName', snake: 'holder_name');
    final university = readString(holderMap, 'university');
    final line = readString(evidenceMap, 'line').isNotEmpty
        ? readString(evidenceMap, 'line')
        : readString(payload, 'line');

    final state = status == 'revoked'
        ? VerificationState.revoked
        : status == 'superseded'
            ? VerificationState.superseded
            : VerificationState.valid;

    final hasEd25519 = keyId.isNotEmpty &&
        publicKey.isNotEmpty &&
        envelopeHash.isNotEmpty &&
        signature.isNotEmpty;

    return VerificationResult(
      kind: VerificationKind.recordEntry,
      state: state,
      code: code,
      holderName: holder,
      university: university,
      title: title.isNotEmpty ? title : 'Record Entry',
      issuerName: issuer,
      detailLine: line,
      issuedAt: signedAt,
      revokedAt: revokedAt,
      revokedCategory: revokedCat,
      supersededByCode: supersededBy,
      keyId: keyId,
      publicKey: publicKey,
      digestHash: envelopeHash,
      signature: signature,
      hasEd25519Proof: hasEd25519,
    );
  }
}

// ---------------------------------------------------------------------------
// Friends (/friends)
// ---------------------------------------------------------------------------

@immutable
class FriendPerson {
  const FriendPerson({
    required this.userId,
    required this.username,
    required this.fullName,
    this.avatarPath = '',
    this.department = '',
    this.graduationYear = 0,
  });

  final String userId;
  final String username;
  final String fullName;
  final String avatarPath;
  final String department;
  final int graduationYear;

  factory FriendPerson.fromJson(Map<String, dynamic> json) => FriendPerson(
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
      );
}

@immutable
class FriendItem {
  const FriendItem({
    required this.person,
    this.since = '',
    this.tier = '',
  });

  final FriendPerson person;
  final String since;
  final String tier;
}

@immutable
class FriendRequestItem {
  const FriendRequestItem({
    required this.id,
    required this.direction,
    required this.person,
    this.createdAt = '',
    this.tier = '',
  });

  final String id;

  /// `received` | `sent`
  final String direction;
  final FriendPerson person;
  final String createdAt;
  final String tier;

  bool get isIncoming => direction == 'received';
}

@immutable
class PeopleSearchHit {
  const PeopleSearchHit({
    required this.person,
    this.university = '',
    this.skills = const [],
    this.friendship = 'none',
    this.tier = '',
  });

  final FriendPerson person;
  final String university;
  final List<String> skills;

  /// `friends` | `request_sent` | `request_received` | `none`
  final String friendship;
  final String tier;

  PeopleSearchHit copyWith({String? friendship}) => PeopleSearchHit(
        person: person,
        university: university,
        skills: skills,
        friendship: friendship ?? this.friendship,
        tier: tier,
      );
}

@immutable
class FriendsPageData {
  const FriendsPageData({
    required this.friends,
    required this.incoming,
    required this.sent,
  });

  final List<FriendItem> friends;
  final List<FriendRequestItem> incoming;
  final List<FriendRequestItem> sent;
}

// ---------------------------------------------------------------------------
// Notifications (/notifications)
// ---------------------------------------------------------------------------

enum NotificationGroup {
  all('all', 'All'),
  social('social', 'Social'),
  posts('posts', 'Posts'),
  societies('societies', 'Societies & events'),
  ventures('ventures', 'Ventures & skills'),
  record('record', 'Record'),
  account('account', 'Account');

  const NotificationGroup(this.key, this.label);
  final String key;
  final String label;
}

NotificationGroup notificationGroupForCategory(String category) {
  switch (category) {
    case 'friend_requests':
    case 'messages':
      return NotificationGroup.social;
    case 'comments':
    case 'mentions':
      return NotificationGroup.posts;
    case 'societies':
    case 'university':
      return NotificationGroup.societies;
    case 'applications':
    case 'invites':
    case 'ownership':
    case 'team':
      return NotificationGroup.ventures;
    case 'record':
    case 'trust':
      return NotificationGroup.record;
    default:
      return NotificationGroup.account;
  }
}

@immutable
class NotificationDisplay {
  const NotificationDisplay({required this.text, required this.route});

  final String text;
  final String route;
}

/// Converts a raw notification into concise copy and a mobile deep route.
NotificationDisplay describeAppNotification(AppNotification n) {
  final who = n.actorName.isNotEmpty ? n.actorName : 'Someone';
  final d = n.data;
  String str(String k) => (d[k]?.toString() ?? '').trim();
  final venture =
      str('venture_title').isNotEmpty ? str('venture_title') : 'a venture';
  final ventureId = str('venture_id');
  final venturePath = ventureId.isNotEmpty ? '/ventures/$ventureId' : '/ventures';
  final postId = str('post_id');
  final postPath = postId.isNotEmpty ? '/post/$postId' : '/feed';

  switch (n.type) {
    case 'friend_request':
      return NotificationDisplay(
        text: '$who sent you a friend request.',
        route: '/friends',
      );
    case 'friend_accepted':
      return NotificationDisplay(
        text: '$who accepted your friend request.',
        route: n.actorUsername.isNotEmpty ? '/u/${n.actorUsername}' : '/friends',
      );
    case 'application_received':
      return NotificationDisplay(
        text: '$who applied to join $venture.',
        route: '/ventures/requests',
      );
    case 'application_decided':
      final status = str('status');
      if (status == 'accepted') {
        return NotificationDisplay(
          text: 'Your application to $venture was accepted.',
          route: venturePath,
        );
      }
      return NotificationDisplay(
        text: 'An update on your application to $venture.',
        route: '/ventures/requests',
      );
    case 'invite_received':
      return NotificationDisplay(
        text: '$who invited you to join $venture.',
        route: '/ventures/requests',
      );
    case 'invite_answered':
      final accepted = str('status') == 'accepted';
      return NotificationDisplay(
        text: accepted
            ? '$who accepted your invite to $venture.'
            : '$who declined your invite to $venture.',
        route: venturePath,
      );
    case 'venture_completed':
      return NotificationDisplay(
        text: '$venture is complete.',
        route: venturePath,
      );
    case 'comment_received':
      return NotificationDisplay(
        text: '$who commented on your post.',
        route: postPath,
      );
    case 'comment_reply':
      return NotificationDisplay(
        text: '$who replied to your comment.',
        route: postPath,
      );
    case 'comment_mention':
      return NotificationDisplay(
        text: '$who mentioned you in a comment.',
        route: postPath,
      );
    case 'contribution_confirmed':
      return NotificationDisplay(
        text: '$who confirmed your contribution on $venture.',
        route: venturePath,
      );
    case 'endorsement_received':
      final skill = str('skill_name');
      return NotificationDisplay(
        text: skill.isNotEmpty
            ? '$who endorsed you for $skill.'
            : '$who endorsed your work.',
        route: '/skills',
      );
    case 'record_sealed':
    case 'record_issued':
    case 'record_corrected':
    case 'record_revoked':
      final title = str('title');
      return NotificationDisplay(
        text: title.isNotEmpty
            ? 'The Record updated: $title.'
            : 'Your Record has a new update.',
        route: '/record',
      );
    case 'cv_issued':
    case 'cv_refreshed':
    case 'cv_revoked':
      return const NotificationDisplay(
        text: 'Your Verified CV status was updated.',
        route: '/cv',
      );
    case 'credential_reviewed':
    case 'credential_approved':
    case 'credential_rejected':
      final title = str('title');
      return NotificationDisplay(
        text: title.isNotEmpty
            ? 'Your credential "$title" was reviewed.'
            : 'Your credential was reviewed.',
        route: '/credentials',
      );
    case 'feedback_update':
      return const NotificationDisplay(
        text: 'There is an update on your feedback.',
        route: '/feedback',
      );
    case 'appeal_decided':
    case 'account_restricted':
      return const NotificationDisplay(
        text: 'There is an update on your account trust status.',
        route: '/appeals',
      );
    case 'deletion_requested':
      return const NotificationDisplay(
        text: 'Your account is scheduled for deletion.',
        route: '/settings/account/delete',
      );
    case 'event_registered':
    case 'event_reminder':
    case 'event_cancelled':
      final eventId = str('event_id');
      return NotificationDisplay(
        text: str('title').isNotEmpty
            ? 'Event update: ${str('title')}.'
            : 'You have an event update.',
        route: eventId.isNotEmpty ? '/events/$eventId' : '/events',
      );
    case 'society_invite':
    case 'society_join_decided':
      final slug = str('society_slug');
      return NotificationDisplay(
        text: 'Society update from ${str('society_name').isNotEmpty ? str('society_name') : 'a society'}.',
        route: slug.isNotEmpty ? '/societies/$slug' : '/societies',
      );
    default:
      final fallbackRoute = switch (n.entityType) {
        'post' when n.entityId.isNotEmpty => '/post/${n.entityId}',
        'venture' when n.entityId.isNotEmpty => '/ventures/${n.entityId}',
        'event' when n.entityId.isNotEmpty => '/events/${n.entityId}',
        'record_entry' => '/record',
        'cv_record' => '/cv',
        'credential' => '/credentials',
        _ => '/me',
      };
      final readableType = n.type.replaceAll('_', ' ');
      return NotificationDisplay(
        text: n.actorName.isNotEmpty
            ? '$who: $readableType.'
            : 'Update: $readableType.',
        route: fallbackRoute,
      );
  }
}

// ---------------------------------------------------------------------------
// Settings, Security, Chat, GitHub, Feedback & Appeals
// ---------------------------------------------------------------------------

@immutable
class RelationUserItem {
  const RelationUserItem({
    required this.username,
    required this.fullName,
    this.createdAt = '',
  });

  final String username;
  final String fullName;
  final String createdAt;

  factory RelationUserItem.fromJson(Map<String, dynamic> json) =>
      RelationUserItem(
        username: readString(json, 'username'),
        fullName: readString(json, 'fullName', snake: 'full_name'),
        createdAt: readString(json, 'createdAt', snake: 'created_at'),
      );
}

@immutable
class EmailNotifCategory {
  const EmailNotifCategory({
    required this.category,
    required this.label,
    required this.description,
    required this.channel,
    this.allowInstant = false,
  });

  final String category;
  final String label;
  final String description;

  /// `EMAIL_CHANNEL_INSTANT_EMAIL` | `EMAIL_CHANNEL_DIGEST` | `EMAIL_CHANNEL_OFF`
  final String channel;
  final bool allowInstant;

  EmailNotifCategory copyWith({String? channel}) => EmailNotifCategory(
        category: category,
        label: label,
        description: description,
        channel: channel ?? this.channel,
        allowInstant: allowInstant,
      );

  factory EmailNotifCategory.fromJson(Map<String, dynamic> json) {
    final raw = readField(json, 'channel');
    String norm;
    if (raw is int) {
      norm = switch (raw) {
        1 => 'EMAIL_CHANNEL_INSTANT_EMAIL',
        2 => 'EMAIL_CHANNEL_DIGEST',
        3 => 'EMAIL_CHANNEL_OFF',
        _ => 'EMAIL_CHANNEL_DIGEST',
      };
    } else {
      final s = raw?.toString() ?? '';
      norm = s.isEmpty ? 'EMAIL_CHANNEL_DIGEST' : s;
    }
    return EmailNotifCategory(
      category: readString(json, 'category'),
      label: readString(json, 'label'),
      description: readString(json, 'description'),
      channel: norm,
      allowInstant: readBool(json, 'allowInstant', snake: 'allow_instant'),
    );
  }
}

@immutable
class AuthenticatorItem {
  const AuthenticatorItem({
    required this.factorId,
    required this.createdAt,
    this.verifiedAt = '',
  });

  final String factorId;
  final String createdAt;
  final String verifiedAt;

  bool get isVerified => verifiedAt.isNotEmpty;

  factory AuthenticatorItem.fromJson(Map<String, dynamic> json) =>
      AuthenticatorItem(
        factorId: readString(json, 'factorId', snake: 'factor_id'),
        createdAt: readString(json, 'createdAt', snake: 'created_at'),
        verifiedAt: readString(json, 'verifiedAt', snake: 'verified_at'),
      );
}

@immutable
class ActiveDeviceSession {
  const ActiveDeviceSession({
    required this.sessionId,
    required this.userAgent,
    required this.createdAt,
    required this.lastSeenAt,
    required this.current,
  });

  final String sessionId;
  final String userAgent;
  final String createdAt;
  final String lastSeenAt;
  final bool current;

  factory ActiveDeviceSession.fromJson(Map<String, dynamic> json) =>
      ActiveDeviceSession(
        sessionId: readString(json, 'sessionId', snake: 'session_id'),
        userAgent: readString(json, 'userAgent', snake: 'user_agent'),
        createdAt: readString(json, 'createdAt', snake: 'created_at'),
        lastSeenAt: readString(json, 'lastSeenAt', snake: 'last_seen_at'),
        current: readBool(json, 'current', snake: 'is_current'),
      );
}

@immutable
class SecurityActivityEvent {
  const SecurityActivityEvent({
    required this.kind,
    required this.at,
    this.userAgent = '',
    this.method = '',
    this.newDevice = false,
  });

  final String kind;
  final String at;
  final String userAgent;
  final String method;
  final bool newDevice;

  factory SecurityActivityEvent.fromJson(Map<String, dynamic> json) =>
      SecurityActivityEvent(
        kind: readString(json, 'kind'),
        at: readString(json, 'at', snake: 'created_at'),
        userAgent: readString(json, 'userAgent', snake: 'user_agent'),
        method: readString(json, 'method'),
        newDevice: readBool(json, 'newDevice', snake: 'new_device'),
      );
}

@immutable
class TotpEnrollment {
  const TotpEnrollment({
    required this.factorId,
    required this.secret,
    required this.otpauthUri,
  });

  final String factorId;
  final String secret;
  final String otpauthUri;

  factory TotpEnrollment.fromJson(Map<String, dynamic> json) => TotpEnrollment(
        factorId: readString(json, 'factorId', snake: 'factor_id'),
        secret: readString(json, 'secret'),
        otpauthUri: readString(json, 'otpauthUri', snake: 'otpauth_uri'),
      );
}

@immutable
class SecurityPageData {
  const SecurityPageData({
    required this.email,
    required this.hasPassword,
    required this.authenticators,
    required this.backupCodesRemaining,
    required this.sessions,
    required this.events,
  });

  final String email;
  final bool hasPassword;
  final List<AuthenticatorItem> authenticators;
  final int backupCodesRemaining;
  final List<ActiveDeviceSession> sessions;
  final List<SecurityActivityEvent> events;

  bool get hasVerifiedTotp => authenticators.any((a) => a.isVerified);
}

@immutable
class GithubRepoItem {
  const GithubRepoItem({
    required this.repoId,
    required this.fullName,
    required this.isPrivate,
    required this.kind,
    required this.excluded,
    this.harvestedAt = '',
  });

  final int repoId;
  final String fullName;
  final bool isPrivate;
  final String kind;
  final bool excluded;
  final String harvestedAt;

  GithubRepoItem copyWith({bool? excluded}) => GithubRepoItem(
        repoId: repoId,
        fullName: fullName,
        isPrivate: isPrivate,
        kind: kind,
        excluded: excluded ?? this.excluded,
        harvestedAt: harvestedAt,
      );

  factory GithubRepoItem.fromJson(Map<String, dynamic> json) => GithubRepoItem(
        repoId: readInt(json, 'repoId', snake: 'repo_id'),
        fullName: readString(json, 'fullName', snake: 'full_name'),
        isPrivate: readBool(json, 'private'),
        kind: readString(json, 'kind'),
        excluded: readBool(json, 'excluded'),
        harvestedAt: readString(json, 'harvestedAt', snake: 'harvested_at'),
      );
}

@immutable
class GithubSyncInfo {
  const GithubSyncInfo({
    required this.status,
    this.stage = '',
    this.reposTotal = 0,
    this.reposDone = 0,
    this.commitsAnalysed = 0,
    this.skillsFound = 0,
    this.createdAt = '',
    this.finishedAt = '',
  });

  final String status;
  final String stage;
  final int reposTotal;
  final int reposDone;
  final int commitsAnalysed;
  final int skillsFound;
  final String createdAt;
  final String finishedAt;

  factory GithubSyncInfo.fromJson(Map<String, dynamic> json) => GithubSyncInfo(
        status: readString(json, 'status'),
        stage: readString(json, 'stage'),
        reposTotal: readInt(json, 'reposTotal', snake: 'repos_total'),
        reposDone: readInt(json, 'reposDone', snake: 'repos_done'),
        commitsAnalysed:
            readInt(json, 'commitsAnalysed', snake: 'commits_analysed'),
        skillsFound: readInt(json, 'skillsFound', snake: 'skills_found'),
        createdAt: readString(json, 'createdAt', snake: 'created_at'),
        finishedAt: readString(json, 'finishedAt', snake: 'finished_at'),
      );
}

@immutable
class GithubPageData {
  const GithubPageData({
    required this.connected,
    this.login = '',
    this.connectedAt = '',
    this.revokedAt = '',
    this.sync,
    this.repos = const [],
  });

  final bool connected;
  final String login;
  final String connectedAt;
  final String revokedAt;
  final GithubSyncInfo? sync;
  final List<GithubRepoItem> repos;

  GithubPageData copyWith({List<GithubRepoItem>? repos}) => GithubPageData(
        connected: connected,
        login: login,
        connectedAt: connectedAt,
        revokedAt: revokedAt,
        sync: sync,
        repos: repos ?? this.repos,
      );

  factory GithubPageData.fromJson(Map<String, dynamic> json) {
    final syncMap = readMap(json, 'sync');
    return GithubPageData(
      connected: readBool(json, 'connected'),
      login: readString(json, 'login'),
      connectedAt: readString(json, 'connectedAt', snake: 'connected_at'),
      revokedAt: readString(json, 'revokedAt', snake: 'revoked_at'),
      sync: syncMap != null ? GithubSyncInfo.fromJson(syncMap) : null,
      repos:
          readMapList(json, 'repos').map(GithubRepoItem.fromJson).toList(),
    );
  }
}

@immutable
class FeedbackEntry {
  const FeedbackEntry({
    required this.id,
    required this.type,
    required this.body,
    required this.status,
    this.staffReply = '',
    this.createdAt = '',
    this.repliedAt = '',
    this.hasScreenshot = false,
  });

  final String id;
  final String type;
  final String body;
  final String status;
  final String staffReply;
  final String createdAt;
  final String repliedAt;
  final bool hasScreenshot;

  factory FeedbackEntry.fromJson(Map<String, dynamic> json) => FeedbackEntry(
        id: readString(json, 'id'),
        type: readString(json, 'type'),
        body: readString(json, 'body'),
        status: readString(json, 'status', fallback: 'received'),
        staffReply: readString(json, 'staffReply', snake: 'staff_reply'),
        createdAt: readString(json, 'createdAt', snake: 'created_at'),
        repliedAt: readString(json, 'repliedAt', snake: 'replied_at'),
        hasScreenshot:
            readBool(json, 'hasScreenshot', snake: 'has_screenshot'),
      );
}

@immutable
class AppealableDecision {
  const AppealableDecision({
    required this.id,
    required this.type,
    required this.decidedAt,
    required this.deadline,
    this.summary = const {},
  });

  final String id;
  final String type;
  final String decidedAt;
  final String deadline;
  final Map<String, dynamic> summary;

  String get summaryLine {
    final reason = readString(summary, 'reason');
    final excerpt = readString(summary, 'excerpt');
    final title = readString(summary, 'title');
    if (title.isNotEmpty) return title;
    if (excerpt.isNotEmpty) return excerpt;
    if (reason.isNotEmpty) return reason;
    return type.replaceAll('_', ' ');
  }

  factory AppealableDecision.fromJson(Map<String, dynamic> json) =>
      AppealableDecision(
        id: readString(json, 'id'),
        type: readString(json, 'type'),
        decidedAt: readString(json, 'decidedAt', snake: 'decided_at'),
        deadline: readString(json, 'deadline'),
        summary: readMap(json, 'summary') ?? const {},
      );
}

@immutable
class AppealEntry {
  const AppealEntry({
    required this.id,
    required this.type,
    required this.body,
    required this.status,
    this.createdAt = '',
    this.decidedAt = '',
    this.decisionReason = '',
    this.summary = const {},
  });

  final String id;
  final String type;
  final String body;
  final String status;
  final String createdAt;
  final String decidedAt;
  final String decisionReason;
  final Map<String, dynamic> summary;

  factory AppealEntry.fromJson(Map<String, dynamic> json) => AppealEntry(
        id: readString(json, 'id'),
        type: readString(json, 'type'),
        body: readString(json, 'body'),
        status: readString(json, 'status', fallback: 'pending'),
        createdAt: readString(json, 'createdAt', snake: 'created_at'),
        decidedAt: readString(json, 'decidedAt', snake: 'decided_at'),
        decisionReason:
            readString(json, 'decisionReason', snake: 'decision_reason'),
        summary: readMap(json, 'summary') ?? const {},
      );
}

@immutable
class RestrictionNotice {
  const RestrictionNotice({
    required this.id,
    required this.kind,
    this.until = '',
    this.reason = '',
  });

  final String id;
  final String kind;
  final String until;
  final String reason;

  factory RestrictionNotice.fromJson(Map<String, dynamic> json) =>
      RestrictionNotice(
        id: readString(json, 'id'),
        kind: readString(json, 'kind'),
        until: readString(json, 'until'),
        reason: readString(json, 'reason'),
      );
}

@immutable
class AppealsPageData {
  const AppealsPageData({
    required this.appealable,
    required this.appeals,
    this.restriction,
  });

  final List<AppealableDecision> appealable;
  final List<AppealEntry> appeals;
  final RestrictionNotice? restriction;
}
