import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/json_helpers.dart';
import '../../../../core/network/realtime_socket.dart';
import '../../../../core/network/skilient_exception.dart';
import '../../../../core/providers.dart';
import '../../data/events_models_ext.dart';
import '../../data/events_repository.dart';
import 'societies_controller.dart';

@immutable
class CheckInConsoleState {
  const CheckInConsoleState({
    this.eventTitle = 'Event Check-in',
    this.headcount = const CheckInHeadcountState(),
    this.latestScan,
    this.history = const [],
    this.searchResults = const [],
    this.loading = false,
    this.scanning = false,
    this.searching = false,
    this.cameraActive = true,
    this.realtimeConnected = false,
    this.error,
  });

  final String eventTitle;
  final CheckInHeadcountState headcount;
  final CheckInScanEntry? latestScan;
  final List<CheckInScanEntry> history;
  final List<CheckInSearchRow> searchResults;
  final bool loading;
  final bool scanning;
  final bool searching;
  final bool cameraActive;
  final bool realtimeConnected;
  final String? error;

  CheckInConsoleState copyWith({
    String? eventTitle,
    CheckInHeadcountState? headcount,
    CheckInScanEntry? latestScan,
    bool clearLatestScan = false,
    List<CheckInScanEntry>? history,
    List<CheckInSearchRow>? searchResults,
    bool? loading,
    bool? scanning,
    bool? searching,
    bool? cameraActive,
    bool? realtimeConnected,
    String? error,
    bool clearError = false,
  }) {
    return CheckInConsoleState(
      eventTitle: eventTitle ?? this.eventTitle,
      headcount: headcount ?? this.headcount,
      latestScan: clearLatestScan ? null : (latestScan ?? this.latestScan),
      history: history ?? this.history,
      searchResults: searchResults ?? this.searchResults,
      loading: loading ?? this.loading,
      scanning: scanning ?? this.scanning,
      searching: searching ?? this.searching,
      cameraActive: cameraActive ?? this.cameraActive,
      realtimeConnected: realtimeConnected ?? this.realtimeConnected,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

/// Controller for `/events/:id/check-in`:
/// - Loads `community/EventHeadcount` (sessions + live checked-in/expected).
/// - Subscribes to Realtime `event:<eventId>` (`subscribeEvent` / `unsubscribeEvent`
///   on dispose) and applies incoming `headcount` events immediately.
/// - Submits scanned QR payloads or manual 8-char ticket codes via `community/CheckInScan`.
/// - Maintains a live scan history log and deduplicates rapid camera reads.
class CheckInController extends Notifier<CheckInConsoleState> {
  CheckInController(this.eventId);

  final String eventId;

  StreamSubscription<RealtimeEvent>? _rtSub;
  StreamSubscription<RealtimeConnectionState>? _rtStateSub;
  String? _lastCameraPayload;
  DateTime? _lastCameraAt;

  @override
  CheckInConsoleState build() {
    final socket = ref.watch(realtimeSocketProvider);
    socket.subscribeEvent(eventId);

    _rtSub?.cancel();
    _rtSub = socket.events.listen(_onRealtimeEvent);

    _rtStateSub?.cancel();
    _rtStateSub = socket.stateStream.listen((connState) {
      state = state.copyWith(
        realtimeConnected: connState == RealtimeConnectionState.connected,
      );
    });

    ref.onDispose(() {
      _rtSub?.cancel();
      _rtSub = null;
      _rtStateSub?.cancel();
      _rtStateSub = null;
      socket.unsubscribeEvent(eventId);
    });

    Future.microtask(load);
    return CheckInConsoleState(
      loading: true,
      realtimeConnected: socket.state == RealtimeConnectionState.connected,
    );
  }

  void _onRealtimeEvent(RealtimeEvent event) {
    if (event is! RealtimeMessageEvent) return;
    if (event.topic != 'event:$eventId') return;
    if (event.event != 'headcount') return;

    final payload = event.payload;
    final incomingSession =
        readString(payload, 'sessionId', snake: 'session_id');
    final checkedIn = readNullableInt(payload, 'checkedIn', snake: 'checked_in');
    final expected = readNullableInt(payload, 'expected') ??
        readNullableInt(payload, 'registered');

    if (checkedIn == null) return;
    // Update when matching current session or if sessionId is not yet set.
    if (state.headcount.sessionId.isEmpty ||
        incomingSession.isEmpty ||
        incomingSession == state.headcount.sessionId) {
      state = state.copyWith(
        headcount: state.headcount.copyWith(
          sessionId: incomingSession.isNotEmpty
              ? incomingSession
              : state.headcount.sessionId,
          checkedIn: checkedIn,
          expected: expected ?? state.headcount.expected,
        ),
      );
    }
  }

  Future<void> load({String? sessionId}) async {
    state = state.copyWith(loading: true, clearError: true);
    final repo = ref.read(eventsRepositoryProvider);
    try {
      final results = await Future.wait<Object?>([
        repo.getEventHeadcount(
          eventId: eventId,
          sessionId: sessionId ?? state.headcount.sessionId,
        ),
        repo
            .getEventPage(eventId)
            .then<EventDetail?>((v) => v)
            .catchError((_) => null),
      ]);
      final head = results[0] as CheckInHeadcountState;
      final page = results[1] as EventDetail?;
      state = state.copyWith(
        headcount: head,
        eventTitle: page?.title ?? state.eventTitle,
        loading: false,
      );
    } catch (e) {
      state = state.copyWith(
        loading: false,
        error: formatEventsError(e),
      );
    }
  }

  Future<void> selectSession(String sessionId) async {
    state = state.copyWith(
      headcount: state.headcount.copyWith(sessionId: sessionId),
      clearLatestScan: true,
    );
    await load(sessionId: sessionId);
  }

  void toggleCamera() {
    state = state.copyWith(cameraActive: !state.cameraActive);
  }

  /// Called by the camera QR scanner widget. Applies a 2-second debounce on the
  /// exact same code so holding the phone over a QR doesn't double-fire.
  Future<void> onCameraBarcodeDetected(String rawValue) async {
    final trimmed = rawValue.trim();
    if (trimmed.isEmpty || state.scanning) return;
    final now = DateTime.now();
    if (_lastCameraPayload == trimmed &&
        _lastCameraAt != null &&
        now.difference(_lastCameraAt!) < const Duration(seconds: 2)) {
      return;
    }
    _lastCameraPayload = trimmed;
    _lastCameraAt = now;
    await submitTicketCode(trimmed);
  }

  /// Submits a scanned QR payload or manually entered 8-character ticket code.
  Future<CheckInScanEntry?> submitTicketCode(String payload) async {
    final trimmed = payload.trim();
    if (trimmed.isEmpty || state.scanning) return null;

    state = state.copyWith(scanning: true, clearError: true);
    final repo = ref.read(eventsRepositoryProvider);
    try {
      final entry = await repo.checkInScan(
        eventId: eventId,
        sessionId: state.headcount.sessionId,
        payload: trimmed,
      );
      _recordEntry(entry);
      if (entry.isGreen) {
        unawaited(_refreshHeadcountSilent());
      }
      return entry;
    } on SkilientRefusalException catch (e) {
      final entry = CheckInScanEntry(
        outcome: 'red',
        scannedAt: DateTime.now(),
        message: e.message,
        codeOrMethod: trimmed,
      );
      _recordEntry(entry);
      return entry;
    } catch (e) {
      final entry = CheckInScanEntry(
        outcome: 'red',
        scannedAt: DateTime.now(),
        message: formatEventsError(e),
        codeOrMethod: trimmed,
      );
      _recordEntry(entry);
      return entry;
    }
  }

  Future<void> searchAttendees(String query) async {
    final q = query.trim();
    if (q.length < 2) {
      state = state.copyWith(searchResults: const [], searching: false);
      return;
    }
    state = state.copyWith(searching: true);
    try {
      final rows = await ref.read(eventsRepositoryProvider).checkInSearch(
            eventId: eventId,
            query: q,
          );
      state = state.copyWith(searchResults: rows, searching: false);
    } catch (_) {
      state = state.copyWith(searching: false);
    }
  }

  Future<void> checkInPerson(String userId) async {
    if (state.scanning) return;
    state = state.copyWith(scanning: true);
    try {
      final entry = await ref.read(eventsRepositoryProvider).checkInPerson(
            eventId: eventId,
            sessionId: state.headcount.sessionId,
            userId: userId,
          );
      _recordEntry(entry);
      if (entry.isGreen) {
        unawaited(_refreshHeadcountSilent());
      }
    } catch (e) {
      _recordEntry(
        CheckInScanEntry(
          outcome: 'red',
          scannedAt: DateTime.now(),
          message: formatEventsError(e),
          codeOrMethod: 'Attendee list',
        ),
      );
    }
  }

  Future<void> checkInByEmail(String email) async {
    final trimmed = email.trim();
    if (trimmed.isEmpty || state.scanning) return;
    state = state.copyWith(scanning: true);
    try {
      final entry = await ref.read(eventsRepositoryProvider).checkInEmail(
            eventId: eventId,
            sessionId: state.headcount.sessionId,
            email: trimmed,
          );
      _recordEntry(entry);
      if (entry.isGreen) {
        unawaited(_refreshHeadcountSilent());
      }
    } catch (e) {
      _recordEntry(
        CheckInScanEntry(
          outcome: 'red',
          scannedAt: DateTime.now(),
          message: formatEventsError(e),
          codeOrMethod: trimmed,
        ),
      );
    }
  }

  void _recordEntry(CheckInScanEntry entry) {
    final updatedHistory = [entry, ...state.history].take(40).toList();
    state = state.copyWith(
      scanning: false,
      latestScan: entry,
      history: updatedHistory,
    );
  }

  Future<void> _refreshHeadcountSilent() async {
    try {
      final head = await ref.read(eventsRepositoryProvider).getEventHeadcount(
            eventId: eventId,
            sessionId: state.headcount.sessionId,
          );
      state = state.copyWith(headcount: head);
    } catch (_) {}
  }
}

final checkInProvider = NotifierProvider.autoDispose
    .family<CheckInController, CheckInConsoleState, String>(
  CheckInController.new,
);
