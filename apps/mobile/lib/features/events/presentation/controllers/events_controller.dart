import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/models/events_models.dart';
import '../../../../core/providers.dart';
import '../../data/events_models_ext.dart';
import '../../data/events_repository.dart';
import 'societies_controller.dart';

// ---------------------------------------------------------------------------
// 1. Events Discovery Controller
// ---------------------------------------------------------------------------

enum EventsWhenFilter { upcoming, mine, past }

enum EventsPriceFilter { all, free, paid }

@immutable
class EventsDiscoveryState {
  const EventsDiscoveryState({
    this.events = const [],
    this.when = EventsWhenFilter.upcoming,
    this.universityOnly = false,
    this.priceFilter = EventsPriceFilter.all,
    this.typeFilter = '',
    this.searchQuery = '',
    this.loading = false,
    this.hasLoaded = false,
    this.error,
  });

  final List<EventCardItem> events;
  final EventsWhenFilter when;
  final bool universityOnly;
  final EventsPriceFilter priceFilter;
  final String typeFilter;
  final String searchQuery;
  final bool loading;
  final bool hasLoaded;
  final String? error;

  List<EventCardItem> get filteredEvents {
    final q = searchQuery.trim().toLowerCase();
    return events.where((e) {
      if (universityOnly && !e.ownUniversity) return false;
      if (priceFilter == EventsPriceFilter.free && e.isPaid) return false;
      if (priceFilter == EventsPriceFilter.paid && !e.isPaid) return false;
      if (q.isNotEmpty) {
        final hay =
            '${e.title} ${e.displayHostName} ${e.displayPlace} ${e.type} ${e.university}'
                .toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();
  }

  EventsDiscoveryState copyWith({
    List<EventCardItem>? events,
    EventsWhenFilter? when,
    bool? universityOnly,
    EventsPriceFilter? priceFilter,
    String? typeFilter,
    String? searchQuery,
    bool? loading,
    bool? hasLoaded,
    String? error,
    bool clearError = false,
  }) {
    return EventsDiscoveryState(
      events: events ?? this.events,
      when: when ?? this.when,
      universityOnly: universityOnly ?? this.universityOnly,
      priceFilter: priceFilter ?? this.priceFilter,
      typeFilter: typeFilter ?? this.typeFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      loading: loading ?? this.loading,
      hasLoaded: hasLoaded ?? this.hasLoaded,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class EventsDiscoveryController extends Notifier<EventsDiscoveryState> {
  @override
  EventsDiscoveryState build() {
    Future.microtask(() => load());
    return const EventsDiscoveryState(loading: true);
  }

  Future<void> load({bool force = false}) async {
    if (state.loading && state.hasLoaded && !force) return;
    state = state.copyWith(loading: true, clearError: true);
    try {
      final list = await ref.read(eventsRepositoryProvider).listEvents(
            when: state.when.name,
            type: state.typeFilter,
          );
      state = state.copyWith(
        events: list,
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

  void setWhen(EventsWhenFilter when) {
    if (state.when == when) return;
    state = state.copyWith(when: when);
    unawaited(load(force: true));
  }

  void toggleUniversityOnly() {
    state = state.copyWith(universityOnly: !state.universityOnly);
  }

  void setPriceFilter(EventsPriceFilter priceFilter) {
    final next = state.priceFilter == priceFilter
        ? EventsPriceFilter.all
        : priceFilter;
    state = state.copyWith(priceFilter: next);
  }

  void setTypeFilter(String type) {
    final next = state.typeFilter == type ? '' : type;
    state = state.copyWith(typeFilter: next);
    unawaited(load(force: true));
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }
}

final eventsDiscoveryProvider =
    NotifierProvider<EventsDiscoveryController, EventsDiscoveryState>(
  EventsDiscoveryController.new,
);

// ---------------------------------------------------------------------------
// 2. Event Detail & Registration Controller
// ---------------------------------------------------------------------------

@immutable
class EventDetailState {
  const EventDetailState({
    this.detail,
    this.chatThreadId,
    this.loading = false,
    this.registering = false,
    this.cancelling = false,
    this.error,
    this.actionError,
    this.actionNotice,
    this.cachedTicket,
  });

  final EventDetail? detail;
  final String? chatThreadId;
  final bool loading;
  final bool registering;
  final bool cancelling;
  final String? error;
  final String? actionError;
  final String? actionNotice;
  final EventTicket? cachedTicket;

  EventDetailState copyWith({
    EventDetail? detail,
    String? chatThreadId,
    bool clearChatThreadId = false,
    bool? loading,
    bool? registering,
    bool? cancelling,
    String? error,
    bool clearError = false,
    String? actionError,
    bool clearActionError = false,
    String? actionNotice,
    bool clearActionNotice = false,
    EventTicket? cachedTicket,
  }) {
    return EventDetailState(
      detail: detail ?? this.detail,
      chatThreadId:
          clearChatThreadId ? null : (chatThreadId ?? this.chatThreadId),
      loading: loading ?? this.loading,
      registering: registering ?? this.registering,
      cancelling: cancelling ?? this.cancelling,
      error: clearError ? null : (error ?? this.error),
      actionError: clearActionError ? null : (actionError ?? this.actionError),
      actionNotice:
          clearActionNotice ? null : (actionNotice ?? this.actionNotice),
      cachedTicket: cachedTicket ?? this.cachedTicket,
    );
  }
}

class EventDetailController extends Notifier<EventDetailState> {
  EventDetailController(this.eventId);

  final String eventId;

  @override
  EventDetailState build() {
    Future.microtask(load);
    return const EventDetailState(loading: true);
  }

  Future<void> load() async {
    state = state.copyWith(
      loading: true,
      clearError: true,
      clearActionError: true,
    );
    final repo = ref.read(eventsRepositoryProvider);
    try {
      final results = await Future.wait<Object?>([
        repo.getEventPage(eventId),
        repo.getEventChatThreadId(eventId),
      ]);
      final detail = results[0] as EventDetail;
      final threadId = results[1] as String?;
      state = state.copyWith(
        detail: detail,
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

  /// Registers for the event and immediately persists the returned/hydrated
  /// ticket into `offlineCacheProvider.upsertTicket(...)` for offline gate access.
  Future<bool> register({
    required String ticketTypeId,
    List<Object?> answers = const [],
    String teamCreate = '',
    String teamCode = '',
  }) async {
    final detail = state.detail;
    if (detail == null || state.registering) return false;
    state = state.copyWith(
      registering: true,
      clearActionError: true,
      clearActionNotice: true,
    );
    final repo = ref.read(eventsRepositoryProvider);
    try {
      final reg = await repo.registerEvent(
        eventId: eventId,
        ticketTypeId: ticketTypeId,
        answers: answers,
        teamCreate: teamCreate,
        teamCode: teamCode,
      );

      final selectedType = detail.ticketTypes
          .where((t) => t.id == ticketTypeId)
          .firstOrNull;
      final holderName = ref.read(sessionProvider).shell?.me.fullName ?? '';

      final ticket = await repo.fetchTicketForOfflineCache(
        eventId: eventId,
        registrationId: reg.registrationId,
        fallbackStatus: reg.status,
        event: detail,
        holderName: holderName,
        ticketTypeName: selectedType?.name ?? '',
      );

      await ref.read(offlineCacheProvider).upsertTicket(ticket);
      await load();

      final statusNotice = switch (reg.status) {
        'confirmed' => 'Seat confirmed. Ticket saved offline for check-in.',
        'waitlisted' => reg.waitlistPosition > 0
            ? 'Added to waitlist (#${reg.waitlistPosition}).'
            : 'Added to waitlist.',
        'pending' => 'Registration sent for host approval.',
        'held' => 'Seat held while payment is completed.',
        _ => 'Registration saved.',
      };

      state = state.copyWith(
        registering: false,
        cachedTicket: ticket,
        actionNotice: statusNotice,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        registering: false,
        actionError: formatEventsError(e),
      );
      return false;
    }
  }

  Future<bool> cancelRegistration() async {
    if (state.cancelling) return false;
    state = state.copyWith(
      cancelling: true,
      clearActionError: true,
      clearActionNotice: true,
    );
    try {
      await ref.read(eventsRepositoryProvider).cancelRegistration(eventId);
      // Remove cancelled ticket from offline cache if present.
      final cache = ref.read(offlineCacheProvider);
      final cached = await cache.getTickets();
      final remaining = cached.where((t) => t.eventId != eventId).toList();
      if (remaining.length != cached.length) {
        await cache.saveTickets(remaining);
      }
      await load();
      state = state.copyWith(
        cancelling: false,
        actionNotice: 'Registration cancelled.',
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        cancelling: false,
        actionError: formatEventsError(e),
      );
      return false;
    }
  }
}

final eventDetailProvider = NotifierProvider.autoDispose
    .family<EventDetailController, EventDetailState, String>(
  EventDetailController.new,
);

// ---------------------------------------------------------------------------
// 3. Create Event Controller (Simple & Advanced modes + WebP cover upload)
// ---------------------------------------------------------------------------

@immutable
class CreateEventState {
  const CreateEventState({
    this.advancedMode = false,
    this.officerSocieties = const [],
    this.selectedSocietyId = '',
    this.eventType = 'talk',
    this.eligibilityScope = 'university',
    this.approvalMode = 'automatic',
    this.coverPath = '',
    this.coverPreviewBytes,
    this.uploadingCover = false,
    this.submitting = false,
    this.publishNow = true,
    this.error,
    this.createdEventId,
  });

  final bool advancedMode;
  final List<OfficerSocietyOption> officerSocieties;

  /// Empty string means hosting as self (`asMe: true`).
  final String selectedSocietyId;
  final String eventType;
  final String eligibilityScope;
  final String approvalMode;
  final String coverPath;
  final Uint8List? coverPreviewBytes;
  final bool uploadingCover;
  final bool submitting;
  final bool publishNow;
  final String? error;
  final String? createdEventId;

  bool get hostAsMe => selectedSocietyId.isEmpty;

  CreateEventState copyWith({
    bool? advancedMode,
    List<OfficerSocietyOption>? officerSocieties,
    String? selectedSocietyId,
    String? eventType,
    String? eligibilityScope,
    String? approvalMode,
    String? coverPath,
    Uint8List? coverPreviewBytes,
    bool clearCover = false,
    bool? uploadingCover,
    bool? submitting,
    bool? publishNow,
    String? error,
    bool clearError = false,
    String? createdEventId,
  }) {
    return CreateEventState(
      advancedMode: advancedMode ?? this.advancedMode,
      officerSocieties: officerSocieties ?? this.officerSocieties,
      selectedSocietyId: selectedSocietyId ?? this.selectedSocietyId,
      eventType: eventType ?? this.eventType,
      eligibilityScope: eligibilityScope ?? this.eligibilityScope,
      approvalMode: approvalMode ?? this.approvalMode,
      coverPath: clearCover ? '' : (coverPath ?? this.coverPath),
      coverPreviewBytes:
          clearCover ? null : (coverPreviewBytes ?? this.coverPreviewBytes),
      uploadingCover: uploadingCover ?? this.uploadingCover,
      submitting: submitting ?? this.submitting,
      publishNow: publishNow ?? this.publishNow,
      error: clearError ? null : (error ?? this.error),
      createdEventId: createdEventId ?? this.createdEventId,
    );
  }
}

class CreateEventController extends Notifier<CreateEventState> {
  static const _uuid = Uuid();
  String _saveIdempotencyKey = _uuid.v4();

  @override
  CreateEventState build() {
    Future.microtask(_loadOfficerSocieties);
    return const CreateEventState();
  }

  Future<void> _loadOfficerSocieties() async {
    try {
      final list =
          await ref.read(eventsRepositoryProvider).getMyOfficerSocieties();
      state = state.copyWith(officerSocieties: list);
    } catch (_) {
      // Non-fatal: students without officer roles host as themselves.
    }
  }

  void setAdvancedMode(bool advanced) {
    state = state.copyWith(advancedMode: advanced);
  }

  void setSelectedSociety(String societyId) {
    state = state.copyWith(selectedSocietyId: societyId, clearCover: true);
  }

  void setEventType(String type) {
    state = state.copyWith(eventType: type);
  }

  void setEligibilityScope(String scope) {
    state = state.copyWith(eligibilityScope: scope);
  }

  void setApprovalMode(String mode) {
    state = state.copyWith(approvalMode: mode);
  }

  void setPublishNow(bool publishNow) {
    state = state.copyWith(publishNow: publishNow);
  }

  void clearCover() {
    state = state.copyWith(clearCover: true);
  }

  Future<bool> uploadCoverBytes(Uint8List bytes) async {
    state = state.copyWith(uploadingCover: true, clearError: true);
    try {
      final userId = ref.read(sessionProvider).shell?.me.userId ?? '';
      final folder =
          state.selectedSocietyId.isNotEmpty ? state.selectedSocietyId : userId;
      final uploaded = await ref.read(mediaUploaderProvider).uploadImage(
            bucket: 'society-media',
            bytes: bytes,
            folder: folder,
          );
      state = state.copyWith(
        coverPath: uploaded.path,
        coverPreviewBytes: bytes,
        uploadingCover: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        uploadingCover: false,
        error: formatEventsError(e),
      );
      return false;
    }
  }

  Future<String?> submit({
    required String title,
    required String description,
    required DateTime startsAt,
    required DateTime endsAt,
    required String location,
    required String onlineLink,
    required int capacity,
    String ticketName = 'General Admission',
    int pricePkr = 0,
    List<String> questionLabels = const [],
    int teamMin = 0,
    int teamMax = 0,
  }) async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      state = state.copyWith(error: 'Add a clear event title.');
      return null;
    }
    if (!endsAt.isAfter(startsAt)) {
      state = state.copyWith(error: 'End time must be after start time.');
      return null;
    }
    if (capacity < 1) {
      state = state.copyWith(error: 'Capacity must be at least 1 seat.');
      return null;
    }

    state = state.copyWith(submitting: true, clearError: true);
    final repo = ref.read(eventsRepositoryProvider);
    try {
      final questions = questionLabels
          .map((q) => q.trim())
          .where((q) => q.isNotEmpty)
          .map(
            (label) => {
              'label': label,
              'kind': 'short',
              'options': const <String>[],
              'required': true,
            },
          )
          .toList();

      final eventId = await repo.saveSocietyEvent(
        societyId: state.selectedSocietyId,
        asMe: state.hostAsMe,
        type: state.eventType,
        title: trimmedTitle,
        description: description.trim(),
        coverPath: state.coverPath,
        location: location.trim(),
        link: onlineLink.trim(),
        sessions: [
          {
            'title': 'Main session',
            'startsAt': startsAt.toUtc().toIso8601String(),
            'endsAt': endsAt.toUtc().toIso8601String(),
          },
        ],
        ticketTypes: [
          {
            'name': ticketName.trim().isEmpty
                ? 'General Admission'
                : ticketName.trim(),
            'capacity': capacity,
            'pricePkr': state.hostAsMe ? 0 : pricePkr,
          },
        ],
        eligibilityScope: state.eligibilityScope,
        teamMin: state.advancedMode ? teamMin : 0,
        teamMax: state.advancedMode ? teamMax : 0,
        approvalMode: state.advancedMode ? state.approvalMode : 'automatic',
        questions: state.advancedMode ? questions : const [],
        idempotencyKey: _saveIdempotencyKey,
      );

      if (state.publishNow && eventId.isNotEmpty) {
        await repo.publishEvent(eventId, idempotencyKey: _uuid.v4());
      }

      // Rotate key for any subsequent event creation.
      _saveIdempotencyKey = _uuid.v4();
      state = state.copyWith(
        submitting: false,
        createdEventId: eventId,
      );
      // Refresh events feed in background.
      unawaited(ref.read(eventsDiscoveryProvider.notifier).load(force: true));
      return eventId;
    } catch (e) {
      state = state.copyWith(
        submitting: false,
        error: formatEventsError(e),
      );
      return null;
    }
  }
}

final createEventProvider =
    NotifierProvider.autoDispose<CreateEventController, CreateEventState>(
  CreateEventController.new,
);
