import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/skilient_exception.dart';
import '../data/openings_dto.dart';
import '../data/openings_repository.dart';

@immutable
class OpeningsHubState {
  const OpeningsHubState({
    this.loadingOverview = true,
    this.loadingFeed = true,
    this.loadingThisWeek = false,
    this.overview,
    this.thisWeek,
    this.selectedCategory = OpeningCategoryKey.ventureRoles,
    this.sort = 'newest',
    this.matchedOnly = false,
    this.searchQuery = '',
    this.feedPage,
    this.overviewError,
    this.feedError,
  });

  final bool loadingOverview;
  final bool loadingFeed;
  final bool loadingThisWeek;
  final OpeningsOverviewData? overview;
  final ThisWeekDigest? thisWeek;
  final String selectedCategory;

  /// `newest` | `deadline`
  final String sort;
  final bool matchedOnly;
  final String searchQuery;
  final OpeningsFeedPage? feedPage;
  final String? overviewError;
  final String? feedError;

  bool get isMatchableCategory =>
      selectedCategory == OpeningCategoryKey.ventureRoles ||
      selectedCategory == OpeningCategoryKey.ideas ||
      selectedCategory == OpeningCategoryKey.inductions;

  OpeningsHubState copyWith({
    bool? loadingOverview,
    bool? loadingFeed,
    bool? loadingThisWeek,
    OpeningsOverviewData? overview,
    ThisWeekDigest? thisWeek,
    String? selectedCategory,
    String? sort,
    bool? matchedOnly,
    String? searchQuery,
    OpeningsFeedPage? feedPage,
    String? overviewError,
    bool clearOverviewError = false,
    String? feedError,
    bool clearFeedError = false,
  }) {
    return OpeningsHubState(
      loadingOverview: loadingOverview ?? this.loadingOverview,
      loadingFeed: loadingFeed ?? this.loadingFeed,
      loadingThisWeek: loadingThisWeek ?? this.loadingThisWeek,
      overview: overview ?? this.overview,
      thisWeek: thisWeek ?? this.thisWeek,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      sort: sort ?? this.sort,
      matchedOnly: matchedOnly ?? this.matchedOnly,
      searchQuery: searchQuery ?? this.searchQuery,
      feedPage: feedPage ?? this.feedPage,
      overviewError:
          clearOverviewError ? null : (overviewError ?? this.overviewError),
      feedError: clearFeedError ? null : (feedError ?? this.feedError),
    );
  }
}

class OpeningsHubController extends Notifier<OpeningsHubState> {
  bool _initialized = false;
  int _feedSeq = 0;

  @override
  OpeningsHubState build() {
    if (!_initialized) {
      _initialized = true;
      Future.microtask(refreshAll);
    }
    return const OpeningsHubState();
  }

  OpeningsRepository get _repo => ref.read(openingsRepositoryProvider);

  Future<void> refreshAll() async {
    await Future.wait([
      loadOverview(),
      loadFeed(),
      loadThisWeek(),
    ]);
  }

  Future<void> loadOverview() async {
    state = state.copyWith(loadingOverview: true, clearOverviewError: true);
    try {
      final data = await _repo.fetchOpeningsOverview();
      state = state.copyWith(
        loadingOverview: false,
        overview: data,
        clearOverviewError: true,
      );
      unawaited(_repo.markOpeningsSeen('overview'));
    } on SkilientRefusalException catch (err) {
      state = state.copyWith(loadingOverview: false, overviewError: err.message);
    } on SkilientNetworkException catch (err) {
      state = state.copyWith(loadingOverview: false, overviewError: err.message);
    } catch (_) {
      state = state.copyWith(
        loadingOverview: false,
        overviewError: 'Could not load openings overview. Pull to refresh.',
      );
    }
  }

  Future<void> loadThisWeek() async {
    state = state.copyWith(loadingThisWeek: true);
    try {
      final digest = await _repo.fetchThisWeek();
      state = state.copyWith(loadingThisWeek: false, thisWeek: digest);
    } catch (_) {
      state = state.copyWith(loadingThisWeek: false);
    }
  }

  Future<void> loadFeed() async {
    final seq = ++_feedSeq;
    state = state.copyWith(loadingFeed: true, clearFeedError: true);
    try {
      final page = await _repo.fetchOpenings(
        category: state.selectedCategory,
        sort: state.sort,
        matchedOnly: state.isMatchableCategory && state.matchedOnly,
        query: state.searchQuery,
      );
      if (seq != _feedSeq) return;
      state = state.copyWith(
        loadingFeed: false,
        feedPage: page,
        clearFeedError: true,
      );
    } on SkilientRefusalException catch (err) {
      if (seq != _feedSeq) return;
      state = state.copyWith(loadingFeed: false, feedError: err.message);
    } on SkilientNetworkException catch (err) {
      if (seq != _feedSeq) return;
      state = state.copyWith(loadingFeed: false, feedError: err.message);
    } catch (_) {
      if (seq != _feedSeq) return;
      state = state.copyWith(
        loadingFeed: false,
        feedError: 'Could not load openings right now. Try again.',
      );
    }
  }

  Future<void> selectCategory(String category) async {
    if (state.selectedCategory == category && state.feedPage != null) return;
    state = state.copyWith(selectedCategory: category);
    await loadFeed();
    unawaited(_repo.markOpeningsSeen(category));
  }

  Future<void> setSort(String sort) async {
    if (state.sort == sort) return;
    state = state.copyWith(sort: sort);
    await loadFeed();
  }

  Future<void> toggleMatchedOnly() async {
    state = state.copyWith(matchedOnly: !state.matchedOnly);
    await loadFeed();
  }

  Future<void> setSearchQuery(String query) async {
    final trimmed = query.trim();
    if (state.searchQuery == trimmed) return;
    state = state.copyWith(searchQuery: trimmed);
    await loadFeed();
  }
}

final openingsHubProvider =
    NotifierProvider<OpeningsHubController, OpeningsHubState>(
  OpeningsHubController.new,
);
