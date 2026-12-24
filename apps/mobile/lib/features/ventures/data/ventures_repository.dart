import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/feed_models.dart';
import '../../../core/models/json_helpers.dart';
import '../../../core/models/openings_models.dart';
import '../../../core/network/api_config.dart';
import '../../../core/network/skilient_rpc_client.dart';
import '../../../core/providers.dart';
import 'ventures_models.dart';

final venturesRepositoryProvider = Provider<VenturesRepository>((ref) {
  return VenturesRepository(
    rpc: ref.watch(rpcClientProvider),
    config: ref.watch(apiConfigProvider),
  );
});

/// Real RPC repository for Skilient's Ventures & Proof-of-Work feature.
/// Every service/method name and lowerCamelCase JSON field matches
/// `packages/contracts/proto/skilient/work/v1/work.proto` and `mobile-gateway.ts`.
class VenturesRepository {
  VenturesRepository({
    required this.rpc,
    required this.config,
  });

  final SkilientRpcClient rpc;
  final ApiConfig config;

  // ---------------------------------------------------------------------------
  // Shared hydration helpers
  // ---------------------------------------------------------------------------

  Future<Map<String, PersonCard>> _fetchProfileCards(
    Iterable<String> userIds,
  ) async {
    final ids = userIds.where((id) => id.isNotEmpty).toSet().toList();
    if (ids.isEmpty) return const {};
    try {
      final res = await rpc.query('people', 'ProfileCards', {'userIds': ids});
      final users = readMapList(res, 'users');
      final map = <String, PersonCard>{};
      for (final raw in users) {
        final card = PersonCard.fromJson(raw);
        if (card.userId.isNotEmpty) {
          map[card.userId] = card;
        }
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
      final res = await rpc.query('ranking', 'TiersFor', {'userIds': ids});
      final tiers = readMapList(res, 'tiers');
      final map = <String, String>{};
      for (final raw in tiers) {
        final uid = readString(raw, 'userId', snake: 'user_id');
        final tier = readString(raw, 'tier');
        if (uid.isNotEmpty && tier.isNotEmpty) {
          map[uid] = tier;
        }
      }
      return map;
    } catch (_) {
      return const {};
    }
  }

  Future<List<SkillOption>> fetchSkillCatalogue({
    List<String> skillIds = const [],
  }) async {
    try {
      final res = await rpc.query(
        'work',
        'SkillCatalogue',
        skillIds.isEmpty ? const {} : {'skillIds': skillIds},
      );
      return readMapList(res, 'skills')
          .map(SkillOption.fromJson)
          .where((s) => s.id.isNotEmpty)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<Map<String, String>> _fetchUniversityNames(
    Iterable<String> universityIds,
  ) async {
    final needed = universityIds.where((id) => id.isNotEmpty).toSet();
    if (needed.isEmpty) return const {};
    try {
      final res = await rpc.publicCall('people', 'ListUniversities', const {});
      final list = readMapList(res, 'universities');
      final map = <String, String>{};
      for (final raw in list) {
        final id = readString(raw, 'id');
        final name = readString(raw, 'name');
        if (needed.contains(id) && name.isNotEmpty) {
          map[id] = name;
        }
      }
      return map;
    } catch (_) {
      return const {};
    }
  }

  Future<Map<String, Map<String, dynamic>>> _fetchVentureCards({
    required String viewerId,
    required List<String> ventureIds,
  }) async {
    final ids = ventureIds.where((id) => id.isNotEmpty).toSet().toList();
    if (ids.isEmpty) return const {};
    try {
      final res = await rpc.query('work', 'VentureCards', {
        'viewerId': viewerId,
        'ventureIds': ids,
      });
      final cards = readMapList(res, 'cards');
      final out = <String, Map<String, dynamic>>{};
      for (final card in cards) {
        final id = readString(card, 'id');
        if (id.isNotEmpty) out[id] = card;
      }
      return out;
    } catch (_) {
      return const {};
    }
  }

  // ---------------------------------------------------------------------------
  // Hub: My Ventures & Discover
  // ---------------------------------------------------------------------------

  Future<List<VentureCardItem>> fetchMyVentures(String currentUserId) async {
    if (currentUserId.isEmpty) return const [];
    final results = await Future.wait([
      rpc.query('work', 'ProfileVentures', {'userId': currentUserId}),
      rpc
          .query('work', 'ContributionSummary', {'userId': currentUserId})
          .catchError((_) => const <String, dynamic>{}),
    ]);

    final rawVentures = readMapList(results[0], 'ventures');
    if (rawVentures.isEmpty) return const [];

    final proofByVenture = <String, ({int entries, int verified})>{};
    for (final item in readMapList(results[1], 'ventures')) {
      final vid = readString(item, 'ventureId', snake: 'venture_id');
      if (vid.isNotEmpty) {
        proofByVenture[vid] = (
          entries: readInt(item, 'entries'),
          verified: readInt(item, 'verified'),
        );
      }
    }

    final ventureIds = rawVentures
        .map((v) => readString(v, 'id'))
        .where((id) => id.isNotEmpty)
        .toList();

    final cardsMap = await _fetchVentureCards(
      viewerId: currentUserId,
      ventureIds: ventureIds,
    );

    final memberUserIds = <String>{};
    for (final card in cardsMap.values) {
      for (final m in readMapList(card, 'team')) {
        final uid = readString(m, 'userId', snake: 'user_id');
        if (uid.isNotEmpty) memberUserIds.add(uid);
      }
    }
    final profiles = await _fetchProfileCards(memberUserIds);

    return rawVentures.map((raw) {
      final id = readString(raw, 'id');
      final card = cardsMap[id];
      final proof = proofByVenture[id];

      final roles = card != null ? readMapList(card, 'roles') : const [];
      final openSlots = roles.fold<int>(
        0,
        (sum, r) => sum + readInt(r, 'open'),
      );

      final teamList = card != null ? readMapList(card, 'team') : const [];
      final avatars = teamList.take(4).map((m) {
        final uid = readString(m, 'userId', snake: 'user_id');
        final visible = readBool(
          m,
          'profileVisible',
          snake: 'profile_visible',
          fallback: true,
        );
        final profile = profiles[uid];
        return VentureAvatarChip(
          userId: uid,
          name: profile?.fullName.isNotEmpty == true
              ? profile!.fullName
              : 'Member',
          avatarUrl: visible
              ? config.resolveMediaUrl(profile?.avatarPath, bucket: 'avatars')
              : null,
        );
      }).toList();

      return VentureCardItem(
        id: id,
        type: readString(raw, 'type', fallback: 'project'),
        title: readString(raw, 'title'),
        status: readString(raw, 'status', fallback: 'recruiting'),
        visibility: card != null
            ? readString(card, 'visibility', fallback: 'public')
            : 'public',
        memberCount: card != null
            ? readInt(card, 'members', fallback: avatars.length)
            : 1,
        teamSize: card != null
            ? readInt(card, 'teamSize', snake: 'team_size', fallback: 4)
            : 4,
        openSlots: openSlots,
        verifiedProofCount: proof?.verified ?? 0,
        totalContributionsCount: proof?.entries ?? 0,
        teamAvatars: avatars,
        teamRole: readString(raw, 'teamRole', snake: 'team_role'),
        isOwner: readBool(raw, 'isOwner', snake: 'is_owner'),
        isMember: true,
        createdAt: readString(raw, 'joinedAt', snake: 'joined_at'),
      );
    }).toList();
  }

  Future<List<VentureCardItem>> browseVentures({
    String viewerId = '',
    String type = '',
    String status = '',
    bool openRoles = false,
    bool myUniversity = false,
    String before = '',
    int limit = 20,
  }) async {
    final res = await rpc.query('work', 'BrowseVentures', {
      'type': type,
      'status': status,
      'openRoles': openRoles,
      'myUniversity': myUniversity,
      'before': before,
      'limit': limit,
    });

    final rawList = readMapList(res, 'ventures');
    if (rawList.isEmpty) return const [];

    final ventureIds = rawList
        .map((v) => readString(v, 'id'))
        .where((id) => id.isNotEmpty)
        .toList();
    final ownerIds = rawList
        .map((v) => readString(v, 'ownerId', snake: 'owner_id'))
        .where((id) => id.isNotEmpty)
        .toSet();
    final skillIds = rawList
        .expand((v) => readStringList(v, 'skillIds', snake: 'skill_ids'))
        .toSet()
        .toList();
    final uniIds = rawList
        .map((v) => readString(v, 'universityId', snake: 'university_id'))
        .where((id) => id.isNotEmpty)
        .toSet();

    final hydration = await Future.wait([
      _fetchVentureCards(viewerId: viewerId, ventureIds: ventureIds),
      fetchSkillCatalogue(skillIds: skillIds),
      _fetchUniversityNames(uniIds),
    ]);

    final cardsMap = hydration[0] as Map<String, Map<String, dynamic>>;
    final skillsList = hydration[1] as List<SkillOption>;
    final uniMap = hydration[2] as Map<String, String>;
    final skillMap = {for (final s in skillsList) s.id: s.name};

    final allUserIds = <String>{...ownerIds};
    for (final card in cardsMap.values) {
      for (final m in readMapList(card, 'team')) {
        final uid = readString(m, 'userId', snake: 'user_id');
        if (uid.isNotEmpty) allUserIds.add(uid);
      }
    }
    final profiles = await _fetchProfileCards(allUserIds);

    return rawList.map((raw) {
      final id = readString(raw, 'id');
      final ownerId = readString(raw, 'ownerId', snake: 'owner_id');
      final uniId = readString(raw, 'universityId', snake: 'university_id');
      final ownerProfile = profiles[ownerId];
      final card = cardsMap[id];

      final rawSkills = readStringList(raw, 'skillIds', snake: 'skill_ids');
      final resolvedSkills = rawSkills
          .map((sid) => skillMap[sid] ?? sid)
          .where((s) => s.isNotEmpty)
          .toList();

      final teamList = card != null ? readMapList(card, 'team') : const [];
      final avatars = teamList.isNotEmpty
          ? teamList.take(4).map((m) {
              final uid = readString(m, 'userId', snake: 'user_id');
              final visible = readBool(
                m,
                'profileVisible',
                snake: 'profile_visible',
                fallback: true,
              );
              final p = profiles[uid];
              return VentureAvatarChip(
                userId: uid,
                name: p?.fullName.isNotEmpty == true ? p!.fullName : 'Member',
                avatarUrl: visible
                    ? config.resolveMediaUrl(p?.avatarPath, bucket: 'avatars')
                    : null,
              );
            }).toList()
          : (ownerProfile != null
              ? [
                  VentureAvatarChip(
                    userId: ownerId,
                    name: ownerProfile.fullName,
                    avatarUrl: config.resolveMediaUrl(
                      ownerProfile.avatarPath,
                      bucket: 'avatars',
                    ),
                  ),
                ]
              : const <VentureAvatarChip>[]);

      return VentureCardItem(
        id: id,
        type: readString(raw, 'type', fallback: 'project'),
        title: readString(raw, 'title'),
        summary: readString(raw, 'summary'),
        status: readString(raw, 'status', fallback: 'recruiting'),
        visibility: readString(raw, 'visibility', fallback: 'public'),
        stage: readString(raw, 'stage'),
        ownerId: ownerId,
        ownerName: ownerProfile?.fullName ?? 'Skilient student',
        ownerUsername: ownerProfile?.username ?? '',
        universityName: uniMap[uniId] ?? ownerProfile?.universityName ?? '',
        memberCount: readInt(raw, 'members', fallback: 1),
        teamSize: readInt(raw, 'teamSize', snake: 'team_size', fallback: 4),
        openSlots: readInt(raw, 'openSlots', snake: 'open_slots'),
        skillNames: resolvedSkills,
        teamAvatars: avatars,
        isMember: card != null
            ? readBool(card, 'isMember', snake: 'is_member')
            : false,
        createdAt: readString(raw, 'createdAt', snake: 'created_at'),
      );
    }).toList();
  }

  // ---------------------------------------------------------------------------
  // Create Venture & Idea Prefill
  // ---------------------------------------------------------------------------

  Future<List<OwnerRepoItem>> fetchOwnerRepos() async {
    try {
      final res = await rpc.query('work', 'OwnerRepos', const {});
      final repos = readMapList(res, 'repos')
          .map(OwnerRepoItem.fromJson)
          .where((r) => r.repoId.isNotEmpty && r.fullName.isNotEmpty)
          .toList();
      repos.sort((a, b) => a.fullName.compareTo(b.fullName));
      return repos;
    } catch (_) {
      return const [];
    }
  }

  Future<IdeaPrefillData?> fetchIdeaPrefill(String ideaId) async {
    if (ideaId.trim().isEmpty) return null;
    try {
      final res = await rpc.query('work', 'GetIdea', {'ideaId': ideaId});
      final idea = readMap(res, 'idea');
      if (idea == null) return null;
      final authorId = readString(idea, 'authorId', snake: 'author_id');
      final cards = await _fetchProfileCards([authorId]);
      final status = readString(idea, 'status', fallback: 'open');
      return IdeaPrefillData(
        ideaId: readString(idea, 'id', fallback: ideaId),
        title: readString(idea, 'title'),
        problem: readString(idea, 'problem'),
        skillIds: readStringList(idea, 'skillIds', snake: 'skill_ids'),
        teamSize: readInt(idea, 'teamSize', snake: 'team_size', fallback: 4)
            .clamp(2, VentureLabels.maxMembers),
        link: readString(idea, 'link'),
        authorName: cards[authorId]?.fullName ?? '',
        isOpen: status == 'open',
      );
    } catch (_) {
      return null;
    }
  }

  Future<String> createVenture({
    required String type,
    required String title,
    required String description,
    required String visibility,
    String stage = '',
    String pitchUrl = '',
    String affiliation = '',
    List<String> skillIds = const [],
    int teamSize = 4,
    List<RoleDraft> roles = const [],
    List<String> questions = const [],
    String ideaId = '',
    String? linkRepoId,
    String? externalRepoUrl,
  }) async {
    final res = await rpc.mutate('work', 'CreateVenture', {
      'type': type,
      'title': title.trim(),
      'description': description.trim(),
      'visibility': visibility,
      'stage': stage,
      'pitchUrl': pitchUrl.trim(),
      'affiliation': affiliation.trim(),
      'skillIds': skillIds,
      'teamSize': teamSize,
      'roles': roles.map((r) => r.toRpcJson()).toList(),
      'questions': questions
          .map((q) => q.trim())
          .where((q) => q.isNotEmpty)
          .toList(),
      'ideaId': ideaId.trim(),
    });

    final ventureId = readString(res, 'ventureId', snake: 'venture_id');
    if (ventureId.isEmpty) {
      return '';
    }

    // Best-effort link GitHub repository or save external repository URL as deliverable.
    if (linkRepoId != null && linkRepoId.isNotEmpty && linkRepoId != '0') {
      try {
        await linkVentureRepo(ventureId, linkRepoId);
      } catch (_) {}
    } else if (externalRepoUrl != null &&
        externalRepoUrl.trim().startsWith('https://')) {
      try {
        await addDeliverable(
          ventureId: ventureId,
          label: 'Repository',
          url: externalRepoUrl.trim(),
        );
      } catch (_) {}
    }

    return ventureId;
  }

  // ---------------------------------------------------------------------------
  // Requests Inbox
  // ---------------------------------------------------------------------------

  Future<RequestsInboxData> fetchRequests(String currentUserId) async {
    final res = await rpc.query('work', 'MyRequests', const {});
    final rawApps = readMapList(res, 'applications');
    final rawInvites = readMapList(res, 'invites');

    final userIds = <String>{};
    for (final a in rawApps) {
      final cid = readString(a, 'candidateId', snake: 'candidate_id');
      final oid = readString(a, 'ownerId', snake: 'owner_id');
      if (cid.isNotEmpty) userIds.add(cid);
      if (oid.isNotEmpty) userIds.add(oid);
    }
    for (final inv in rawInvites) {
      final inviterId = readString(inv, 'inviterId', snake: 'inviter_id');
      if (inviterId.isNotEmpty) userIds.add(inviterId);
    }
    final profiles = await _fetchProfileCards(userIds);

    final incoming = <RequestApplication>[];
    final sent = <RequestApplication>[];

    for (final raw in rawApps) {
      final candidateId = readString(raw, 'candidateId', snake: 'candidate_id');
      final ownerId = readString(raw, 'ownerId', snake: 'owner_id');
      final isSent = readBool(
        raw,
        'sent',
        fallback: currentUserId.isNotEmpty && candidateId == currentUserId,
      );
      final otherId = isSent ? ownerId : candidateId;
      final otherProfile = profiles[otherId];

      final messages = readMapList(raw, 'messages').map((m) {
        final senderId = readString(m, 'senderId', snake: 'sender_id');
        return ApplicationThreadMessage(
          id: readString(m, 'id'),
          senderId: senderId,
          body: readString(m, 'body'),
          createdAt: readString(m, 'createdAt', snake: 'created_at'),
          isMine: currentUserId.isNotEmpty && senderId == currentUserId,
        );
      }).toList();

      final app = RequestApplication(
        id: readString(raw, 'id'),
        ventureId: readString(raw, 'ventureId', snake: 'venture_id'),
        ventureTitle: readString(raw, 'ventureTitle', snake: 'venture_title'),
        ventureType: readString(
          raw,
          'ventureType',
          snake: 'venture_type',
          fallback: 'project',
        ),
        roleId: readString(raw, 'roleId', snake: 'role_id'),
        roleTitle: readString(raw, 'roleTitle', snake: 'role_title'),
        candidateId: candidateId,
        ownerId: ownerId,
        status: readString(raw, 'status', fallback: 'pending'),
        message: readString(raw, 'message'),
        answers: ApplicationAnswer.parseJsonList(
          readString(raw, 'answersJson', snake: 'answers_json'),
        ),
        createdAt: readString(raw, 'createdAt', snake: 'created_at'),
        decidedAt: readString(raw, 'decidedAt', snake: 'decided_at'),
        messages: messages,
        sent: isSent,
        otherName: otherProfile?.fullName.isNotEmpty == true
            ? otherProfile!.fullName
            : 'Skilient student',
        otherUsername: otherProfile?.username ?? '',
        otherAvatarUrl: config.resolveMediaUrl(
          otherProfile?.avatarPath,
          bucket: 'avatars',
        ),
      );

      if (isSent) {
        sent.add(app);
      } else {
        incoming.add(app);
      }
    }

    int pendingFirst(RequestApplication a, RequestApplication b) =>
        (b.isPending ? 1 : 0) - (a.isPending ? 1 : 0);
    incoming.sort(pendingFirst);
    sent.sort(pendingFirst);

    final invites = rawInvites.map((raw) {
      final inviterId = readString(raw, 'inviterId', snake: 'inviter_id');
      final inviter = profiles[inviterId];
      return RequestInvite(
        id: readString(raw, 'id'),
        ventureId: readString(raw, 'ventureId', snake: 'venture_id'),
        ventureTitle: readString(raw, 'ventureTitle', snake: 'venture_title'),
        ventureType: readString(
          raw,
          'ventureType',
          snake: 'venture_type',
          fallback: 'project',
        ),
        inviterId: inviterId,
        status: readString(raw, 'status', fallback: 'pending'),
        createdAt: readString(raw, 'createdAt', snake: 'created_at'),
        inviterName: inviter?.fullName.isNotEmpty == true
            ? inviter!.fullName
            : 'Venture lead',
      );
    }).toList();

    return RequestsInboxData(
      incoming: incoming,
      sent: sent,
      invites: invites,
    );
  }

  Future<void> decideApplication({
    required String applicationId,
    required bool accept,
    String? declineNote,
  }) async {
    final trimmedNote = declineNote?.trim() ?? '';
    if (!accept && trimmedNote.isNotEmpty) {
      await rpc.mutate('work', 'AddApplicationMessage', {
        'applicationId': applicationId,
        'body': trimmedNote,
      });
    }
    await rpc.mutate('work', 'DecideApplication', {
      'applicationId': applicationId,
      'accept': accept,
    });
  }

  Future<void> withdrawApplication(String applicationId) async {
    await rpc.mutate('work', 'WithdrawApplication', {
      'applicationId': applicationId,
    });
  }

  Future<void> addApplicationMessage({
    required String applicationId,
    required String body,
  }) async {
    await rpc.mutate('work', 'AddApplicationMessage', {
      'applicationId': applicationId,
      'body': body.trim(),
    });
  }

  Future<void> respondInvite({
    required String inviteId,
    required bool accept,
  }) async {
    await rpc.mutate('work', 'RespondInvite', {
      'inviteId': inviteId,
      'accept': accept,
    });
  }

  // ---------------------------------------------------------------------------
  // Venture Detail Workspace
  // ---------------------------------------------------------------------------

  Future<VentureDetailData?> fetchVentureDetail(
    String ventureId,
    String currentUserId,
  ) async {
    final res = await rpc.query('work', 'GetVenture', {'ventureId': ventureId});
    final v = readMap(res, 'venture');
    if (v == null || readString(v, 'id').isEmpty) return null;

    final byLinkOnly = readBool(res, 'byLinkOnly', snake: 'by_link_only');
    final isMember = readBool(res, 'isMember', snake: 'is_member');
    final isOwner = readBool(res, 'isOwner', snake: 'is_owner');
    final status = readString(v, 'status', fallback: 'recruiting');
    final ideaId = readString(v, 'ideaId', snake: 'idea_id');
    final canEndorse =
        isMember && (status == 'in_progress' || status == 'completed');

    final rawTeam = readMapList(res, 'team');
    final rawRoles = readMapList(res, 'roles');
    final rawQuestions = readMapList(res, 'questions');
    final ventureSkillIds = readStringList(v, 'skillIds', snake: 'skill_ids');

    final allSkillIds = <String>{
      ...ventureSkillIds,
      for (final r in rawRoles) ...readStringList(r, 'skillIds', snake: 'skill_ids'),
    };
    final teamUserIds = rawTeam
        .map((m) => readString(m, 'userId', snake: 'user_id'))
        .where((id) => id.isNotEmpty)
        .toList();

    // Parallel hydration of all workspace tabs
    final futures = await Future.wait([
      _fetchProfileCards(teamUserIds),
      _fetchTiers(teamUserIds),
      fetchSkillCatalogue(skillIds: isOwner ? const [] : allSkillIds.toList()),
      byLinkOnly
          ? Future.value(const <String, dynamic>{})
          : rpc
              .query('work', 'Contributions', {'ventureId': ventureId})
              .catchError((_) => const <String, dynamic>{}),
      byLinkOnly
          ? Future.value(const <String, dynamic>{})
          : rpc
              .query('work', 'VerifiedContributors', {'ventureId': ventureId})
              .catchError((_) => const <String, dynamic>{}),
      (!byLinkOnly && isMember)
          ? rpc
              .query('work', 'Deliverables', {'ventureId': ventureId})
              .catchError((_) => const <String, dynamic>{})
          : Future.value(const <String, dynamic>{}),
      byLinkOnly
          ? Future.value(const <String, dynamic>{})
          : rpc
              .query('work', 'VentureUpdates', {'ventureId': ventureId})
              .catchError((_) => const <String, dynamic>{}),
      isMember
          ? rpc
              .query('messaging', 'VentureChat', {'ventureId': ventureId})
              .catchError((_) => const <String, dynamic>{})
          : Future.value(const <String, dynamic>{}),
      canEndorse
          ? rpc
              .query('work', 'EndorseOptions', {'ventureId': ventureId})
              .catchError((_) => const <String, dynamic>{})
          : Future.value(const <String, dynamic>{}),
      isOwner
          ? rpc
              .query('work', 'OwnerInvites', {'ventureId': ventureId})
              .catchError((_) => const <String, dynamic>{})
          : Future.value(const <String, dynamic>{}),
      isOwner
          ? fetchOwnerRepos()
          : Future.value(const <OwnerRepoItem>[]),
      ideaId.isNotEmpty
          ? fetchIdeaPrefill(ideaId)
          : Future.value(null),
    ]);

    final teamProfiles = Map<String, PersonCard>.from(
      futures[0] as Map<String, PersonCard>,
    );
    final tiersMap = futures[1] as Map<String, String>;
    final skillCatalogue = futures[2] as List<SkillOption>;
    final contributionsRes = futures[3] as Map<String, dynamic>;
    final verifiedCountRes = futures[4] as Map<String, dynamic>;
    final deliverablesRes = futures[5] as Map<String, dynamic>;
    final updatesRes = futures[6] as Map<String, dynamic>;
    final chatRes = futures[7] as Map<String, dynamic>;
    final endorseRes = futures[8] as Map<String, dynamic>;
    final ownerInvitesRes = futures[9] as Map<String, dynamic>;
    final ownerRepos = futures[10] as List<OwnerRepoItem>;
    final ideaPrefill = futures[11] as IdeaPrefillData?;

    final rawOwnerInvites = readMapList(ownerInvitesRes, 'invites');
    final extraUserIds = <String>{
      for (final inv in rawOwnerInvites)
        readString(inv, 'inviteeId', snake: 'invitee_id'),
    }..removeWhere(teamProfiles.containsKey);
    if (extraUserIds.isNotEmpty) {
      teamProfiles.addAll(await _fetchProfileCards(extraUserIds));
    }

    final skillMap = {for (final s in skillCatalogue) s.id: s};

    final team = rawTeam.map((raw) {
      final uid = readString(raw, 'userId', snake: 'user_id');
      final profileVisible = readBool(
        raw,
        'profileVisible',
        snake: 'profile_visible',
        fallback: true,
      );
      final card = teamProfiles[uid];
      return VentureTeamMember(
        userId: uid,
        teamRole: readString(
          raw,
          'teamRole',
          snake: 'team_role',
          fallback: 'other',
        ),
        joinedAt: readString(raw, 'joinedAt', snake: 'joined_at'),
        isOwner: readBool(raw, 'isOwner', snake: 'is_owner'),
        profileVisible: profileVisible,
        fullName: card?.fullName.isNotEmpty == true
            ? card!.fullName
            : 'Skilient student',
        username: profileVisible ? (card?.username ?? '') : '',
        avatarUrl: profileVisible
            ? config.resolveMediaUrl(card?.avatarPath, bucket: 'avatars')
            : null,
        tier: tiersMap[uid] ?? '',
      );
    }).toList();
    // Owner first in roster.
    team.sort((a, b) => (b.isOwner ? 1 : 0) - (a.isOwner ? 1 : 0));

    final memberNames = {for (final m in team) m.userId: m.fullName};

    final roles = rawRoles.map((raw) {
      final sIds = readStringList(raw, 'skillIds', snake: 'skill_ids');
      return VentureRoleItem(
        id: readString(raw, 'id'),
        title: readString(raw, 'title'),
        skillIds: sIds,
        skillNames: sIds.map((sid) => skillMap[sid]?.name ?? sid).toList(),
        slots: readInt(raw, 'slots', fallback: 1),
        filled: readInt(raw, 'filled'),
      );
    }).toList();

    final questions = rawQuestions
        .map(VentureQuestionItem.fromJson)
        .toList()
      ..sort((a, b) => a.position.compareTo(b.position));

    final contributions = readMapList(contributionsRes, 'contributions').map((c) {
      final id = readString(c, 'id');
      final uid = readString(c, 'userId', snake: 'user_id');
      final byMember = readBool(
        c,
        'byMember',
        snake: 'by_member',
        fallback: true,
      );
      final sIds = readStringList(c, 'skillIds', snake: 'skill_ids');
      final currentId = readString(c, 'currentId', snake: 'current_id');
      return ContributionEntry(
        id: id,
        currentId: currentId.isNotEmpty ? currentId : id,
        ventureId: readString(
          c,
          'ventureId',
          snake: 'venture_id',
          fallback: ventureId,
        ),
        userId: uid,
        authorName: memberNames[uid] ??
            (byMember ? 'Team member' : 'Former member'),
        kind: readString(c, 'kind', fallback: 'other'),
        description: readString(c, 'description'),
        evidenceUrl: readString(c, 'evidenceUrl', snake: 'evidence_url'),
        hours: readDouble(c, 'hours'),
        source: readString(c, 'source', fallback: 'manual'),
        commitSha: readString(c, 'commitSha', snake: 'commit_sha'),
        createdAt: readString(c, 'createdAt', snake: 'created_at'),
        correctedAt: readString(c, 'correctedAt', snake: 'corrected_at'),
        confirmations: readInt(c, 'confirmations'),
        verified: readBool(c, 'verified'),
        beforeVenture: readBool(c, 'beforeVenture', snake: 'before_venture'),
        skillIds: sIds,
        skillNames: sIds.map((sid) => skillMap[sid]?.name ?? sid).toList(),
        confirmedByMe: readBool(c, 'confirmedByMe', snake: 'confirmed_by_me'),
        byMember: byMember,
      );
    }).toList();

    final deliverables = readMapList(deliverablesRes, 'deliverables').map((d) {
      final addedBy = readString(d, 'addedBy', snake: 'added_by');
      return DeliverableEntry(
        id: readString(d, 'id'),
        label: readString(d, 'label'),
        url: readString(d, 'url'),
        addedBy: addedBy,
        addedByName: memberNames[addedBy] ?? 'Former member',
        createdAt: readString(d, 'createdAt', snake: 'created_at'),
      );
    }).toList();

    final updates = readMapList(updatesRes, 'updates').map((u) {
      final authorId = readString(u, 'authorId', snake: 'author_id');
      final rawMedia = readMapList(u, 'media');
      final media = rawMedia
          .map((m) {
            final item = MediaItem.fromJson(m);
            final resolvedUrl = config.resolveMediaUrl(
              item.path,
              bucket: 'post-media',
            );
            return MediaItem(
              path: resolvedUrl ?? item.path,
              width: item.width,
              height: item.height,
            );
          })
          .where((m) => m.path.isNotEmpty)
          .toList();
      final canDelete = readBool(
        u,
        'canDelete',
        snake: 'can_delete',
        fallback: isOwner ||
            (currentUserId.isNotEmpty && authorId == currentUserId),
      );
      return UpdateEntry(
        id: readString(u, 'id'),
        ventureId: readString(
          u,
          'ventureId',
          snake: 'venture_id',
          fallback: ventureId,
        ),
        authorId: authorId,
        authorName: memberNames[authorId] ?? 'Former member',
        body: readString(u, 'body'),
        media: media,
        createdAt: readString(u, 'createdAt', snake: 'created_at'),
        canDelete: canDelete,
      );
    }).toList();

    final ownerInvites = rawOwnerInvites.map((inv) {
      final inviteeId = readString(inv, 'inviteeId', snake: 'invitee_id');
      final card = teamProfiles[inviteeId];
      return OwnerPendingInvite(
        id: readString(inv, 'id'),
        inviteeId: inviteeId,
        name: card?.fullName.isNotEmpty == true
            ? card!.fullName
            : 'Invited student',
        username: card?.username ?? '',
        createdAt: readString(inv, 'createdAt', snake: 'created_at'),
      );
    }).toList();

    final endorseOptions =
        canEndorse ? _parseEndorseOptions(endorseRes, teamProfiles) : null;

    final ventureSkills = ventureSkillIds
        .map((sid) => skillMap[sid] ?? SkillOption(id: sid, name: sid))
        .toList();

    return VentureDetailData(
      id: readString(v, 'id'),
      type: readString(v, 'type', fallback: 'project'),
      title: readString(v, 'title'),
      description: readString(v, 'description'),
      status: status,
      visibility: readString(v, 'visibility', fallback: 'public'),
      stage: readString(v, 'stage'),
      pitchUrl: readString(v, 'pitchUrl', snake: 'pitch_url'),
      affiliation: readString(v, 'affiliation'),
      universityId: readString(v, 'universityId', snake: 'university_id'),
      teamSize: readInt(v, 'teamSize', snake: 'team_size', fallback: 4),
      ownerId: readString(v, 'ownerId', snake: 'owner_id'),
      repoFullName: readString(v, 'repoFullName', snake: 'repo_full_name'),
      repoId: readString(v, 'repoId', snake: 'repo_id', fallback: '0'),
      createdAt: readString(v, 'createdAt', snake: 'created_at'),
      completedAt: readString(v, 'completedAt', snake: 'completed_at'),
      abandonedAt: readString(v, 'abandonedAt', snake: 'abandoned_at'),
      ideaId: ideaId,
      ideaTitle: ideaPrefill?.title ?? '',
      ideaAuthorName: ideaPrefill?.authorName ?? '',
      skills: ventureSkills,
      byLinkOnly: byLinkOnly,
      team: team,
      roles: roles,
      questions: questions,
      memberCount: readInt(res, 'members', fallback: team.length),
      followerCount: readInt(res, 'followers'),
      deliverablesCount:
          readInt(res, 'deliverables', fallback: deliverables.length),
      updatesCount: readInt(res, 'updates', fallback: updates.length),
      isMember: isMember,
      isOwner: isOwner,
      following: readBool(res, 'following'),
      pendingApplicationId: readString(
        res,
        'pendingApplicationId',
        snake: 'pending_application_id',
      ),
      pendingInviteId: readString(
        res,
        'pendingInviteId',
        snake: 'pending_invite_id',
      ),
      viewerUniversityId: readString(
        res,
        'viewerUniversityId',
        snake: 'viewer_university_id',
      ),
      contributions: contributions,
      verifiedContributorsCount: readInt(verifiedCountRes, 'count'),
      deliverables: deliverables,
      updates: updates,
      chatThreadId: readString(chatRes, 'threadId', snake: 'thread_id'),
      endorseOptions: endorseOptions,
      ownerInvites: ownerInvites,
      ownerRepos: ownerRepos,
      skillCatalogue: skillCatalogue,
    );
  }

  EndorseOptionsData? _parseEndorseOptions(
    Map<String, dynamic> res,
    Map<String, PersonCard> profiles,
  ) {
    if (res.isEmpty) return null;
    final monthLeft = readInt(res, 'monthLeft', snake: 'month_left');
    final rawJson = readString(res, 'teammatesJson', snake: 'teammates_json');
    final teammates = <EndorseTeammateOption>[];
    if (rawJson.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(rawJson);
        if (decoded is List) {
          for (final item in decoded.whereType<Map>()) {
            final map = Map<String, dynamic>.from(item);
            final uid = readString(map, 'userId', snake: 'user_id');
            final visible = readBool(
              map,
              'profileVisible',
              snake: 'profile_visible',
              fallback: true,
            );
            final card = profiles[uid];
            teammates.add(
              EndorseTeammateOption(
                userId: uid,
                name: card?.fullName.isNotEmpty == true
                    ? card!.fullName
                    : 'Teammate',
                avatarUrl: visible
                    ? config.resolveMediaUrl(
                        card?.avatarPath,
                        bucket: 'avatars',
                      )
                    : null,
                profileVisible: visible,
                skills: readMapList(map, 'skills')
                    .map(EndorseSkillOption.fromJson)
                    .toList(),
                given: readStringList(map, 'given'),
                evidence: readMapList(map, 'evidence')
                    .map(EndorseEvidenceOption.fromJson)
                    .toList(),
              ),
            );
          }
        }
      } catch (_) {}
    }
    return EndorseOptionsData(monthLeft: monthLeft, teammates: teammates);
  }

  // ---------------------------------------------------------------------------
  // Workspace Actions & Mutations
  // ---------------------------------------------------------------------------

  Future<String> fetchVentureChatThreadId(String ventureId) async {
    final res = await rpc.query('messaging', 'VentureChat', {
      'ventureId': ventureId,
    });
    return readString(res, 'threadId', snake: 'thread_id');
  }

  Future<bool> followVenture({
    required String ventureId,
    required bool follow,
  }) async {
    final res = await rpc.mutate('work', 'FollowVenture', {
      'ventureId': ventureId,
      'follow': follow,
    });
    return readBool(res, 'following', fallback: follow);
  }

  Future<String> applyToVenture({
    required String ventureId,
    String roleId = '',
    required String message,
    List<String> answers = const [],
  }) async {
    final res = await rpc.mutate('work', 'ApplyToVenture', {
      'ventureId': ventureId,
      'roleId': roleId,
      'message': message.trim(),
      'answers': answers.map((a) => a.trim()).toList(),
    });
    return readString(res, 'applicationId', snake: 'application_id');
  }

  Future<String> logContribution({
    required String ventureId,
    required String kind,
    required String description,
    String evidenceUrl = '',
    double hours = 0,
    List<String> skillIds = const [],
  }) async {
    final res = await rpc.mutate('work', 'LogContribution', {
      'ventureId': ventureId,
      'kind': kind,
      'description': description.trim(),
      'evidenceUrl': evidenceUrl.trim(),
      'hours': hours,
      'skillIds': skillIds,
    });
    return readString(res, 'contributionId', snake: 'contribution_id');
  }

  Future<String> correctContribution({
    required String originalId,
    required String kind,
    required String description,
    String evidenceUrl = '',
    double hours = 0,
    List<String> skillIds = const [],
  }) async {
    final res = await rpc.mutate('work', 'CorrectContribution', {
      'originalId': originalId,
      'kind': kind,
      'description': description.trim(),
      'evidenceUrl': evidenceUrl.trim(),
      'hours': hours,
      'skillIds': skillIds,
    });
    return readString(res, 'contributionId', snake: 'contribution_id');
  }

  Future<bool> confirmContribution(String contributionId) async {
    final res = await rpc.mutate('work', 'ConfirmContribution', {
      'contributionId': contributionId,
    });
    return readBool(res, 'confirmed', fallback: true);
  }

  /// Flags/disputes an inaccurate contribution entry through Trust review
  /// (`trust/SubmitReport` on targetType `venture`).
  Future<void> disputeContribution({
    required String ventureId,
    required String contributionId,
    required String reason,
  }) async {
    await rpc.mutate('trust', 'SubmitReport', {
      'targetType': 'venture',
      'targetId': ventureId,
      'reason': 'misinformation',
      'detail': 'Disputed contribution $contributionId: ${reason.trim()}',
    });
  }

  Future<int> endorseTeammate({
    required String endorseeId,
    required String ventureId,
    required List<({String skillId, String evidenceId})> items,
    String note = '',
  }) async {
    final res = await rpc.mutate('work', 'Endorse', {
      'endorseeId': endorseeId,
      'ventureId': ventureId,
      'items': items
          .map(
            (i) => {
              'skillId': i.skillId,
              'evidenceId': i.evidenceId,
            },
          )
          .toList(),
      'note': note.trim(),
    });
    return readInt(res, 'given', fallback: items.length);
  }

  Future<String> addDeliverable({
    required String ventureId,
    required String label,
    required String url,
  }) async {
    final res = await rpc.mutate('work', 'AddVentureDeliverable', {
      'ventureId': ventureId,
      'label': label.trim(),
      'url': url.trim(),
    });
    return readString(res, 'deliverableId', snake: 'deliverable_id');
  }

  Future<void> removeDeliverable(String deliverableId) async {
    await rpc.mutate('work', 'RemoveVentureDeliverable', {
      'deliverableId': deliverableId,
    });
  }

  Future<String> postUpdate({
    required String ventureId,
    required String body,
    List<MediaItem> media = const [],
  }) async {
    final res = await rpc.mutate('work', 'PostVentureUpdate', {
      'ventureId': ventureId,
      'body': body.trim(),
      'media': media.map((m) => m.toJson()).toList(),
    });
    return readString(res, 'updateId', snake: 'update_id');
  }

  Future<void> deleteUpdate(String updateId) async {
    await rpc.mutate('work', 'DeleteVentureUpdate', {
      'updateId': updateId,
    });
  }

  // ---------------------------------------------------------------------------
  // Manage & Team Administration
  // ---------------------------------------------------------------------------

  Future<void> updateVenture({
    required String ventureId,
    required String title,
    required String description,
    required String visibility,
    String stage = '',
    String pitchUrl = '',
    String affiliation = '',
    List<String> skillIds = const [],
    required int teamSize,
  }) async {
    await rpc.mutate('work', 'UpdateVenture', {
      'ventureId': ventureId,
      'title': title.trim(),
      'description': description.trim(),
      'visibility': visibility,
      'stage': stage,
      'pitchUrl': pitchUrl.trim(),
      'affiliation': affiliation.trim(),
      'setSkillIds': true,
      'skillIds': skillIds,
      'teamSize': teamSize,
    });
  }

  Future<void> transitionVenture({
    required String ventureId,
    required String to,
  }) async {
    await rpc.mutate('work', 'TransitionVenture', {
      'ventureId': ventureId,
      'to': to,
    });
  }

  Future<String> saveVentureRole({
    required String ventureId,
    String roleId = '',
    required String title,
    List<String> skillIds = const [],
    int slots = 1,
  }) async {
    final res = await rpc.mutate('work', 'SaveVentureRole', {
      'ventureId': ventureId,
      'roleId': roleId,
      'title': title.trim(),
      'skillIds': skillIds,
      'slots': slots,
    });
    return readString(res, 'roleId', snake: 'role_id');
  }

  Future<void> deleteVentureRole({
    required String ventureId,
    required String roleId,
  }) async {
    await rpc.mutate('work', 'DeleteVentureRole', {
      'ventureId': ventureId,
      'roleId': roleId,
    });
  }

  Future<void> setVentureQuestions({
    required String ventureId,
    required List<String> questions,
  }) async {
    await rpc.mutate('work', 'SetVentureQuestions', {
      'ventureId': ventureId,
      'questions': questions
          .map((q) => q.trim())
          .where((q) => q.isNotEmpty)
          .toList(),
    });
  }

  Future<String> inviteToVenture({
    required String ventureId,
    required String username,
  }) async {
    final clean = username.trim().toLowerCase().replaceFirst(RegExp(r'^@'), '');
    final res = await rpc.mutate('work', 'InviteToVenture', {
      'ventureId': ventureId,
      'username': clean,
    });
    return readString(res, 'inviteId', snake: 'invite_id');
  }

  Future<void> revokeInvite(String inviteId) async {
    await rpc.mutate('work', 'RevokeInvite', {'inviteId': inviteId});
  }

  Future<void> setMemberRole({
    required String ventureId,
    required String memberId,
    required String teamRole,
  }) async {
    await rpc.mutate('work', 'SetMemberRole', {
      'ventureId': ventureId,
      'memberId': memberId,
      'teamRole': teamRole,
    });
  }

  Future<void> removeMember({
    required String ventureId,
    required String memberId,
  }) async {
    await rpc.mutate('work', 'RemoveVentureMember', {
      'ventureId': ventureId,
      'memberId': memberId,
    });
  }

  Future<void> transferOwnership({
    required String ventureId,
    required String memberId,
  }) async {
    await rpc.mutate('work', 'TransferVentureOwnership', {
      'ventureId': ventureId,
      'memberId': memberId,
    });
  }

  Future<void> leaveVenture(String ventureId) async {
    await rpc.mutate('work', 'LeaveVenture', {'ventureId': ventureId});
  }

  Future<void> linkVentureRepo(String ventureId, String repoId) async {
    await rpc.mutate('work', 'LinkVentureRepo', {
      'ventureId': ventureId,
      'repoId': repoId.isEmpty ? '0' : repoId,
    });
  }
}
