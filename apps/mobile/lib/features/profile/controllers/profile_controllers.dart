import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/profile_models.dart';
import '../../../core/network/pdf_downloader.dart';
import '../../../core/network/skilient_exception.dart';
import '../../../core/providers.dart';
import '../data/profile_models.dart';
import '../data/profile_repository.dart';

String formatProfileError(Object err) {
  if (err is SkilientRefusalException) return err.message;
  if (err is SkilientNetworkException) return err.message;
  return 'Something went wrong. Try again.';
}

// ---------------------------------------------------------------------------
// Me Hub Summary (tier + department)
// ---------------------------------------------------------------------------

@immutable
class MeHubSummary {
  const MeHubSummary({
    this.tier = '',
    this.department = '',
    this.programme = '',
    this.graduationYear = 0,
  });

  final String tier;
  final String department;
  final String programme;
  final int graduationYear;
}

final meHubSummaryProvider = FutureProvider.autoDispose<MeHubSummary>((ref) async {
  final session = ref.watch(sessionProvider);
  final me = session.shell?.me;
  if (me == null || me.userId.isEmpty) return const MeHubSummary();

  final repo = ref.watch(profileRepositoryProvider);
  final tiersFuture = repo.fetchTiers([me.userId]);
  MyProfile? profile;
  try {
    profile = await repo.getMyProfile();
  } catch (_) {}
  final tiers = await tiersFuture;

  return MeHubSummary(
    tier: tiers[me.userId] ?? '',
    department: profile?.department ?? '',
    programme: profile?.programme ?? '',
    graduationYear: profile?.graduationYear ?? 0,
  );
});

// ---------------------------------------------------------------------------
// Student Profile Controller (/u/:username)
// ---------------------------------------------------------------------------

@immutable
class StudentProfileState {
  const StudentProfileState({
    this.loading = true,
    this.busy = false,
    this.data,
    this.error,
  });

  final bool loading;
  final bool busy;
  final ProfileViewData? data;
  final String? error;

  StudentProfileState copyWith({
    bool? loading,
    bool? busy,
    ProfileViewData? data,
    String? error,
    bool clearError = false,
  }) =>
      StudentProfileState(
        loading: loading ?? this.loading,
        busy: busy ?? this.busy,
        data: data ?? this.data,
        error: clearError ? null : (error ?? this.error),
      );
}

class StudentProfileController extends Notifier<StudentProfileState> {
  StudentProfileController(this.username);
  final String username;

  @override
  StudentProfileState build() {
    Future.microtask(load);
    return const StudentProfileState(loading: true);
  }

  Future<void> load() async {
    if (!ref.mounted) return;
    state = state.copyWith(loading: true, clearError: true);
    try {
      final data = await ref
          .read(profileRepositoryProvider)
          .getStudentProfile(username);
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, data: data, clearError: true);
    } catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, error: formatProfileError(err));
    }
  }

  Future<void> sendFriendRequest() async {
    final current = state.data;
    if (current == null) return;
    state = state.copyWith(busy: true, clearError: true);
    try {
      final status = await ref
          .read(profileRepositoryProvider)
          .sendFriendRequest(current.username);
      if (!ref.mounted) return;
      state = state.copyWith(
        busy: false,
        data: current.copyWith(
          friendshipState: status == 'accepted' ? 'friends' : 'sent',
        ),
      );
    } catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(busy: false, error: formatProfileError(err));
    }
  }

  Future<void> respondFriendRequest({required bool accept}) async {
    final current = state.data;
    if (current == null || current.friendRequestId.isEmpty) return;
    state = state.copyWith(busy: true, clearError: true);
    try {
      await ref.read(profileRepositoryProvider).respondFriendRequest(
            requestId: current.friendRequestId,
            accept: accept,
          );
      if (!ref.mounted) return;
      state = state.copyWith(
        busy: false,
        data: current.copyWith(
          friendshipState: accept ? 'friends' : 'none',
          friendRequestId: '',
        ),
      );
    } catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(busy: false, error: formatProfileError(err));
    }
  }

  Future<void> cancelFriendRequest() async {
    final current = state.data;
    if (current == null || current.friendRequestId.isEmpty) return;
    state = state.copyWith(busy: true, clearError: true);
    try {
      await ref
          .read(profileRepositoryProvider)
          .cancelFriendRequest(current.friendRequestId);
      if (!ref.mounted) return;
      state = state.copyWith(
        busy: false,
        data: current.copyWith(friendshipState: 'none', friendRequestId: ''),
      );
    } catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(busy: false, error: formatProfileError(err));
    }
  }

  Future<void> unfriend() async {
    final current = state.data;
    if (current == null) return;
    state = state.copyWith(busy: true, clearError: true);
    try {
      await ref.read(profileRepositoryProvider).unfriend(current.username);
      if (!ref.mounted) return;
      state = state.copyWith(
        busy: false,
        data: current.copyWith(friendshipState: 'none'),
      );
    } catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(busy: false, error: formatProfileError(err));
    }
  }

  Future<String?> openDm() async {
    final current = state.data;
    if (current == null) return null;
    state = state.copyWith(busy: true, clearError: true);
    try {
      final threadId = await ref
          .read(profileRepositoryProvider)
          .openOrCreateDm(current.username);
      if (!ref.mounted) return null;
      state = state.copyWith(busy: false);
      return threadId.isEmpty ? null : threadId;
    } catch (err) {
      if (!ref.mounted) return null;
      state = state.copyWith(busy: false, error: formatProfileError(err));
      return null;
    }
  }

  Future<bool> blockUser() async {
    final current = state.data;
    if (current == null) return false;
    state = state.copyWith(busy: true, clearError: true);
    try {
      await ref.read(profileRepositoryProvider).blockUser(current.username);
      if (!ref.mounted) return false;
      state = state.copyWith(
        busy: false,
        data: const ProfileViewData(accessState: ProfileAccessState.notFound),
      );
      return true;
    } catch (err) {
      if (!ref.mounted) return false;
      state = state.copyWith(busy: false, error: formatProfileError(err));
      return false;
    }
  }

  Future<bool> muteUser() async {
    final current = state.data;
    if (current == null) return false;
    state = state.copyWith(busy: true, clearError: true);
    try {
      await ref
          .read(profileRepositoryProvider)
          .muteUser(current.username, mute: true);
      if (!ref.mounted) return false;
      state = state.copyWith(busy: false);
      return true;
    } catch (err) {
      if (!ref.mounted) return false;
      state = state.copyWith(busy: false, error: formatProfileError(err));
      return false;
    }
  }

  Future<bool> saveProfileEdits({
    String? fullName,
    String? bio,
    String? department,
    String? programme,
    String? campus,
    int? graduationYear,
    List<String>? lookingFor,
  }) async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      await ref.read(profileRepositoryProvider).updateProfile(
            fullName: fullName,
            bio: bio,
            department: department,
            programme: programme,
            campus: campus,
            graduationYear: graduationYear,
            lookingFor: lookingFor,
          );
      if (!ref.mounted) return false;
      await load();
      return true;
    } catch (err) {
      if (!ref.mounted) return false;
      state = state.copyWith(busy: false, error: formatProfileError(err));
      return false;
    }
  }

  Future<bool> updateAvatar(Uint8List bytes) async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      final path =
          await ref.read(profileRepositoryProvider).uploadAndSetAvatar(bytes);
      if (!ref.mounted) return false;
      final current = state.data;
      if (current != null) {
        state = state.copyWith(
          busy: false,
          data: current.copyWith(avatarPath: path),
        );
      } else {
        state = state.copyWith(busy: false);
      }
      return true;
    } catch (err) {
      if (!ref.mounted) return false;
      state = state.copyWith(busy: false, error: formatProfileError(err));
      return false;
    }
  }
}

final studentProfileControllerProvider = NotifierProvider.autoDispose
    .family<StudentProfileController, StudentProfileState, String>(
  StudentProfileController.new,
);

// ---------------------------------------------------------------------------
// Skills Controller (/skills)
// ---------------------------------------------------------------------------

@immutable
class SkillsState {
  const SkillsState({
    this.loading = true,
    this.saving = false,
    this.data,
    this.error,
  });

  final bool loading;
  final bool saving;
  final SkillsPageData? data;
  final String? error;

  SkillsState copyWith({
    bool? loading,
    bool? saving,
    SkillsPageData? data,
    String? error,
    bool clearError = false,
  }) =>
      SkillsState(
        loading: loading ?? this.loading,
        saving: saving ?? this.saving,
        data: data ?? this.data,
        error: clearError ? null : (error ?? this.error),
      );
}

class SkillsController extends Notifier<SkillsState> {
  @override
  SkillsState build() {
    Future.microtask(load);
    return const SkillsState(loading: true);
  }

  Future<void> load() async {
    if (!ref.mounted) return;
    state = state.copyWith(loading: true, clearError: true);
    try {
      final data = await ref.read(profileRepositoryProvider).getMySkills();
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, data: data, clearError: true);
    } catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, error: formatProfileError(err));
    }
  }

  Future<bool> saveClaimedSkills(List<String> skillIds) async {
    state = state.copyWith(saving: true, clearError: true);
    try {
      final saved = await ref
          .read(profileRepositoryProvider)
          .setClaimedSkills(skillIds);
      if (!ref.mounted) return false;
      final current = state.data;
      if (current != null) {
        final byId = {for (final c in current.catalogue) c.id: c};
        final verifiedIds = current.verified.map((v) => v.skillId).toSet();
        final claimed = saved
            .where((id) => !verifiedIds.contains(id))
            .map((id) => byId[id] ?? SkillCatalogueEntry(id: id, name: id))
            .toList();
        state = state.copyWith(
          saving: false,
          data: current.copyWith(claimed: claimed),
        );
      } else {
        state = state.copyWith(saving: false);
      }
      return true;
    } catch (err) {
      if (!ref.mounted) return false;
      state = state.copyWith(saving: false, error: formatProfileError(err));
      return false;
    }
  }
}

final skillsControllerProvider =
    NotifierProvider.autoDispose<SkillsController, SkillsState>(
  SkillsController.new,
);

final skillEvidenceProvider =
    FutureProvider.autoDispose.family<SkillEvidenceData, String>(
  (ref, skillId) =>
      ref.watch(profileRepositoryProvider).getSkillEvidence(skillId),
);

// ---------------------------------------------------------------------------
// The Record Controller (/record)
// ---------------------------------------------------------------------------

@immutable
class RecordState {
  const RecordState({
    this.loading = true,
    this.busy = false,
    this.exporting = false,
    this.data,
    this.error,
  });

  final bool loading;
  final bool busy;
  final bool exporting;
  final RecordPageData? data;
  final String? error;

  RecordState copyWith({
    bool? loading,
    bool? busy,
    bool? exporting,
    RecordPageData? data,
    String? error,
    bool clearError = false,
  }) =>
      RecordState(
        loading: loading ?? this.loading,
        busy: busy ?? this.busy,
        exporting: exporting ?? this.exporting,
        data: data ?? this.data,
        error: clearError ? null : (error ?? this.error),
      );
}

class RecordController extends Notifier<RecordState> {
  @override
  RecordState build() {
    Future.microtask(load);
    return const RecordState(loading: true);
  }

  Future<void> load() async {
    if (!ref.mounted) return;
    state = state.copyWith(loading: true, clearError: true);
    try {
      final data = await ref.read(profileRepositoryProvider).getMyRecord();
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, data: data, clearError: true);
    } catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, error: formatProfileError(err));
    }
  }

  Future<void> toggleDisplay({
    required String entryId,
    required bool pinned,
    required bool hidden,
  }) async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      await ref.read(profileRepositoryProvider).setRecordDisplay(
            entryId: entryId,
            pinned: pinned,
            hidden: hidden,
          );
      if (!ref.mounted) return;
      final current = state.data;
      if (current != null) {
        final updated = current.entries
            .map(
              (e) => e.id == entryId
                  ? e.copyWith(pinned: pinned, hidden: hidden)
                  : e,
            )
            .toList();
        state = state.copyWith(
          busy: false,
          data: current.copyWith(entries: updated),
        );
      } else {
        state = state.copyWith(busy: false);
      }
    } catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(busy: false, error: formatProfileError(err));
    }
  }

  Future<bool> reportMistake({
    required String entryId,
    required String note,
  }) async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      await ref.read(profileRepositoryProvider).reportRecordMistake(
            entryId: entryId,
            note: note,
          );
      if (!ref.mounted) return false;
      final current = state.data;
      if (current != null) {
        final updated = current.entries
            .map((e) => e.id == entryId ? e.copyWith(mistakeOpen: true) : e)
            .toList();
        state = state.copyWith(
          busy: false,
          data: current.copyWith(entries: updated),
        );
      } else {
        state = state.copyWith(busy: false);
      }
      return true;
    } catch (err) {
      if (!ref.mounted) return false;
      state = state.copyWith(busy: false, error: formatProfileError(err));
      return false;
    }
  }

  Future<int?> claimWaitingEntries() async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      final count =
          await ref.read(profileRepositoryProvider).claimRecordEntries();
      if (!ref.mounted) return null;
      await load();
      return count;
    } catch (err) {
      if (!ref.mounted) return null;
      state = state.copyWith(busy: false, error: formatProfileError(err));
      return null;
    }
  }

  Future<String?> startClaimEmail(String email) async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      final challengeId =
          await ref.read(profileRepositoryProvider).startClaimEmail(email);
      if (!ref.mounted) return null;
      state = state.copyWith(busy: false);
      return challengeId;
    } catch (err) {
      if (!ref.mounted) return null;
      state = state.copyWith(busy: false, error: formatProfileError(err));
      return null;
    }
  }

  Future<int?> confirmClaimEmail({
    required String challengeId,
    required String email,
    required String code,
  }) async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      final count = await ref.read(profileRepositoryProvider).confirmClaimEmail(
            challengeId: challengeId,
            email: email,
            code: code,
          );
      if (!ref.mounted) return null;
      await load();
      return count;
    } catch (err) {
      if (!ref.mounted) return null;
      state = state.copyWith(busy: false, error: formatProfileError(err));
      return null;
    }
  }

  Future<({String linkId, String token})?> createShareLink({
    required String label,
    required int days,
  }) async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      final created =
          await ref.read(profileRepositoryProvider).createRecordShareLink(
                label: label,
                days: days,
              );
      if (!ref.mounted) return null;
      await load();
      return created;
    } catch (err) {
      if (!ref.mounted) return null;
      state = state.copyWith(busy: false, error: formatProfileError(err));
      return null;
    }
  }

  Future<void> revokeShareLink(String linkId) async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      await ref
          .read(profileRepositoryProvider)
          .revokeRecordShareLink(linkId);
      if (!ref.mounted) return;
      final current = state.data;
      if (current != null) {
        state = state.copyWith(
          busy: false,
          data: current.copyWith(
            links: current.links.where((l) => l.id != linkId).toList(),
          ),
        );
      } else {
        state = state.copyWith(busy: false);
      }
    } catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(busy: false, error: formatProfileError(err));
    }
  }

  Future<DownloadedPdf?> exportPdf({
    required String kind,
    String? entryId,
  }) async {
    state = state.copyWith(exporting: true, clearError: true);
    try {
      final pdf = await ref
          .read(profileRepositoryProvider)
          .downloadRecordPdf(kind: kind, entryId: entryId);
      if (!ref.mounted) return null;
      await ref.read(profileShareFileProvider)(
        filePath: pdf.filePath,
        subject: kind == 'certificate'
            ? 'Skilient Record Certificate'
            : 'Skilient Co-Curricular Record Transcript',
      );
      if (!ref.mounted) return pdf;
      state = state.copyWith(exporting: false);
      return pdf;
    } catch (err) {
      if (!ref.mounted) return null;
      state = state.copyWith(exporting: false, error: formatProfileError(err));
      return null;
    }
  }
}

final recordControllerProvider =
    NotifierProvider.autoDispose<RecordController, RecordState>(
  RecordController.new,
);

// ---------------------------------------------------------------------------
// Credentials Controller (/credentials)
// ---------------------------------------------------------------------------

@immutable
class CredentialsState {
  const CredentialsState({
    this.loading = true,
    this.busy = false,
    this.data,
    this.error,
  });

  final bool loading;
  final bool busy;
  final CredentialsPageData? data;
  final String? error;

  CredentialsState copyWith({
    bool? loading,
    bool? busy,
    CredentialsPageData? data,
    String? error,
    bool clearError = false,
  }) =>
      CredentialsState(
        loading: loading ?? this.loading,
        busy: busy ?? this.busy,
        data: data ?? this.data,
        error: clearError ? null : (error ?? this.error),
      );
}

class CredentialsController extends Notifier<CredentialsState> {
  @override
  CredentialsState build() {
    Future.microtask(load);
    return const CredentialsState(loading: true);
  }

  Future<void> load() async {
    if (!ref.mounted) return;
    state = state.copyWith(loading: true, clearError: true);
    try {
      final myId = ref.read(sessionProvider).shell?.me.userId ?? '';
      final data =
          await ref.read(profileRepositoryProvider).getMyCredentials(myId);
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, data: data, clearError: true);
    } catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, error: formatProfileError(err));
    }
  }

  Future<bool> submitCredential({
    required PickedUploadFile file,
    required String title,
    required String issuer,
    required String issuedOn,
    String expiresOn = '',
    String verifyUrl = '',
  }) async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      await ref.read(profileRepositoryProvider).uploadAndSubmitCredential(
            file: file,
            title: title,
            issuer: issuer,
            issuedOn: issuedOn,
            expiresOn: expiresOn,
            verifyUrl: verifyUrl,
          );
      if (!ref.mounted) return false;
      await load();
      return true;
    } catch (err) {
      if (!ref.mounted) return false;
      state = state.copyWith(busy: false, error: formatProfileError(err));
      return false;
    }
  }

  Future<void> deleteCredential(String id) async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      await ref.read(profileRepositoryProvider).deleteCredential(id);
      if (!ref.mounted) return;
      final current = state.data;
      if (current != null) {
        state = state.copyWith(
          busy: false,
          data: CredentialsPageData(
            uploaded: current.uploaded.where((c) => c.id != id).toList(),
            certificates: current.certificates,
          ),
        );
      } else {
        state = state.copyWith(busy: false);
      }
    } catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(busy: false, error: formatProfileError(err));
    }
  }
}

final credentialsControllerProvider =
    NotifierProvider.autoDispose<CredentialsController, CredentialsState>(
  CredentialsController.new,
);

// ---------------------------------------------------------------------------
// Score Controller (/score)
// ---------------------------------------------------------------------------

final scoreProvider = FutureProvider.autoDispose<ScoreDetailData>(
  (ref) => ref.watch(profileRepositoryProvider).getMyScore(),
);

// ---------------------------------------------------------------------------
// Verified CV Controller (/cv)
// ---------------------------------------------------------------------------

@immutable
class VerifiedCvState {
  const VerifiedCvState({
    this.loading = true,
    this.busy = false,
    this.exporting = false,
    this.selectedTemplate = 'standard',
    this.selectedPaper = 'a4',
    this.data,
    this.error,
  });

  final bool loading;
  final bool busy;
  final bool exporting;
  final String selectedTemplate;
  final String selectedPaper;
  final VerifiedCvPageData? data;
  final String? error;

  VerifiedCvState copyWith({
    bool? loading,
    bool? busy,
    bool? exporting,
    String? selectedTemplate,
    String? selectedPaper,
    VerifiedCvPageData? data,
    String? error,
    bool clearError = false,
  }) =>
      VerifiedCvState(
        loading: loading ?? this.loading,
        busy: busy ?? this.busy,
        exporting: exporting ?? this.exporting,
        selectedTemplate: selectedTemplate ?? this.selectedTemplate,
        selectedPaper: selectedPaper ?? this.selectedPaper,
        data: data ?? this.data,
        error: clearError ? null : (error ?? this.error),
      );
}

class VerifiedCvController extends Notifier<VerifiedCvState> {
  @override
  VerifiedCvState build() {
    Future.microtask(load);
    return const VerifiedCvState(loading: true);
  }

  Future<void> load() async {
    if (!ref.mounted) return;
    state = state.copyWith(loading: true, clearError: true);
    try {
      final data = await ref.read(profileRepositoryProvider).getMyCv();
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, data: data, clearError: true);
    } catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, error: formatProfileError(err));
    }
  }

  void setTemplate(String template) {
    state = state.copyWith(selectedTemplate: template);
  }

  void setPaper(String paper) {
    state = state.copyWith(selectedPaper: paper);
  }

  Future<bool> saveSettings(CvSettings settings) async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      await ref.read(profileRepositoryProvider).saveCvSettings(settings);
      if (!ref.mounted) return false;
      final current = state.data;
      if (current != null) {
        state = state.copyWith(
          busy: false,
          data: current.copyWith(settings: settings),
        );
      } else {
        state = state.copyWith(busy: false);
      }
      return true;
    } catch (err) {
      if (!ref.mounted) return false;
      state = state.copyWith(busy: false, error: formatProfileError(err));
      return false;
    }
  }

  Future<String?> issueCv(String action) async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      final res = await ref.read(profileRepositoryProvider).issueCv(action);
      if (!ref.mounted) return null;
      await load();
      return res.code;
    } catch (err) {
      if (!ref.mounted) return null;
      state = state.copyWith(busy: false, error: formatProfileError(err));
      return null;
    }
  }

  Future<void> revokeCv(String recordId) async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      await ref.read(profileRepositoryProvider).revokeCv(recordId);
      if (!ref.mounted) return;
      await load();
    } catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(busy: false, error: formatProfileError(err));
    }
  }

  Future<({String linkId, String token})?> createShareLink({
    required String label,
    required int days,
  }) async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      final created =
          await ref.read(profileRepositoryProvider).createCvShareLink(
                label: label,
                days: days,
              );
      if (!ref.mounted) return null;
      await load();
      return created;
    } catch (err) {
      if (!ref.mounted) return null;
      state = state.copyWith(busy: false, error: formatProfileError(err));
      return null;
    }
  }

  Future<void> revokeShareLink(String linkId) async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      await ref.read(profileRepositoryProvider).revokeCvShareLink(linkId);
      if (!ref.mounted) return;
      final current = state.data;
      if (current != null) {
        state = state.copyWith(
          busy: false,
          data: current.copyWith(
            links: current.links.where((l) => l.id != linkId).toList(),
          ),
        );
      } else {
        state = state.copyWith(busy: false);
      }
    } catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(busy: false, error: formatProfileError(err));
    }
  }

  Future<DownloadedPdf?> exportPdf() async {
    final recordId = state.data?.latest?.recordId ?? '';
    if (recordId.isEmpty) return null;
    state = state.copyWith(exporting: true, clearError: true);
    try {
      final pdf = await ref.read(profileRepositoryProvider).downloadCvPdf(
            recordId: recordId,
            template: state.selectedTemplate,
            paper: state.selectedPaper,
          );
      if (!ref.mounted) return null;
      await ref.read(profileShareFileProvider)(
        filePath: pdf.filePath,
        subject: 'Skilient Verified CV',
      );
      if (!ref.mounted) return pdf;
      state = state.copyWith(exporting: false);
      return pdf;
    } catch (err) {
      if (!ref.mounted) return null;
      state = state.copyWith(exporting: false, error: formatProfileError(err));
      return null;
    }
  }
}

final verifiedCvControllerProvider =
    NotifierProvider.autoDispose<VerifiedCvController, VerifiedCvState>(
  VerifiedCvController.new,
);

// ---------------------------------------------------------------------------
// Public Verification Checker Controller (/verify, /verify/:code)
// ---------------------------------------------------------------------------

@immutable
class VerifyCheckerState {
  const VerifyCheckerState({
    this.loading = false,
    this.result,
    this.error,
  });

  final bool loading;
  final VerificationResult? result;
  final String? error;

  VerifyCheckerState copyWith({
    bool? loading,
    VerificationResult? result,
    bool clearResult = false,
    String? error,
    bool clearError = false,
  }) =>
      VerifyCheckerState(
        loading: loading ?? this.loading,
        result: clearResult ? null : (result ?? this.result),
        error: clearError ? null : (error ?? this.error),
      );
}

class VerifyCheckerController extends Notifier<VerifyCheckerState> {
  @override
  VerifyCheckerState build() => const VerifyCheckerState();

  Future<void> verify(String code) async {
    final normalized = normalizeVerificationCode(code);
    if (normalized.isEmpty) {
      state = state.copyWith(
        error: 'Enter a verification code from a CV or Record certificate.',
      );
      return;
    }
    state = state.copyWith(loading: true, clearError: true);
    try {
      final result =
          await ref.read(profileRepositoryProvider).verifyCode(normalized);
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, result: result, clearError: true);
    } catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, error: formatProfileError(err));
    }
  }
}

final verifyCheckerControllerProvider =
    NotifierProvider.autoDispose<VerifyCheckerController, VerifyCheckerState>(
  VerifyCheckerController.new,
);

// ---------------------------------------------------------------------------
// Friends Controller (/friends)
// ---------------------------------------------------------------------------

@immutable
class FriendsState {
  const FriendsState({
    this.loading = true,
    this.busy = false,
    this.searching = false,
    this.query = '',
    this.data,
    this.searchResults = const [],
    this.error,
  });

  final bool loading;
  final bool busy;
  final bool searching;
  final String query;
  final FriendsPageData? data;
  final List<PeopleSearchHit> searchResults;
  final String? error;

  FriendsState copyWith({
    bool? loading,
    bool? busy,
    bool? searching,
    String? query,
    FriendsPageData? data,
    List<PeopleSearchHit>? searchResults,
    String? error,
    bool clearError = false,
  }) =>
      FriendsState(
        loading: loading ?? this.loading,
        busy: busy ?? this.busy,
        searching: searching ?? this.searching,
        query: query ?? this.query,
        data: data ?? this.data,
        searchResults: searchResults ?? this.searchResults,
        error: clearError ? null : (error ?? this.error),
      );
}

class FriendsController extends Notifier<FriendsState> {
  @override
  FriendsState build() {
    Future.microtask(load);
    return const FriendsState(loading: true);
  }

  Future<void> load() async {
    if (!ref.mounted) return;
    state = state.copyWith(loading: true, clearError: true);
    try {
      final data = await ref.read(profileRepositoryProvider).getFriendsData();
      if (!ref.mounted) return;
      final currentBadges = ref.read(shellCountsProvider);
      ref
          .read(shellCountsProvider.notifier)
          .update(currentBadges.copyWith(friends: data.incoming.length));
      state = state.copyWith(loading: false, data: data, clearError: true);
    } catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, error: formatProfileError(err));
    }
  }

  Future<void> search(String query) async {
    final trimmed = query.trim();
    state = state.copyWith(query: trimmed, clearError: true);
    if (trimmed.isEmpty) {
      state = state.copyWith(searching: false, searchResults: const []);
      return;
    }
    state = state.copyWith(searching: true);
    try {
      final hits =
          await ref.read(profileRepositoryProvider).searchPeople(trimmed);
      if (!ref.mounted) return;
      state = state.copyWith(searching: false, searchResults: hits);
    } catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(searching: false, error: formatProfileError(err));
    }
  }

  Future<void> respond(String requestId, {required bool accept}) async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      await ref.read(profileRepositoryProvider).respondFriendRequest(
            requestId: requestId,
            accept: accept,
          );
      if (!ref.mounted) return;
      await load();
      state = state.copyWith(busy: false);
    } catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(busy: false, error: formatProfileError(err));
    }
  }

  Future<void> cancelSent(String requestId) async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      await ref.read(profileRepositoryProvider).cancelFriendRequest(requestId);
      if (!ref.mounted) return;
      await load();
      state = state.copyWith(busy: false);
    } catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(busy: false, error: formatProfileError(err));
    }
  }

  Future<void> unfriend(String username) async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      await ref.read(profileRepositoryProvider).unfriend(username);
      if (!ref.mounted) return;
      await load();
      state = state.copyWith(busy: false);
    } catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(busy: false, error: formatProfileError(err));
    }
  }

  Future<void> sendRequest(String username) async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      final status =
          await ref.read(profileRepositoryProvider).sendFriendRequest(username);
      if (!ref.mounted) return;
      final updatedHits = state.searchResults
          .map(
            (h) => h.person.username == username
                ? h.copyWith(
                    friendship:
                        status == 'accepted' ? 'friends' : 'request_sent',
                  )
                : h,
          )
          .toList();
      state = state.copyWith(busy: false, searchResults: updatedHits);
      unawaited(load());
    } catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(busy: false, error: formatProfileError(err));
    }
  }
}

final friendsControllerProvider =
    NotifierProvider.autoDispose<FriendsController, FriendsState>(
  FriendsController.new,
);

// ---------------------------------------------------------------------------
// Notifications Controller (/notifications)
// ---------------------------------------------------------------------------

@immutable
class NotificationsState {
  const NotificationsState({
    this.loading = true,
    this.loadingMore = false,
    this.markingAll = false,
    this.selectedGroup = NotificationGroup.all,
    this.items = const [],
    this.unreadCount = 0,
    this.hasMore = false,
    this.error,
  });

  final bool loading;
  final bool loadingMore;
  final bool markingAll;
  final NotificationGroup selectedGroup;
  final List<AppNotification> items;
  final int unreadCount;
  final bool hasMore;
  final String? error;

  List<AppNotification> get visibleItems {
    if (selectedGroup == NotificationGroup.all) return items;
    return items
        .where((n) => notificationGroupForCategory(n.category) == selectedGroup)
        .toList();
  }

  NotificationsState copyWith({
    bool? loading,
    bool? loadingMore,
    bool? markingAll,
    NotificationGroup? selectedGroup,
    List<AppNotification>? items,
    int? unreadCount,
    bool? hasMore,
    String? error,
    bool clearError = false,
  }) =>
      NotificationsState(
        loading: loading ?? this.loading,
        loadingMore: loadingMore ?? this.loadingMore,
        markingAll: markingAll ?? this.markingAll,
        selectedGroup: selectedGroup ?? this.selectedGroup,
        items: items ?? this.items,
        unreadCount: unreadCount ?? this.unreadCount,
        hasMore: hasMore ?? this.hasMore,
        error: clearError ? null : (error ?? this.error),
      );
}

class NotificationsController extends Notifier<NotificationsState> {
  @override
  NotificationsState build() {
    Future.microtask(load);
    return const NotificationsState(loading: true);
  }

  Future<void> load() async {
    if (!ref.mounted) return;
    state = state.copyWith(loading: true, clearError: true);
    try {
      final res =
          await ref.read(profileRepositoryProvider).getNotifications(limit: 50);
      if (!ref.mounted) return;
      ref
          .read(shellCountsProvider.notifier)
          .setNotificationCount(res.unreadCount);
      state = state.copyWith(
        loading: false,
        items: res.items,
        unreadCount: res.unreadCount,
        hasMore: res.items.length >= 50,
        clearError: true,
      );
    } catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, error: formatProfileError(err));
    }
  }

  void setGroup(NotificationGroup group) {
    state = state.copyWith(selectedGroup: group);
  }

  Future<void> markRead(AppNotification notification) async {
    if (!notification.isUnread) return;
    final nowIso = DateTime.now().toUtc().toIso8601String();
    final updated = state.items
        .map(
          (n) => n.id == notification.id
              ? AppNotification(
                  id: n.id,
                  type: n.type,
                  category: n.category,
                  createdAt: n.createdAt,
                  actorUsername: n.actorUsername,
                  actorName: n.actorName,
                  actorAvatarPath: n.actorAvatarPath,
                  entityType: n.entityType,
                  entityId: n.entityId,
                  data: n.data,
                  readAt: nowIso,
                )
              : n,
        )
        .toList();
    final nextUnread = (state.unreadCount - 1).clamp(0, 99999);
    state = state.copyWith(items: updated, unreadCount: nextUnread);
    ref.read(shellCountsProvider.notifier).setNotificationCount(nextUnread);

    try {
      await ref
          .read(profileRepositoryProvider)
          .markNotificationRead(notification.id);
    } catch (_) {}
  }

  Future<void> markAllRead() async {
    state = state.copyWith(markingAll: true, clearError: true);
    try {
      await ref.read(profileRepositoryProvider).markAllNotificationsRead();
      if (!ref.mounted) return;
      final nowIso = DateTime.now().toUtc().toIso8601String();
      final updated = state.items
          .map(
            (n) => n.isUnread
                ? AppNotification(
                    id: n.id,
                    type: n.type,
                    category: n.category,
                    createdAt: n.createdAt,
                    actorUsername: n.actorUsername,
                    actorName: n.actorName,
                    actorAvatarPath: n.actorAvatarPath,
                    entityType: n.entityType,
                    entityId: n.entityId,
                    data: n.data,
                    readAt: nowIso,
                  )
                : n,
          )
          .toList();
      ref.read(shellCountsProvider.notifier).setNotificationCount(0);
      state = state.copyWith(
        markingAll: false,
        items: updated,
        unreadCount: 0,
      );
    } catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(markingAll: false, error: formatProfileError(err));
    }
  }

  Future<void> loadMore() async {
    if (state.loadingMore || !state.hasMore || state.items.isEmpty) return;
    state = state.copyWith(loadingMore: true, clearError: true);
    try {
      final before = state.items.last.createdAt;
      final res = await ref
          .read(profileRepositoryProvider)
          .getNotifications(before: before, limit: 50);
      if (!ref.mounted) return;
      state = state.copyWith(
        loadingMore: false,
        items: [...state.items, ...res.items],
        hasMore: res.items.length >= 50,
      );
    } catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(
        loadingMore: false,
        error: formatProfileError(err),
      );
    }
  }
}

final notificationsControllerProvider =
    NotifierProvider.autoDispose<NotificationsController, NotificationsState>(
  NotificationsController.new,
);

// ---------------------------------------------------------------------------
// Settings, Security, Chat Prefs, GitHub, Feedback, Appeals Controllers
// ---------------------------------------------------------------------------

@immutable
class SettingsData {
  const SettingsData({
    required this.profile,
    required this.blocks,
    required this.mutes,
    required this.emailCategories,
  });

  final MyProfile profile;
  final List<RelationUserItem> blocks;
  final List<RelationUserItem> mutes;
  final List<EmailNotifCategory> emailCategories;

  SettingsData copyWith({
    MyProfile? profile,
    List<RelationUserItem>? blocks,
    List<RelationUserItem>? mutes,
    List<EmailNotifCategory>? emailCategories,
  }) =>
      SettingsData(
        profile: profile ?? this.profile,
        blocks: blocks ?? this.blocks,
        mutes: mutes ?? this.mutes,
        emailCategories: emailCategories ?? this.emailCategories,
      );
}

@immutable
class SettingsState {
  const SettingsState({
    this.loading = true,
    this.saving = false,
    this.data,
    this.error,
  });

  final bool loading;
  final bool saving;
  final SettingsData? data;
  final String? error;

  SettingsState copyWith({
    bool? loading,
    bool? saving,
    SettingsData? data,
    String? error,
    bool clearError = false,
  }) =>
      SettingsState(
        loading: loading ?? this.loading,
        saving: saving ?? this.saving,
        data: data ?? this.data,
        error: clearError ? null : (error ?? this.error),
      );
}

class SettingsController extends Notifier<SettingsState> {
  @override
  SettingsState build() {
    Future.microtask(load);
    return const SettingsState(loading: true);
  }

  Future<void> load() async {
    if (!ref.mounted) return;
    state = state.copyWith(loading: true, clearError: true);
    try {
      final repo = ref.read(profileRepositoryProvider);
      final profile = await repo.getMyProfile();
      List<RelationUserItem> blocks = const [];
      List<RelationUserItem> mutes = const [];
      List<EmailNotifCategory> emailCats = const [];
      try {
        blocks = await repo.listBlocks();
      } catch (_) {}
      try {
        mutes = await repo.listMutes();
      } catch (_) {}
      try {
        emailCats = await repo.getEmailNotificationSettings();
      } catch (_) {}
      if (!ref.mounted) return;
      state = state.copyWith(
        loading: false,
        data: SettingsData(
          profile: profile,
          blocks: blocks,
          mutes: mutes,
          emailCategories: emailCats,
        ),
        clearError: true,
      );
    } catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, error: formatProfileError(err));
    }
  }

  Future<void> setVisibility(String visibility) async {
    state = state.copyWith(saving: true, clearError: true);
    try {
      await ref
          .read(profileRepositoryProvider)
          .updateProfile(visibility: visibility);
      if (!ref.mounted) return;
      await load();
      state = state.copyWith(saving: false);
    } catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(saving: false, error: formatProfileError(err));
    }
  }

  Future<void> setRecruiterVisible(bool visible) async {
    state = state.copyWith(saving: true, clearError: true);
    try {
      await ref
          .read(profileRepositoryProvider)
          .updateProfile(recruiterVisible: visible);
      if (!ref.mounted) return;
      await load();
      state = state.copyWith(saving: false);
    } catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(saving: false, error: formatProfileError(err));
    }
  }

  Future<void> setLeaderboardOptOut(bool optOut) async {
    state = state.copyWith(saving: true, clearError: true);
    try {
      await ref.read(profileRepositoryProvider).setLeaderboardOptOut(optOut);
      if (!ref.mounted) return;
      await load();
      state = state.copyWith(saving: false);
    } catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(saving: false, error: formatProfileError(err));
    }
  }

  Future<void> unblock(String username) async {
    state = state.copyWith(saving: true, clearError: true);
    try {
      await ref.read(profileRepositoryProvider).unblockUser(username);
      if (!ref.mounted) return;
      final current = state.data;
      if (current != null) {
        state = state.copyWith(
          saving: false,
          data: current.copyWith(
            blocks: current.blocks
                .where((b) => b.username != username)
                .toList(),
          ),
        );
      } else {
        state = state.copyWith(saving: false);
      }
    } catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(saving: false, error: formatProfileError(err));
    }
  }

  Future<void> unmute(String username) async {
    state = state.copyWith(saving: true, clearError: true);
    try {
      await ref
          .read(profileRepositoryProvider)
          .muteUser(username, mute: false);
      if (!ref.mounted) return;
      final current = state.data;
      if (current != null) {
        state = state.copyWith(
          saving: false,
          data: current.copyWith(
            mutes: current.mutes
                .where((m) => m.username != username)
                .toList(),
          ),
        );
      } else {
        state = state.copyWith(saving: false);
      }
    } catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(saving: false, error: formatProfileError(err));
    }
  }

  Future<void> setEmailPref(String category, String channel) async {
    state = state.copyWith(saving: true, clearError: true);
    try {
      await ref.read(profileRepositoryProvider).setEmailNotificationPref(
            category: category,
            channel: channel,
          );
      if (!ref.mounted) return;
      final current = state.data;
      if (current != null) {
        final next = current.emailCategories
            .map(
              (c) => c.category == category ? c.copyWith(channel: channel) : c,
            )
            .toList();
        state = state.copyWith(
          saving: false,
          data: current.copyWith(emailCategories: next),
        );
      } else {
        state = state.copyWith(saving: false);
      }
    } catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(saving: false, error: formatProfileError(err));
    }
  }
}

final settingsControllerProvider =
    NotifierProvider.autoDispose<SettingsController, SettingsState>(
  SettingsController.new,
);

@immutable
class SecurityState {
  const SecurityState({
    this.loading = true,
    this.busy = false,
    this.data,
    this.error,
  });

  final bool loading;
  final bool busy;
  final SecurityPageData? data;
  final String? error;

  SecurityState copyWith({
    bool? loading,
    bool? busy,
    SecurityPageData? data,
    String? error,
    bool clearError = false,
  }) =>
      SecurityState(
        loading: loading ?? this.loading,
        busy: busy ?? this.busy,
        data: data ?? this.data,
        error: clearError ? null : (error ?? this.error),
      );
}

class SecurityController extends Notifier<SecurityState> {
  @override
  SecurityState build() {
    Future.microtask(load);
    return const SecurityState(loading: true);
  }

  Future<void> load() async {
    if (!ref.mounted) return;
    state = state.copyWith(loading: true, clearError: true);
    try {
      final data =
          await ref.read(profileRepositoryProvider).getSecurityData();
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, data: data, clearError: true);
    } catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, error: formatProfileError(err));
    }
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      final tokens = await ref.read(profileRepositoryProvider).changePassword(
            currentPassword: currentPassword,
            newPassword: newPassword,
          );
      if (!ref.mounted) return false;
      if (tokens != null) {
        await ref.read(tokenStoreProvider).write(tokens);
        ref.read(sessionProvider.notifier).onTokensRotated(tokens);
      }
      await load();
      state = state.copyWith(busy: false);
      return true;
    } catch (err) {
      if (!ref.mounted) return false;
      state = state.copyWith(busy: false, error: formatProfileError(err));
      return false;
    }
  }

  Future<TotpEnrollment?> startTotp() async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      final enrollment = await ref.read(profileRepositoryProvider).enrollTotp();
      if (!ref.mounted) return null;
      state = state.copyWith(busy: false);
      return enrollment;
    } catch (err) {
      if (!ref.mounted) return null;
      state = state.copyWith(busy: false, error: formatProfileError(err));
      return null;
    }
  }

  Future<bool> verifyTotp({
    required String factorId,
    required String code,
  }) async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      final tokens = await ref.read(profileRepositoryProvider).verifyTotp(
            factorId: factorId,
            code: code,
          );
      if (!ref.mounted) return false;
      if (tokens != null) {
        await ref.read(tokenStoreProvider).write(tokens);
        ref.read(sessionProvider.notifier).onTokensRotated(tokens);
      }
      await load();
      state = state.copyWith(busy: false);
      return true;
    } catch (err) {
      if (!ref.mounted) return false;
      state = state.copyWith(busy: false, error: formatProfileError(err));
      return false;
    }
  }

  Future<bool> removeTotp(String factorId) async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      await ref.read(profileRepositoryProvider).removeTotp(factorId);
      if (!ref.mounted) return false;
      await load();
      state = state.copyWith(busy: false);
      return true;
    } catch (err) {
      if (!ref.mounted) return false;
      state = state.copyWith(busy: false, error: formatProfileError(err));
      return false;
    }
  }

  Future<List<String>?> generateBackupCodes() async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      final codes =
          await ref.read(profileRepositoryProvider).createBackupCodes();
      if (!ref.mounted) return null;
      await load();
      state = state.copyWith(busy: false);
      return codes;
    } catch (err) {
      if (!ref.mounted) return null;
      state = state.copyWith(busy: false, error: formatProfileError(err));
      return null;
    }
  }

  Future<bool> deleteBackupCodes() async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      await ref.read(profileRepositoryProvider).deleteBackupCodes();
      if (!ref.mounted) return false;
      await load();
      state = state.copyWith(busy: false);
      return true;
    } catch (err) {
      if (!ref.mounted) return false;
      state = state.copyWith(busy: false, error: formatProfileError(err));
      return false;
    }
  }

  Future<bool> signOutOtherDevices() async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      await ref
          .read(profileRepositoryProvider)
          .signOutScope('SIGN_OUT_SCOPE_OTHERS');
      if (!ref.mounted) return false;
      await load();
      state = state.copyWith(busy: false);
      return true;
    } catch (err) {
      if (!ref.mounted) return false;
      state = state.copyWith(busy: false, error: formatProfileError(err));
      return false;
    }
  }

  Future<void> signOutEverywhere() async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      await ref
          .read(profileRepositoryProvider)
          .signOutScope('SIGN_OUT_SCOPE_GLOBAL');
    } catch (_) {}
    await ref.read(sessionProvider.notifier).clearLocalSession();
  }
}

final securityControllerProvider =
    NotifierProvider.autoDispose<SecurityController, SecurityState>(
  SecurityController.new,
);

@immutable
class ChatPrefsState {
  const ChatPrefsState({
    this.loading = true,
    this.saving = false,
    this.dmPolicy = 'university',
    this.showActive = true,
    this.readReceipts = true,
    this.error,
  });

  final bool loading;
  final bool saving;
  final String dmPolicy;
  final bool showActive;
  final bool readReceipts;
  final String? error;

  ChatPrefsState copyWith({
    bool? loading,
    bool? saving,
    String? dmPolicy,
    bool? showActive,
    bool? readReceipts,
    String? error,
    bool clearError = false,
  }) =>
      ChatPrefsState(
        loading: loading ?? this.loading,
        saving: saving ?? this.saving,
        dmPolicy: dmPolicy ?? this.dmPolicy,
        showActive: showActive ?? this.showActive,
        readReceipts: readReceipts ?? this.readReceipts,
        error: clearError ? null : (error ?? this.error),
      );
}

class ChatPrefsController extends Notifier<ChatPrefsState> {
  @override
  ChatPrefsState build() {
    Future.microtask(load);
    return const ChatPrefsState(loading: true);
  }

  Future<void> load() async {
    if (!ref.mounted) return;
    state = state.copyWith(loading: true, clearError: true);
    try {
      final profile = await ref.read(profileRepositoryProvider).getMyProfile();
      if (!ref.mounted) return;
      state = state.copyWith(
        loading: false,
        dmPolicy: profile.dmPolicy.isNotEmpty ? profile.dmPolicy : 'university',
        showActive: profile.showActive,
        readReceipts: profile.readReceipts,
        clearError: true,
      );
    } catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, error: formatProfileError(err));
    }
  }

  Future<bool> save({
    String? dmPolicy,
    bool? showActive,
    bool? readReceipts,
  }) async {
    final nextDm = dmPolicy ?? state.dmPolicy;
    final nextActive = showActive ?? state.showActive;
    final nextReceipts = readReceipts ?? state.readReceipts;
    state = state.copyWith(
      saving: true,
      dmPolicy: nextDm,
      showActive: nextActive,
      readReceipts: nextReceipts,
      clearError: true,
    );
    try {
      await ref.read(profileRepositoryProvider).setChatPrefs(
            dmPolicy: nextDm,
            showActive: nextActive,
            readReceipts: nextReceipts,
          );
      // Sync live Realtime presence opt-out immediately.
      ref.read(realtimeSocketProvider).setPresenceOptOut(!nextActive);
      if (!ref.mounted) return false;
      state = state.copyWith(saving: false);
      return true;
    } catch (err) {
      if (!ref.mounted) return false;
      state = state.copyWith(saving: false, error: formatProfileError(err));
      return false;
    }
  }
}

final chatPrefsControllerProvider =
    NotifierProvider.autoDispose<ChatPrefsController, ChatPrefsState>(
  ChatPrefsController.new,
);

@immutable
class GithubState {
  const GithubState({
    this.loading = true,
    this.busy = false,
    this.data,
    this.error,
  });

  final bool loading;
  final bool busy;
  final GithubPageData? data;
  final String? error;

  GithubState copyWith({
    bool? loading,
    bool? busy,
    GithubPageData? data,
    String? error,
    bool clearError = false,
  }) =>
      GithubState(
        loading: loading ?? this.loading,
        busy: busy ?? this.busy,
        data: data ?? this.data,
        error: clearError ? null : (error ?? this.error),
      );
}

class GithubController extends Notifier<GithubState> {
  @override
  GithubState build() {
    Future.microtask(load);
    return const GithubState(loading: true);
  }

  Future<void> load() async {
    if (!ref.mounted) return;
    state = state.copyWith(loading: true, clearError: true);
    try {
      final data =
          await ref.read(profileRepositoryProvider).getGithubOverview();
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, data: data, clearError: true);
    } catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, error: formatProfileError(err));
    }
  }

  Future<bool> resync() async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      final started =
          await ref.read(profileRepositoryProvider).requestGithubResync();
      if (!ref.mounted) return false;
      await load();
      state = state.copyWith(busy: false);
      return started;
    } catch (err) {
      if (!ref.mounted) return false;
      state = state.copyWith(busy: false, error: formatProfileError(err));
      return false;
    }
  }

  Future<void> toggleRepoExcluded(int repoId, bool excluded) async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      await ref.read(profileRepositoryProvider).setRepoExcluded(
            repoId: repoId,
            excluded: excluded,
          );
      if (!ref.mounted) return;
      final current = state.data;
      if (current != null) {
        state = state.copyWith(
          busy: false,
          data: current.copyWith(
            repos: current.repos
                .map(
                  (r) => r.repoId == repoId ? r.copyWith(excluded: excluded) : r,
                )
                .toList(),
          ),
        );
      } else {
        state = state.copyWith(busy: false);
      }
    } catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(busy: false, error: formatProfileError(err));
    }
  }

  Future<bool> disconnect() async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      await ref.read(profileRepositoryProvider).disconnectGithub();
      if (!ref.mounted) return false;
      await load();
      state = state.copyWith(busy: false);
      return true;
    } catch (err) {
      if (!ref.mounted) return false;
      state = state.copyWith(busy: false, error: formatProfileError(err));
      return false;
    }
  }
}

final githubControllerProvider =
    NotifierProvider.autoDispose<GithubController, GithubState>(
  GithubController.new,
);

@immutable
class FeedbackState {
  const FeedbackState({
    this.loading = true,
    this.submitting = false,
    this.items = const [],
    this.error,
  });

  final bool loading;
  final bool submitting;
  final List<FeedbackEntry> items;
  final String? error;

  FeedbackState copyWith({
    bool? loading,
    bool? submitting,
    List<FeedbackEntry>? items,
    String? error,
    bool clearError = false,
  }) =>
      FeedbackState(
        loading: loading ?? this.loading,
        submitting: submitting ?? this.submitting,
        items: items ?? this.items,
        error: clearError ? null : (error ?? this.error),
      );
}

class FeedbackController extends Notifier<FeedbackState> {
  @override
  FeedbackState build() {
    Future.microtask(load);
    return const FeedbackState(loading: true);
  }

  Future<void> load() async {
    if (!ref.mounted) return;
    state = state.copyWith(loading: true, clearError: true);
    try {
      final items = await ref.read(profileRepositoryProvider).getMyFeedback();
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, items: items, clearError: true);
    } catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, error: formatProfileError(err));
    }
  }

  Future<bool> submit({
    required String type,
    required String body,
    Uint8List? screenshotBytes,
  }) async {
    state = state.copyWith(submitting: true, clearError: true);
    try {
      await ref.read(profileRepositoryProvider).submitFeedback(
            type: type,
            body: body,
            screenshotBytes: screenshotBytes,
          );
      if (!ref.mounted) return false;
      await load();
      state = state.copyWith(submitting: false);
      return true;
    } catch (err) {
      if (!ref.mounted) return false;
      state = state.copyWith(submitting: false, error: formatProfileError(err));
      return false;
    }
  }
}

final feedbackControllerProvider =
    NotifierProvider.autoDispose<FeedbackController, FeedbackState>(
  FeedbackController.new,
);

@immutable
class AppealsState {
  const AppealsState({
    this.loading = true,
    this.submitting = false,
    this.data,
    this.error,
  });

  final bool loading;
  final bool submitting;
  final AppealsPageData? data;
  final String? error;

  AppealsState copyWith({
    bool? loading,
    bool? submitting,
    AppealsPageData? data,
    String? error,
    bool clearError = false,
  }) =>
      AppealsState(
        loading: loading ?? this.loading,
        submitting: submitting ?? this.submitting,
        data: data ?? this.data,
        error: clearError ? null : (error ?? this.error),
      );
}

class AppealsController extends Notifier<AppealsState> {
  @override
  AppealsState build() {
    Future.microtask(load);
    return const AppealsState(loading: true);
  }

  Future<void> load() async {
    if (!ref.mounted) return;
    state = state.copyWith(loading: true, clearError: true);
    try {
      final data = await ref.read(profileRepositoryProvider).getAppealsData();
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, data: data, clearError: true);
    } catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, error: formatProfileError(err));
    }
  }

  Future<bool> submitAppeal({
    required String decisionType,
    required String decisionId,
    required String body,
  }) async {
    state = state.copyWith(submitting: true, clearError: true);
    try {
      await ref.read(profileRepositoryProvider).submitAppeal(
            decisionType: decisionType,
            decisionId: decisionId,
            body: body,
          );
      if (!ref.mounted) return false;
      await load();
      state = state.copyWith(submitting: false);
      return true;
    } catch (err) {
      if (!ref.mounted) return false;
      state = state.copyWith(submitting: false, error: formatProfileError(err));
      return false;
    }
  }
}

final appealsControllerProvider =
    NotifierProvider.autoDispose<AppealsController, AppealsState>(
  AppealsController.new,
);
