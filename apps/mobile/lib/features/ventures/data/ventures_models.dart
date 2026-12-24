import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../core/models/feed_models.dart';
import '../../../core/models/json_helpers.dart';
import '../../../core/models/openings_models.dart';

/// Shared labels and constants mirroring Skilient's venture rules.
abstract final class VentureLabels {
  static const int maxMembers = 6;
  static const int maxRoles = 6;
  static const int maxQuestions = 3;
  static const int maxContributionSkills = 3;
  static const int maxEndorsementsPerTeammate = 5;
  static const int maxEndorsementNoteLength = 280;
  static const Duration correctionWindow = Duration(hours: 24);

  static const Map<String, String> statusLabels = {
    'recruiting': 'Recruiting',
    'in_progress': 'In progress',
    'completed': 'Completed',
    'abandoned': 'Abandoned',
  };

  static const Map<String, String> typeLabels = {
    'project': 'Project',
    'startup': 'Startup',
  };

  static const Map<String, String> stageLabels = {
    'idea': 'Idea',
    'prototype': 'Prototype',
    'launched': 'Launched',
    'revenue': 'Earning revenue',
  };

  static const Map<String, String> visibilityLabels = {
    'public': 'Public',
    'university': 'My university only',
    'unlisted': 'Unlisted',
  };

  static const Map<String, String> visibilityDescriptions = {
    'public': 'Students at every university can see it and apply.',
    'university': 'Only students at your university can see it and apply.',
    'unlisted': 'Only people with the link can see it. They join by invite.',
  };

  static const Map<String, String> teamRoleLabels = {
    'lead': 'Lead',
    'developer': 'Developer',
    'designer': 'Designer',
    'researcher': 'Researcher',
    'other': 'Member',
  };

  static const Map<String, String> contributionKindLabels = {
    'code': 'Code',
    'design': 'Design',
    'research': 'Research',
    'docs': 'Docs',
    'management': 'Management',
    'other': 'Other',
  };

  static const List<String> allStatuses = [
    'recruiting',
    'in_progress',
    'completed',
    'abandoned',
  ];

  static const List<String> allStages = [
    'idea',
    'prototype',
    'launched',
    'revenue',
  ];

  static const List<String> allVisibilities = [
    'public',
    'university',
    'unlisted',
  ];

  static const List<String> allTeamRoles = [
    'lead',
    'developer',
    'designer',
    'researcher',
    'other',
  ];

  static const List<String> allContributionKinds = [
    'code',
    'design',
    'research',
    'docs',
    'management',
    'other',
  ];

  static String statusLabel(String status) => statusLabels[status] ?? status;
  static String typeLabel(String type) => typeLabels[type] ?? 'Project';
  static String stageLabel(String stage) => stageLabels[stage] ?? stage;
  static String visibilityLabel(String visibility) =>
      visibilityLabels[visibility] ?? visibility;
  static String teamRoleLabel(String role) => teamRoleLabels[role] ?? 'Member';
  static String contributionKindLabel(String kind) =>
      contributionKindLabels[kind] ?? 'Other';
}

@immutable
class SkillOption {
  const SkillOption({
    required this.id,
    required this.name,
    this.category = '',
  });

  final String id;
  final String name;
  final String category;

  factory SkillOption.fromJson(Map<String, dynamic> json) => SkillOption(
        id: readString(json, 'id'),
        name: readString(json, 'name'),
        category: readString(json, 'category'),
      );
}

@immutable
class VentureAvatarChip {
  const VentureAvatarChip({
    required this.userId,
    required this.name,
    this.avatarUrl,
  });

  final String userId;
  final String name;
  final String? avatarUrl;
}

/// Unified card model for My Ventures and Discover tabs.
@immutable
class VentureCardItem {
  const VentureCardItem({
    required this.id,
    required this.type,
    required this.title,
    required this.status,
    this.summary = '',
    this.visibility = 'public',
    this.stage = '',
    this.ownerId = '',
    this.ownerName = '',
    this.ownerUsername = '',
    this.universityName = '',
    this.memberCount = 0,
    this.teamSize = 4,
    this.openSlots = 0,
    this.verifiedProofCount = 0,
    this.totalContributionsCount = 0,
    this.skillNames = const [],
    this.teamAvatars = const [],
    this.teamRole = '',
    this.isOwner = false,
    this.isMember = false,
    this.createdAt = '',
  });

  final String id;
  final String type;
  final String title;
  final String status;
  final String summary;
  final String visibility;
  final String stage;
  final String ownerId;
  final String ownerName;
  final String ownerUsername;
  final String universityName;
  final int memberCount;
  final int teamSize;
  final int openSlots;
  final int verifiedProofCount;
  final int totalContributionsCount;
  final List<String> skillNames;
  final List<VentureAvatarChip> teamAvatars;
  final String teamRole;
  final bool isOwner;
  final bool isMember;
  final String createdAt;
}

@immutable
class VentureTeamMember {
  const VentureTeamMember({
    required this.userId,
    required this.teamRole,
    required this.joinedAt,
    required this.isOwner,
    required this.profileVisible,
    this.fullName = 'Skilient student',
    this.username = '',
    this.avatarUrl,
    this.tier = '',
  });

  final String userId;
  final String teamRole;
  final String joinedAt;
  final bool isOwner;
  final bool profileVisible;
  final String fullName;
  final String username;
  final String? avatarUrl;
  final String tier;
}

@immutable
class VentureRoleItem {
  const VentureRoleItem({
    required this.id,
    required this.title,
    this.skillIds = const [],
    this.skillNames = const [],
    this.slots = 1,
    this.filled = 0,
  });

  final String id;
  final String title;
  final List<String> skillIds;
  final List<String> skillNames;
  final int slots;
  final int filled;

  int get openSlots => (slots - filled) < 0 ? 0 : (slots - filled);
  bool get isOpen => openSlots > 0;
}

@immutable
class VentureQuestionItem {
  const VentureQuestionItem({
    required this.position,
    required this.body,
  });

  final int position;
  final String body;

  factory VentureQuestionItem.fromJson(Map<String, dynamic> json) =>
      VentureQuestionItem(
        position: readInt(json, 'position'),
        body: readString(json, 'body'),
      );
}

@immutable
class ContributionEntry {
  const ContributionEntry({
    required this.id,
    required this.currentId,
    required this.ventureId,
    required this.userId,
    required this.kind,
    required this.description,
    required this.source,
    required this.createdAt,
    this.authorName = 'Team member',
    this.evidenceUrl = '',
    this.hours = 0,
    this.commitSha = '',
    this.correctedAt = '',
    this.confirmations = 0,
    this.verified = false,
    this.beforeVenture = false,
    this.skillIds = const [],
    this.skillNames = const [],
    this.confirmedByMe = false,
    this.byMember = true,
  });

  final String id;
  final String currentId;
  final String ventureId;
  final String userId;
  final String kind;
  final String description;

  /// `manual` | `github`
  final String source;
  final String createdAt;
  final String authorName;
  final String evidenceUrl;
  final double hours;
  final String commitSha;
  final String correctedAt;
  final int confirmations;
  final bool verified;
  final bool beforeVenture;
  final List<String> skillIds;
  final List<String> skillNames;
  final bool confirmedByMe;
  final bool byMember;

  bool get needsTeammateConfirmation => source == 'manual' || beforeVenture;
  bool get isCorrected => correctedAt.isNotEmpty;

  bool canBeCorrectedBy(String viewerUserId, {DateTime? now}) {
    if (userId != viewerUserId || source != 'manual') return false;
    final created = DateTime.tryParse(createdAt);
    if (created == null) return false;
    final refNow = (now ?? DateTime.now().toUtc());
    return refNow.difference(created.toUtc()) < VentureLabels.correctionWindow;
  }
}

@immutable
class DeliverableEntry {
  const DeliverableEntry({
    required this.id,
    required this.label,
    required this.url,
    required this.addedBy,
    required this.createdAt,
    this.addedByName = 'Team member',
  });

  final String id;
  final String label;
  final String url;
  final String addedBy;
  final String createdAt;
  final String addedByName;
}

@immutable
class UpdateEntry {
  const UpdateEntry({
    required this.id,
    required this.ventureId,
    required this.authorId,
    required this.body,
    required this.createdAt,
    this.authorName = 'Team member',
    this.media = const [],
    this.canDelete = false,
  });

  final String id;
  final String ventureId;
  final String authorId;
  final String body;
  final String createdAt;
  final String authorName;
  final List<MediaItem> media;
  final bool canDelete;
}

@immutable
class OwnerPendingInvite {
  const OwnerPendingInvite({
    required this.id,
    required this.inviteeId,
    required this.name,
    this.username = '',
    this.createdAt = '',
  });

  final String id;
  final String inviteeId;
  final String name;
  final String username;
  final String createdAt;
}

@immutable
class OwnerRepoItem {
  const OwnerRepoItem({
    required this.repoId,
    required this.fullName,
  });

  final String repoId;
  final String fullName;

  factory OwnerRepoItem.fromJson(Map<String, dynamic> json) => OwnerRepoItem(
        repoId: readString(json, 'repoId', snake: 'repo_id'),
        fullName: readString(json, 'fullName', snake: 'full_name'),
      );
}

@immutable
class EndorseSkillOption {
  const EndorseSkillOption({
    required this.id,
    required this.name,
    this.fromVenture = false,
  });

  final String id;
  final String name;
  final bool fromVenture;

  factory EndorseSkillOption.fromJson(Map<String, dynamic> json) =>
      EndorseSkillOption(
        id: readString(json, 'id'),
        name: readString(json, 'name'),
        fromVenture: readBool(json, 'fromVenture', snake: 'from_venture'),
      );
}

@immutable
class EndorseEvidenceOption {
  const EndorseEvidenceOption({
    required this.id,
    required this.description,
    required this.kind,
    required this.source,
    this.peerVerified = false,
    this.skills = const [],
  });

  final String id;
  final String description;
  final String kind;
  final String source;
  final bool peerVerified;
  final List<String> skills;

  factory EndorseEvidenceOption.fromJson(Map<String, dynamic> json) =>
      EndorseEvidenceOption(
        id: readString(json, 'id'),
        description: readString(json, 'description'),
        kind: readString(json, 'kind'),
        source: readString(json, 'source'),
        peerVerified: readBool(json, 'peerVerified', snake: 'peer_verified'),
        skills: readStringList(json, 'skills'),
      );
}

@immutable
class EndorseTeammateOption {
  const EndorseTeammateOption({
    required this.userId,
    required this.name,
    this.avatarUrl,
    this.profileVisible = true,
    this.skills = const [],
    this.given = const [],
    this.evidence = const [],
  });

  final String userId;
  final String name;
  final String? avatarUrl;
  final bool profileVisible;
  final List<EndorseSkillOption> skills;
  final List<String> given;
  final List<EndorseEvidenceOption> evidence;
}

@immutable
class EndorseOptionsData {
  const EndorseOptionsData({
    required this.monthLeft,
    this.teammates = const [],
  });

  final int monthLeft;
  final List<EndorseTeammateOption> teammates;
}

@immutable
class ApplicationAnswer {
  const ApplicationAnswer({
    required this.position,
    required this.question,
    required this.answer,
  });

  final int position;
  final String question;
  final String answer;

  static List<ApplicationAnswer> parseJsonList(String raw) {
    if (raw.trim().isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((m) {
            final map = Map<String, dynamic>.from(m);
            return ApplicationAnswer(
              position: readInt(map, 'position'),
              question: readString(map, 'question'),
              answer: readString(map, 'answer'),
            );
          })
          .toList();
    } catch (_) {
      return const [];
    }
  }
}

@immutable
class ApplicationThreadMessage {
  const ApplicationThreadMessage({
    required this.id,
    required this.senderId,
    required this.body,
    required this.createdAt,
    required this.isMine,
  });

  final String id;
  final String senderId;
  final String body;
  final String createdAt;
  final bool isMine;
}

@immutable
class RequestApplication {
  const RequestApplication({
    required this.id,
    required this.ventureId,
    required this.ventureTitle,
    required this.ventureType,
    required this.candidateId,
    required this.ownerId,
    required this.status,
    required this.message,
    required this.createdAt,
    required this.sent,
    this.roleId = '',
    this.roleTitle = '',
    this.answers = const [],
    this.decidedAt = '',
    this.messages = const [],
    this.otherName = 'Skilient student',
    this.otherUsername = '',
    this.otherAvatarUrl,
  });

  final String id;
  final String ventureId;
  final String ventureTitle;
  final String ventureType;
  final String candidateId;
  final String ownerId;
  final String status;
  final String message;
  final String createdAt;
  final bool sent;
  final String roleId;
  final String roleTitle;
  final List<ApplicationAnswer> answers;
  final String decidedAt;
  final List<ApplicationThreadMessage> messages;
  final String otherName;
  final String otherUsername;
  final String? otherAvatarUrl;

  bool get isPending => status == 'pending';
}

@immutable
class RequestInvite {
  const RequestInvite({
    required this.id,
    required this.ventureId,
    required this.ventureTitle,
    required this.ventureType,
    required this.inviterId,
    required this.status,
    required this.createdAt,
    this.inviterName = 'Venture lead',
  });

  final String id;
  final String ventureId;
  final String ventureTitle;
  final String ventureType;
  final String inviterId;
  final String status;
  final String createdAt;
  final String inviterName;

  bool get isPending => status == 'pending' || status.isEmpty;
}

@immutable
class RequestsInboxData {
  const RequestsInboxData({
    this.incoming = const [],
    this.sent = const [],
    this.invites = const [],
  });

  final List<RequestApplication> incoming;
  final List<RequestApplication> sent;
  final List<RequestInvite> invites;

  int get pendingIncomingCount =>
      incoming.where((a) => a.isPending).length;
  int get pendingInvitesAndSentCount =>
      invites.where((i) => i.isPending).length +
      sent.where((a) => a.isPending).length;
  int get totalPendingCount =>
      pendingIncomingCount + invites.where((i) => i.isPending).length;
}

@immutable
class IdeaPrefillData {
  const IdeaPrefillData({
    required this.ideaId,
    required this.title,
    required this.problem,
    this.skillIds = const [],
    this.teamSize = 4,
    this.link = '',
    this.authorName = '',
    this.isOpen = true,
  });

  final String ideaId;
  final String title;
  final String problem;
  final List<String> skillIds;
  final int teamSize;
  final String link;
  final String authorName;
  final bool isOpen;

  factory IdeaPrefillData.fromProjectIdea(ProjectIdea idea) => IdeaPrefillData(
        ideaId: idea.id,
        title: idea.title,
        problem: idea.body,
        authorName: idea.authorName,
        isOpen: idea.status == 'open',
      );
}

@immutable
class RoleDraft {
  const RoleDraft({
    required this.title,
    this.skillIds = const [],
    this.slots = 1,
  });

  final String title;
  final List<String> skillIds;
  final int slots;

  Map<String, dynamic> toRpcJson() => {
        'title': title,
        'skillIds': skillIds,
        'slots': slots,
      };
}

@immutable
class VentureDetailData {
  const VentureDetailData({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.status,
    required this.visibility,
    required this.teamSize,
    required this.ownerId,
    required this.createdAt,
    this.stage = '',
    this.pitchUrl = '',
    this.affiliation = '',
    this.universityId = '',
    this.repoFullName = '',
    this.repoId = '0',
    this.completedAt = '',
    this.abandonedAt = '',
    this.ideaId = '',
    this.ideaTitle = '',
    this.ideaAuthorName = '',
    this.skills = const [],
    this.byLinkOnly = false,
    this.team = const [],
    this.roles = const [],
    this.questions = const [],
    this.memberCount = 0,
    this.followerCount = 0,
    this.deliverablesCount = 0,
    this.updatesCount = 0,
    this.isMember = false,
    this.isOwner = false,
    this.following = false,
    this.pendingApplicationId = '',
    this.pendingInviteId = '',
    this.viewerUniversityId = '',
    this.contributions = const [],
    this.verifiedContributorsCount = 0,
    this.deliverables = const [],
    this.updates = const [],
    this.chatThreadId = '',
    this.endorseOptions,
    this.ownerInvites = const [],
    this.ownerRepos = const [],
    this.skillCatalogue = const [],
  });

  final String id;
  final String type;
  final String title;
  final String description;
  final String status;
  final String visibility;
  final int teamSize;
  final String ownerId;
  final String createdAt;
  final String stage;
  final String pitchUrl;
  final String affiliation;
  final String universityId;
  final String repoFullName;
  final String repoId;
  final String completedAt;
  final String abandonedAt;
  final String ideaId;
  final String ideaTitle;
  final String ideaAuthorName;
  final List<SkillOption> skills;
  final bool byLinkOnly;
  final List<VentureTeamMember> team;
  final List<VentureRoleItem> roles;
  final List<VentureQuestionItem> questions;
  final int memberCount;
  final int followerCount;
  final int deliverablesCount;
  final int updatesCount;
  final bool isMember;
  final bool isOwner;
  final bool following;
  final String pendingApplicationId;
  final String pendingInviteId;
  final String viewerUniversityId;
  final List<ContributionEntry> contributions;
  final int verifiedContributorsCount;
  final List<DeliverableEntry> deliverables;
  final List<UpdateEntry> updates;
  final String chatThreadId;
  final EndorseOptionsData? endorseOptions;
  final List<OwnerPendingInvite> ownerInvites;
  final List<OwnerRepoItem> ownerRepos;
  final List<SkillOption> skillCatalogue;

  bool get isActive => status == 'recruiting' || status == 'in_progress';
  bool get isCompleted => status == 'completed';
  bool get isAbandoned => status == 'abandoned';
  bool get canEndorse =>
      isMember && (status == 'in_progress' || status == 'completed');

  int get openSlots =>
      roles.fold(0, (sum, r) => sum + r.openSlots);

  bool get teamFull {
    final allRolesFilled = roles.isNotEmpty && openSlots == 0;
    return memberCount >= teamSize ||
        memberCount >= VentureLabels.maxMembers ||
        allRolesFilled;
  }

  bool get canComplete =>
      status == 'in_progress' &&
      memberCount >= 2 &&
      deliverablesCount >= 1 &&
      verifiedContributorsCount >= 2;

  int get verifiedContributionsCount =>
      contributions.where((c) => c.verified).length;

  VentureTeamMember? get owner {
    for (final m in team) {
      if (m.isOwner) return m;
    }
    return null;
  }

  VentureDetailData copyWith({
    bool? following,
    int? followerCount,
    String? chatThreadId,
    String? pendingApplicationId,
    String? pendingInviteId,
  }) {
    return VentureDetailData(
      id: id,
      type: type,
      title: title,
      description: description,
      status: status,
      visibility: visibility,
      teamSize: teamSize,
      ownerId: ownerId,
      createdAt: createdAt,
      stage: stage,
      pitchUrl: pitchUrl,
      affiliation: affiliation,
      universityId: universityId,
      repoFullName: repoFullName,
      repoId: repoId,
      completedAt: completedAt,
      abandonedAt: abandonedAt,
      ideaId: ideaId,
      ideaTitle: ideaTitle,
      ideaAuthorName: ideaAuthorName,
      skills: skills,
      byLinkOnly: byLinkOnly,
      team: team,
      roles: roles,
      questions: questions,
      memberCount: memberCount,
      followerCount: followerCount ?? this.followerCount,
      deliverablesCount: deliverablesCount,
      updatesCount: updatesCount,
      isMember: isMember,
      isOwner: isOwner,
      following: following ?? this.following,
      pendingApplicationId: pendingApplicationId ?? this.pendingApplicationId,
      pendingInviteId: pendingInviteId ?? this.pendingInviteId,
      viewerUniversityId: viewerUniversityId,
      contributions: contributions,
      verifiedContributorsCount: verifiedContributorsCount,
      deliverables: deliverables,
      updates: updates,
      chatThreadId: chatThreadId ?? this.chatThreadId,
      endorseOptions: endorseOptions,
      ownerInvites: ownerInvites,
      ownerRepos: ownerRepos,
      skillCatalogue: skillCatalogue,
    );
  }
}
