import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/models/auth_models.dart';
import '../../../core/models/json_helpers.dart';
import '../../../core/models/openings_models.dart';
import '../../../core/models/profile_models.dart';
import '../../../core/network/api_config.dart';
import '../../../core/network/skilient_exception.dart';
import '../../../core/network/skilient_rpc_client.dart';
import '../../../core/providers.dart';
import '../../../core/storage/offline_cache.dart';
import 'auth_domain_helper.dart';
import 'google_pkce.dart';

/// Overridable external browser launcher for Google OAuth PKCE (tests can
/// override without launching a real browser).
typedef GoogleAuthLauncher = Future<bool> Function(Uri uri);

final googleAuthLauncherProvider = Provider<GoogleAuthLauncher>(
  (ref) => (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);

@immutable
class SignInGoogleResult {
  const SignInGoogleResult({
    required this.tokens,
    required this.newAccount,
  });

  final SessionTokens tokens;
  final bool newAccount;
}

@immutable
class SignInPasswordResult {
  const SignInPasswordResult({
    required this.tokens,
    required this.twoFactorRequired,
  });

  final SessionTokens tokens;
  final bool twoFactorRequired;
}

@immutable
class SignUpResult {
  const SignUpResult({
    required this.userId,
    required this.verificationSent,
  });

  final String userId;
  final bool verificationSent;
}

@immutable
class UseBackupCodeResult {
  const UseBackupCodeResult({
    required this.ok,
    this.tokens,
  });

  final bool ok;
  final SessionTokens? tokens;
}

@immutable
class RequestUniversityResult {
  const RequestUniversityResult({
    required this.status,
    required this.university,
  });

  /// `created` or `exists`
  final String status;
  final String university;
}

@immutable
class DepartmentItem {
  const DepartmentItem({
    required this.id,
    required this.name,
    this.programmes = const [],
  });

  final String id;
  final String name;
  final List<String> programmes;

  factory DepartmentItem.fromJson(Map<String, dynamic> json) => DepartmentItem(
        id: readString(json, 'id'),
        name: readString(json, 'name'),
        programmes: readStringList(json, 'programmes'),
      );
}

@immutable
class OnboardingData {
  const OnboardingData({
    required this.step,
    required this.completed,
    required this.profile,
    required this.universities,
    required this.ownList,
    required this.departments,
    this.notes = const {},
  });

  final int step;
  final bool completed;
  final MyProfile profile;
  final List<UniversityOption> universities;
  final bool ownList;
  final List<DepartmentItem> departments;
  final Map<String, dynamic> notes;

  factory OnboardingData.fromJson(Map<String, dynamic> json) {
    final profileMap = readMap(json, 'profile') ?? const <String, dynamic>{};
    return OnboardingData(
      step: readInt(json, 'step', fallback: 1),
      completed: readBool(json, 'completed'),
      profile: MyProfile.fromJson(profileMap),
      universities: readMapList(json, 'universities')
          .map(UniversityOption.fromJson)
          .toList(),
      ownList: readBool(json, 'ownList', snake: 'own_list'),
      departments: readMapList(json, 'departments')
          .map(DepartmentItem.fromJson)
          .toList(),
      notes: decodeJsonString(
            readNullableString(json, 'dataJson', snake: 'data_json'),
          ) ??
          const {},
    );
  }
}

@immutable
class GithubOverviewData {
  const GithubOverviewData({
    required this.connected,
    this.login = '',
    this.revokedAt = '',
    this.syncStatus = '',
    this.reposDone = 0,
    this.reposTotal = 0,
    this.skillsFound = 0,
  });

  final bool connected;
  final String login;
  final String revokedAt;
  final String syncStatus;
  final int reposDone;
  final int reposTotal;
  final int skillsFound;

  bool get isActivelyConnected =>
      connected && login.isNotEmpty && revokedAt.isEmpty;

  factory GithubOverviewData.fromJson(Map<String, dynamic> json) {
    final sync = readMap(json, 'sync');
    return GithubOverviewData(
      connected: readBool(json, 'connected'),
      login: readString(json, 'login'),
      revokedAt: readString(json, 'revokedAt', snake: 'revoked_at'),
      syncStatus: sync == null ? '' : readString(sync, 'status'),
      reposDone:
          sync == null ? 0 : readInt(sync, 'reposDone', snake: 'repos_done'),
      reposTotal:
          sync == null ? 0 : readInt(sync, 'reposTotal', snake: 'repos_total'),
      skillsFound: sync == null
          ? 0
          : readInt(sync, 'skillsFound', snake: 'skills_found'),
    );
  }
}

@immutable
class SkillCatalogueItem {
  const SkillCatalogueItem({
    required this.id,
    required this.name,
    required this.category,
    this.parentId = '',
  });

  final String id;
  final String name;
  final String category;
  final String parentId;

  factory SkillCatalogueItem.fromJson(Map<String, dynamic> json) =>
      SkillCatalogueItem(
        id: readString(json, 'id'),
        name: readString(json, 'name'),
        category: readString(json, 'category'),
        parentId: readString(json, 'parentId', snake: 'parent_id'),
      );
}

@immutable
class SkillsStepData {
  const SkillsStepData({
    required this.detectedSkills,
    required this.catalogue,
    required this.claimedSkillIds,
    required this.githubLogin,
  });

  final List<SkillItem> detectedSkills;
  final List<SkillCatalogueItem> catalogue;
  final List<String> claimedSkillIds;
  final String githubLogin;
}

/// Typed RPC adapter for Auth, MFA, Agreement, Onboarding, and Account Deletion.
class AuthRepository {
  const AuthRepository(
    this._rpc, {
    required this.cache,
    required this.config,
  });

  final SkilientRpcClient _rpc;
  final OfflineCache cache;
  final ApiConfig config;

  static final RegExp _hex64Re = RegExp(r'^[0-9a-f]{64}$');

  Future<String> _resolveDeviceHash(String provided) async {
    final trimmed = provided.trim().toLowerCase();
    if (_hex64Re.hasMatch(trimmed)) return trimmed;
    return cache.getOrCreateDeviceHash();
  }

  // ---- Sign-In ----

  Future<SigninStatus> signinStatus(String email) async {
    final res = await _rpc.publicCall('identity', 'SigninStatus', {
      'email': normalizeEmail(email),
    });
    return SigninStatus.fromJson(res);
  }

  Future<SignInPasswordResult> signInPassword({
    required String email,
    required String password,
    String deviceHash = '',
    String captchaToken = '',
  }) async {
    final effectiveDeviceHash = await _resolveDeviceHash(deviceHash);
    final res = await _rpc.publicCall(
      'identity',
      'SignInPassword',
      {
        'email': normalizeEmail(email),
        'password': password,
        'deviceHash': effectiveDeviceHash,
        'captchaToken': captchaToken,
      },
      true,
    );
    final sessionMap = readMap(res, 'session') ?? res;
    return SignInPasswordResult(
      tokens: SessionTokens.fromRpcSession(sessionMap),
      twoFactorRequired: readBool(
        res,
        'twoFactorRequired',
        snake: 'two_factor_required',
      ),
    );
  }

  Future<void> requestEmailCode({
    required String email,
    bool verify = false,
    String captchaToken = '',
  }) async {
    await _rpc.publicCall(
      'identity',
      'RequestEmailCode',
      {
        'email': normalizeEmail(email),
        'verify': verify,
        'captchaToken': captchaToken,
      },
      true,
    );
  }

  Future<SessionTokens> signInWithCode({
    required String email,
    required String code,
    String deviceHash = '',
  }) async {
    final effectiveDeviceHash = await _resolveDeviceHash(deviceHash);
    final res = await _rpc.publicCall(
      'identity',
      'SignInWithCode',
      {
        'email': normalizeEmail(email),
        'code': code.trim(),
        'deviceHash': effectiveDeviceHash,
      },
      true,
    );
    final sessionMap = readMap(res, 'session') ?? res;
    return SessionTokens.fromRpcSession(sessionMap);
  }

  // ---- Google OAuth PKCE ----

  /// Resolves the public Google OAuth Client ID from compile-time config or
  /// `GET /api/mobile/health`.
  Future<String?> resolveGoogleClientId() async {
    final fromConfig = config.googleClientId?.trim();
    if (fromConfig != null && fromConfig.isNotEmpty) {
      return fromConfig;
    }
    try {
      final health = await _rpc.checkHealth();
      final fromHealth = health.googleClientId?.trim();
      if (fromHealth != null && fromHealth.isNotEmpty) {
        return fromHealth;
      }
    } catch (_) {
      // Surface unavailable cleanly to caller.
    }
    return null;
  }

  /// Prepares PKCE verifier/state, persists them in `OfflineCache`, and opens
  /// Google's authorize screen in the system browser.
  Future<Uri> startGoogleOAuth({
    required GoogleAuthLauncher launcher,
    String emailHint = '',
    int agreementVersion = 0,
  }) async {
    final clientId = await resolveGoogleClientId();
    if (clientId == null || clientId.isEmpty) {
      throw const SkilientRefusalException(
        statusCode: 503,
        code: 'unavailable',
        reason: 'google_unavailable',
        message:
            'Google sign-in is not available right now. Sign in with your university email instead.',
      );
    }

    final verifier = generatePkceVerifier();
    final state = generateMobileGoogleState();
    final baseUrl = config.apiBaseUrl.replaceAll(RegExp(r'/$'), '');
    final redirectUri = '$baseUrl/auth/callback';
    final hostedDomain = extractEmailDomain(emailHint);

    final pending = PendingGoogleAuth(
      state: state,
      codeVerifier: verifier,
      redirectUri: redirectUri,
      agreementVersion: agreementVersion,
      createdAtMs: DateTime.now().toUtc().millisecondsSinceEpoch,
    );
    await cache.savePendingGoogleAuth(pending.toJson());

    final authorizeUri = buildGoogleAuthorizeUri(
      clientId: clientId,
      redirectUri: redirectUri,
      state: state,
      codeVerifier: verifier,
      hostedDomain: hostedDomain,
    );

    final launched = await launcher(authorizeUri);
    if (!launched) {
      await cache.clearPendingGoogleAuth();
      throw const SkilientNetworkException(
        'Could not open a browser for Google sign-in. Try signing in with your email instead.',
      );
    }
    return authorizeUri;
  }

  Future<SignInGoogleResult> signInWithGoogle({
    required String code,
    required String codeVerifier,
    required String redirectUri,
    int agreementVersion = 0,
    String deviceHash = '',
  }) async {
    final effectiveDeviceHash = await _resolveDeviceHash(deviceHash);
    final res = await _rpc.publicCall(
      'identity',
      'SignInWithGoogle',
      {
        'code': code.trim(),
        'codeVerifier': codeVerifier,
        'redirectUri': redirectUri,
        'deviceHash': effectiveDeviceHash,
        'agreementVersion': agreementVersion,
      },
      true,
    );
    final sessionMap = readMap(res, 'session') ?? res;
    return SignInGoogleResult(
      tokens: SessionTokens.fromRpcSession(sessionMap),
      newAccount: readBool(res, 'newAccount', snake: 'new_account'),
    );
  }

  // ---- Sign-Up & Domain Directory ----

  Future<DomainDirectoryData> loadDomainDirectory() async {
    final results = await Future.wait([
      _rpc.publicCall('people', 'DomainDirectory'),
      _rpc
          .publicCall('identity', 'PersonalEmailDomains')
          .catchError((_) => const <String, dynamic>{}),
    ]);

    final entries = readMapList(results[0], 'entries');
    final map = <String, List<DirectoryUniversity>>{};
    for (final entry in entries) {
      final domain = readString(entry, 'domain').trim().toLowerCase();
      final uniMap = readMap(entry, 'university');
      if (domain.isEmpty || uniMap == null) continue;
      final uni = DirectoryUniversity(
        id: readString(uniMap, 'id'),
        name: readString(uniMap, 'name'),
        slug: readString(uniMap, 'slug'),
        live: readBool(uniMap, 'live'),
      );
      if (uni.id.isEmpty) continue;
      map.putIfAbsent(domain, () => <DirectoryUniversity>[]).add(uni);
    }

    final personal = readStringList(results[1], 'domains')
        .map((d) => d.trim().toLowerCase())
        .where((d) => d.isNotEmpty)
        .toSet();

    return DomainDirectoryData(domains: map, personalDomains: personal);
  }

  Future<RequestUniversityResult> requestUniversity({
    required String email,
    required String universityName,
    bool consent = true,
    String captchaToken = '',
  }) async {
    final res = await _rpc.publicCall(
      'people',
      'RequestUniversity',
      {
        'email': normalizeEmail(email),
        'universityName': universityName.trim(),
        'consent': consent,
        'token': '',
        'ipHash': '',
        'captchaToken': captchaToken,
      },
      true,
    );
    return RequestUniversityResult(
      status: readString(res, 'status', fallback: 'created'),
      university: readString(res, 'university'),
    );
  }

  Future<SignUpResult> signUp({
    required String fullName,
    required String email,
    required String password,
    required int agreementVersion,
    String universityId = '',
    String captchaToken = '',
  }) async {
    final res = await _rpc.publicCall(
      'identity',
      'SignUp',
      {
        'email': normalizeEmail(email),
        'password': password,
        'role': 'ACCOUNT_ROLE_STUDENT',
        'universityId': universityId,
        'fullName': fullName.trim(),
        'agreementVersion': agreementVersion,
        'captchaToken': captchaToken,
      },
      true,
    );
    return SignUpResult(
      userId: readString(res, 'userId', snake: 'user_id'),
      verificationSent: readBool(
        res,
        'verificationSent',
        snake: 'verification_sent',
        fallback: true,
      ),
    );
  }

  Future<SessionTokens> verifyEmail({
    required String email,
    required String code,
  }) async {
    final res = await _rpc.publicCall(
      'identity',
      'VerifyEmail',
      {
        'email': normalizeEmail(email),
        'code': code.trim(),
      },
      true,
    );
    final sessionMap = readMap(res, 'session') ?? res;
    return SessionTokens.fromRpcSession(sessionMap);
  }

  // ---- Password Reset ----

  Future<void> requestPasswordReset({
    required String email,
    String captchaToken = '',
  }) async {
    await _rpc.publicCall(
      'identity',
      'RequestPasswordReset',
      {
        'email': normalizeEmail(email),
        'captchaToken': captchaToken,
      },
      true,
    );
  }

  Future<SessionTokens?> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    final res = await _rpc.publicCall(
      'identity',
      'ResetPassword',
      {
        'token': token.trim(),
        'newPassword': newPassword,
      },
      true,
    );
    final sessionMap = readMap(res, 'session');
    if (sessionMap == null) return null;
    final tokens = SessionTokens.fromRpcSession(sessionMap);
    return tokens.accessToken.isNotEmpty ? tokens : null;
  }

  // ---- MFA Challenge ----

  Future<SessionTokens> verifyTotp(String code) async {
    final res = await _rpc.mutate('identity', 'VerifyTotp', {
      'factorId': '',
      'code': code.trim(),
    });
    final sessionMap = readMap(res, 'session') ?? res;
    return SessionTokens.fromRpcSession(sessionMap);
  }

  Future<UseBackupCodeResult> useBackupCode(String code) async {
    final res = await _rpc.mutate('identity', 'UseBackupCode', {
      'code': normalizeBackupCode(code),
    });
    final ok = readBool(res, 'ok');
    final sessionMap = readMap(res, 'session');
    final tokens =
        sessionMap == null ? null : SessionTokens.fromRpcSession(sessionMap);
    return UseBackupCodeResult(
      ok: ok,
      tokens: (tokens != null && tokens.accessToken.isNotEmpty) ? tokens : null,
    );
  }

  // ---- User Agreement ----

  Future<AgreementVersion> currentAgreementVersion({
    bool withText = true,
  }) async {
    final res = await _rpc.publicCall('identity', 'CurrentAgreementVersion', {
      'withText': withText,
    });
    return AgreementVersion.fromJson(res);
  }

  Future<void> acceptAgreement(int version) async {
    await _rpc.mutate('identity', 'AcceptAgreement', {
      'version': version,
    });
  }

  // ---- Onboarding ----

  Future<OnboardingData> getOnboarding() async {
    final res = await _rpc.query('people', 'GetOnboarding');
    return OnboardingData.fromJson(res);
  }

  Future<List<UniversityOption>> listUniversities({String domain = ''}) async {
    final res = await _rpc.publicCall('people', 'ListUniversities', {
      if (domain.isNotEmpty) 'domain': domain,
    });
    return readMapList(res, 'universities')
        .map(UniversityOption.fromJson)
        .toList();
  }

  Future<int> saveUniversityStep({
    required String universityId,
    required String department,
    required String programme,
    required int graduationYear,
    required String campus,
  }) async {
    final res = await _rpc.mutate('people', 'SaveUniversityStep', {
      'universityId': universityId,
      'department': department,
      'programme': programme.trim(),
      'graduationYear': graduationYear,
      'campus': campus.trim(),
    });
    return readInt(res, 'nextStep', snake: 'next_step', fallback: 2);
  }

  Future<bool> isUsernameAvailable(String username) async {
    final res = await _rpc.query('people', 'UsernameAvailable', {
      'username': username.trim().toLowerCase(),
    });
    return readBool(res, 'available');
  }

  Future<void> setProfileImage({
    required String kind,
    required String path,
  }) async {
    await _rpc.mutate('people', 'SetProfileImage', {
      'kind': kind,
      'path': path,
    });
  }

  Future<int> saveProfileStep({
    required String username,
    required String bio,
  }) async {
    final res = await _rpc.mutate('people', 'SaveProfileStep', {
      'username': username.trim().toLowerCase(),
      'bio': bio.trim(),
    });
    return readInt(res, 'nextStep', snake: 'next_step', fallback: 3);
  }

  Future<GithubOverviewData> getGithubOverview() async {
    final res = await _rpc.query('work', 'GithubOverview', {
      'withRepos': false,
    });
    return GithubOverviewData.fromJson(res);
  }

  Future<int> saveGithubStep({required String choice}) async {
    final res = await _rpc.mutate('people', 'SaveGithubStep', {
      'choice': choice,
    });
    return readInt(res, 'nextStep', snake: 'next_step', fallback: 4);
  }

  Future<SkillsStepData> loadSkillsStep() async {
    final results = await Future.wait([
      _rpc.query('work', 'MySkills').catchError((_) => const <String, dynamic>{}),
      _rpc
          .query('work', 'SkillCatalogue')
          .catchError((_) => const <String, dynamic>{}),
      _rpc
          .query('work', 'ClaimedSkills')
          .catchError((_) => const <String, dynamic>{}),
    ]);

    final catalogue = readMapList(results[1], 'skills')
        .map(SkillCatalogueItem.fromJson)
        .where((s) => s.id.isNotEmpty)
        .toList();
    final nameById = {for (final s in catalogue) s.id: s.name};

    final detected = readMapList(results[0], 'skills').map((m) {
      final id = readString(m, 'skillId', snake: 'skill_id');
      final level = readInt(m, 'level', fallback: 1);
      return SkillItem(
        id: id,
        label: nameById[id] ?? id,
        level: level,
        verified: level >= 1,
      );
    }).toList();

    final claimed = readStringList(
      results[2],
      'skillIds',
      snake: 'skill_ids',
    );
    final githubLogin = readString(
      results[0],
      'githubLogin',
      snake: 'github_login',
    );

    return SkillsStepData(
      detectedSkills: detected,
      catalogue: catalogue,
      claimedSkillIds: claimed,
      githubLogin: githubLogin,
    );
  }

  Future<int> saveSkillsStep({required List<String> claimedSkillIds}) async {
    await _rpc.mutate('work', 'SetClaimedSkills', {
      'skillIds': claimedSkillIds.take(10).toList(),
    });
    final res = await _rpc.mutate('people', 'SaveSkillsStep', const {});
    return readInt(res, 'nextStep', snake: 'next_step', fallback: 5);
  }

  Future<int> saveLookingForStep({
    required List<String> lookingFor,
    required bool recruiterVisible,
  }) async {
    final res = await _rpc.mutate('people', 'SaveLookingForStep', {
      'lookingFor': lookingFor,
      'recruiterVisible': recruiterVisible,
    });
    return readInt(res, 'nextStep', snake: 'next_step', fallback: 6);
  }

  Future<List<PersonCard>> loadClassmates({int limit = 12}) async {
    final res = await _rpc.query('people', 'Classmates', {'limit': limit});
    return readMapList(res, 'people').map(PersonCard.fromJson).toList();
  }

  Future<List<PersonCard>> loadPeopleYouMayKnow({int limit = 8}) async {
    final res = await _rpc.query('people', 'PeopleYouMayKnow', {'limit': limit});
    return readMapList(res, 'suggestions').map(PersonCard.fromJson).toList();
  }

  Future<String> sendFriendRequest(String username) async {
    final res = await _rpc.mutate('people', 'SendFriendRequest', {
      'username': username,
    });
    return readString(res, 'status', fallback: 'pending');
  }

  Future<void> dismissSuggestion(String username) async {
    await _rpc.mutate('people', 'DismissSuggestion', {'username': username});
  }

  Future<bool> completeOnboarding() async {
    final res = await _rpc.mutate('people', 'CompleteOnboarding', const {});
    return readBool(res, 'completed');
  }

  // ---- Welcome / Record Claim ----

  Future<int> getRecordWaiting() async {
    final res = await _rpc.query('credentials', 'RecordWaiting');
    return readInt(res, 'count');
  }

  Future<int> claimRecordEntries() async {
    final res = await _rpc.mutate('credentials', 'ClaimRecordEntries', const {});
    return readInt(res, 'claimed');
  }

  // ---- Account Deletion ----

  Future<MyProfile> getMyProfile() async {
    final res = await _rpc.query('people', 'GetMyProfile');
    return MyProfile.fromJson(res);
  }

  Future<String> requestAccountDeletion() async {
    final res = await _rpc.mutate('identity', 'RequestAccountDeletion', const {});
    return readString(res, 'deleteAfter', snake: 'delete_after');
  }

  Future<void> cancelAccountDeletion() async {
    await _rpc.mutate('identity', 'CancelAccountDeletion', const {});
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    ref.watch(rpcClientProvider),
    cache: ref.watch(offlineCacheProvider),
    config: ref.watch(apiConfigProvider),
  );
});
