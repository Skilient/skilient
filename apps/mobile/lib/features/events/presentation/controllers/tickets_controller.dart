import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/skilient_exception.dart';
import '../../../../core/providers.dart';
import '../../data/events_models_ext.dart';
import '../../data/events_repository.dart';
import 'societies_controller.dart';

@immutable
class MyTicketsState {
  const MyTicketsState({
    this.tickets = const [],
    this.loadingCache = true,
    this.refreshing = false,
    this.isOfflineCopy = false,
    this.error,
  });

  final List<TicketDisplayItem> tickets;
  final bool loadingCache;
  final bool refreshing;
  final bool isOfflineCopy;
  final String? error;

  List<TicketDisplayItem> get upcomingTickets =>
      tickets.where((t) => !t.isPast).toList();
  List<TicketDisplayItem> get pastTickets =>
      tickets.where((t) => t.isPast).toList();

  MyTicketsState copyWith({
    List<TicketDisplayItem>? tickets,
    bool? loadingCache,
    bool? refreshing,
    bool? isOfflineCopy,
    String? error,
    bool clearError = false,
  }) {
    return MyTicketsState(
      tickets: tickets ?? this.tickets,
      loadingCache: loadingCache ?? this.loadingCache,
      refreshing: refreshing ?? this.refreshing,
      isOfflineCopy: isOfflineCopy ?? this.isOfflineCopy,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

/// Offline-first controller for `/tickets`:
/// 1. Immediately renders cached tickets from `offlineCacheProvider.getTickets()`.
/// 2. Refreshes from `community/MyTickets` (+ signed `community/EventTicket`) in
///    the background and persists fresh tickets via `offlineCacheProvider.saveTickets(...)`.
/// 3. On `SkilientNetworkException` (airplane mode / zero campus gate signal),
///    keeps showing cached tickets with a subtle "Offline copy" badge.
class MyTicketsController extends Notifier<MyTicketsState> {
  @override
  MyTicketsState build() {
    Future.microtask(_bootstrap);
    return const MyTicketsState(loadingCache: true, refreshing: true);
  }

  Future<void> _bootstrap() async {
    final cache = ref.read(offlineCacheProvider);
    final cached = await cache.getTickets();
    if (cached.isNotEmpty) {
      state = state.copyWith(
        tickets: cached
            .map((t) => TicketDisplayItem(ticket: t))
            .toList(),
        loadingCache: false,
      );
    } else {
      state = state.copyWith(loadingCache: false);
    }
    await refresh();
  }

  Future<void> refresh() async {
    state = state.copyWith(refreshing: true, clearError: true);
    final repo = ref.read(eventsRepositoryProvider);
    final cache = ref.read(offlineCacheProvider);
    try {
      final fresh = await repo.fetchMyTickets();
      await cache.saveTickets(fresh.map((t) => t.ticket).toList());
      state = state.copyWith(
        tickets: fresh,
        refreshing: false,
        loadingCache: false,
        isOfflineCopy: false,
        clearError: true,
      );
    } on SkilientNetworkException catch (e) {
      final hasCached = state.tickets.isNotEmpty;
      state = state.copyWith(
        refreshing: false,
        loadingCache: false,
        isOfflineCopy: true,
        error: hasCached ? null : e.message,
      );
    } catch (e) {
      final hasCached = state.tickets.isNotEmpty;
      state = state.copyWith(
        refreshing: false,
        loadingCache: false,
        isOfflineCopy: hasCached,
        error: hasCached ? null : formatEventsError(e),
      );
    }
  }
}

final myTicketsProvider =
    NotifierProvider.autoDispose<MyTicketsController, MyTicketsState>(
  MyTicketsController.new,
);
