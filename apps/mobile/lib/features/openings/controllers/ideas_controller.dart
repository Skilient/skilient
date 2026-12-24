import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/skilient_exception.dart';
import '../data/openings_dto.dart';
import '../data/openings_repository.dart';

/// Supported sort modes for `work/ListIdeas`.
abstract final class IdeaSortMode {
  static const String topWeek = 'top_week';
  static const String topAll = 'top_all';
  static const String newest = 'new';

  static const List<(String, String)> options = [
    (topWeek, 'Top this week'),
    (topAll, 'Top all time'),
    (newest, 'New'),
  ];
}

// -----------------------------------------------------------------------------
// Ideas list controller (`/ideas`)
// -----------------------------------------------------------------------------

@immutable
class IdeasListState {
  const IdeasListState({
    this.loading = true,
    this.sort = IdeaSortMode.topWeek,
    this.query = '',
    this.skillId = '',
    this.skillLabel = '',
    this.ideas = const [],
    this.availableSkills = const [],
    this.error,
    this.voteError,
    this.votingIds = const {},
  });

  final bool loading;
  final String sort;
  final String query;
  final String skillId;
  final String skillLabel;
  final List<IdeaSummaryItem> ideas;
  final List<SkillCatalogueItem> availableSkills;
  final String? error;
  final String? voteError;
  final Set<String> votingIds;

  IdeasListState copyWith({
    bool? loading,
    String? sort,
    String? query,
    String? skillId,
    String? skillLabel,
    List<IdeaSummaryItem>? ideas,
    List<SkillCatalogueItem>? availableSkills,
    String? error,
    bool clearError = false,
    String? voteError,
    bool clearVoteError = false,
    Set<String>? votingIds,
  }) {
    return IdeasListState(
      loading: loading ?? this.loading,
      sort: sort ?? this.sort,
      query: query ?? this.query,
      skillId: skillId ?? this.skillId,
      skillLabel: skillLabel ?? this.skillLabel,
      ideas: ideas ?? this.ideas,
      availableSkills: availableSkills ?? this.availableSkills,
      error: clearError ? null : (error ?? this.error),
      voteError: clearVoteError ? null : (voteError ?? this.voteError),
      votingIds: votingIds ?? this.votingIds,
    );
  }
}

class IdeasListController extends Notifier<IdeasListState> {
  bool _initialized = false;
  int _loadSeq = 0;

  @override
  IdeasListState build() {
    if (!_initialized) {
      _initialized = true;
      Future.microtask(_bootstrap);
    }
    return const IdeasListState();
  }

  OpeningsRepository get _repo => ref.read(openingsRepositoryProvider);

  Future<void> _bootstrap() async {
    await Future.wait([load(), _loadSkills()]);
  }

  Future<void> _loadSkills() async {
    try {
      final skills = await _repo.fetchSkillCatalogue();
      state = state.copyWith(availableSkills: skills);
    } catch (_) {
      // Optional filter chips.
    }
  }

  Future<void> load() async {
    final seq = ++_loadSeq;
    state = state.copyWith(loading: true, clearError: true);
    try {
      final rows = await _repo.listIdeas(
        sort: state.sort,
        skillId: state.skillId,
        query: state.query,
      );
      if (seq != _loadSeq) return;
      state = state.copyWith(loading: false, ideas: rows, clearError: true);
    } on SkilientRefusalException catch (err) {
      if (seq != _loadSeq) return;
      state = state.copyWith(loading: false, error: err.message);
    } on SkilientNetworkException catch (err) {
      if (seq != _loadSeq) return;
      state = state.copyWith(loading: false, error: err.message);
    } catch (_) {
      if (seq != _loadSeq) return;
      state = state.copyWith(
        loading: false,
        error: 'Could not load project ideas. Try again.',
      );
    }
  }

  Future<void> setSort(String sort) async {
    if (state.sort == sort) return;
    state = state.copyWith(sort: sort);
    await load();
  }

  Future<void> setQuery(String query) async {
    final trimmed = query.trim();
    if (state.query == trimmed) return;
    state = state.copyWith(query: trimmed);
    await load();
  }

  Future<void> setSkillFilter(String skillId, {String label = ''}) async {
    if (state.skillId == skillId) return;
    state = state.copyWith(skillId: skillId, skillLabel: label);
    await load();
  }

  /// Optimistically applies an up (`+1`) or down (`-1`) vote, toggling back to
  /// `0` if already selected, and rolls back cleanly on any refusal or error.
  Future<void> vote(String ideaId, int direction) async {
    if (state.votingIds.contains(ideaId)) return;
    final idx = state.ideas.indexWhere((i) => i.id == ideaId);
    if (idx < 0) return;

    final prev = state.ideas[idx];
    final targetVote = prev.myVote == direction ? 0 : direction;
    final optimisticScore = prev.score - prev.myVote + targetVote;

    final nextList = [...state.ideas];
    nextList[idx] = prev.copyWith(score: optimisticScore, myVote: targetVote);

    state = state.copyWith(
      ideas: nextList,
      votingIds: {...state.votingIds, ideaId},
      clearVoteError: true,
    );

    try {
      final result = await _repo.voteIdea(ideaId: ideaId, value: targetVote);
      final synced = [...state.ideas];
      final nowIdx = synced.indexWhere((i) => i.id == ideaId);
      if (nowIdx >= 0) {
        synced[nowIdx] = synced[nowIdx].copyWith(
          score: result.score,
          myVote: result.myVote,
        );
      }
      state = state.copyWith(
        ideas: synced,
        votingIds: {...state.votingIds}..remove(ideaId),
      );
    } on SkilientRefusalException catch (err) {
      final rolledBack = [...state.ideas];
      final nowIdx = rolledBack.indexWhere((i) => i.id == ideaId);
      if (nowIdx >= 0) rolledBack[nowIdx] = prev;
      state = state.copyWith(
        ideas: rolledBack,
        voteError: err.message,
        votingIds: {...state.votingIds}..remove(ideaId),
      );
    } catch (_) {
      final rolledBack = [...state.ideas];
      final nowIdx = rolledBack.indexWhere((i) => i.id == ideaId);
      if (nowIdx >= 0) rolledBack[nowIdx] = prev;
      state = state.copyWith(
        ideas: rolledBack,
        voteError: 'Could not save your vote right now. Try again.',
        votingIds: {...state.votingIds}..remove(ideaId),
      );
    }
  }

  void dismissVoteError() {
    state = state.copyWith(clearVoteError: true);
  }
}

final ideasListProvider =
    NotifierProvider<IdeasListController, IdeasListState>(
  IdeasListController.new,
);

// -----------------------------------------------------------------------------
// Idea detail controller (`/ideas/:id`)
// -----------------------------------------------------------------------------

@immutable
class IdeaDetailState {
  const IdeaDetailState({
    this.loading = true,
    this.notFound = false,
    this.detail,
    this.error,
    this.actionError,
    this.voting = false,
    this.submittingComment = false,
    this.updatingStatus = false,
    this.deletingCommentIds = const {},
  });

  final bool loading;
  final bool notFound;
  final IdeaDetailData? detail;
  final String? error;
  final String? actionError;
  final bool voting;
  final bool submittingComment;
  final bool updatingStatus;
  final Set<String> deletingCommentIds;

  IdeaDetailState copyWith({
    bool? loading,
    bool? notFound,
    IdeaDetailData? detail,
    String? error,
    bool clearError = false,
    String? actionError,
    bool clearActionError = false,
    bool? voting,
    bool? submittingComment,
    bool? updatingStatus,
    Set<String>? deletingCommentIds,
  }) {
    return IdeaDetailState(
      loading: loading ?? this.loading,
      notFound: notFound ?? this.notFound,
      detail: detail ?? this.detail,
      error: clearError ? null : (error ?? this.error),
      actionError: clearActionError ? null : (actionError ?? this.actionError),
      voting: voting ?? this.voting,
      submittingComment: submittingComment ?? this.submittingComment,
      updatingStatus: updatingStatus ?? this.updatingStatus,
      deletingCommentIds: deletingCommentIds ?? this.deletingCommentIds,
    );
  }
}

class IdeaDetailController extends Notifier<IdeaDetailState> {
  IdeaDetailController(this.ideaId);

  final String ideaId;
  bool _initialized = false;

  @override
  IdeaDetailState build() {
    if (!_initialized) {
      _initialized = true;
      Future.microtask(() {
        if (ref.mounted) unawaited(load());
      });
    }
    return const IdeaDetailState();
  }

  OpeningsRepository get _repo => ref.read(openingsRepositoryProvider);

  Future<void> load() async {
    state = state.copyWith(loading: true, notFound: false, clearError: true);
    try {
      final data = await _repo.getIdea(ideaId);
      if (!ref.mounted) return;
      if (data == null) {
        state = state.copyWith(loading: false, notFound: true);
        return;
      }
      state = state.copyWith(
        loading: false,
        notFound: false,
        detail: data,
        clearError: true,
      );
    } on SkilientRefusalException catch (err) {
      if (!ref.mounted) return;
      if (err.isNotFound) {
        state = state.copyWith(loading: false, notFound: true);
      } else {
        state = state.copyWith(loading: false, error: err.message);
      }
    } on SkilientNetworkException catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, error: err.message);
    } catch (_) {
      if (!ref.mounted) return;
      state = state.copyWith(
        loading: false,
        error: 'Could not load this project idea right now.',
      );
    }
  }

  Future<void> vote(int direction) async {
    final current = state.detail;
    if (current == null || state.voting) return;

    final prevIdea = current.idea;
    final targetVote = prevIdea.myVote == direction ? 0 : direction;
    final optimisticScore = prevIdea.score - prevIdea.myVote + targetVote;

    state = state.copyWith(
      voting: true,
      clearActionError: true,
      detail: current.copyWith(
        idea: prevIdea.copyWith(score: optimisticScore, myVote: targetVote),
      ),
    );

    try {
      final res = await _repo.voteIdea(ideaId: ideaId, value: targetVote);
      final latest = state.detail;
      if (latest != null) {
        state = state.copyWith(
          voting: false,
          detail: latest.copyWith(
            idea: latest.idea.copyWith(score: res.score, myVote: res.myVote),
          ),
        );
      } else {
        state = state.copyWith(voting: false);
      }
    } on SkilientRefusalException catch (err) {
      state = state.copyWith(
        voting: false,
        detail: current,
        actionError: err.message,
      );
    } catch (_) {
      state = state.copyWith(
        voting: false,
        detail: current,
        actionError: 'Could not save your vote. Try again.',
      );
    }
  }

  Future<bool> addComment(String body, {String parentId = ''}) async {
    final trimmed = body.trim();
    if (trimmed.isEmpty || state.submittingComment) return false;

    state = state.copyWith(submittingComment: true, clearActionError: true);
    try {
      await _repo.addIdeaComment(
        ideaId: ideaId,
        body: trimmed,
        parentId: parentId,
      );
      state = state.copyWith(submittingComment: false);
      await load();
      return true;
    } on SkilientRefusalException catch (err) {
      state = state.copyWith(
        submittingComment: false,
        actionError: err.message,
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        submittingComment: false,
        actionError: 'Could not post your comment. Try again.',
      );
      return false;
    }
  }

  Future<void> deleteComment(String commentId) async {
    if (state.deletingCommentIds.contains(commentId)) return;
    state = state.copyWith(
      deletingCommentIds: {...state.deletingCommentIds, commentId},
      clearActionError: true,
    );
    try {
      await _repo.deleteIdeaComment(commentId);
      final current = state.detail;
      if (current != null) {
        final remaining = current.comments
            .where((c) => c.id != commentId && c.parentId != commentId)
            .toList();
        state = state.copyWith(
          detail: current.copyWith(
            comments: remaining,
            idea: current.idea.copyWith(commentsCount: remaining.length),
          ),
          deletingCommentIds: {...state.deletingCommentIds}..remove(commentId),
        );
      } else {
        state = state.copyWith(
          deletingCommentIds: {...state.deletingCommentIds}..remove(commentId),
        );
      }
    } on SkilientRefusalException catch (err) {
      state = state.copyWith(
        actionError: err.message,
        deletingCommentIds: {...state.deletingCommentIds}..remove(commentId),
      );
    } catch (_) {
      state = state.copyWith(
        actionError: 'Could not delete comment right now.',
        deletingCommentIds: {...state.deletingCommentIds}..remove(commentId),
      );
    }
  }

  Future<void> toggleStatus() async {
    final current = state.detail;
    if (current == null || state.updatingStatus) return;
    final nextStatus = current.idea.isOpen ? 'closed' : 'open';
    state = state.copyWith(updatingStatus: true, clearActionError: true);
    try {
      await _repo.updateIdeaStatus(ideaId: ideaId, status: nextStatus);
      state = state.copyWith(
        updatingStatus: false,
        detail: current.copyWith(
          idea: current.idea.copyWith(status: nextStatus),
        ),
      );
    } on SkilientRefusalException catch (err) {
      state = state.copyWith(updatingStatus: false, actionError: err.message);
    } catch (_) {
      state = state.copyWith(
        updatingStatus: false,
        actionError: 'Could not update idea status right now.',
      );
    }
  }

  void dismissActionError() {
    state = state.copyWith(clearActionError: true);
  }
}

final ideaDetailProvider = NotifierProvider.autoDispose
    .family<IdeaDetailController, IdeaDetailState, String>(
  IdeaDetailController.new,
);

// -----------------------------------------------------------------------------
// Create Idea controller (`/ideas/new`)
// -----------------------------------------------------------------------------

@immutable
class CreateIdeaState {
  const CreateIdeaState({
    this.loadingSkills = true,
    this.skills = const [],
    this.submitting = false,
    this.error,
  });

  final bool loadingSkills;
  final List<SkillCatalogueItem> skills;
  final bool submitting;
  final String? error;

  CreateIdeaState copyWith({
    bool? loadingSkills,
    List<SkillCatalogueItem>? skills,
    bool? submitting,
    String? error,
    bool clearError = false,
  }) {
    return CreateIdeaState(
      loadingSkills: loadingSkills ?? this.loadingSkills,
      skills: skills ?? this.skills,
      submitting: submitting ?? this.submitting,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class CreateIdeaController extends Notifier<CreateIdeaState> {
  bool _initialized = false;

  @override
  CreateIdeaState build() {
    if (!_initialized) {
      _initialized = true;
      Future.microtask(() {
        if (ref.mounted) unawaited(loadSkills());
      });
    }
    return const CreateIdeaState();
  }

  OpeningsRepository get _repo => ref.read(openingsRepositoryProvider);

  Future<void> loadSkills() async {
    state = state.copyWith(loadingSkills: true);
    try {
      final skills = await _repo.fetchSkillCatalogue();
      if (!ref.mounted) return;
      state = state.copyWith(loadingSkills: false, skills: skills);
    } catch (_) {
      if (!ref.mounted) return;
      state = state.copyWith(loadingSkills: false);
    }
  }

  Future<String?> submit({
    required String title,
    required String problem,
    required List<String> skillIds,
    required int teamSize,
    String link = '',
  }) async {
    if (title.trim().length < 5) {
      state = state.copyWith(
        error: 'Give your idea a clear title (at least 5 characters).',
      );
      return null;
    }
    if (problem.trim().length < 20) {
      state = state.copyWith(
        error: 'Describe the problem and first version (at least 20 characters).',
      );
      return null;
    }
    final trimmedLink = link.trim();
    if (trimmedLink.isNotEmpty &&
        !trimmedLink.startsWith('https://') &&
        !trimmedLink.startsWith('http://')) {
      state = state.copyWith(
        error: 'Reference link must start with https:// or http://.',
      );
      return null;
    }

    state = state.copyWith(submitting: true, clearError: true);
    try {
      final id = await _repo.createIdea(
        title: title,
        problem: problem,
        skillIds: skillIds,
        teamSize: teamSize.clamp(2, 6),
        link: trimmedLink,
      );
      state = state.copyWith(submitting: false);
      return id;
    } on SkilientRefusalException catch (err) {
      state = state.copyWith(submitting: false, error: err.message);
      return null;
    } on SkilientNetworkException catch (err) {
      state = state.copyWith(submitting: false, error: err.message);
      return null;
    } catch (_) {
      state = state.copyWith(
        submitting: false,
        error: 'Could not publish your project idea. Try again.',
      );
      return null;
    }
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }
}

final createIdeaProvider =
    NotifierProvider.autoDispose<CreateIdeaController, CreateIdeaState>(
  CreateIdeaController.new,
);
