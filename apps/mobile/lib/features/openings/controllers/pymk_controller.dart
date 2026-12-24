import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/skilient_exception.dart';
import '../data/openings_dto.dart';
import '../data/openings_repository.dart';

@immutable
class PymkState {
  const PymkState({
    this.loading = true,
    this.suggestions = const [],
    this.error,
    this.actionError,
    this.dismissingUsernames = const {},
  });

  final bool loading;
  final List<PymkSuggestion> suggestions;
  final String? error;
  final String? actionError;
  final Set<String> dismissingUsernames;

  PymkState copyWith({
    bool? loading,
    List<PymkSuggestion>? suggestions,
    String? error,
    bool clearError = false,
    String? actionError,
    bool clearActionError = false,
    Set<String>? dismissingUsernames,
  }) {
    return PymkState(
      loading: loading ?? this.loading,
      suggestions: suggestions ?? this.suggestions,
      error: clearError ? null : (error ?? this.error),
      actionError: clearActionError ? null : (actionError ?? this.actionError),
      dismissingUsernames: dismissingUsernames ?? this.dismissingUsernames,
    );
  }
}

class PymkController extends Notifier<PymkState> {
  bool _initialized = false;

  @override
  PymkState build() {
    if (!_initialized) {
      _initialized = true;
      Future.microtask(load);
    }
    return const PymkState();
  }

  OpeningsRepository get _repo => ref.read(openingsRepositoryProvider);

  Future<void> load({int limit = 24}) async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      final items = await _repo.fetchPeopleYouMayKnow(limit: limit);
      state = state.copyWith(
        loading: false,
        suggestions: items,
        clearError: true,
      );
    } on SkilientRefusalException catch (err) {
      state = state.copyWith(loading: false, error: err.message);
    } on SkilientNetworkException catch (err) {
      state = state.copyWith(loading: false, error: err.message);
    } catch (_) {
      state = state.copyWith(
        loading: false,
        error: 'Could not load classmate suggestions right now.',
      );
    }
  }

  Future<void> connect(String username) async {
    final idx = state.suggestions.indexWhere((s) => s.username == username);
    if (idx < 0) return;
    final current = state.suggestions[idx];
    if (current.requestStatus != 'none') return;

    final sending = [...state.suggestions];
    sending[idx] = current.copyWith(requestStatus: 'sending');
    state = state.copyWith(suggestions: sending, clearActionError: true);

    try {
      final status = await _repo.sendFriendRequest(username);
      final updated = [...state.suggestions];
      final nowIdx = updated.indexWhere((s) => s.username == username);
      if (nowIdx >= 0) {
        updated[nowIdx] = updated[nowIdx].copyWith(
          requestStatus: status == 'accepted' ? 'accepted' : 'pending',
        );
      }
      state = state.copyWith(suggestions: updated);
    } on SkilientRefusalException catch (err) {
      final rolledBack = [...state.suggestions];
      final nowIdx = rolledBack.indexWhere((s) => s.username == username);
      if (nowIdx >= 0) rolledBack[nowIdx] = current;
      state = state.copyWith(
        suggestions: rolledBack,
        actionError: err.message,
      );
    } catch (_) {
      final rolledBack = [...state.suggestions];
      final nowIdx = rolledBack.indexWhere((s) => s.username == username);
      if (nowIdx >= 0) rolledBack[nowIdx] = current;
      state = state.copyWith(
        suggestions: rolledBack,
        actionError: 'Could not send friend request. Try again.',
      );
    }
  }

  Future<void> dismiss(String username) async {
    if (state.dismissingUsernames.contains(username)) return;
    final previous = state.suggestions;
    final nextList = previous.where((s) => s.username != username).toList();
    state = state.copyWith(
      suggestions: nextList,
      dismissingUsernames: {...state.dismissingUsernames, username},
      clearActionError: true,
    );

    try {
      await _repo.dismissSuggestion(username);
      state = state.copyWith(
        dismissingUsernames: {...state.dismissingUsernames}..remove(username),
      );
    } on SkilientRefusalException catch (err) {
      state = state.copyWith(
        suggestions: previous,
        actionError: err.message,
        dismissingUsernames: {...state.dismissingUsernames}..remove(username),
      );
    } catch (_) {
      state = state.copyWith(
        suggestions: previous,
        actionError: 'Could not dismiss suggestion right now.',
        dismissingUsernames: {...state.dismissingUsernames}..remove(username),
      );
    }
  }

  void dismissActionError() {
    state = state.copyWith(clearActionError: true);
  }
}

final pymkControllerProvider = NotifierProvider<PymkController, PymkState>(
  PymkController.new,
);
