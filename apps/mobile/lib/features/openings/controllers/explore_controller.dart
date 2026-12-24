import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/skilient_exception.dart';
import '../data/openings_dto.dart';
import '../data/openings_repository.dart';

enum ExploreTab {
  people('People'),
  ventures('Ventures'),
  ideas('Ideas'),
  skills('Skills');

  const ExploreTab(this.label);
  final String label;
}

@immutable
class ExploreState {
  const ExploreState({
    this.tab = ExploreTab.people,
    this.query = '',
    this.skillId = '',
    this.skillLabel = '',
    this.ventureType = '',
    this.skillCategory = '',
    this.loading = false,
    this.hasSearched = false,
    this.people = const [],
    this.ventures = const [],
    this.ideas = const [],
    this.skills = const [],
    this.skillsLoaded = false,
    this.error,
    this.actionError,
    this.connectingUsernames = const {},
    this.votingIdeaIds = const {},
  });

  final ExploreTab tab;
  final String query;
  final String skillId;
  final String skillLabel;

  /// `''` (all) | `'project'` | `'startup'`
  final String ventureType;
  final String skillCategory;
  final bool loading;
  final bool hasSearched;
  final List<ExplorePersonResult> people;
  final List<ExploreVentureResult> ventures;
  final List<IdeaSummaryItem> ideas;
  final List<SkillCatalogueItem> skills;
  final bool skillsLoaded;
  final String? error;
  final String? actionError;
  final Set<String> connectingUsernames;
  final Set<String> votingIdeaIds;

  List<SkillCatalogueItem> get filteredSkills {
    final q = query.trim().toLowerCase();
    return skills.where((s) {
      if (skillCategory.isNotEmpty && s.category != skillCategory) return false;
      if (q.isEmpty) return true;
      return s.name.toLowerCase().contains(q) ||
          s.id.toLowerCase().contains(q) ||
          s.category.toLowerCase().contains(q);
    }).toList();
  }

  ExploreState copyWith({
    ExploreTab? tab,
    String? query,
    String? skillId,
    String? skillLabel,
    String? ventureType,
    String? skillCategory,
    bool? loading,
    bool? hasSearched,
    List<ExplorePersonResult>? people,
    List<ExploreVentureResult>? ventures,
    List<IdeaSummaryItem>? ideas,
    List<SkillCatalogueItem>? skills,
    bool? skillsLoaded,
    String? error,
    bool clearError = false,
    String? actionError,
    bool clearActionError = false,
    Set<String>? connectingUsernames,
    Set<String>? votingIdeaIds,
  }) {
    return ExploreState(
      tab: tab ?? this.tab,
      query: query ?? this.query,
      skillId: skillId ?? this.skillId,
      skillLabel: skillLabel ?? this.skillLabel,
      ventureType: ventureType ?? this.ventureType,
      skillCategory: skillCategory ?? this.skillCategory,
      loading: loading ?? this.loading,
      hasSearched: hasSearched ?? this.hasSearched,
      people: people ?? this.people,
      ventures: ventures ?? this.ventures,
      ideas: ideas ?? this.ideas,
      skills: skills ?? this.skills,
      skillsLoaded: skillsLoaded ?? this.skillsLoaded,
      error: clearError ? null : (error ?? this.error),
      actionError: clearActionError ? null : (actionError ?? this.actionError),
      connectingUsernames: connectingUsernames ?? this.connectingUsernames,
      votingIdeaIds: votingIdeaIds ?? this.votingIdeaIds,
    );
  }
}

class ExploreController extends Notifier<ExploreState> {
  int _requestSeq = 0;

  @override
  ExploreState build() => const ExploreState();

  OpeningsRepository get _repo => ref.read(openingsRepositoryProvider);

  Future<void> selectTab(ExploreTab tab) async {
    if (state.tab == tab) return;
    state = state.copyWith(tab: tab, clearError: true, clearActionError: true);
    await search();
  }

  Future<void> setQuery(String query) async {
    state = state.copyWith(query: query, clearActionError: true);
    if (state.tab == ExploreTab.skills) {
      if (!state.skillsLoaded) await _loadSkills();
      return;
    }
    await search();
  }

  Future<void> setVentureType(String type) async {
    if (state.ventureType == type) return;
    state = state.copyWith(ventureType: type);
    if (state.tab == ExploreTab.ventures) {
      await search();
    }
  }

  void setSkillCategory(String category) {
    state = state.copyWith(skillCategory: category);
  }

  Future<void> applySkillFilter(
    SkillCatalogueItem skill, {
    ExploreTab targetTab = ExploreTab.people,
  }) async {
    state = state.copyWith(
      skillId: skill.id,
      skillLabel: skill.name,
      tab: targetTab,
      clearError: true,
      clearActionError: true,
    );
    await search();
  }

  Future<void> clearSkillFilter() async {
    if (state.skillId.isEmpty) return;
    state = state.copyWith(skillId: '', skillLabel: '', clearError: true);
    await search();
  }

  Future<void> search() async {
    final seq = ++_requestSeq;
    final tab = state.tab;

    if (tab == ExploreTab.skills) {
      await _loadSkills();
      return;
    }

    final trimmed = state.query.trim();
    if (tab == ExploreTab.people &&
        trimmed.length < 2 &&
        state.skillId.isEmpty) {
      state = state.copyWith(
        loading: false,
        hasSearched: false,
        people: const [],
        clearError: true,
      );
      return;
    }

    state = state.copyWith(loading: true, clearError: true);
    try {
      switch (tab) {
        case ExploreTab.people:
          final rows = await _repo.searchPeople(
            query: trimmed,
            skill: state.skillId,
          );
          if (seq != _requestSeq) return;
          state = state.copyWith(
            loading: false,
            hasSearched: true,
            people: rows,
            clearError: true,
          );
        case ExploreTab.ventures:
          final rows = await _repo.searchVentures(
            query: trimmed,
            type: state.ventureType,
            skillId: state.skillId,
          );
          if (seq != _requestSeq) return;
          state = state.copyWith(
            loading: false,
            hasSearched: true,
            ventures: rows,
            clearError: true,
          );
        case ExploreTab.ideas:
          final rows = await _repo.listIdeas(
            sort: 'top_week',
            skillId: state.skillId,
            query: trimmed,
            limit: 30,
          );
          if (seq != _requestSeq) return;
          state = state.copyWith(
            loading: false,
            hasSearched: true,
            ideas: rows,
            clearError: true,
          );
        case ExploreTab.skills:
          break;
      }
    } on SkilientRefusalException catch (err) {
      if (seq != _requestSeq) return;
      final msg = err.isRateLimited
          ? 'You are searching very fast. Wait a moment and try again.'
          : err.message;
      state = state.copyWith(loading: false, error: msg);
    } on SkilientNetworkException catch (err) {
      if (seq != _requestSeq) return;
      state = state.copyWith(loading: false, error: err.message);
    } catch (_) {
      if (seq != _requestSeq) return;
      state = state.copyWith(
        loading: false,
        error: 'Could not complete search right now. Try again.',
      );
    }
  }

  Future<void> _loadSkills() async {
    if (state.skillsLoaded && state.skills.isNotEmpty) {
      state = state.copyWith(loading: false, clearError: true);
      return;
    }
    state = state.copyWith(loading: true, clearError: true);
    try {
      final catalogue = await _repo.fetchSkillCatalogue();
      state = state.copyWith(
        loading: false,
        skills: catalogue,
        skillsLoaded: true,
        clearError: true,
      );
    } on SkilientRefusalException catch (err) {
      state = state.copyWith(loading: false, error: err.message);
    } on SkilientNetworkException catch (err) {
      state = state.copyWith(loading: false, error: err.message);
    } catch (_) {
      state = state.copyWith(
        loading: false,
        error: 'Could not load skills catalogue right now.',
      );
    }
  }

  Future<void> sendFriendRequest(String username) async {
    if (state.connectingUsernames.contains(username)) return;
    state = state.copyWith(
      connectingUsernames: {...state.connectingUsernames, username},
      clearActionError: true,
    );
    try {
      final status = await _repo.sendFriendRequest(username);
      final nextFriendship =
          status == 'accepted' ? 'friends' : 'request_sent';
      state = state.copyWith(
        people: state.people
            .map((p) => p.username == username
                ? p.copyWith(friendship: nextFriendship)
                : p)
            .toList(),
        connectingUsernames: {...state.connectingUsernames}..remove(username),
      );
    } on SkilientRefusalException catch (err) {
      state = state.copyWith(
        actionError: err.message,
        connectingUsernames: {...state.connectingUsernames}..remove(username),
      );
    } catch (_) {
      state = state.copyWith(
        actionError: 'Could not send friend request right now.',
        connectingUsernames: {...state.connectingUsernames}..remove(username),
      );
    }
  }

  Future<void> voteIdea(String ideaId, int direction) async {
    if (state.votingIdeaIds.contains(ideaId)) return;
    final idx = state.ideas.indexWhere((i) => i.id == ideaId);
    if (idx < 0) return;
    final current = state.ideas[idx];
    final targetVote = current.myVote == direction ? 0 : direction;
    final optimisticScore = current.score - current.myVote + targetVote;

    final optimisticList = [...state.ideas];
    optimisticList[idx] = current.copyWith(
      score: optimisticScore,
      myVote: targetVote,
    );

    state = state.copyWith(
      ideas: optimisticList,
      votingIdeaIds: {...state.votingIdeaIds, ideaId},
      clearActionError: true,
    );

    try {
      final res = await _repo.voteIdea(ideaId: ideaId, value: targetVote);
      final confirmed = [...state.ideas];
      final nowIdx = confirmed.indexWhere((i) => i.id == ideaId);
      if (nowIdx >= 0) {
        confirmed[nowIdx] = confirmed[nowIdx].copyWith(
          score: res.score,
          myVote: res.myVote,
        );
      }
      state = state.copyWith(
        ideas: confirmed,
        votingIdeaIds: {...state.votingIdeaIds}..remove(ideaId),
      );
    } on SkilientRefusalException catch (err) {
      final rolledBack = [...state.ideas];
      final nowIdx = rolledBack.indexWhere((i) => i.id == ideaId);
      if (nowIdx >= 0) rolledBack[nowIdx] = current;
      state = state.copyWith(
        ideas: rolledBack,
        actionError: err.message,
        votingIdeaIds: {...state.votingIdeaIds}..remove(ideaId),
      );
    } catch (_) {
      final rolledBack = [...state.ideas];
      final nowIdx = rolledBack.indexWhere((i) => i.id == ideaId);
      if (nowIdx >= 0) rolledBack[nowIdx] = current;
      state = state.copyWith(
        ideas: rolledBack,
        actionError: 'Could not record your vote. Try again.',
        votingIdeaIds: {...state.votingIdeaIds}..remove(ideaId),
      );
    }
  }

  void dismissActionError() {
    state = state.copyWith(clearActionError: true);
  }
}

final exploreControllerProvider =
    NotifierProvider<ExploreController, ExploreState>(
  ExploreController.new,
);
