import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/feed_models.dart';
import '../../../../core/network/skilient_exception.dart';
import '../../../../core/providers.dart';
import '../../data/ventures_models.dart';
import '../../data/ventures_repository.dart';

String formatVentureError(Object error) {
  if (error is SkilientRefusalException) return error.message;
  if (error is SkilientNetworkException) return error.message;
  return 'Something went wrong. Try again.';
}

// ---------------------------------------------------------------------------
// 1. Ventures Hub Controller (My Ventures & Discover)
// ---------------------------------------------------------------------------

enum VenturesHubSegment { my, discover }

@immutable
class VenturesHubState {
  const VenturesHubState({
    this.segment = VenturesHubSegment.my,
    this.myVentures = const [],
    this.discoverVentures = const [],
    this.typeFilter = '',
    this.statusFilter = '',
    this.openRolesOnly = false,
    this.myUniversityOnly = false,
    this.loadingMy = false,
    this.loadingDiscover = false,
    this.loadingMoreDiscover = false,
    this.hasMoreDiscover = false,
    this.pendingRequestsCount = 0,
    this.myError,
    this.discoverError,
    this.hasLoadedMy = false,
    this.hasLoadedDiscover = false,
  });

  final VenturesHubSegment segment;
  final List<VentureCardItem> myVentures;
  final List<VentureCardItem> discoverVentures;

  /// `""` (all) | `"project"` | `"startup"`
  final String typeFilter;

  /// `""` (any) | `"recruiting"` | `"in_progress"` | `"completed"` | `"abandoned"`
  final String statusFilter;
  final bool openRolesOnly;
  final bool myUniversityOnly;

  final bool loadingMy;
  final bool loadingDiscover;
  final bool loadingMoreDiscover;
  final bool hasMoreDiscover;
  final int pendingRequestsCount;
  final String? myError;
  final String? discoverError;
  final bool hasLoadedMy;
  final bool hasLoadedDiscover;

  bool get hasActiveDiscoverFilters =>
      typeFilter.isNotEmpty ||
      statusFilter.isNotEmpty ||
      openRolesOnly ||
      myUniversityOnly;

  VenturesHubState copyWith({
    VenturesHubSegment? segment,
    List<VentureCardItem>? myVentures,
    List<VentureCardItem>? discoverVentures,
    String? typeFilter,
    String? statusFilter,
    bool? openRolesOnly,
    bool? myUniversityOnly,
    bool? loadingMy,
    bool? loadingDiscover,
    bool? loadingMoreDiscover,
    bool? hasMoreDiscover,
    int? pendingRequestsCount,
    String? myError,
    bool clearMyError = false,
    String? discoverError,
    bool clearDiscoverError = false,
    bool? hasLoadedMy,
    bool? hasLoadedDiscover,
  }) {
    return VenturesHubState(
      segment: segment ?? this.segment,
      myVentures: myVentures ?? this.myVentures,
      discoverVentures: discoverVentures ?? this.discoverVentures,
      typeFilter: typeFilter ?? this.typeFilter,
      statusFilter: statusFilter ?? this.statusFilter,
      openRolesOnly: openRolesOnly ?? this.openRolesOnly,
      myUniversityOnly: myUniversityOnly ?? this.myUniversityOnly,
      loadingMy: loadingMy ?? this.loadingMy,
      loadingDiscover: loadingDiscover ?? this.loadingDiscover,
      loadingMoreDiscover: loadingMoreDiscover ?? this.loadingMoreDiscover,
      hasMoreDiscover: hasMoreDiscover ?? this.hasMoreDiscover,
      pendingRequestsCount: pendingRequestsCount ?? this.pendingRequestsCount,
      myError: clearMyError ? null : (myError ?? this.myError),
      discoverError:
          clearDiscoverError ? null : (discoverError ?? this.discoverError),
      hasLoadedMy: hasLoadedMy ?? this.hasLoadedMy,
      hasLoadedDiscover: hasLoadedDiscover ?? this.hasLoadedDiscover,
    );
  }
}

class VenturesHubController extends Notifier<VenturesHubState> {
  static const int _pageSize = 20;

  String get _currentUserId =>
      ref.read(sessionProvider).shell?.me.userId ?? '';

  @override
  VenturesHubState build() {
    Future.microtask(loadInitial);
    return const VenturesHubState(loadingMy: true);
  }

  Future<void> loadInitial() async {
    await Future.wait([
      loadMyVentures(),
      loadDiscover(),
      refreshPendingRequestsCount(),
    ]);
  }

  void setSegment(VenturesHubSegment segment) {
    if (state.segment == segment) return;
    state = state.copyWith(segment: segment);
    if (segment == VenturesHubSegment.my && !state.hasLoadedMy) {
      unawaited(loadMyVentures());
    } else if (segment == VenturesHubSegment.discover &&
        !state.hasLoadedDiscover) {
      unawaited(loadDiscover());
    }
  }

  Future<void> refreshCurrentSegment() async {
    unawaited(refreshPendingRequestsCount());
    if (state.segment == VenturesHubSegment.my) {
      await loadMyVentures();
    } else {
      await loadDiscover();
    }
  }

  Future<void> refreshPendingRequestsCount() async {
    try {
      final repo = ref.read(venturesRepositoryProvider);
      final data = await repo.fetchRequests(_currentUserId);
      if (!ref.mounted) return;
      state = state.copyWith(pendingRequestsCount: data.totalPendingCount);
    } catch (_) {
      // Keep existing shell count if requests probe fails silently.
    }
  }

  Future<void> loadMyVentures() async {
    if (!ref.mounted) return;
    state = state.copyWith(loadingMy: true, clearMyError: true);
    try {
      final repo = ref.read(venturesRepositoryProvider);
      final list = await repo.fetchMyVentures(_currentUserId);
      if (!ref.mounted) return;
      state = state.copyWith(
        myVentures: list,
        loadingMy: false,
        hasLoadedMy: true,
        clearMyError: true,
      );
    } catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(
        loadingMy: false,
        hasLoadedMy: true,
        myError: formatVentureError(e),
      );
    }
  }

  Future<void> loadDiscover() async {
    if (!ref.mounted) return;
    state = state.copyWith(loadingDiscover: true, clearDiscoverError: true);
    try {
      final repo = ref.read(venturesRepositoryProvider);
      final list = await repo.browseVentures(
        viewerId: _currentUserId,
        type: state.typeFilter,
        status: state.statusFilter,
        openRoles: state.openRolesOnly,
        myUniversity: state.myUniversityOnly,
        limit: _pageSize,
      );
      if (!ref.mounted) return;
      state = state.copyWith(
        discoverVentures: list,
        loadingDiscover: false,
        hasLoadedDiscover: true,
        hasMoreDiscover: list.length >= _pageSize,
        clearDiscoverError: true,
      );
    } catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(
        loadingDiscover: false,
        hasLoadedDiscover: true,
        discoverError: formatVentureError(e),
      );
    }
  }

  Future<void> loadMoreDiscover() async {
    if (!ref.mounted ||
        state.loadingMoreDiscover ||
        !state.hasMoreDiscover ||
        state.discoverVentures.isEmpty) {
      return;
    }
    state = state.copyWith(loadingMoreDiscover: true);
    try {
      final repo = ref.read(venturesRepositoryProvider);
      final lastCreatedAt = state.discoverVentures.last.createdAt;
      final next = await repo.browseVentures(
        viewerId: _currentUserId,
        type: state.typeFilter,
        status: state.statusFilter,
        openRoles: state.openRolesOnly,
        myUniversity: state.myUniversityOnly,
        before: lastCreatedAt,
        limit: _pageSize,
      );
      if (!ref.mounted) return;
      final existingIds = state.discoverVentures.map((v) => v.id).toSet();
      final merged = [
        ...state.discoverVentures,
        ...next.where((v) => !existingIds.contains(v.id)),
      ];
      state = state.copyWith(
        discoverVentures: merged,
        loadingMoreDiscover: false,
        hasMoreDiscover: next.length >= _pageSize,
      );
    } catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(
        loadingMoreDiscover: false,
        discoverError: formatVentureError(e),
      );
    }
  }

  Future<void> setTypeFilter(String type) async {
    state = state.copyWith(typeFilter: type);
    await loadDiscover();
  }

  Future<void> setStatusFilter(String status) async {
    state = state.copyWith(statusFilter: status);
    await loadDiscover();
  }

  Future<void> toggleOpenRoles() async {
    state = state.copyWith(openRolesOnly: !state.openRolesOnly);
    await loadDiscover();
  }

  Future<void> toggleMyUniversity() async {
    state = state.copyWith(myUniversityOnly: !state.myUniversityOnly);
    await loadDiscover();
  }

  Future<void> clearDiscoverFilters() async {
    state = state.copyWith(
      typeFilter: '',
      statusFilter: '',
      openRolesOnly: false,
      myUniversityOnly: false,
    );
    await loadDiscover();
  }
}

final venturesHubProvider =
    NotifierProvider<VenturesHubController, VenturesHubState>(
  VenturesHubController.new,
);

// ---------------------------------------------------------------------------
// 2. Requests Inbox Controller
// ---------------------------------------------------------------------------

@immutable
class RequestsInboxState {
  const RequestsInboxState({
    this.data = const RequestsInboxData(),
    this.loading = false,
    this.error,
    this.actionError,
    this.busyIds = const {},
  });

  final RequestsInboxData data;
  final bool loading;
  final String? error;
  final String? actionError;
  final Set<String> busyIds;

  bool isBusy(String id) => busyIds.contains(id);

  RequestsInboxState copyWith({
    RequestsInboxData? data,
    bool? loading,
    String? error,
    bool clearError = false,
    String? actionError,
    bool clearActionError = false,
    Set<String>? busyIds,
  }) {
    return RequestsInboxState(
      data: data ?? this.data,
      loading: loading ?? this.loading,
      error: clearError ? null : (error ?? this.error),
      actionError:
          clearActionError ? null : (actionError ?? this.actionError),
      busyIds: busyIds ?? this.busyIds,
    );
  }
}

class RequestsInboxController extends Notifier<RequestsInboxState> {
  String get _currentUserId =>
      ref.read(sessionProvider).shell?.me.userId ?? '';

  @override
  RequestsInboxState build() {
    Future.microtask(load);
    return const RequestsInboxState(loading: true);
  }

  Future<void> load() async {
    if (!ref.mounted) return;
    state = state.copyWith(loading: true, clearError: true);
    try {
      final repo = ref.read(venturesRepositoryProvider);
      final data = await repo.fetchRequests(_currentUserId);
      if (!ref.mounted) return;
      state = state.copyWith(data: data, loading: false, clearError: true);
    } catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, error: formatVentureError(e));
    }
  }

  void clearActionError() {
    state = state.copyWith(clearActionError: true);
  }

  Future<bool> decideApplication(
    String applicationId, {
    required bool accept,
    String? declineNote,
  }) async {
    state = state.copyWith(
      busyIds: {...state.busyIds, applicationId},
      clearActionError: true,
    );
    try {
      final repo = ref.read(venturesRepositoryProvider);
      await repo.decideApplication(
        applicationId: applicationId,
        accept: accept,
        declineNote: declineNote,
      );
      await load();
      return true;
    } catch (e) {
      state = state.copyWith(actionError: formatVentureError(e));
      return false;
    } finally {
      final next = {...state.busyIds}..remove(applicationId);
      state = state.copyWith(busyIds: next);
    }
  }

  Future<bool> withdrawApplication(String applicationId) async {
    state = state.copyWith(
      busyIds: {...state.busyIds, applicationId},
      clearActionError: true,
    );
    try {
      final repo = ref.read(venturesRepositoryProvider);
      await repo.withdrawApplication(applicationId);
      await load();
      return true;
    } catch (e) {
      state = state.copyWith(actionError: formatVentureError(e));
      return false;
    } finally {
      final next = {...state.busyIds}..remove(applicationId);
      state = state.copyWith(busyIds: next);
    }
  }

  Future<bool> respondInvite(String inviteId, {required bool accept}) async {
    state = state.copyWith(
      busyIds: {...state.busyIds, inviteId},
      clearActionError: true,
    );
    try {
      final repo = ref.read(venturesRepositoryProvider);
      await repo.respondInvite(inviteId: inviteId, accept: accept);
      await load();
      return true;
    } catch (e) {
      state = state.copyWith(actionError: formatVentureError(e));
      return false;
    } finally {
      final next = {...state.busyIds}..remove(inviteId);
      state = state.copyWith(busyIds: next);
    }
  }

  Future<bool> addMessage(String applicationId, String body) async {
    state = state.copyWith(
      busyIds: {...state.busyIds, applicationId},
      clearActionError: true,
    );
    try {
      final repo = ref.read(venturesRepositoryProvider);
      await repo.addApplicationMessage(
        applicationId: applicationId,
        body: body,
      );
      await load();
      return true;
    } catch (e) {
      state = state.copyWith(actionError: formatVentureError(e));
      return false;
    } finally {
      final next = {...state.busyIds}..remove(applicationId);
      state = state.copyWith(busyIds: next);
    }
  }
}

final requestsInboxProvider =
    NotifierProvider.autoDispose<RequestsInboxController, RequestsInboxState>(
  RequestsInboxController.new,
);

// ---------------------------------------------------------------------------
// 3. Venture Detail Controller (family keyed by ventureId)
// ---------------------------------------------------------------------------

@immutable
class VentureDetailState {
  const VentureDetailState({
    this.detail,
    this.loading = false,
    this.notFound = false,
    this.error,
    this.actionError,
    this.busyAction = false,
  });

  final VentureDetailData? detail;
  final bool loading;
  final bool notFound;
  final String? error;
  final String? actionError;
  final bool busyAction;

  VentureDetailState copyWith({
    VentureDetailData? detail,
    bool? loading,
    bool? notFound,
    String? error,
    bool clearError = false,
    String? actionError,
    bool clearActionError = false,
    bool? busyAction,
  }) {
    return VentureDetailState(
      detail: detail ?? this.detail,
      loading: loading ?? this.loading,
      notFound: notFound ?? this.notFound,
      error: clearError ? null : (error ?? this.error),
      actionError:
          clearActionError ? null : (actionError ?? this.actionError),
      busyAction: busyAction ?? this.busyAction,
    );
  }
}

class VentureDetailController extends Notifier<VentureDetailState> {
  VentureDetailController(this.ventureId);

  final String ventureId;

  String get _currentUserId =>
      ref.read(sessionProvider).shell?.me.userId ?? '';

  @override
  VentureDetailState build() {
    Future.microtask(load);
    return const VentureDetailState(loading: true);
  }

  Future<void> load() async {
    if (!ref.mounted) return;
    state = state.copyWith(
      loading: true,
      notFound: false,
      clearError: true,
    );
    try {
      final repo = ref.read(venturesRepositoryProvider);
      final data = await repo.fetchVentureDetail(ventureId, _currentUserId);
      if (!ref.mounted) return;
      if (data == null) {
        state = state.copyWith(loading: false, notFound: true);
      } else {
        state = state.copyWith(
          detail: data,
          loading: false,
          notFound: false,
          clearError: true,
        );
      }
    } on SkilientRefusalException catch (err) {
      if (!ref.mounted) return;
      if (err.isNotFound || err.isForbidden) {
        state = state.copyWith(
          loading: false,
          notFound: true,
          error: err.message,
        );
      } else {
        state = state.copyWith(loading: false, error: err.message);
      }
    } catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, error: formatVentureError(e));
    }
  }

  void clearActionError() {
    if (!ref.mounted) return;
    state = state.copyWith(clearActionError: true);
  }

  Future<String?> runMutation(Future<void> Function() action) async {
    if (!ref.mounted) return null;
    state = state.copyWith(busyAction: true, clearActionError: true);
    try {
      await action();
      await load();
      return null;
    } catch (e) {
      final msg = formatVentureError(e);
      if (ref.mounted) {
        state = state.copyWith(actionError: msg);
      }
      return msg;
    } finally {
      if (ref.mounted) {
        state = state.copyWith(busyAction: false);
      }
    }
  }

  Future<String?> toggleFollow() async {
    final current = state.detail;
    if (current == null) return null;
    final nextFollow = !current.following;
    state = state.copyWith(clearActionError: true);
    try {
      final repo = ref.read(venturesRepositoryProvider);
      final following = await repo.followVenture(
        ventureId: ventureId,
        follow: nextFollow,
      );
      final delta = following == current.following
          ? 0
          : (following ? 1 : -1);
      state = state.copyWith(
        detail: current.copyWith(
          following: following,
          followerCount:
              (current.followerCount + delta).clamp(0, 1000000),
        ),
      );
      return null;
    } catch (e) {
      final msg = formatVentureError(e);
      state = state.copyWith(actionError: msg);
      return msg;
    }
  }

  Future<String?> resolveChatThreadId() async {
    final existing = state.detail?.chatThreadId ?? '';
    if (existing.isNotEmpty) return existing;
    try {
      final repo = ref.read(venturesRepositoryProvider);
      final threadId = await repo.fetchVentureChatThreadId(ventureId);
      if (threadId.isNotEmpty && state.detail != null) {
        state = state.copyWith(
          detail: state.detail!.copyWith(chatThreadId: threadId),
        );
      }
      return threadId.isEmpty ? null : threadId;
    } catch (e) {
      state = state.copyWith(actionError: formatVentureError(e));
      return null;
    }
  }

  Future<String?> applyToVenture({
    String roleId = '',
    required String message,
    List<String> answers = const [],
  }) =>
      runMutation(() async {
        await ref.read(venturesRepositoryProvider).applyToVenture(
              ventureId: ventureId,
              roleId: roleId,
              message: message,
              answers: answers,
            );
      });

  Future<String?> withdrawPendingApplication() {
    final appId = state.detail?.pendingApplicationId ?? '';
    if (appId.isEmpty) return Future.value('No pending application found.');
    return runMutation(() async {
      await ref.read(venturesRepositoryProvider).withdrawApplication(appId);
    });
  }

  Future<String?> respondPendingInvite({required bool accept}) {
    final inviteId = state.detail?.pendingInviteId ?? '';
    if (inviteId.isEmpty) return Future.value('No pending invite found.');
    return runMutation(() async {
      await ref
          .read(venturesRepositoryProvider)
          .respondInvite(inviteId: inviteId, accept: accept);
    });
  }

  Future<String?> logContribution({
    required String kind,
    required String description,
    String evidenceUrl = '',
    double hours = 0,
    List<String> skillIds = const [],
  }) =>
      runMutation(() async {
        await ref.read(venturesRepositoryProvider).logContribution(
              ventureId: ventureId,
              kind: kind,
              description: description,
              evidenceUrl: evidenceUrl,
              hours: hours,
              skillIds: skillIds,
            );
      });

  Future<String?> correctContribution({
    required String originalId,
    required String kind,
    required String description,
    String evidenceUrl = '',
    double hours = 0,
    List<String> skillIds = const [],
  }) =>
      runMutation(() async {
        await ref.read(venturesRepositoryProvider).correctContribution(
              originalId: originalId,
              kind: kind,
              description: description,
              evidenceUrl: evidenceUrl,
              hours: hours,
              skillIds: skillIds,
            );
      });

  Future<String?> confirmContribution(String contributionId) =>
      runMutation(() async {
        await ref
            .read(venturesRepositoryProvider)
            .confirmContribution(contributionId);
      });

  Future<String?> disputeContribution(
    String contributionId,
    String reason,
  ) =>
      runMutation(() async {
        await ref.read(venturesRepositoryProvider).disputeContribution(
              ventureId: ventureId,
              contributionId: contributionId,
              reason: reason,
            );
      });

  Future<String?> endorseTeammate({
    required String endorseeId,
    required List<({String skillId, String evidenceId})> items,
    String note = '',
  }) =>
      runMutation(() async {
        await ref.read(venturesRepositoryProvider).endorseTeammate(
              endorseeId: endorseeId,
              ventureId: ventureId,
              items: items,
              note: note,
            );
      });

  Future<String?> addDeliverable({
    required String label,
    required String url,
  }) =>
      runMutation(() async {
        await ref.read(venturesRepositoryProvider).addDeliverable(
              ventureId: ventureId,
              label: label,
              url: url,
            );
      });

  Future<String?> removeDeliverable(String deliverableId) =>
      runMutation(() async {
        await ref
            .read(venturesRepositoryProvider)
            .removeDeliverable(deliverableId);
      });

  Future<String?> postUpdate({
    required String body,
    List<MediaItem> media = const [],
  }) =>
      runMutation(() async {
        await ref.read(venturesRepositoryProvider).postUpdate(
              ventureId: ventureId,
              body: body,
              media: media,
            );
      });

  Future<String?> deleteUpdate(String updateId) => runMutation(() async {
        await ref.read(venturesRepositoryProvider).deleteUpdate(updateId);
      });

  Future<String?> updateVentureDetails({
    required String title,
    required String description,
    required String visibility,
    String stage = '',
    String pitchUrl = '',
    String affiliation = '',
    List<String> skillIds = const [],
    required int teamSize,
  }) =>
      runMutation(() async {
        await ref.read(venturesRepositoryProvider).updateVenture(
              ventureId: ventureId,
              title: title,
              description: description,
              visibility: visibility,
              stage: stage,
              pitchUrl: pitchUrl,
              affiliation: affiliation,
              skillIds: skillIds,
              teamSize: teamSize,
            );
      });

  Future<String?> transitionVenture(String to) => runMutation(() async {
        await ref
            .read(venturesRepositoryProvider)
            .transitionVenture(ventureId: ventureId, to: to);
      });

  Future<String?> saveRole({
    String roleId = '',
    required String title,
    List<String> skillIds = const [],
    int slots = 1,
  }) =>
      runMutation(() async {
        await ref.read(venturesRepositoryProvider).saveVentureRole(
              ventureId: ventureId,
              roleId: roleId,
              title: title,
              skillIds: skillIds,
              slots: slots,
            );
      });

  Future<String?> deleteRole(String roleId) => runMutation(() async {
        await ref
            .read(venturesRepositoryProvider)
            .deleteVentureRole(ventureId: ventureId, roleId: roleId);
      });

  Future<String?> setQuestions(List<String> questions) =>
      runMutation(() async {
        await ref
            .read(venturesRepositoryProvider)
            .setVentureQuestions(ventureId: ventureId, questions: questions);
      });

  Future<String?> inviteClassmate(String username) => runMutation(() async {
        await ref
            .read(venturesRepositoryProvider)
            .inviteToVenture(ventureId: ventureId, username: username);
      });

  Future<String?> revokeInvite(String inviteId) => runMutation(() async {
        await ref.read(venturesRepositoryProvider).revokeInvite(inviteId);
      });

  Future<String?> setMemberRole(String memberId, String teamRole) =>
      runMutation(() async {
        await ref.read(venturesRepositoryProvider).setMemberRole(
              ventureId: ventureId,
              memberId: memberId,
              teamRole: teamRole,
            );
      });

  Future<String?> removeMember(String memberId) => runMutation(() async {
        await ref
            .read(venturesRepositoryProvider)
            .removeMember(ventureId: ventureId, memberId: memberId);
      });

  Future<String?> transferOwnership(String memberId) => runMutation(() async {
        await ref
            .read(venturesRepositoryProvider)
            .transferOwnership(ventureId: ventureId, memberId: memberId);
      });

  Future<String?> leaveVenture() => runMutation(() async {
        await ref.read(venturesRepositoryProvider).leaveVenture(ventureId);
      });

  Future<String?> linkRepo(String repoId) => runMutation(() async {
        await ref
            .read(venturesRepositoryProvider)
            .linkVentureRepo(ventureId, repoId);
      });
}

final ventureDetailProvider = NotifierProvider.autoDispose
    .family<VentureDetailController, VentureDetailState, String>(
  VentureDetailController.new,
);
