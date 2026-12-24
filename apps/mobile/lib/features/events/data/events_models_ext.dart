import 'package:flutter/foundation.dart';

import '../../../core/models/events_models.dart';
import '../../../core/models/json_helpers.dart';

// ---------------------------------------------------------------------------
// Societies & Inductions Models
// ---------------------------------------------------------------------------

const List<String> kSocietyCategories = [
  'technology',
  'business',
  'debating',
  'arts',
  'sports',
  'community',
  'religious',
  'other',
];

const List<String> kEventTypes = [
  'talk',
  'workshop',
  'hackathon',
  'competition',
  'social',
  'volunteering',
  'other',
];

String formatCategoryLabel(String raw) {
  if (raw.isEmpty) return 'General';
  return raw[0].toUpperCase() + raw.substring(1).replaceAll('_', ' ');
}

@immutable
class SocietyCardItem {
  const SocietyCardItem({
    required this.id,
    required this.slug,
    required this.name,
    this.category = '',
    this.about = '',
    this.logoPath = '',
    this.coverPath = '',
    this.status = 'verified',
    this.membershipMode = 'open',
    this.university = '',
    this.universityId = '',
    this.members = 0,
    this.followers = 0,
    this.openRounds = 0,
    this.following = false,
    this.isMember = false,
  });

  final String id;
  final String slug;
  final String name;
  final String category;
  final String about;
  final String logoPath;
  final String coverPath;
  final String status;
  final String membershipMode;
  final String university;
  final String universityId;
  final int members;
  final int followers;
  final int openRounds;
  final bool following;
  final bool isMember;

  bool get isVerified => status == 'verified';

  factory SocietyCardItem.fromJson(Map<String, dynamic> json) {
    final membersCount = readInt(json, 'members');
    final fallbackMembers = readInt(
      json,
      'memberCount',
      snake: 'member_count',
    );
    return SocietyCardItem(
      id: readString(json, 'id'),
      slug: readString(json, 'slug'),
      name: readString(json, 'name'),
      category: readString(json, 'category'),
      about: readString(json, 'about'),
      logoPath: readString(json, 'logoPath', snake: 'logo_path'),
      coverPath: readString(json, 'coverPath', snake: 'cover_path'),
      status: readString(json, 'status', fallback: 'verified'),
      membershipMode: readString(
        json,
        'membershipMode',
        snake: 'membership_mode',
        fallback: 'open',
      ),
      university: readString(json, 'university', snake: 'university_name'),
      universityId: readString(json, 'universityId', snake: 'university_id'),
      members: membersCount > 0 ? membersCount : fallbackMembers,
      followers: readInt(json, 'followers'),
      openRounds: readInt(json, 'openRounds', snake: 'open_rounds'),
      following: readBool(json, 'following'),
      isMember: readBool(json, 'member', snake: 'is_member') ||
          readBool(json, 'isMember'),
    );
  }
}

@immutable
class SocietiesDirectoryResult {
  const SocietiesDirectoryResult({
    this.viewerUniversity = '',
    this.items = const [],
  });

  final String viewerUniversity;
  final List<SocietyCardItem> items;

  factory SocietiesDirectoryResult.fromJson(Map<String, dynamic> json) {
    final items = readMapList(json, 'items')
        .map(SocietyCardItem.fromJson)
        .toList();
    return SocietiesDirectoryResult(
      viewerUniversity: readString(json, 'university'),
      items: items,
    );
  }
}

@immutable
class SocietyOfficer {
  const SocietyOfficer({
    required this.userId,
    required this.name,
    this.username = '',
    this.avatarPath = '',
    this.role = 'officer',
    this.title = '',
    this.tier,
  });

  final String userId;
  final String name;
  final String username;
  final String avatarPath;
  final String role;
  final String title;
  final String? tier;

  factory SocietyOfficer.fromJson(
    Map<String, dynamic> json, {
    Map<String, String> tiers = const {},
  }) {
    final userId = readString(json, 'userId', snake: 'user_id');
    return SocietyOfficer(
      userId: userId,
      name: readString(json, 'name'),
      username: readString(json, 'username'),
      avatarPath: readString(json, 'avatarPath', snake: 'avatar_path'),
      role: readString(json, 'role', fallback: 'officer'),
      title: readString(json, 'title'),
      tier: tiers[userId],
    );
  }
}

@immutable
class InductionRoundSummary {
  const InductionRoundSummary({
    required this.id,
    required this.title,
    required this.deadline,
    this.status = 'open',
    this.seats = 0,
  });

  final String id;
  final String title;
  final String deadline;
  final String status;
  final int seats;

  factory InductionRoundSummary.fromJson(Map<String, dynamic> json) {
    return InductionRoundSummary(
      id: readString(json, 'id'),
      title: readString(json, 'title'),
      deadline: readString(json, 'deadline'),
      status: readString(json, 'status', fallback: 'open'),
      seats: readInt(json, 'seats'),
    );
  }
}

@immutable
class SocietyDetail {
  const SocietyDetail({
    required this.card,
    this.isOfficer = false,
    this.isPresident = false,
    this.myRole = '',
    this.myTeam = '',
    this.following = false,
    this.joinRequested = false,
    this.rollCall = const [],
    this.rounds = const [],
    this.statusReason = '',
  });

  final SocietyCardItem card;
  final bool isOfficer;
  final bool isPresident;
  final String myRole;
  final String myTeam;
  final bool following;
  final bool joinRequested;
  final List<SocietyOfficer> rollCall;
  final List<InductionRoundSummary> rounds;
  final String statusReason;

  String get id => card.id;
  String get slug => card.slug;
  String get name => card.name;
  bool get isMember => myRole.isNotEmpty || card.isMember;

  factory SocietyDetail.fromJson(
    Map<String, dynamic> json, {
    Map<String, String> tiers = const {},
  }) {
    final baseCard = SocietyCardItem.fromJson(json);
    final myRole = readString(json, 'myRole', snake: 'my_role');
    final rollCall = readMapList(json, 'rollCall', snake: 'roll_call')
        .map((m) => SocietyOfficer.fromJson(m, tiers: tiers))
        .toList();
    final rounds = readMapList(json, 'rounds')
        .map(InductionRoundSummary.fromJson)
        .toList();
    return SocietyDetail(
      card: baseCard,
      isOfficer: readBool(json, 'officer', snake: 'is_officer'),
      isPresident: readBool(json, 'president', snake: 'is_president'),
      myRole: myRole,
      myTeam: readString(json, 'myTeam', snake: 'my_team'),
      following: readBool(json, 'following'),
      joinRequested: readBool(json, 'joinRequested', snake: 'join_requested'),
      rollCall: rollCall,
      rounds: rounds,
      statusReason: readString(json, 'statusReason', snake: 'status_reason'),
    );
  }
}

@immutable
class InductionRoleItem {
  const InductionRoleItem({
    required this.id,
    required this.title,
    this.seats = 1,
    this.filled = 0,
    this.skillIds = const [],
  });

  final String id;
  final String title;
  final int seats;
  final int filled;
  final List<String> skillIds;

  int get remainingSeats => (seats - filled).clamp(0, seats);

  factory InductionRoleItem.fromJson(Map<String, dynamic> json) {
    return InductionRoleItem(
      id: readString(json, 'id'),
      title: readString(json, 'title'),
      seats: readInt(json, 'seats', fallback: 1),
      filled: readInt(json, 'filled'),
      skillIds: readStringList(json, 'skillIds', snake: 'skill_ids'),
    );
  }
}

@immutable
class InductionApplicationItem {
  const InductionApplicationItem({
    required this.id,
    required this.name,
    this.username = '',
    required this.roleId,
    this.answers = const [],
    this.status = 'pending',
    this.note = '',
    this.createdAt = '',
  });

  final String id;
  final String name;
  final String username;
  final String roleId;
  final List<String> answers;
  final String status;
  final String note;
  final String createdAt;

  factory InductionApplicationItem.fromJson(Map<String, dynamic> json) {
    return InductionApplicationItem(
      id: readString(json, 'id'),
      name: readString(json, 'name'),
      username: readString(json, 'username'),
      roleId: readString(json, 'roleId', snake: 'role_id'),
      answers: readStringList(json, 'answers'),
      status: readString(json, 'status', fallback: 'pending'),
      note: readString(json, 'note'),
      createdAt: readString(json, 'createdAt', snake: 'created_at'),
    );
  }
}

@immutable
class InductionRoundDetail {
  const InductionRoundDetail({
    required this.id,
    required this.title,
    this.description = '',
    this.deadline = '',
    this.status = 'open',
    this.closed = false,
    this.isOfficer = false,
    this.roles = const [],
    this.questions = const [],
    this.myApplicationStatus = '',
    this.myApplicationRoleId = '',
    this.myApplicationNote = '',
    this.applications = const [],
  });

  final String id;
  final String title;
  final String description;
  final String deadline;
  final String status;
  final bool closed;
  final bool isOfficer;
  final List<InductionRoleItem> roles;
  final List<String> questions;
  final String myApplicationStatus;
  final String myApplicationRoleId;
  final String myApplicationNote;
  final List<InductionApplicationItem> applications;

  bool get hasApplied => myApplicationStatus.isNotEmpty;

  factory InductionRoundDetail.fromJson(Map<String, dynamic> json) {
    final mine = readMap(json, 'mine');
    return InductionRoundDetail(
      id: readString(json, 'id'),
      title: readString(json, 'title'),
      description: readString(json, 'description'),
      deadline: readString(json, 'deadline'),
      status: readString(json, 'status', fallback: 'open'),
      closed: readBool(json, 'closed'),
      isOfficer: readBool(json, 'officer'),
      roles: readMapList(json, 'roles')
          .map(InductionRoleItem.fromJson)
          .toList(),
      questions: readStringList(json, 'questions'),
      myApplicationStatus:
          mine != null ? readString(mine, 'status') : '',
      myApplicationRoleId:
          mine != null ? readString(mine, 'roleId', snake: 'role_id') : '',
      myApplicationNote:
          mine != null ? readString(mine, 'note') : '',
      applications: readMapList(json, 'applications')
          .map(InductionApplicationItem.fromJson)
          .toList(),
    );
  }
}

@immutable
class SocietyManageMember {
  const SocietyManageMember({
    required this.userId,
    required this.name,
    this.username = '',
    this.role = 'member',
    this.title = '',
    this.teamTitle = '',
    this.joinedAt = '',
    this.tier,
  });

  final String userId;
  final String name;
  final String username;
  final String role;
  final String title;
  final String teamTitle;
  final String joinedAt;
  final String? tier;

  factory SocietyManageMember.fromJson(
    Map<String, dynamic> json, {
    Map<String, String> tiers = const {},
  }) {
    final uid = readString(json, 'userId', snake: 'user_id');
    return SocietyManageMember(
      userId: uid,
      name: readString(json, 'name'),
      username: readString(json, 'username'),
      role: readString(json, 'role', fallback: 'member'),
      title: readString(json, 'title'),
      teamTitle: readString(json, 'teamTitle', snake: 'team_title'),
      joinedAt: readString(json, 'joinedAt', snake: 'joined_at'),
      tier: tiers[uid],
    );
  }
}

@immutable
class SocietyJoinRequestItem {
  const SocietyJoinRequestItem({
    required this.userId,
    required this.name,
    this.username = '',
    this.createdAt = '',
  });

  final String userId;
  final String name;
  final String username;
  final String createdAt;

  factory SocietyJoinRequestItem.fromJson(Map<String, dynamic> json) {
    return SocietyJoinRequestItem(
      userId: readString(json, 'userId', snake: 'user_id'),
      name: readString(json, 'name'),
      username: readString(json, 'username'),
      createdAt: readString(json, 'createdAt', snake: 'created_at'),
    );
  }
}

@immutable
class SocietyManageData {
  const SocietyManageData({
    required this.societyId,
    required this.name,
    required this.slug,
    this.membershipMode = 'open',
    this.isPresident = false,
    this.members = const [],
    this.joinRequests = const [],
  });

  final String societyId;
  final String name;
  final String slug;
  final String membershipMode;
  final bool isPresident;
  final List<SocietyManageMember> members;
  final List<SocietyJoinRequestItem> joinRequests;

  factory SocietyManageData.fromJson(
    Map<String, dynamic> json, {
    Map<String, String> tiers = const {},
  }) {
    return SocietyManageData(
      societyId: readString(json, 'id'),
      name: readString(json, 'name'),
      slug: readString(json, 'slug'),
      membershipMode: readString(
        json,
        'membershipMode',
        snake: 'membership_mode',
        fallback: 'open',
      ),
      isPresident: readBool(json, 'president'),
      members: readMapList(json, 'members')
          .map((m) => SocietyManageMember.fromJson(m, tiers: tiers))
          .toList(),
      joinRequests: readMapList(
        json,
        'joinRequests',
        snake: 'join_requests',
      ).map(SocietyJoinRequestItem.fromJson).toList(),
    );
  }
}

@immutable
class OfficerSocietyOption {
  const OfficerSocietyOption({
    required this.id,
    required this.name,
    required this.slug,
    this.logoPath = '',
  });

  final String id;
  final String name;
  final String slug;
  final String logoPath;

  factory OfficerSocietyOption.fromJson(Map<String, dynamic> json) {
    return OfficerSocietyOption(
      id: readString(json, 'id'),
      name: readString(json, 'name'),
      slug: readString(json, 'slug'),
      logoPath: readString(json, 'logoPath', snake: 'logo_path'),
    );
  }
}

// ---------------------------------------------------------------------------
// Events Models
// ---------------------------------------------------------------------------

@immutable
class EventCardItem {
  const EventCardItem({
    required this.id,
    required this.title,
    this.type = 'talk',
    this.status = 'published',
    this.startsAt = '',
    this.endsAt = '',
    this.location = '',
    this.link = '',
    this.coverPath = '',
    this.societyId = '',
    this.societyName = '',
    this.societySlug = '',
    this.societyLogoPath = '',
    this.hostType = 'society',
    this.hostName = '',
    this.hostVerified = false,
    this.university = '',
    this.ownUniversity = false,
    this.seatsLeft = 0,
    this.isPaid = false,
    this.friendsGoing = 0,
    this.myStatus = '',
    this.blockReason = '',
  });

  final String id;
  final String title;
  final String type;
  final String status;
  final String startsAt;
  final String endsAt;
  final String location;
  final String link;
  final String coverPath;
  final String societyId;
  final String societyName;
  final String societySlug;
  final String societyLogoPath;
  final String hostType;
  final String hostName;
  final bool hostVerified;
  final String university;
  final bool ownUniversity;
  final int seatsLeft;
  final bool isPaid;
  final int friendsGoing;
  final String myStatus;
  final String blockReason;

  String get displayHostName {
    if (societyName.isNotEmpty) return societyName;
    if (hostName.isNotEmpty) return hostName;
    return university.isNotEmpty ? university : 'Campus host';
  }

  String get displayPlace {
    if (location.isNotEmpty) return location;
    if (link.isNotEmpty) return 'Online event';
    return 'Venue TBA';
  }

  bool get isVerifiedHost => societyId.isNotEmpty || hostVerified;

  factory EventCardItem.fromJson(Map<String, dynamic> json) {
    final society = readMap(json, 'society');
    final host = readMap(json, 'host');
    final societyId = society != null
        ? readString(society, 'id')
        : readString(json, 'societyId', snake: 'society_id');
    final societyName = society != null
        ? readString(society, 'name')
        : readString(json, 'hostName', snake: 'host_name');
    final societySlug = society != null ? readString(society, 'slug') : '';
    final societyLogo = society != null
        ? readString(society, 'logoPath', snake: 'logo_path')
        : '';
    final hostType = host != null
        ? readString(host, 'type', fallback: 'society')
        : (societyId.isNotEmpty ? 'society' : 'user');
    final hostName = host != null
        ? readString(host, 'name')
        : readString(json, 'hostName', snake: 'host_name');
    final hostVerified = host != null ? readBool(host, 'verified') : false;

    final statusReg = readString(
      json,
      'myStatus',
      snake: 'my_status',
    );
    final regStatus = readString(
      json,
      'registrationStatus',
      snake: 'registration_status',
    );

    return EventCardItem(
      id: readString(json, 'id'),
      title: readString(json, 'title'),
      type: readString(json, 'type', fallback: 'talk'),
      status: readString(json, 'status', fallback: 'published'),
      startsAt: readString(json, 'startsAt', snake: 'starts_at'),
      endsAt: readString(json, 'endsAt', snake: 'ends_at'),
      location: readString(json, 'location', snake: 'place'),
      link: readString(json, 'link'),
      coverPath: readString(json, 'coverPath', snake: 'cover_path'),
      societyId: societyId,
      societyName: societyName,
      societySlug: societySlug,
      societyLogoPath: societyLogo,
      hostType: hostType,
      hostName: hostName,
      hostVerified: hostVerified,
      university: readString(json, 'university'),
      ownUniversity: readBool(json, 'ownUniversity', snake: 'own_university'),
      seatsLeft: readInt(json, 'seatsLeft', snake: 'seats_left'),
      isPaid: readBool(json, 'paid', snake: 'is_paid') ||
          readBool(json, 'isPaid'),
      friendsGoing: readInt(json, 'friendsGoing', snake: 'friends_going'),
      myStatus: statusReg.isNotEmpty ? statusReg : regStatus,
      blockReason: readString(json, 'blockReason', snake: 'block_reason'),
    );
  }
}

@immutable
class EventSessionItem {
  const EventSessionItem({
    required this.id,
    this.title = '',
    required this.startsAt,
    this.endsAt = '',
  });

  final String id;
  final String title;
  final String startsAt;
  final String endsAt;

  factory EventSessionItem.fromJson(Map<String, dynamic> json) {
    return EventSessionItem(
      id: readString(json, 'id'),
      title: readString(json, 'title'),
      startsAt: readString(json, 'startsAt', snake: 'starts_at'),
      endsAt: readString(json, 'endsAt', snake: 'ends_at'),
    );
  }
}

@immutable
class EventTicketTypeItem {
  const EventTicketTypeItem({
    required this.id,
    required this.name,
    this.capacity = 0,
    this.pricePkr,
    this.seatsLeft = 0,
  });

  final String id;
  final String name;
  final int capacity;
  final int? pricePkr;
  final int seatsLeft;

  bool get isFree => pricePkr == null || pricePkr! <= 0;
  int get taken => (capacity - seatsLeft).clamp(0, capacity);

  factory EventTicketTypeItem.fromJson(Map<String, dynamic> json) {
    final rawPrice = readNullableInt(json, 'pricePkr', snake: 'price_pkr');
    return EventTicketTypeItem(
      id: readString(json, 'id'),
      name: readString(json, 'name', fallback: 'General Admission'),
      capacity: readInt(json, 'capacity'),
      pricePkr: (rawPrice != null && rawPrice > 0) ? rawPrice : null,
      seatsLeft: readInt(json, 'left', snake: 'seats_left'),
    );
  }
}

@immutable
class EventQuestionItem {
  const EventQuestionItem({
    required this.position,
    required this.label,
    this.kind = 'short',
    this.options = const [],
    this.required = false,
  });

  final int position;
  final String label;
  final String kind;
  final List<String> options;
  final bool required;

  factory EventQuestionItem.fromJson(Map<String, dynamic> json) {
    return EventQuestionItem(
      position: readInt(json, 'position', fallback: 1),
      label: readString(json, 'label'),
      kind: readString(json, 'kind', fallback: 'short'),
      options: readStringList(json, 'options'),
      required: readBool(json, 'required'),
    );
  }
}

@immutable
class EventRegistrationInfo {
  const EventRegistrationInfo({
    required this.id,
    required this.status,
    this.waitlistPosition = 0,
    this.ticketTypeId = '',
    this.holdExpiresAt = '',
    this.teamName = '',
    this.teamCode = '',
  });

  final String id;
  final String status;
  final int waitlistPosition;
  final String ticketTypeId;
  final String holdExpiresAt;
  final String teamName;
  final String teamCode;

  bool get isActive =>
      status.isNotEmpty && status != 'cancelled' && status != 'declined';

  factory EventRegistrationInfo.fromJson(Map<String, dynamic> json) {
    final team = readMap(json, 'team');
    return EventRegistrationInfo(
      id: readString(json, 'id', snake: 'registration_id'),
      status: readString(json, 'status'),
      waitlistPosition:
          readInt(json, 'waitlistPosition', snake: 'waitlist_position'),
      ticketTypeId: readString(json, 'ticketTypeId', snake: 'ticket_type_id'),
      holdExpiresAt:
          readString(json, 'holdExpiresAt', snake: 'hold_expires_at'),
      teamName: team != null ? readString(team, 'name') : '',
      teamCode: team != null ? readString(team, 'code') : '',
    );
  }
}

@immutable
class EventDetail {
  const EventDetail({
    required this.card,
    this.description = '',
    this.eligibilityScope = 'university',
    this.approvalMode = 'automatic',
    this.recordKinds = const [],
    this.volunteerHours = false,
    this.teamMin,
    this.teamMax,
    this.refundPolicy = 'none',
    this.refundDays = 0,
    this.cancelReason = '',
    this.isOfficer = false,
    this.isStaff = false,
    this.sessions = const [],
    this.ticketTypes = const [],
    this.questions = const [],
    this.registration,
    this.feedbackOpen = false,
    this.cohosts = const [],
  });

  final EventCardItem card;
  final String description;
  final String eligibilityScope;
  final String approvalMode;
  final List<String> recordKinds;
  final bool volunteerHours;
  final int? teamMin;
  final int? teamMax;
  final String refundPolicy;
  final int refundDays;
  final String cancelReason;
  final bool isOfficer;
  final bool isStaff;
  final List<EventSessionItem> sessions;
  final List<EventTicketTypeItem> ticketTypes;
  final List<EventQuestionItem> questions;
  final EventRegistrationInfo? registration;
  final bool feedbackOpen;
  final List<String> cohosts;

  String get id => card.id;
  String get title => card.title;
  bool get canCheckIn => isOfficer || isStaff;
  bool get hasTeamRequirement => teamMax != null && teamMax! > 0;
  bool get hasActiveRegistration => registration?.isActive ?? false;

  int get totalCapacity =>
      ticketTypes.fold<int>(0, (sum, t) => sum + t.capacity);
  int get totalTaken => ticketTypes.fold<int>(0, (sum, t) => sum + t.taken);
  int get totalLeft =>
      ticketTypes.isNotEmpty
          ? ticketTypes.fold<int>(0, (sum, t) => sum + t.seatsLeft)
          : card.seatsLeft;

  factory EventDetail.fromJson(Map<String, dynamic> json) {
    final baseCard = EventCardItem.fromJson(json);
    final eligibility = readMap(json, 'eligibility');
    final team = readMap(json, 'team');
    final reg = readMap(json, 'registration');
    final cohostList = readMapList(json, 'cohosts')
        .map((c) => readString(c, 'name'))
        .where((s) => s.isNotEmpty)
        .toList();

    return EventDetail(
      card: baseCard,
      description: readString(json, 'description'),
      eligibilityScope: eligibility != null
          ? readString(eligibility, 'scope', fallback: 'university')
          : 'university',
      approvalMode: readString(
        json,
        'approvalMode',
        snake: 'approval_mode',
        fallback: 'automatic',
      ),
      recordKinds: readStringList(json, 'recordKinds', snake: 'record_kinds'),
      volunteerHours:
          readBool(json, 'volunteerHours', snake: 'volunteer_hours'),
      teamMin: team != null ? readNullableInt(team, 'min') : null,
      teamMax: team != null ? readNullableInt(team, 'max') : null,
      refundPolicy: readString(
        json,
        'refundPolicy',
        snake: 'refund_policy',
        fallback: 'none',
      ),
      refundDays: readInt(json, 'refundDays', snake: 'refund_days'),
      cancelReason: readString(json, 'cancelReason', snake: 'cancel_reason'),
      isOfficer: readBool(json, 'officer'),
      isStaff: readBool(json, 'staff'),
      sessions: readMapList(json, 'sessions')
          .map(EventSessionItem.fromJson)
          .toList(),
      ticketTypes: readMapList(json, 'ticketTypes', snake: 'ticket_types')
          .map(EventTicketTypeItem.fromJson)
          .toList(),
      questions: readMapList(json, 'questions')
          .map(EventQuestionItem.fromJson)
          .toList(),
      registration: reg != null ? EventRegistrationInfo.fromJson(reg) : null,
      feedbackOpen: readBool(json, 'feedbackOpen', snake: 'feedback_open'),
      cohosts: cohostList,
    );
  }
}

// ---------------------------------------------------------------------------
// Tickets & Check-In Models
// ---------------------------------------------------------------------------

/// Rich ticket view combining the offline-cached `EventTicket` with optional
/// short printed code and live metadata.
@immutable
class TicketDisplayItem {
  const TicketDisplayItem({
    required this.ticket,
    this.shortCode = '',
    this.waitlistPosition = 0,
    this.canCancel = false,
    this.isPast = false,
  });

  final EventTicket ticket;
  final String shortCode;
  final int waitlistPosition;
  final bool canCancel;
  final bool isPast;

  bool get isCheckedIn => ticket.checkedInAt.isNotEmpty;

  /// Monospace ticket code displayed under the QR for manual check-in fallback.
  String get displayCode {
    if (shortCode.isNotEmpty) return shortCode.toUpperCase();
    final reg = ticket.registrationId.replaceAll('-', '').toUpperCase();
    if (reg.length >= 8) {
      return '${reg.substring(0, 4)}-${reg.substring(4, 8)}';
    }
    if (ticket.qrPayload.length >= 8) {
      return ticket.qrPayload.substring(0, 8).toUpperCase();
    }
    return reg.isNotEmpty ? reg : 'PENDING';
  }

  /// Parses an `EventTicket` response from `community/EventTicket` JSON.
  factory TicketDisplayItem.fromEventTicketJson(
    Map<String, dynamic> json, {
    bool isPast = false,
  }) {
    final ticketTypeMap = readMap(json, 'ticketType', snake: 'ticket_type');
    final ticketTypeName = ticketTypeMap != null
        ? readString(ticketTypeMap, 'name')
        : readString(json, 'ticketType', snake: 'ticket_type');

    final society = readMap(json, 'society');
    final host = readMap(json, 'host');
    final hostName = (society != null ? readString(society, 'name') : '')
            .isNotEmpty
        ? readString(society!, 'name')
        : (host != null ? readString(host, 'name') : '')
                .isNotEmpty
            ? readString(host!, 'name')
            : readString(json, 'hostName', snake: 'host_name');

    final checkedInList = readMapList(json, 'checkedIn', snake: 'checked_in');
    final checkedInAt = checkedInList.isNotEmpty
        ? readString(checkedInList.first, 'at')
        : readString(json, 'checkedInAt', snake: 'checked_in_at');

    final qrPayload = readString(json, 'payload').isNotEmpty
        ? readString(json, 'payload')
        : readString(json, 'qrPayload', snake: 'qr_payload');

    final regId = readString(
      json,
      'registrationId',
      snake: 'registration_id',
    ).isNotEmpty
        ? readString(json, 'registrationId', snake: 'registration_id')
        : readString(json, 'id');

    final eventId = readString(json, 'eventId', snake: 'event_id').isNotEmpty
        ? readString(json, 'eventId', snake: 'event_id')
        : readString(json, 'id');

    final title = readString(json, 'title').isNotEmpty
        ? readString(json, 'title')
        : readString(json, 'eventTitle', snake: 'event_title');

    final status = readString(json, 'status').isNotEmpty
        ? readString(json, 'status')
        : readString(
            json,
            'registrationStatus',
            snake: 'registration_status',
          );

    final place = readString(json, 'location').isNotEmpty
        ? readString(json, 'location')
        : readString(json, 'place').isNotEmpty
            ? readString(json, 'place')
            : (readString(json, 'link').isNotEmpty ? 'Online event' : '');

    final holderName = readString(json, 'name').isNotEmpty
        ? readString(json, 'name')
        : readString(json, 'holderName', snake: 'holder_name');

    return TicketDisplayItem(
      ticket: EventTicket(
        registrationId: regId,
        eventId: eventId,
        eventTitle: title,
        status: status,
        qrPayload: qrPayload,
        ticketType: ticketTypeName,
        holderName: holderName,
        startsAt: readString(json, 'startsAt', snake: 'starts_at'),
        place: place,
        hostName: hostName,
        checkedInAt: checkedInAt,
      ),
      shortCode: readString(json, 'code'),
      waitlistPosition:
          readInt(json, 'waitlistPosition', snake: 'waitlist_position'),
      canCancel: readBool(json, 'canCancel', snake: 'can_cancel'),
      isPast: isPast,
    );
  }
}

@immutable
class CheckInScanEntry {
  const CheckInScanEntry({
    required this.outcome,
    required this.scannedAt,
    this.attendeeName = '',
    this.firstCheckedInAt = '',
    this.message = '',
    this.codeOrMethod = '',
    this.isGuest = false,
    this.isClaimWalkIn = false,
  });

  /// `green` (verified) | `amber` (duplicate) | `red` (invalid/refused)
  final String outcome;
  final DateTime scannedAt;
  final String attendeeName;
  final String firstCheckedInAt;
  final String message;
  final String codeOrMethod;
  final bool isGuest;
  final bool isClaimWalkIn;

  bool get isGreen => outcome == 'green' || outcome == 'ok';
  bool get isAmber => outcome == 'amber' || outcome == 'already_checked_in';
  bool get isRed => !isGreen && !isAmber;

  factory CheckInScanEntry.fromRpcJson(
    Map<String, dynamic> json, {
    String codeOrMethod = '',
    DateTime? now,
  }) {
    final rawResult = readString(json, 'result', snake: 'outcome');
    final normalized = switch (rawResult) {
      'green' || 'ok' => 'green',
      'amber' || 'already_checked_in' => 'amber',
      _ => 'red',
    };
    return CheckInScanEntry(
      outcome: normalized,
      scannedAt: now ?? DateTime.now(),
      attendeeName: readString(json, 'name', snake: 'attendee_name'),
      firstCheckedInAt:
          readString(json, 'firstAt', snake: 'first_at').isNotEmpty
              ? readString(json, 'firstAt', snake: 'first_at')
              : readString(
                  json,
                  'firstCheckedInAt',
                  snake: 'first_checked_in_at',
                ),
      message: readString(json, 'message'),
      codeOrMethod: codeOrMethod,
      isGuest: readBool(json, 'guest'),
      isClaimWalkIn: readBool(json, 'claim'),
    );
  }
}

@immutable
class CheckInHeadcountState {
  const CheckInHeadcountState({
    this.sessionId = '',
    this.checkedIn = 0,
    this.expected = 0,
    this.sessions = const [],
  });

  final String sessionId;
  final int checkedIn;
  final int expected;
  final List<EventSessionItem> sessions;

  CheckInHeadcountState copyWith({
    String? sessionId,
    int? checkedIn,
    int? expected,
    List<EventSessionItem>? sessions,
  }) {
    return CheckInHeadcountState(
      sessionId: sessionId ?? this.sessionId,
      checkedIn: checkedIn ?? this.checkedIn,
      expected: expected ?? this.expected,
      sessions: sessions ?? this.sessions,
    );
  }

  factory CheckInHeadcountState.fromJson(Map<String, dynamic> json) {
    final expectedVal = readInt(json, 'expected');
    final regFallback = readInt(json, 'registered');
    return CheckInHeadcountState(
      sessionId: readString(json, 'sessionId', snake: 'session_id'),
      checkedIn: readInt(json, 'checkedIn', snake: 'checked_in'),
      expected: expectedVal > 0 ? expectedVal : regFallback,
      sessions: readMapList(json, 'sessions')
          .map(EventSessionItem.fromJson)
          .toList(),
    );
  }
}

@immutable
class CheckInSearchRow {
  const CheckInSearchRow({
    this.userId = '',
    required this.name,
    this.username = '',
    this.email = '',
    this.status = '',
    this.checkedIn = false,
    this.isGuest = false,
  });

  final String userId;
  final String name;
  final String username;
  final String email;
  final String status;
  final bool checkedIn;
  final bool isGuest;

  factory CheckInSearchRow.fromJson(Map<String, dynamic> json) {
    return CheckInSearchRow(
      userId: readString(json, 'userId', snake: 'user_id'),
      name: readString(json, 'name'),
      username: readString(json, 'username'),
      email: readString(json, 'email'),
      status: readString(json, 'status'),
      checkedIn: readBool(json, 'checkedIn', snake: 'checked_in'),
      isGuest: readBool(json, 'guest'),
    );
  }
}

// ---------------------------------------------------------------------------
// Date & formatting helpers (zero em-dashes)
// ---------------------------------------------------------------------------

String formatEventDateTime(String iso) {
  if (iso.isEmpty) return 'Time TBA';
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
  const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final wd = weekdays[dt.weekday - 1];
  final mo = months[dt.month - 1];
  final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
  final min = dt.minute.toString().padLeft(2, '0');
  final ampm = dt.hour >= 12 ? 'PM' : 'AM';
  return '$wd, $mo ${dt.day} · $hour12:$min $ampm';
}

String formatShortTime(String iso) {
  final dt = DateTime.tryParse(iso)?.toLocal();
  if (dt == null) return iso;
  final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
  final min = dt.minute.toString().padLeft(2, '0');
  final ampm = dt.hour >= 12 ? 'PM' : 'AM';
  return '$hour12:$min $ampm';
}
