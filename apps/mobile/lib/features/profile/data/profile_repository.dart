import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/models/auth_models.dart';
import '../../../core/models/json_helpers.dart';
import '../../../core/models/profile_models.dart';
import '../../../core/network/api_config.dart';
import '../../../core/network/media_uploader.dart';
import '../../../core/network/pdf_downloader.dart';
import '../../../core/network/skilient_exception.dart';
import '../../../core/network/skilient_rpc_client.dart';
import '../../../core/providers.dart';
import '../../../core/storage/offline_cache.dart';
import 'profile_models.dart';

/// Picked file payload abstracted so widget tests can supply files without platform channels.
class PickedUploadFile {
  const PickedUploadFile({
    required this.name,
    required this.bytes,
    required this.isPdf,
  });

  final String name;
  final Uint8List bytes;
  final bool isPdf;
}

typedef ShareFileFn = Future<void> Function({
  required String filePath,
  String? subject,
  String? text,
});

typedef ShareTextFn = Future<void> Function({
  required String text,
  String? subject,
});

typedef PickCredentialFileFn = Future<PickedUploadFile?> Function();

final profileShareFileProvider = Provider<ShareFileFn>((ref) {
  return ({required String filePath, String? subject, String? text}) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(filePath)],
        subject: subject,
        text: text,
      ),
    );
  };
});

final profileShareTextProvider = Provider<ShareTextFn>((ref) {
  return ({required String text, String? subject}) async {
    await SharePlus.instance.share(
      ShareParams(text: text, subject: subject),
    );
  };
});

final profilePickCredentialFileProvider = Provider<PickCredentialFileFn>((ref) {
  return () async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'webp', 'png', 'jpg', 'jpeg'],
      withData: true,
    );
    final file = result?.files.firstOrNull;
    if (file == null || file.bytes == null) return null;
    final lower = file.name.toLowerCase();
    return PickedUploadFile(
      name: file.name,
      bytes: file.bytes!,
      isPdf: lower.endsWith('.pdf'),
    );
  };
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(
    rpc: ref.watch(rpcClientProvider),
    offlineCache: ref.watch(offlineCacheProvider),
    mediaUploader: ref.watch(mediaUploaderProvider),
    pdfDownloader: ref.watch(pdfDownloaderProvider),
    apiConfig: ref.watch(apiConfigProvider),
  );
});

/// Central RPC & offline-cache repository for Me Hub, Profile, Skills, Record,
/// Credentials, Score, Verified CV, Verification Checker, Friends, Notifications,
/// Settings, Security, Chat prefs, GitHub, Feedback, and Appeals.
class ProfileRepository {
  ProfileRepository({
    required this.rpc,
    required this.offlineCache,
    required this.mediaUploader,
    required this.pdfDownloader,
    required this.apiConfig,
  });

  final SkilientRpcClient rpc;
  final OfflineCache offlineCache;
  final MediaUploader mediaUploader;
  final PdfDownloader pdfDownloader;
  final ApiConfig apiConfig;

  /// Resolves an avatar or cover path to a public CDN URL.
  String? resolveAvatarUrl(String path) =>
      apiConfig.resolveMediaUrl(path, bucket: 'avatars');

  // -------------------------------------------------------------------------
  // Tiers & Profiles
  // -------------------------------------------------------------------------

  Future<Map<String, String>> fetchTiers(List<String> userIds) async {
    final clean = userIds.where((id) => id.isNotEmpty).toSet().toList();
    if (clean.isEmpty) return const {};
    try {
      final res = await rpc.query('ranking', 'TiersFor', {'userIds': clean});
      final map = <String, String>{};
      for (final row in readMapList(res, 'tiers')) {
        final uid = readString(row, 'userId', snake: 'user_id');
        final tier = readString(row, 'tier');
        if (uid.isNotEmpty && tier.isNotEmpty) {
          map[uid] = tier;
        }
      }
      return map;
    } catch (_) {
      return const {};
    }
  }

  Future<Map<String, Map<String, dynamic>>> fetchProfileCards(
    List<String> userIds,
  ) async {
    final clean = userIds.where((id) => id.isNotEmpty).toSet().toList();
    if (clean.isEmpty) return const {};
    try {
      final res = await rpc.query('people', 'ProfileCards', {'userIds': clean});
      final map = <String, Map<String, dynamic>>{};
      for (final row in readMapList(res, 'users')) {
        final uid = readString(row, 'userId', snake: 'user_id');
        if (uid.isNotEmpty) map[uid] = row;
      }
      return map;
    } catch (_) {
      return const {};
    }
  }

  Future<MyProfile> getMyProfile() async {
    final res = await rpc.query('people', 'GetMyProfile');
    return MyProfile.fromJson(res);
  }

  Future<void> updateProfile({
    String? fullName,
    String? username,
    String? bio,
    String? campus,
    String? programme,
    String? department,
    int? graduationYear,
    String? visibility,
    List<String>? lookingFor,
    bool? recruiterVisible,
  }) async {
    final body = <String, dynamic>{};
    if (fullName != null) body['fullName'] = fullName;
    if (username != null) body['username'] = username;
    if (bio != null) body['bio'] = bio;
    if (campus != null) body['campus'] = campus;
    if (programme != null) body['programme'] = programme;
    if (department != null) body['department'] = department;
    if (graduationYear != null) body['graduationYear'] = graduationYear;
    if (visibility != null) body['visibility'] = visibility;
    if (lookingFor != null) {
      body['lookingFor'] = lookingFor;
      body['lookingForSet'] = true;
    }
    if (recruiterVisible != null) body['recruiterVisible'] = recruiterVisible;
    await rpc.mutate('people', 'UpdateProfile', body);
  }

  Future<String> uploadAndSetAvatar(Uint8List bytes) async {
    final uploaded = await mediaUploader.uploadImage(
      bucket: 'avatars',
      bytes: bytes,
      maxDimension: 512,
    );
    await rpc.mutate('people', 'SetProfileImage', {
      'kind': 'avatar',
      'path': uploaded.path,
    });
    return uploaded.path;
  }

  Future<ProfileViewData> getStudentProfile(String username) async {
    final res = await rpc.mutate('people', 'GetProfile', {
      'username': username,
    });

    final full = readMap(res, 'full');
    final card = readMap(res, 'card');
    if (full == null && card == null) {
      return const ProfileViewData(accessState: ProfileAccessState.notFound);
    }

    if (card != null && full == null) {
      final uid = readString(card, 'userId', snake: 'user_id');
      final uname = readString(card, 'username', fallback: username);
      final friendRes = await _safeQuery('people', 'FriendshipState', {
        'username': uname,
      });
      final tiers = await fetchTiers([uid]);
      return ProfileViewData(
        accessState: ProfileAccessState.restrictedCard,
        userId: uid,
        username: uname,
        fullName: readString(card, 'fullName', snake: 'full_name'),
        department: readString(card, 'department'),
        graduationYear: readInt(
          card,
          'graduationYear',
          snake: 'graduation_year',
        ),
        visibility: readString(card, 'visibility', fallback: 'university'),
        tier: tiers[uid] ?? '',
        friendshipState: readString(friendRes, 'state', fallback: 'none'),
        friendRequestId: readString(
          friendRes,
          'requestId',
          snake: 'request_id',
        ),
      );
    }

    final f = full!;
    final uid = readString(f, 'userId', snake: 'user_id');
    final uname = readString(f, 'username', fallback: username);
    final isOwner = readBool(f, 'isOwner', snake: 'is_owner');

    final extras = await Future.wait<Map<String, dynamic>>([
      _safeQuery('people', 'FriendshipState', {'username': uname}),
      _safeQuery('work', 'SkillsOf', {
        'userIds': [uid],
      }),
      _safeQuery('work', 'SkillCatalogue', const {}),
      _safeQuery('work', 'ProfileVentures', {'userId': uid}),
      _safeQuery('work', 'EndorsementsFor', {'userId': uid}),
      _safeQuery('work', 'CredentialsFor', {'userId': uid}),
      _safeQuery('work', 'GithubLoginOf', {'userId': uid}),
      _safeQuery('credentials', 'RecordHighlights', {'userId': uid}),
      _safeQuery('credentials', 'ProfileCertificates', {'userId': uid}),
    ]);

    final friendRes = extras[0];
    final skillsRes = extras[1];
    final catalogueRes = extras[2];
    final venturesRes = extras[3];
    final endorsementsRes = extras[4];
    final credentialsRes = extras[5];
    final githubRes = extras[6];
    final highlightsRes = extras[7];
    final certsRes = extras[8];

    final tiers = await fetchTiers([uid]);

    final catById = <String, String>{};
    for (final row in readMapList(catalogueRes, 'skills')) {
      final id = readString(row, 'id');
      final name = readString(row, 'name');
      if (id.isNotEmpty) catById[id] = name.isNotEmpty ? name : id;
    }

    final skills = readMapList(skillsRes, 'skills')
        .where((s) => readString(s, 'userId', snake: 'user_id') == uid ||
            readString(s, 'userId', snake: 'user_id').isEmpty)
        .map((s) {
      final id = readString(s, 'skillId', snake: 'skill_id');
      return ProfileSkillItem(
        skillId: id,
        label: catById[id] ?? id,
        level: readInt(s, 'level'),
        peerVerified: readBool(s, 'peerVerified', snake: 'peer_verified'),
      );
    }).toList()
      ..sort((a, b) => b.level.compareTo(a.level));

    final ventures = readMapList(venturesRes, 'ventures')
        .map(ProfileVentureItem.fromJson)
        .toList();

    final rawEndorsements = readMapList(endorsementsRes, 'endorsements');
    final endorserIds = rawEndorsements
        .map((e) => readString(e, 'endorserId', snake: 'endorser_id'))
        .where((id) => id.isNotEmpty)
        .toList();
    final endorserCards = await fetchProfileCards(endorserIds);
    final endorsements = rawEndorsements.map((e) {
      final eid = readString(e, 'endorserId', snake: 'endorser_id');
      final cardMap = endorserCards[eid];
      return ProfileEndorsementItem.fromJson(
        e,
        endorserName:
            cardMap != null ? readString(cardMap, 'fullName', snake: 'full_name') : '',
        endorserUsername:
            cardMap != null ? readString(cardMap, 'username') : '',
      );
    }).toList();

    final highlights = decodeJsonListPayload(highlightsRes['json'])
        .map(ProofRecordEntry.fromJson)
        .toList();
    final certificates = decodeJsonListPayload(certsRes['json'])
        .map(EventCertificateItem.fromJson)
        .toList();
    final credentials = readMapList(credentialsRes, 'credentials')
        .map(WorkCredential.fromJson)
        .toList();

    return ProfileViewData(
      accessState: ProfileAccessState.full,
      userId: uid,
      username: uname,
      fullName: readString(f, 'fullName', snake: 'full_name'),
      universityName:
          readString(f, 'universityName', snake: 'university_name'),
      department: readString(f, 'department'),
      programme: readString(f, 'programme'),
      graduationYear: readInt(f, 'graduationYear', snake: 'graduation_year'),
      campus: readString(f, 'campus'),
      bio: readString(f, 'bio'),
      avatarPath: readString(f, 'avatarPath', snake: 'avatar_path'),
      coverPath: readString(f, 'coverPath', snake: 'cover_path'),
      visibility: readString(f, 'visibility', fallback: 'university'),
      lookingFor: readStringList(f, 'lookingFor', snake: 'looking_for'),
      isOwner: isOwner,
      tier: tiers[uid] ?? '',
      githubLogin: readString(githubRes, 'login'),
      friendshipState: readString(
        friendRes,
        'state',
        fallback: isOwner ? 'self' : 'none',
      ),
      friendRequestId: readString(friendRes, 'requestId', snake: 'request_id'),
      skills: skills,
      ventures: ventures,
      endorsements: endorsements,
      highlights: highlights,
      certificates: certificates,
      credentials: credentials,
    );
  }

  Future<String> openOrCreateDm(String username) async {
    final res = await rpc.mutate('messaging', 'GetOrCreateDm', {
      'username': username,
    });
    return readString(res, 'threadId', snake: 'thread_id');
  }

  // -------------------------------------------------------------------------
  // Skills & Evidence (/skills)
  // -------------------------------------------------------------------------

  Future<SkillsPageData> getMySkills() async {
    final results = await Future.wait([
      rpc.query('work', 'MySkills'),
      rpc.query('work', 'ClaimedSkills'),
      rpc.query('work', 'SkillCatalogue'),
    ]);

    final mySkillsRes = results[0];
    final claimedRes = results[1];
    final catalogueRes = results[2];

    final catalogue = readMapList(catalogueRes, 'skills')
        .map(SkillCatalogueEntry.fromJson)
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    final byId = {for (final c in catalogue) c.id: c};

    final verified = readMapList(mySkillsRes, 'skills').map((row) {
      final id = readString(row, 'skillId', snake: 'skill_id');
      final cat = byId[id];
      return MySkillDetail(
        skillId: id,
        name: cat?.name ?? id,
        category: cat?.category ?? '',
        level: readInt(row, 'level'),
        activeDays: readInt(row, 'activeDays', snake: 'active_days'),
        lines: readInt(row, 'lines'),
        hits: readInt(row, 'hits'),
        repos: readInt(row, 'repos'),
        lastUsedAt: readString(row, 'lastUsedAt', snake: 'last_used_at'),
        peerVerified: readBool(row, 'peerVerified', snake: 'peer_verified'),
      );
    }).toList()
      ..sort((a, b) => b.level.compareTo(a.level));

    final verifiedIds = verified.map((v) => v.skillId).toSet();
    final claimedIds = readStringList(claimedRes, 'skillIds', snake: 'skill_ids');
    final claimed = claimedIds
        .where((id) => !verifiedIds.contains(id))
        .map((id) => byId[id] ?? SkillCatalogueEntry(id: id, name: id))
        .toList();

    return SkillsPageData(
      verified: verified,
      claimed: claimed,
      catalogue: catalogue,
      heldCommits: readInt(mySkillsRes, 'heldCommits', snake: 'held_commits'),
      githubLogin: readString(mySkillsRes, 'githubLogin', snake: 'github_login'),
    );
  }

  Future<SkillEvidenceData> getSkillEvidence(String skillId) async {
    final res = await rpc.query('work', 'SkillEvidence', {'skillId': skillId});
    final items = readMapList(res, 'items')
        .map(SkillEvidenceItem.fromJson)
        .toList();
    final rawProofs = readMapList(res, 'proofs');
    final endorserIds = rawProofs
        .map((p) => readString(p, 'endorserId', snake: 'endorser_id'))
        .where((id) => id.isNotEmpty)
        .toList();
    final cards = await fetchProfileCards(endorserIds);
    final proofs = rawProofs.map((p) {
      final eid = readString(p, 'endorserId', snake: 'endorser_id');
      final name = cards[eid] != null
          ? readString(cards[eid]!, 'fullName', snake: 'full_name')
          : '';
      return SkillProofItem.fromJson(p, endorserName: name);
    }).toList();

    return SkillEvidenceData(
      skillId: skillId,
      items: items,
      total: readInt(res, 'total', fallback: items.length),
      proofs: proofs,
    );
  }

  Future<List<String>> setClaimedSkills(List<String> skillIds) async {
    final res = await rpc.mutate('work', 'SetClaimedSkills', {
      'skillIds': skillIds,
    });
    return readStringList(res, 'skillIds', snake: 'skill_ids');
  }

  // -------------------------------------------------------------------------
  // The Record (/record) - with offline cache fallback
  // -------------------------------------------------------------------------

  Future<RecordPageData> getMyRecord() async {
    try {
      final res = await rpc.query('credentials', 'MyRecord');
      final doc = decodeJsonString(readNullableString(res, 'json')) ?? res;

      final entries = readMapList(doc, 'entries')
          .map(ProofRecordEntry.fromJson)
          .toList();
      final superseded = readMapList(doc, 'superseded')
          .map(ProofRecordEntry.fromJson)
          .toList();
      final links =
          readMapList(doc, 'links').map(ProofShareLink.fromJson).toList();
      int waiting = readInt(doc, 'waiting');
      if (waiting == 0) {
        final w = await _safeQuery('credentials', 'RecordWaiting', const {});
        waiting = readInt(w, 'count');
      }
      final maxPins = readInt(doc, 'pins', fallback: 3);

      await offlineCache.saveCachedRecordEntries(
        entries.map((e) => e.entry).toList(),
      );

      return RecordPageData(
        entries: entries,
        superseded: superseded,
        links: links,
        waitingCount: waiting,
        maxPins: maxPins,
        fromOfflineCache: false,
      );
    } on SkilientNetworkException {
      final cached = await offlineCache.getCachedRecordEntries();
      if (cached.isNotEmpty) {
        return RecordPageData(
          entries: cached.map(ProofRecordEntry.fromRecordEntry).toList(),
          fromOfflineCache: true,
        );
      }
      rethrow;
    }
  }

  Future<void> setRecordDisplay({
    required String entryId,
    required bool pinned,
    required bool hidden,
  }) async {
    await rpc.mutate('credentials', 'SetRecordDisplay', {
      'entryId': entryId,
      'pinned': pinned,
      'hidden': hidden,
    });
  }

  Future<String> reportRecordMistake({
    required String entryId,
    required String note,
  }) async {
    final res = await rpc.mutate('credentials', 'ReportRecordMistake', {
      'entryId': entryId,
      'note': note.trim(),
    });
    return readString(res, 'correctionId', snake: 'correction_id');
  }

  Future<int> claimRecordEntries() async {
    final res = await rpc.mutate('credentials', 'ClaimRecordEntries');
    return readInt(res, 'claimed');
  }

  Future<String> startClaimEmail(String email) async {
    final res = await rpc.mutate('credentials', 'StartClaimEmail', {
      'email': email.trim(),
    });
    return readString(res, 'challengeId', snake: 'challenge_id');
  }

  Future<int> confirmClaimEmail({
    required String challengeId,
    required String email,
    required String code,
  }) async {
    final res = await rpc.mutate('credentials', 'ConfirmClaimEmail', {
      'challengeId': challengeId,
      'email': email.trim(),
      'code': code.trim(),
    });
    return readInt(res, 'claimed');
  }

  Future<({String linkId, String token})> createRecordShareLink({
    required String label,
    required int days,
  }) async {
    final res = await rpc.mutate('credentials', 'CreateRecordShareLink', {
      'label': label.trim(),
      'days': days,
    });
    return (
      linkId: readString(res, 'linkId', snake: 'link_id'),
      token: readString(res, 'token'),
    );
  }

  Future<void> revokeRecordShareLink(String linkId) async {
    await rpc.mutate('credentials', 'RevokeRecordShareLink', {
      'linkId': linkId,
    });
  }

  Future<DownloadedPdf> downloadRecordPdf({
    required String kind,
    String? entryId,
  }) =>
      pdfDownloader.downloadRecordPdf(kind: kind, entryId: entryId);

  // -------------------------------------------------------------------------
  // Credentials (/credentials)
  // -------------------------------------------------------------------------

  Future<CredentialsPageData> getMyCredentials(String myUserId) async {
    final credsFuture = rpc.query('work', 'MyCredentials');
    final certsFuture = myUserId.isNotEmpty
        ? _safeQuery('credentials', 'ProfileCertificates', {'userId': myUserId})
        : Future.value(<String, dynamic>{});

    final results = await Future.wait([credsFuture, certsFuture]);
    final uploaded = readMapList(results[0], 'credentials')
        .map(WorkCredential.fromJson)
        .toList();
    final certificates = decodeJsonListPayload(results[1]['json'])
        .map(EventCertificateItem.fromJson)
        .toList();
    return CredentialsPageData(uploaded: uploaded, certificates: certificates);
  }

  Future<String> uploadAndSubmitCredential({
    required PickedUploadFile file,
    required String title,
    required String issuer,
    required String issuedOn,
    String expiresOn = '',
    String verifyUrl = '',
  }) async {
    final uploaded = file.isPdf
        ? await mediaUploader.uploadPdf(bucket: 'credentials', bytes: file.bytes)
        : await mediaUploader.uploadImage(
            bucket: 'credentials',
            bytes: file.bytes,
          );
    final res = await rpc.mutate('work', 'SubmitCredential', {
      'path': uploaded.path,
      'title': title.trim(),
      'issuer': issuer.trim(),
      'issuedOn': issuedOn.trim(),
      'expiresOn': expiresOn.trim(),
      'verifyUrl': verifyUrl.trim(),
    });
    return readString(res, 'credentialId', snake: 'credential_id');
  }

  Future<void> deleteCredential(String credentialId) async {
    await rpc.mutate('work', 'DeleteCredential', {
      'credentialId': credentialId,
    });
  }

  // -------------------------------------------------------------------------
  // Score & Tier Ladder (/score)
  // -------------------------------------------------------------------------

  Future<ScoreDetailData> getMyScore() async {
    final res = await rpc.query('ranking', 'MyScore');
    final overview = ScoreOverview.fromJson(res);
    return ScoreDetailData.fromOverview(overview);
  }

  // -------------------------------------------------------------------------
  // Verified CV (/cv) - with offline cache fallback
  // -------------------------------------------------------------------------

  Future<VerifiedCvPageData> getMyCv() async {
    try {
      final results = await Future.wait([
        rpc.query('credentials', 'MyCv'),
        _safeQuery('credentials', 'CvExportRights', const {}),
      ]);

      final cvRes = results[0];
      final rightsRes = results[1];
      final doc = decodeJsonString(readNullableString(cvRes, 'json')) ?? cvRes;

      final versions = readMapList(doc, 'records')
          .map(CvVersionItem.fromJson)
          .toList();
      final links =
          readMapList(doc, 'links').map(ProofShareLink.fromJson).toList();
      final viewsMap = readMap(doc, 'views') ?? const {};
      final settingsMap = readMap(doc, 'settings');
      final defaultSections = readStringList(
        doc,
        'defaultSections',
        snake: 'default_sections',
      );

      final settings = CvSettings(
        sections: settingsMap != null &&
                readStringList(settingsMap, 'sections').isNotEmpty
            ? readStringList(settingsMap, 'sections')
            : (defaultSections.isNotEmpty
                ? defaultSections
                : const CvSettings().sections),
        showPercentile: settingsMap != null
            ? readBool(
                settingsMap,
                'showPercentile',
                snake: 'show_percentile',
                fallback: true,
              )
            : true,
        showEmail: settingsMap != null
            ? readBool(settingsMap, 'showEmail', snake: 'show_email')
            : false,
        visibility: settingsMap != null
            ? readString(settingsMap, 'visibility', fallback: 'link')
            : 'link',
      );

      final active = versions.where((v) => v.isActive).firstOrNull ??
          versions.firstOrNull;
      final latest = active != null
          ? VerifiedCvSummary(
              recordId: active.id,
              code: active.code,
              issuedAt: active.issuedAt,
              expiresAt: active.expiresAt,
              revokedAt: active.revokedAt,
              visibility: settings.visibility,
              snapshot: active.snapshot,
            )
          : null;

      if (latest != null) {
        await offlineCache.saveCachedCv(latest);
      }

      return VerifiedCvPageData(
        latest: latest,
        versions: versions,
        settings: settings,
        links: links,
        viewsLast30: readInt(
          viewsMap,
          'last30Days',
          snake: 'last_30_days',
        ),
        viewsTotal: readInt(viewsMap, 'total'),
        tier: readString(doc, 'tier'),
        username: readString(doc, 'username'),
        rights: CvExportRights.fromJson(rightsRes),
        fromOfflineCache: false,
      );
    } on SkilientNetworkException {
      final cached = await offlineCache.getCachedCv();
      if (cached != null) {
        return VerifiedCvPageData(
          latest: cached,
          fromOfflineCache: true,
        );
      }
      rethrow;
    }
  }

  Future<void> saveCvSettings(CvSettings settings) async {
    await rpc.mutate('credentials', 'SaveCvSettings', {
      'sections': settings.sections,
      'showPercentile': settings.showPercentile,
      'showEmail': settings.showEmail,
      'visibility': settings.visibility,
    });
  }

  Future<({String status, String code})> issueCv(String action) async {
    final res = await rpc.mutate('credentials', 'IssueCv', {'action': action});
    return (
      status: readString(res, 'status'),
      code: readString(res, 'code'),
    );
  }

  Future<void> revokeCv(String recordId) async {
    await rpc.mutate('credentials', 'RevokeCv', {'recordId': recordId});
  }

  Future<({String linkId, String token})> createCvShareLink({
    required String label,
    required int days,
  }) async {
    final res = await rpc.mutate('credentials', 'CreateCvShareLink', {
      'label': label.trim(),
      'days': days,
    });
    return (
      linkId: readString(res, 'linkId', snake: 'link_id'),
      token: readString(res, 'token'),
    );
  }

  Future<void> revokeCvShareLink(String linkId) async {
    await rpc.mutate('credentials', 'RevokeCvShareLink', {'linkId': linkId});
  }

  Future<DownloadedPdf> downloadCvPdf({
    required String recordId,
    required String template,
    required String paper,
  }) =>
      pdfDownloader.downloadCvPdf(
        recordId: recordId,
        template: template,
        paper: paper,
      );

  // -------------------------------------------------------------------------
  // Public Verification Checker (/verify, /verify/:code)
  // -------------------------------------------------------------------------

  Future<VerificationResult> verifyCode(String rawCode) async {
    final code = normalizeVerificationCode(rawCode);
    if (code.isEmpty) {
      return const VerificationResult(
        kind: VerificationKind.notFound,
        state: VerificationState.notFound,
        code: '',
      );
    }

    final cvRes = await rpc.publicCall('credentials', 'VerifyCv', {
      'code': code,
    });
    final cvResult = VerificationResult.fromVerifyCvJson(cvRes, code);
    if (cvResult.kind != VerificationKind.notFound) {
      return cvResult;
    }

    final recRes = await rpc.publicCall('credentials', 'VerifyRecordEntry', {
      'code': code,
    });
    return VerificationResult.fromVerifyRecordJson(recRes, code);
  }

  // -------------------------------------------------------------------------
  // Friends (/friends)
  // -------------------------------------------------------------------------

  Future<FriendsPageData> getFriendsData() async {
    final results = await Future.wait([
      rpc.query('people', 'ListFriends'),
      rpc.query('people', 'ListFriendRequests'),
    ]);

    final rawFriends = readMapList(results[0], 'friends');
    final rawRequests = readMapList(results[1], 'requests');

    final userIds = <String>[
      for (final f in rawFriends)
        readString(readMap(f, 'person') ?? const {}, 'userId', snake: 'user_id'),
      for (final r in rawRequests)
        readString(readMap(r, 'person') ?? const {}, 'userId', snake: 'user_id'),
    ];
    final tiers = await fetchTiers(userIds);

    final friends = rawFriends.map((f) {
      final p = FriendPerson.fromJson(readMap(f, 'person') ?? const {});
      return FriendItem(
        person: p,
        since: readString(f, 'since'),
        tier: tiers[p.userId] ?? '',
      );
    }).toList();

    final incoming = <FriendRequestItem>[];
    final sent = <FriendRequestItem>[];
    for (final r in rawRequests) {
      final p = FriendPerson.fromJson(readMap(r, 'person') ?? const {});
      final item = FriendRequestItem(
        id: readString(r, 'id'),
        direction: readString(r, 'direction'),
        person: p,
        createdAt: readString(r, 'createdAt', snake: 'created_at'),
        tier: tiers[p.userId] ?? '',
      );
      if (item.isIncoming) {
        incoming.add(item);
      } else {
        sent.add(item);
      }
    }

    return FriendsPageData(friends: friends, incoming: incoming, sent: sent);
  }

  Future<List<PeopleSearchHit>> searchPeople(String query) async {
    final q = query.trim();
    if (q.isEmpty) return const [];
    final res = await rpc.mutate('people', 'SearchPeople', {'q': q});
    final raw = readMapList(res, 'results');
    final ids = raw
        .map((r) => readString(
              readMap(r, 'person') ?? const {},
              'userId',
              snake: 'user_id',
            ))
        .toList();
    final tiers = await fetchTiers(ids);
    return raw.map((r) {
      final p = FriendPerson.fromJson(readMap(r, 'person') ?? const {});
      return PeopleSearchHit(
        person: p,
        university: readString(r, 'university'),
        skills: readStringList(r, 'skills'),
        friendship: readString(r, 'friendship', fallback: 'none'),
        tier: tiers[p.userId] ?? '',
      );
    }).toList();
  }

  Future<String> sendFriendRequest(String username) async {
    final res = await rpc.mutate('people', 'SendFriendRequest', {
      'username': username,
    });
    return readString(res, 'status', fallback: 'pending');
  }

  Future<void> respondFriendRequest({
    required String requestId,
    required bool accept,
  }) async {
    await rpc.mutate('people', 'RespondFriendRequest', {
      'requestId': requestId,
      'accept': accept,
    });
  }

  Future<void> cancelFriendRequest(String requestId) async {
    await rpc.mutate('people', 'CancelFriendRequest', {
      'requestId': requestId,
    });
  }

  Future<void> unfriend(String username) async {
    await rpc.mutate('people', 'Unfriend', {'username': username});
  }

  Future<void> blockUser(String username) async {
    await rpc.mutate('people', 'BlockUser', {'username': username});
  }

  Future<void> unblockUser(String username) async {
    await rpc.mutate('people', 'UnblockUser', {'username': username});
  }

  Future<void> muteUser(String username, {required bool mute}) async {
    await rpc.mutate('people', 'MuteUser', {
      'username': username,
      'mute': mute,
    });
  }

  // -------------------------------------------------------------------------
  // Notifications (/notifications)
  // -------------------------------------------------------------------------

  Future<({List<AppNotification> items, int unreadCount})> getNotifications({
    String before = '',
    int limit = 50,
  }) async {
    final results = await Future.wait([
      rpc.query('notify', 'MyNotifications', {
        if (before.isNotEmpty) 'before': before,
        'limit': limit,
      }),
      rpc.query('notify', 'UnreadCount'),
    ]);
    final items = readMapList(results[0], 'notifications')
        .map(AppNotification.fromJson)
        .toList();
    final unread = readInt(results[1], 'count');
    return (items: items, unreadCount: unread);
  }

  Future<void> markNotificationRead(String id) async {
    await rpc.mutate('notify', 'MarkRead', {'id': id});
  }

  Future<int> markAllNotificationsRead() async {
    final res = await rpc.mutate('notify', 'MarkAllRead');
    return readInt(res, 'count');
  }

  // -------------------------------------------------------------------------
  // Settings, Privacy, Security, Chat, GitHub
  // -------------------------------------------------------------------------

  Future<List<RelationUserItem>> listBlocks() async {
    final res = await rpc.query('people', 'ListBlocks');
    return readMapList(res, 'blocked').map(RelationUserItem.fromJson).toList();
  }

  Future<List<RelationUserItem>> listMutes() async {
    final res = await rpc.query('people', 'ListMutes');
    return readMapList(res, 'muted').map(RelationUserItem.fromJson).toList();
  }

  Future<void> setLeaderboardOptOut(bool optOut) async {
    await rpc.mutate('people', 'SetLeaderboardOptOut', {'out': optOut});
  }

  Future<List<EmailNotifCategory>> getEmailNotificationSettings() async {
    final res = await rpc.query('notify', 'MySettings');
    return readMapList(res, 'categories')
        .map(EmailNotifCategory.fromJson)
        .toList();
  }

  Future<void> setEmailNotificationPref({
    required String category,
    required String channel,
  }) async {
    await rpc.mutate('notify', 'SetPref', {
      'category': category,
      'channel': channel,
    });
  }

  Future<void> setChatPrefs({
    required String dmPolicy,
    required bool showActive,
    required bool readReceipts,
  }) async {
    await rpc.mutate('people', 'SetChatPrefs', {
      'dmPolicy': dmPolicy,
      'showActive': showActive,
      'readReceipts': readReceipts,
    });
  }

  Future<SecurityPageData> getSecurityData() async {
    final results = await Future.wait([
      rpc.query('identity', 'MyAccount'),
      rpc.query('identity', 'ListAuthenticators'),
      rpc.query('identity', 'BackupCodesRemaining'),
      rpc.query('identity', 'ListSessions'),
      rpc.query('identity', 'ListSecurityEvents'),
    ]);

    final account = AuthAccount.fromJson(results[0]);
    final authenticators = readMapList(results[1], 'authenticators')
        .map(AuthenticatorItem.fromJson)
        .toList();
    final remaining = readInt(results[2], 'remaining');
    final sessions = readMapList(results[3], 'sessions')
        .map(ActiveDeviceSession.fromJson)
        .toList();
    final events = readMapList(results[4], 'events')
        .map(SecurityActivityEvent.fromJson)
        .toList();

    return SecurityPageData(
      email: account.email,
      hasPassword: account.hasPassword,
      authenticators: authenticators,
      backupCodesRemaining: remaining,
      sessions: sessions,
      events: events,
    );
  }

  Future<SessionTokens?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final res = await rpc.mutate('identity', 'ChangePassword', {
      'currentPassword': currentPassword,
      'newPassword': newPassword,
    });
    final sess = readMap(res, 'session');
    return sess != null ? SessionTokens.fromRpcSession(sess) : null;
  }

  Future<TotpEnrollment> enrollTotp() async {
    final res = await rpc.mutate('identity', 'EnrollTotp');
    return TotpEnrollment.fromJson(res);
  }

  Future<SessionTokens?> verifyTotp({
    required String factorId,
    required String code,
  }) async {
    final res = await rpc.mutate('identity', 'VerifyTotp', {
      'factorId': factorId,
      'code': code.trim(),
    });
    final sess = readMap(res, 'session');
    return sess != null ? SessionTokens.fromRpcSession(sess) : null;
  }

  Future<void> removeTotp(String factorId) async {
    await rpc.mutate('identity', 'RemoveTotp', {'factorId': factorId});
  }

  Future<List<String>> createBackupCodes() async {
    final res = await rpc.mutate('identity', 'CreateBackupCodes');
    return readStringList(res, 'codes');
  }

  Future<void> deleteBackupCodes() async {
    await rpc.mutate('identity', 'DeleteBackupCodes');
  }

  /// Signs out other devices (`SIGN_OUT_SCOPE_OTHERS`) or all devices (`SIGN_OUT_SCOPE_GLOBAL`).
  Future<void> signOutScope(String scopeEnum) async {
    await rpc.mutate('identity', 'SignOut', {'scope': scopeEnum});
  }

  Future<GithubPageData> getGithubOverview() async {
    final res = await rpc.query('work', 'GithubOverview', {'withRepos': true});
    return GithubPageData.fromJson(res);
  }

  Future<bool> requestGithubResync() async {
    final res = await rpc.mutate('work', 'RequestGithubResync');
    return readBool(res, 'started');
  }

  Future<void> setRepoExcluded({
    required int repoId,
    required bool excluded,
  }) async {
    await rpc.mutate('work', 'SetRepoExcluded', {
      'repoId': repoId,
      'excluded': excluded,
    });
  }

  Future<void> disconnectGithub() async {
    await rpc.mutate('work', 'DisconnectGithub');
  }

  // -------------------------------------------------------------------------
  // Feedback & Appeals
  // -------------------------------------------------------------------------

  Future<List<FeedbackEntry>> getMyFeedback() async {
    final res = await rpc.query('trust', 'MyFeedback');
    return decodeJsonListPayload(res['json'])
        .map(FeedbackEntry.fromJson)
        .toList();
  }

  Future<String> submitFeedback({
    required String type,
    required String body,
    String page = '/feedback',
    Uint8List? screenshotBytes,
  }) async {
    String screenshotPath = '';
    if (screenshotBytes != null && screenshotBytes.isNotEmpty) {
      final uploaded = await mediaUploader.uploadImage(
        bucket: 'feedback',
        bytes: screenshotBytes,
      );
      screenshotPath = uploaded.path;
    }
    final res = await rpc.mutate('trust', 'SubmitFeedback', {
      'type': type,
      'body': body.trim(),
      if (screenshotPath.isNotEmpty) 'screenshotPath': screenshotPath,
      'page': page,
      'device': 'Android',
      'appVersion': '1.0.0',
    });
    return readString(res, 'feedbackId', snake: 'feedback_id');
  }

  Future<AppealsPageData> getAppealsData() async {
    final results = await Future.wait([
      rpc.query('trust', 'MyAppealable'),
      rpc.query('trust', 'MyAppeals'),
      _safeQuery('trust', 'MyRestriction', const {}),
    ]);

    final appealable = decodeJsonListPayload(results[0]['json'])
        .map(AppealableDecision.fromJson)
        .toList();
    final appeals = decodeJsonListPayload(results[1]['json'])
        .map(AppealEntry.fromJson)
        .toList();
    final restMap = decodeJsonString(readNullableString(results[2], 'json'));
    final restriction =
        restMap != null && restMap.isNotEmpty && readString(restMap, 'id').isNotEmpty
            ? RestrictionNotice.fromJson(restMap)
            : null;

    return AppealsPageData(
      appealable: appealable,
      appeals: appeals,
      restriction: restriction,
    );
  }

  Future<String> submitAppeal({
    required String decisionType,
    required String decisionId,
    required String body,
  }) async {
    final res = await rpc.mutate('trust', 'SubmitAppeal', {
      'decisionType': decisionType,
      'decisionId': decisionId,
      'body': body.trim(),
    });
    return readString(res, 'appealId', snake: 'appeal_id');
  }

  Future<Map<String, dynamic>> _safeQuery(
    String service,
    String method,
    Map<String, dynamic> body,
  ) async {
    try {
      return await rpc.query(service, method, body);
    } catch (_) {
      return const {};
    }
  }
}
