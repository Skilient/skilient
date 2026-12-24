import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/skilient_exception.dart';
import '../../../../core/providers.dart';
import '../../data/events_models_ext.dart';
import '../../data/events_repository.dart';

String formatEventsError(Object error) {
  if (error is SkilientRefusalException) return error.message;
  if (error is SkilientNetworkException) return error.message;
  return 'Something went wrong. Try again.';
}

// ---------------------------------------------------------------------------
// 1. Societies Directory Controller
// ---------------------------------------------------------------------------

enum SocietiesScopeFilter { university, all }

@immutable
class SocietiesDirectoryState {
  const SocietiesDirectoryState({
    this.items = const [],
    this.viewerUniversity = '',
    this.scope = SocietiesScopeFilter.university,
    this.category = '',
    this.searchQuery = '',
    this.loading = false,
    this.hasLoaded = false,
    this.error,
  });

  final List<SocietyCardItem> items;
  final String viewerUniversity;
  final SocietiesScopeFilter scope;
  final String category;
  final String searchQuery;
  final bool loading;
  final bool hasLoaded;
  final String? error;

  List<SocietyCardItem> get filteredItems {
    final q = searchQuery.trim().toLowerCase();
    return items.where((s) {
      if (scope == SocietiesScopeFilter.university &&
          viewerUniversity.isNotEmpty &&
          s.university.isNotEmpty &&
          s.university.toLowerCase() != viewerUniversity.toLowerCase()) {
        return false;
      }
      if (category.isNotEmpty &&
          s.category.toLowerCase() != category.toLowerCase()) {
        return false;
      }
      if (q.isNotEmpty) {
        final hay =
            '${s.name} ${s.about} ${s.category} ${s.university}'.toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();
  }

  SocietiesDirectoryState copyWith({
    List<SocietyCardItem>? items,
    String? viewerUniversity,
    SocietiesScopeFilter? scope,
    String? category,
    String? searchQuery,
    bool? loading,
    bool? hasLoaded,
    String? error,
    bool clearError = false,
  }) {
    return SocietiesDirectoryState(
      items: items ?? this.items,
      viewerUniversity: viewerUniversity ?? this.viewerUniversity,
      scope: scope ?? this.scope,
      category: category ?? this.category,
      searchQuery: searchQuery ?? this.searchQuery,
      loading: loading ?? this.loading,
      hasLoaded: hasLoaded ?? this.hasLoaded,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class SocietiesDirectoryController extends Notifier<SocietiesDirectoryState> {
  @override
  SocietiesDirectoryState build() {
    Future.microtask(() => load());
    return const SocietiesDirectoryState(loading: true);
  }

  Future<void> load({bool force = false}) async {
    if (state.loading && state.hasLoaded && !force) return;
    state = state.copyWith(loading: true, clearError: true);
    try {
      final res = await ref.read(eventsRepositoryProvider).listSocieties(
            query: state.searchQuery,
            category: state.category,
          );
      final viewerUni = res.viewerUniversity.isNotEmpty
          ? res.viewerUniversity
          : (ref.read(sessionProvider).shell?.me.universityName ?? '');
      state = state.copyWith(
        items: res.items,
        viewerUniversity: viewerUni,
        loading: false,
        hasLoaded: true,
      );
    } catch (e) {
      state = state.copyWith(
        loading: false,
        hasLoaded: true,
        error: formatEventsError(e),
      );
    }
  }

  void setScope(SocietiesScopeFilter scope) {
    if (state.scope == scope) return;
    state = state.copyWith(scope: scope);
  }

  void setCategory(String category) {
    final next = state.category == category ? '' : category;
    state = state.copyWith(category: next);
    unawaited(load(force: true));
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  Future<void> submitSearch(String query) async {
    state = state.copyWith(searchQuery: query);
    await load(force: true);
  }
}

final societiesDirectoryProvider =
    NotifierProvider<SocietiesDirectoryController, SocietiesDirectoryState>(
  SocietiesDirectoryController.new,
);

// ---------------------------------------------------------------------------
// 2. Society Detail & Manage Controller
// ---------------------------------------------------------------------------

@immutable
class SocietyDetailState {
  const SocietyDetailState({
    this.detail,
    this.events = const [],
    this.chatThreadId,
    this.manageData,
    this.loading = false,
    this.loadingManage = false,
    this.mutating = false,
    this.error,
    this.actionError,
    this.actionNotice,
  });

  final SocietyDetail? detail;
  final List<EventCardItem> events;
  final String? chatThreadId;
  final SocietyManageData? manageData;
  final bool loading;
  final bool loadingManage;
  final bool mutating;
  final String? error;
  final String? actionError;
  final String? actionNotice;

  SocietyDetailState copyWith({
    SocietyDetail? detail,
    List<EventCardItem>? events,
    String? chatThreadId,
    bool clearChatThreadId = false,
    SocietyManageData? manageData,
    bool? loading,
    bool? loadingManage,
    bool? mutating,
    String? error,
    bool clearError = false,
    String? actionError,
    bool clearActionError = false,
    String? actionNotice,
    bool clearActionNotice = false,
  }) {
    return SocietyDetailState(
      detail: detail ?? this.detail,
      events: events ?? this.events,
      chatThreadId:
          clearChatThreadId ? null : (chatThreadId ?? this.chatThreadId),
      manageData: manageData ?? this.manageData,
      loading: loading ?? this.loading,
      loadingManage: loadingManage ?? this.loadingManage,
      mutating: mutating ?? this.mutating,
      error: clearError ? null : (error ?? this.error),
      actionError: clearActionError ? null : (actionError ?? this.actionError),
      actionNotice:
          clearActionNotice ? null : (actionNotice ?? this.actionNotice),
    );
  }
}

class SocietyDetailController extends Notifier<SocietyDetailState> {
  SocietyDetailController(this.slug);

  final String slug;

  @override
  SocietyDetailState build() {
    Future.microtask(load);
    return const SocietyDetailState(loading: true);
  }

  Future<void> load() async {
    state = state.copyWith(
      loading: true,
      clearError: true,
      clearActionError: true,
    );
    final repo = ref.read(eventsRepositoryProvider);
    try {
      final detail = await repo.getSocietyPage(slug);
      final results = await Future.wait<Object?>([
        repo.listSocietyEvents(detail.id).catchError((_) => <EventCardItem>[]),
        repo.getSocietyChatThreadId(detail.id),
      ]);
      final events = results[0] as List<EventCardItem>;
      final threadId = results[1] as String?;
      state = state.copyWith(
        detail: detail,
        events: events,
        chatThreadId: threadId,
        clearChatThreadId: threadId == null,
        loading: false,
      );
    } catch (e) {
      state = state.copyWith(
        loading: false,
        error: formatEventsError(e),
      );
    }
  }

  Future<void> joinSociety() async {
    final detail = state.detail;
    if (detail == null || state.mutating) return;
    state = state.copyWith(
      mutating: true,
      clearActionError: true,
      clearActionNotice: true,
    );
    try {
      final result =
          await ref.read(eventsRepositoryProvider).joinSociety(detail.id);
      await load();
      state = state.copyWith(
        mutating: false,
        actionNotice: result == 'requested'
            ? 'Join request sent to society officers.'
            : 'Joined ${detail.name}.',
      );
    } catch (e) {
      state = state.copyWith(
        mutating: false,
        actionError: formatEventsError(e),
      );
    }
  }

  Future<void> leaveSociety() async {
    final detail = state.detail;
    if (detail == null || state.mutating) return;
    state = state.copyWith(
      mutating: true,
      clearActionError: true,
      clearActionNotice: true,
    );
    try {
      await ref.read(eventsRepositoryProvider).leaveSociety(detail.id);
      await load();
      state = state.copyWith(
        mutating: false,
        actionNotice: 'Left ${detail.name}.',
      );
    } catch (e) {
      state = state.copyWith(
        mutating: false,
        actionError: formatEventsError(e),
      );
    }
  }

  Future<void> toggleFollow() async {
    final detail = state.detail;
    if (detail == null || state.mutating) return;
    final nextOn = !detail.following;
    state = state.copyWith(mutating: true, clearActionError: true);
    try {
      await ref
          .read(eventsRepositoryProvider)
          .followSociety(detail.id, on: nextOn);
      await load();
      state = state.copyWith(mutating: false);
    } catch (e) {
      state = state.copyWith(
        mutating: false,
        actionError: formatEventsError(e),
      );
    }
  }

  Future<SocietyManageData?> loadManageData() async {
    final detail = state.detail;
    if (detail == null) return null;
    state = state.copyWith(loadingManage: true, clearActionError: true);
    try {
      final data =
          await ref.read(eventsRepositoryProvider).getSocietyManage(detail.id);
      state = state.copyWith(manageData: data, loadingManage: false);
      return data;
    } catch (e) {
      state = state.copyWith(
        loadingManage: false,
        actionError: formatEventsError(e),
      );
      return null;
    }
  }

  Future<String?> decideJoinRequest({
    required String userId,
    required bool accept,
  }) async {
    final detail = state.detail;
    if (detail == null) return 'Society not loaded.';
    try {
      await ref.read(eventsRepositoryProvider).decideJoinRequest(
            societyId: detail.id,
            userId: userId,
            accept: accept,
          );
      await loadManageData();
      await load();
      return null;
    } catch (e) {
      return formatEventsError(e);
    }
  }

  Future<String?> removeOfficer(String userId) async {
    final detail = state.detail;
    if (detail == null) return 'Society not loaded.';
    try {
      await ref.read(eventsRepositoryProvider).removeOfficer(
            societyId: detail.id,
            userId: userId,
          );
      await loadManageData();
      await load();
      return null;
    } catch (e) {
      return formatEventsError(e);
    }
  }

  Future<String?> setMembershipMode(String mode) async {
    final detail = state.detail;
    if (detail == null) return 'Society not loaded.';
    try {
      await ref.read(eventsRepositoryProvider).setMembershipMode(
            societyId: detail.id,
            mode: mode,
          );
      await loadManageData();
      await load();
      return null;
    } catch (e) {
      return formatEventsError(e);
    }
  }

  Future<InductionRoundDetail> loadInductionRound(String roundId) {
    return ref.read(eventsRepositoryProvider).getInductionRoundPage(roundId);
  }

  Future<String?> applyToInduction({
    required String roundId,
    required String roleId,
    required List<String> answers,
  }) async {
    try {
      await ref.read(eventsRepositoryProvider).applyInduction(
            roundId: roundId,
            roleId: roleId,
            answers: answers,
          );
      await load();
      return null;
    } catch (e) {
      return formatEventsError(e);
    }
  }

  Future<String?> decideInductionApplication({
    required String applicationId,
    required String action,
    String note = '',
  }) async {
    try {
      await ref.read(eventsRepositoryProvider).decideInductionApplication(
            applicationId: applicationId,
            action: action,
            note: note,
          );
      await load();
      return null;
    } catch (e) {
      return formatEventsError(e);
    }
  }
}

final societyDetailProvider = NotifierProvider.autoDispose
    .family<SocietyDetailController, SocietyDetailState, String>(
  SocietyDetailController.new,
);
