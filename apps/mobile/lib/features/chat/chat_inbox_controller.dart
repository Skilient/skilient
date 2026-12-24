import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/chat_models.dart';
import '../../core/network/realtime_socket.dart';
import '../../core/network/skilient_exception.dart';
import '../../core/providers.dart';
import 'chat_helpers.dart';
import 'chat_repository.dart';

@immutable
class ChatInboxState {
  const ChatInboxState({
    this.threads = const [],
    this.drafts = const {},
    this.presence = const {},
    this.filter = ChatInboxFilter.all,
    this.searchQuery = '',
    this.searchHits = const [],
    this.searching = false,
    this.searchError,
    this.loading = true,
    this.refreshing = false,
    this.error,
    this.actionError,
    this.busyThreadId,
  });

  final List<ChatThread> threads;
  final Map<String, String> drafts;
  final Map<String, PresenceStatus> presence;
  final ChatInboxFilter filter;
  final String searchQuery;
  final List<ChatSearchHit> searchHits;
  final bool searching;
  final String? searchError;
  final bool loading;
  final bool refreshing;
  final String? error;
  final String? actionError;
  final String? busyThreadId;

  bool get isSearchActive => searchQuery.trim().length >= 2;
  bool get showArchived => filter == ChatInboxFilter.archived;

  int get requestCount =>
      threads.where((t) => t.requestIncoming && !t.isArchived).length;

  int get archivedCount => threads.where((t) => t.isArchived).length;

  int get pinnedCount =>
      threads.where((t) => t.isPinned && !t.isArchived).length;

  int get totalUnread => threads
      .where((t) => !t.muted && !t.isArchived)
      .fold<int>(0, (sum, t) => sum + t.unread);

  /// Threads matching the currently selected inbox filter chip.
  List<ChatThread> get visibleThreads {
    final filtered = threads.where((t) {
      if (filter == ChatInboxFilter.archived) return t.isArchived;
      if (t.isArchived) return false;
      if (filter == ChatInboxFilter.requests) return t.requestIncoming;
      if (t.requestIncoming) return false;
      switch (filter) {
        case ChatInboxFilter.all:
          return true;
        case ChatInboxFilter.unread:
          return t.unread > 0;
        case ChatInboxFilter.ventures:
          return t.isVenture;
        case ChatInboxFilter.events:
          return t.isEvent;
        case ChatInboxFilter.societies:
          return t.isSociety;
        case ChatInboxFilter.requests:
        case ChatInboxFilter.archived:
          return false;
      }
    });
    return sortInboxThreads(filtered);
  }

  /// Local threads matching the unified search query.
  List<ChatThread> get matchingThreads {
    final q = searchQuery.trim().toLowerCase();
    if (q.length < 2) return const [];
    return sortInboxThreads(
      threads.where(
        (t) =>
            t.displayTitle.toLowerCase().contains(q) ||
            t.username.toLowerCase().contains(q),
      ),
    ).take(6).toList();
  }

  ChatInboxState copyWith({
    List<ChatThread>? threads,
    Map<String, String>? drafts,
    Map<String, PresenceStatus>? presence,
    ChatInboxFilter? filter,
    String? searchQuery,
    List<ChatSearchHit>? searchHits,
    bool? searching,
    String? searchError,
    bool clearSearchError = false,
    bool? loading,
    bool? refreshing,
    String? error,
    bool clearError = false,
    String? actionError,
    bool clearActionError = false,
    String? busyThreadId,
    bool clearBusyThreadId = false,
  }) {
    return ChatInboxState(
      threads: threads ?? this.threads,
      drafts: drafts ?? this.drafts,
      presence: presence ?? this.presence,
      filter: filter ?? this.filter,
      searchQuery: searchQuery ?? this.searchQuery,
      searchHits: searchHits ?? this.searchHits,
      searching: searching ?? this.searching,
      searchError:
          clearSearchError ? null : (searchError ?? this.searchError),
      loading: loading ?? this.loading,
      refreshing: refreshing ?? this.refreshing,
      error: clearError ? null : (error ?? this.error),
      actionError: clearActionError ? null : (actionError ?? this.actionError),
      busyThreadId:
          clearBusyThreadId ? null : (busyThreadId ?? this.busyThreadId),
    );
  }
}

class ChatInboxController extends Notifier<ChatInboxState> {
  StreamSubscription<RealtimeEvent>? _realtimeSub;
  Timer? _searchDebounce;
  Timer? _presenceTimer;
  int _searchSeq = 0;
  bool _initialized = false;

  @override
  ChatInboxState build() {
    final socket = ref.watch(realtimeSocketProvider);
    _realtimeSub?.cancel();
    _realtimeSub = socket.events.listen(_onRealtimeEvent);

    _presenceTimer?.cancel();
    _presenceTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _queryPresenceForCurrentThreads(),
    );

    ref.onDispose(() {
      _realtimeSub?.cancel();
      _realtimeSub = null;
      _searchDebounce?.cancel();
      _searchDebounce = null;
      _presenceTimer?.cancel();
      _presenceTimer = null;
    });

    if (!_initialized) {
      _initialized = true;
      Future.microtask(() {
        if (ref.mounted) unawaited(load());
      });
    }

    return const ChatInboxState();
  }

  ChatRepository get _repo => ref.read(chatRepositoryProvider);

  /// Initial load of threads + offline drafts + presence query.
  Future<void> load({bool silent = false}) async {
    if (!silent) {
      state = state.copyWith(
        loading: state.threads.isEmpty,
        refreshing: state.threads.isNotEmpty,
        clearError: true,
      );
    }

    try {
      final results = await Future.wait([
        _repo.myThreads(),
        ref.read(offlineCacheProvider).getAllChatDrafts(),
      ]);
      if (!ref.mounted) return;

      final threads = sortInboxThreads(results[0] as List<ChatThread>);
      final drafts = results[1] as Map<String, String>;

      state = state.copyWith(
        threads: threads,
        drafts: drafts,
        loading: false,
        refreshing: false,
        clearError: true,
      );
      _syncShellChatCount(threads);
      _queryPresenceForCurrentThreads();
    } on SkilientRefusalException catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(
        loading: false,
        refreshing: false,
        error: err.message,
      );
    } on SkilientNetworkException catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(
        loading: false,
        refreshing: false,
        error: err.message,
      );
    } catch (_) {
      if (!ref.mounted) return;
      state = state.copyWith(
        loading: false,
        refreshing: false,
        error: 'Could not load conversations. Pull to try again.',
      );
    }
  }

  /// Refreshes local draft previews (e.g. after returning from a conversation).
  Future<void> refreshDrafts() async {
    final drafts = await ref.read(offlineCacheProvider).getAllChatDrafts();
    if (!ref.mounted) return;
    state = state.copyWith(drafts: drafts);
  }

  void setFilter(ChatInboxFilter next) {
    state = state.copyWith(filter: next, clearActionError: true);
  }

  void toggleArchived() {
    final next = state.showArchived
        ? ChatInboxFilter.all
        : ChatInboxFilter.archived;
    state = state.copyWith(filter: next, clearActionError: true);
  }

  void setSearchQuery(String query) {
    final trimmed = query.trim();
    _searchDebounce?.cancel();
    _searchSeq++;
    final runSeq = _searchSeq;

    if (trimmed.length < 2) {
      state = state.copyWith(
        searchQuery: query,
        searchHits: const [],
        searching: false,
        clearSearchError: true,
      );
      return;
    }

    state = state.copyWith(
      searchQuery: query,
      searching: true,
      clearSearchError: true,
    );

    _searchDebounce = Timer(const Duration(milliseconds: 250), () {
      unawaited(_executeSearch(trimmed, runSeq));
    });
  }

  /// Runs a chat search immediately (useful when submitting the search keyboard action).
  Future<void> submitSearchNow() async {
    final trimmed = state.searchQuery.trim();
    if (trimmed.length < 2) return;
    _searchDebounce?.cancel();
    final runSeq = ++_searchSeq;
    await _executeSearch(trimmed, runSeq);
  }

  Future<void> _executeSearch(String query, int runSeq) async {
    try {
      final hits = await _repo.searchChats(query);
      if (!ref.mounted || runSeq != _searchSeq) return;
      state = state.copyWith(
        searchHits: hits,
        searching: false,
        clearSearchError: true,
      );
    } on SkilientRefusalException catch (err) {
      if (!ref.mounted || runSeq != _searchSeq) return;
      state = state.copyWith(
        searchHits: const [],
        searching: false,
        searchError: err.message,
      );
    } catch (_) {
      if (!ref.mounted || runSeq != _searchSeq) return;
      state = state.copyWith(
        searchHits: const [],
        searching: false,
        searchError: 'Search failed. Try again.',
      );
    }
  }

  void clearSearch() {
    _searchDebounce?.cancel();
    _searchSeq++;
    state = state.copyWith(
      searchQuery: '',
      searchHits: const [],
      searching: false,
      clearSearchError: true,
    );
  }

  Future<bool> togglePin(ChatThread thread) async {
    final shouldPin = !thread.isPinned;
    if (shouldPin && state.pinnedCount >= kMaxPinnedThreads) {
      state = state.copyWith(
        actionError: 'You can pin up to $kMaxPinnedThreads chats. Unpin one first.',
      );
      return false;
    }

    final previous = state.threads;
    final nowIso = DateTime.now().toUtc().toIso8601String();
    final optimistic = sortInboxThreads(
      previous.map(
        (t) => t.id == thread.id
            ? t.copyWith(pinnedAt: shouldPin ? nowIso : '')
            : t,
      ),
    );
    state = state.copyWith(
      threads: optimistic,
      busyThreadId: thread.id,
      clearActionError: true,
    );

    try {
      await _repo.pinThread(thread.id, pin: shouldPin);
      if (!ref.mounted) return true;
      state = state.copyWith(clearBusyThreadId: true);
      return true;
    } on SkilientRefusalException catch (err) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        threads: previous,
        clearBusyThreadId: true,
        actionError: err.message,
      );
      return false;
    } catch (_) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        threads: previous,
        clearBusyThreadId: true,
        actionError: 'Could not update pin right now.',
      );
      return false;
    }
  }

  Future<bool> toggleArchive(ChatThread thread) async {
    final shouldArchive = !thread.isArchived;
    final previous = state.threads;
    final nowIso = DateTime.now().toUtc().toIso8601String();
    final optimistic = sortInboxThreads(
      previous.map(
        (t) => t.id == thread.id
            ? t.copyWith(
                archivedAt: shouldArchive ? nowIso : '',
                pinnedAt: shouldArchive ? '' : t.pinnedAt,
              )
            : t,
      ),
    );
    state = state.copyWith(
      threads: optimistic,
      busyThreadId: thread.id,
      clearActionError: true,
    );

    try {
      await _repo.archiveThread(thread.id, archive: shouldArchive);
      if (!ref.mounted) return true;
      state = state.copyWith(clearBusyThreadId: true);
      _syncShellChatCount(state.threads);
      return true;
    } on SkilientRefusalException catch (err) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        threads: previous,
        clearBusyThreadId: true,
        actionError: err.message,
      );
      return false;
    } catch (_) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        threads: previous,
        clearBusyThreadId: true,
        actionError: 'Could not update archive right now.',
      );
      return false;
    }
  }

  Future<bool> toggleMute(ChatThread thread, {int hours = 8760}) async {
    final shouldMute = !thread.muted;
    final previous = state.threads;
    final optimistic = previous
        .map((t) => t.id == thread.id ? t.copyWith(muted: shouldMute) : t)
        .toList();
    state = state.copyWith(
      threads: optimistic,
      busyThreadId: thread.id,
      clearActionError: true,
    );

    try {
      await _repo.muteThread(thread.id, hours: shouldMute ? hours : 0);
      if (!ref.mounted) return true;
      state = state.copyWith(clearBusyThreadId: true);
      _syncShellChatCount(state.threads);
      return true;
    } on SkilientRefusalException catch (err) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        threads: previous,
        clearBusyThreadId: true,
        actionError: err.message,
      );
      return false;
    } catch (_) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        threads: previous,
        clearBusyThreadId: true,
        actionError: 'Could not update mute setting.',
      );
      return false;
    }
  }

  Future<bool> markThreadRead(ChatThread thread) async {
    final previous = state.threads;
    final optimistic = previous
        .map((t) => t.id == thread.id ? t.copyWith(unread: 0) : t)
        .toList();
    state = state.copyWith(
      threads: optimistic,
      busyThreadId: thread.id,
      clearActionError: true,
    );

    try {
      await _repo.markThreadRead(thread.id);
      if (!ref.mounted) return true;
      state = state.copyWith(clearBusyThreadId: true);
      _syncShellChatCount(state.threads);
      return true;
    } on SkilientRefusalException catch (err) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        threads: previous,
        clearBusyThreadId: true,
        actionError: err.message,
      );
      return false;
    } catch (_) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        threads: previous,
        clearBusyThreadId: true,
        actionError: 'Could not mark conversation as read.',
      );
      return false;
    }
  }

  /// Updates a thread's read state locally (called when a conversation opens & marks read).
  void markLocalRead(String threadId) {
    final idx = state.threads.indexWhere((t) => t.id == threadId);
    if (idx < 0 || state.threads[idx].unread == 0) return;
    final updated = List<ChatThread>.from(state.threads);
    updated[idx] = updated[idx].copyWith(unread: 0);
    state = state.copyWith(threads: updated);
    _syncShellChatCount(updated);
  }

  /// Removes a thread locally (e.g. after declining a request or leaving an event chat).
  void removeLocalThread(String threadId) {
    final updated = state.threads.where((t) => t.id != threadId).toList();
    state = state.copyWith(threads: updated);
    _syncShellChatCount(updated);
  }

  /// Opens or creates a 1-on-1 DM with [username] via `messaging/GetOrCreateDm`.
  Future<String?> openOrCreateDm(String username) async {
    try {
      final threadId = await _repo.getOrCreateDm(username);
      if (ref.mounted && threadId.isNotEmpty) {
        unawaited(load(silent: true));
      }
      return threadId.isEmpty ? null : threadId;
    } on SkilientRefusalException catch (err) {
      if (ref.mounted) {
        state = state.copyWith(actionError: err.message);
      }
      rethrow;
    }
  }

  void dismissActionError() {
    state = state.copyWith(clearActionError: true);
  }

  void _queryPresenceForCurrentThreads() {
    if (!ref.mounted) return;
    final ids = state.threads
        .where((t) => t.isDm && t.otherId.isNotEmpty)
        .map((t) => t.otherId)
        .toSet()
        .toList();
    if (ids.isEmpty) return;
    ref.read(realtimeSocketProvider).queryPresence(ids);
  }

  void _syncShellChatCount(List<ChatThread> threads) {
    final unread = threads
        .where((t) => !t.muted && !t.isArchived)
        .fold<int>(0, (sum, t) => sum + t.unread);
    ref.read(shellCountsProvider.notifier).setChatCount(unread);
  }

  void _onRealtimeEvent(RealtimeEvent event) {
    if (!ref.mounted) return;

    if (event is RealtimeReadyEvent) {
      _queryPresenceForCurrentThreads();
      return;
    }

    if (event is RealtimePresenceEvent) {
      final merged = Map<String, PresenceStatus>.from(state.presence)
        ..addAll(event.users);
      state = state.copyWith(presence: merged);
      return;
    }

    if (event is! RealtimeMessageEvent) return;

    // Handle `user:<id>` chat badge updates from messaging service.
    if (event.topic.startsWith('user:')) {
      final payload = event.payload;
      final isChatBadge =
          (event.event == 'badge' && payload['key'] == 'chat') ||
              event.event == 'chat_badge';
      if (!isChatBadge) return;

      final countRaw = payload['count'] ?? payload['unread'];
      if (countRaw is num) {
        ref.read(shellCountsProvider.notifier).setChatCount(countRaw.toInt());
      }

      final threadId =
          (payload['thread_id'] ?? payload['threadId'])?.toString() ?? '';
      if (threadId.isNotEmpty) {
        final nowIso = DateTime.now().toUtc().toIso8601String();
        final snippet =
            (payload['last_message'] ?? payload['body'])?.toString();
        final idx = state.threads.indexWhere((t) => t.id == threadId);
        if (idx >= 0) {
          final current = state.threads[idx];
          final updated = List<ChatThread>.from(state.threads);
          updated[idx] = current.copyWith(
            lastMessageAt: nowIso,
            lastMessage: (snippet != null && snippet.isNotEmpty)
                ? snippet
                : current.lastMessage,
            unread: current.unread + 1,
            lastSenderIsMe: false,
          );
          state = state.copyWith(threads: sortInboxThreads(updated));
        }
      }
      unawaited(load(silent: true));
      return;
    }

    // Handle live messages on subscribed `thread:<id>` topics.
    if (event.topic.startsWith('thread:') && event.event == 'message.sent') {
      final threadId = event.topic.substring('thread:'.length);
      final idx = state.threads.indexWhere((t) => t.id == threadId);
      if (idx < 0) return;
      final p = event.payload;
      final body = p['body']?.toString() ?? '';
      final createdAt = (p['created_at'] ?? p['createdAt'])?.toString() ??
          DateTime.now().toUtc().toIso8601String();
      final senderId = (p['sender_id'] ?? p['senderId'])?.toString() ?? '';
      final meId = ref.read(sessionProvider).shell?.me.userId ?? '';
      final hasMedia =
          (p['media_path'] ?? p['mediaPath'])?.toString().isNotEmpty == true;
      final snippet = body.trim().isNotEmpty
          ? body.trim()
          : (hasMedia ? 'Sent an image' : state.threads[idx].lastMessage);
      final updated = List<ChatThread>.from(state.threads);
      updated[idx] = updated[idx].copyWith(
        lastMessage: snippet,
        lastMessageAt: createdAt,
        lastSenderIsMe: meId.isNotEmpty && senderId == meId,
      );
      state = state.copyWith(threads: sortInboxThreads(updated));
    }
  }
}

final chatInboxProvider =
    NotifierProvider<ChatInboxController, ChatInboxState>(
  ChatInboxController.new,
);
