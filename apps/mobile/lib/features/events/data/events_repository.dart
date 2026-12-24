import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/events_models.dart';
import '../../../core/models/json_helpers.dart';
import '../../../core/network/skilient_rpc_client.dart';
import '../../../core/providers.dart';
import 'events_models_ext.dart';

/// Typed repository over `community/*` and `messaging/*` RPCs for Societies,
/// Inductions, Events, Tickets, and Live QR Check-in.
class EventsRepository {
  EventsRepository(this._rpc);

  final SkilientRpcClient _rpc;

  // -------------------------------------------------------------------------
  // Helpers for community's embedded `json` string responses
  // -------------------------------------------------------------------------

  Map<String, dynamic> _decodeJsonObject(Map<String, dynamic> response) {
    final raw = response['json'];
    if (raw is String && raw.trim().isNotEmpty) {
      final parsed = decodeJsonString(raw);
      if (parsed != null) return parsed;
    }
    return response;
  }

  List<Map<String, dynamic>> _decodeJsonList(Map<String, dynamic> response) {
    final raw = response['json'];
    if (raw is String && raw.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          return decoded
              .whereType<Map>()
              .map((m) => Map<String, dynamic>.from(m))
              .toList();
        }
        if (decoded is Map) {
          final map = Map<String, dynamic>.from(decoded);
          for (final key in const ['items', 'events', 'tickets', 'rows']) {
            if (map[key] is List) {
              return (map[key] as List)
                  .whereType<Map>()
                  .map((m) => Map<String, dynamic>.from(m))
                  .toList();
            }
          }
        }
      } catch (_) {}
    }
    for (final key in const ['items', 'events', 'tickets', 'rows']) {
      if (response[key] is List) {
        return readMapList(response, key);
      }
    }
    return const [];
  }

  Map<String, String> _readTiers(Map<String, dynamic> response) {
    final raw = readMap(response, 'tiers');
    if (raw == null) return const {};
    return raw.map((k, v) => MapEntry(k, v.toString()));
  }

  // -------------------------------------------------------------------------
  // Societies & Inductions
  // -------------------------------------------------------------------------

  Future<SocietiesDirectoryResult> listSocieties({
    String query = '',
    String category = '',
  }) async {
    final res = await _rpc.query('community', 'SocietiesDirectory', {
      'query': query,
      'category': category,
    });
    final doc = _decodeJsonObject(res);
    return SocietiesDirectoryResult.fromJson(doc);
  }

  Future<SocietyDetail> getSocietyPage(String slug) async {
    final res = await _rpc.query('community', 'SocietyPage', {'slug': slug});
    final doc = _decodeJsonObject(res);
    return SocietyDetail.fromJson(doc, tiers: _readTiers(res));
  }

  Future<List<EventCardItem>> listSocietyEvents(String societyId) async {
    final res = await _rpc.query('community', 'SocietyEventList', {
      'societyId': societyId,
    });
    return _decodeJsonList(res).map(EventCardItem.fromJson).toList();
  }

  Future<String?> getSocietyChatThreadId(String societyId) async {
    try {
      final res = await _rpc.query('messaging', 'SocietyChat', {
        'societyId': societyId,
      });
      final tid = readString(res, 'threadId', snake: 'thread_id');
      return tid.isEmpty ? null : tid;
    } catch (_) {
      return null;
    }
  }

  Future<String> joinSociety(String societyId) async {
    final res = await _rpc.mutate('community', 'JoinSociety', {
      'societyId': societyId,
    });
    return readString(res, 'result', fallback: 'member');
  }

  Future<void> leaveSociety(String societyId) async {
    await _rpc.mutate('community', 'LeaveSociety', {
      'societyId': societyId,
    });
  }

  Future<void> followSociety(String societyId, {required bool on}) async {
    await _rpc.mutate('community', 'FollowSociety', {
      'societyId': societyId,
      'on': on,
    });
  }

  Future<SocietyManageData> getSocietyManage(String societyId) async {
    final res = await _rpc.query('community', 'SocietyManage', {
      'societyId': societyId,
    });
    final doc = _decodeJsonObject(res);
    return SocietyManageData.fromJson(doc, tiers: _readTiers(res));
  }

  Future<void> decideJoinRequest({
    required String societyId,
    required String userId,
    required bool accept,
  }) async {
    await _rpc.mutate('community', 'DecideJoinRequest', {
      'societyId': societyId,
      'userId': userId,
      'accept': accept,
    });
  }

  Future<void> removeOfficer({
    required String societyId,
    required String userId,
  }) async {
    await _rpc.mutate('community', 'RemoveOfficer', {
      'societyId': societyId,
      'userId': userId,
    });
  }

  Future<void> setMembershipMode({
    required String societyId,
    required String mode,
  }) async {
    await _rpc.mutate('community', 'SetMembershipMode', {
      'societyId': societyId,
      'mode': mode,
    });
  }

  Future<List<OfficerSocietyOption>> getMyOfficerSocieties() async {
    final res = await _rpc.query('community', 'MyOfficerSocieties', const {});
    return _decodeJsonList(res).map(OfficerSocietyOption.fromJson).toList();
  }

  Future<InductionRoundDetail> getInductionRoundPage(String roundId) async {
    final res = await _rpc.query('community', 'InductionRoundPage', {
      'roundId': roundId,
    });
    return InductionRoundDetail.fromJson(_decodeJsonObject(res));
  }

  Future<String> applyInduction({
    required String roundId,
    required String roleId,
    required List<String> answers,
  }) async {
    final res = await _rpc.mutate('community', 'ApplyInduction', {
      'roundId': roundId,
      'roleId': roleId,
      'answers': answers,
    });
    return readString(res, 'applicationId', snake: 'application_id');
  }

  Future<void> decideInductionApplication({
    required String applicationId,
    required String action,
    String note = '',
  }) async {
    await _rpc.mutate('community', 'DecideInductionApplication', {
      'applicationId': applicationId,
      'action': action,
      'note': note,
    });
  }

  // -------------------------------------------------------------------------
  // Events Discovery, Detail, Registration & Creation
  // -------------------------------------------------------------------------

  Future<List<EventCardItem>> listEvents({
    String when = 'upcoming',
    String type = '',
  }) async {
    final res = await _rpc.query('community', 'SocietyEvents', {
      'when': when,
      'type': type,
    });
    return _decodeJsonList(res).map(EventCardItem.fromJson).toList();
  }

  Future<EventDetail> getEventPage(String eventId) async {
    final res = await _rpc.query('community', 'EventPage', {
      'eventId': eventId,
    });
    return EventDetail.fromJson(_decodeJsonObject(res));
  }

  Future<String?> getEventChatThreadId(String eventId) async {
    try {
      final res = await _rpc.query('messaging', 'EventChat', {
        'eventId': eventId,
      });
      final tid = readString(res, 'threadId', snake: 'thread_id');
      return tid.isEmpty ? null : tid;
    } catch (_) {
      return null;
    }
  }

  Future<({String status, int waitlistPosition, String registrationId})>
      registerEvent({
    required String eventId,
    required String ticketTypeId,
    List<Object?> answers = const [],
    String teamCreate = '',
    String teamCode = '',
  }) async {
    final res = await _rpc.mutate('community', 'RegisterEvent', {
      'eventId': eventId,
      'ticketTypeId': ticketTypeId,
      'answersJson': jsonEncode(answers),
      'teamCreate': teamCreate,
      'teamCode': teamCode,
    });
    return (
      status: readString(res, 'status', fallback: 'confirmed'),
      waitlistPosition:
          readInt(res, 'waitlistPosition', snake: 'waitlist_position'),
      registrationId:
          readString(res, 'registrationId', snake: 'registration_id'),
    );
  }

  Future<void> cancelRegistration(String eventId) async {
    await _rpc.mutate('community', 'CancelRegistration', {
      'eventId': eventId,
    });
  }

  Future<String> saveSocietyEvent({
    String societyId = '',
    bool asMe = true,
    String orgId = '',
    String eventId = '',
    required String type,
    required String title,
    String description = '',
    String coverPath = '',
    String location = '',
    String link = '',
    required List<Map<String, dynamic>> sessions,
    required List<Map<String, dynamic>> ticketTypes,
    String eligibilityScope = 'university',
    int teamMin = 0,
    int teamMax = 0,
    String approvalMode = 'automatic',
    String registrationOpensAt = '',
    String registrationClosesAt = '',
    List<Map<String, dynamic>> questions = const [],
    List<String> recordKinds = const ['attended'],
    int completedMin = 0,
    bool volunteerHours = false,
    String refundPolicy = 'none',
    int refundDays = 0,
    String feeBearer = 'buyer',
    List<String> cohosts = const [],
    List<String> cohostUsernames = const [],
    String? idempotencyKey,
  }) async {
    final res = await _rpc.mutate(
      'community',
      'SaveSocietyEvent',
      {
        'societyId': societyId,
        'asMe': asMe,
        'orgId': orgId,
        'eventId': eventId,
        'type': type,
        'title': title,
        'description': description,
        'coverPath': coverPath,
        'location': location,
        'link': link,
        'sessions': sessions,
        'ticketTypes': ticketTypes,
        'eligibility': {
          'scope': eligibilityScope,
          'departments': const <String>[],
          'batches': const <int>[],
          'universities': const <String>[],
        },
        'teamMin': teamMin,
        'teamMax': teamMax,
        'approvalMode': approvalMode,
        'registrationOpensAt': registrationOpensAt,
        'registrationClosesAt': registrationClosesAt,
        'questions': questions,
        'recordKinds': recordKinds,
        'completedMin': completedMin,
        'volunteerHours': volunteerHours,
        'refundPolicy': refundPolicy,
        'refundDays': refundDays,
        'feeBearer': feeBearer,
        'cohosts': cohosts,
        'cohostUsernames': cohostUsernames,
      },
      idempotencyKey,
    );
    return readString(res, 'eventId', snake: 'event_id');
  }

  Future<String> publishEvent(String eventId, {String? idempotencyKey}) async {
    final res = await _rpc.mutate(
      'community',
      'PublishEvent',
      {'eventId': eventId},
      idempotencyKey,
    );
    return readString(res, 'postId', snake: 'post_id');
  }

  // -------------------------------------------------------------------------
  // Tickets (Online fetch + signed EventTicket hydration)
  // -------------------------------------------------------------------------

  Future<TicketDisplayItem> getEventTicket(
    String eventId, {
    bool isPast = false,
  }) async {
    final res = await _rpc.query('community', 'EventTicket', {
      'eventId': eventId,
    });
    return TicketDisplayItem.fromEventTicketJson(
      _decodeJsonObject(res),
      isPast: isPast,
    );
  }

  /// Fetches `community/MyTickets` and hydrates upcoming tickets with signed
  /// QR payloads from `community/EventTicket` so they work offline at gates.
  Future<List<TicketDisplayItem>> fetchMyTickets() async {
    final res = await _rpc.query('community', 'MyTickets', const {});
    final doc = _decodeJsonObject(res);

    // Support both canonical `{ upcoming: [...], past: [...] }` and flat `{ tickets: [...] }`.
    final upcomingRaw = readMapList(doc, 'upcoming');
    final pastRaw = readMapList(doc, 'past');
    final flatRaw = readMapList(doc, 'tickets');

    if (upcomingRaw.isEmpty && pastRaw.isEmpty && flatRaw.isNotEmpty) {
      return flatRaw
          .map((m) => TicketDisplayItem.fromEventTicketJson(m))
          .toList();
    }

    final results = <TicketDisplayItem>[];

    // Hydrate upcoming tickets concurrently so each confirmed ticket carries
    // its signed cryptographic QR payload for offline caching.
    final hydratedUpcoming = await Future.wait(
      upcomingRaw.map((raw) async {
        final existingPayload = readString(raw, 'payload').isNotEmpty
            ? readString(raw, 'payload')
            : readString(raw, 'qrPayload', snake: 'qr_payload');
        final eventId = readString(raw, 'eventId', snake: 'event_id').isNotEmpty
            ? readString(raw, 'eventId', snake: 'event_id')
            : readString(raw, 'id');

        if (existingPayload.isNotEmpty || eventId.isEmpty) {
          return TicketDisplayItem.fromEventTicketJson(raw);
        }

        try {
          return await getEventTicket(eventId);
        } catch (_) {
          return TicketDisplayItem.fromEventTicketJson(raw);
        }
      }),
    );

    results.addAll(hydratedUpcoming);
    results.addAll(
      pastRaw.map((m) => TicketDisplayItem.fromEventTicketJson(m, isPast: true)),
    );
    return results;
  }

  /// Convenience helper to fetch a single `EventTicket` after registering so it
  /// can be saved directly into `offlineCacheProvider.upsertTicket(...)`.
  Future<EventTicket> fetchTicketForOfflineCache({
    required String eventId,
    required String registrationId,
    required String fallbackStatus,
    required EventDetail event,
    String holderName = '',
    String ticketTypeName = '',
  }) async {
    try {
      final hydrated = await getEventTicket(eventId);
      return hydrated.ticket;
    } catch (_) {
      return EventTicket(
        registrationId: registrationId,
        eventId: eventId,
        eventTitle: event.title,
        status: fallbackStatus,
        qrPayload: '',
        ticketType: ticketTypeName,
        holderName: holderName,
        startsAt: event.card.startsAt,
        place: event.card.displayPlace,
        hostName: event.card.displayHostName,
      );
    }
  }

  // -------------------------------------------------------------------------
  // Live QR Check-in Console
  // -------------------------------------------------------------------------

  Future<CheckInHeadcountState> getEventHeadcount({
    required String eventId,
    String sessionId = '',
  }) async {
    final res = await _rpc.query('community', 'EventHeadcount', {
      'eventId': eventId,
      'sessionId': sessionId,
    });
    return CheckInHeadcountState.fromJson(_decodeJsonObject(res));
  }

  Future<CheckInScanEntry> checkInScan({
    required String eventId,
    String sessionId = '',
    required String payload,
  }) async {
    final res = await _rpc.mutate('community', 'CheckInScan', {
      'eventId': eventId,
      'sessionId': sessionId,
      'payload': payload.trim(),
    });
    return CheckInScanEntry.fromRpcJson(
      _decodeJsonObject(res),
      codeOrMethod: payload.trim(),
    );
  }

  Future<List<CheckInSearchRow>> checkInSearch({
    required String eventId,
    required String query,
  }) async {
    final res = await _rpc.query('community', 'CheckInSearch', {
      'eventId': eventId,
      'query': query.trim(),
    });
    return _decodeJsonList(res).map(CheckInSearchRow.fromJson).toList();
  }

  Future<CheckInScanEntry> checkInPerson({
    required String eventId,
    String sessionId = '',
    required String userId,
  }) async {
    final res = await _rpc.mutate('community', 'CheckInPerson', {
      'eventId': eventId,
      'sessionId': sessionId,
      'userId': userId,
    });
    return CheckInScanEntry.fromRpcJson(
      _decodeJsonObject(res),
      codeOrMethod: 'Name search',
    );
  }

  Future<CheckInScanEntry> checkInEmail({
    required String eventId,
    String sessionId = '',
    required String email,
  }) async {
    final res = await _rpc.mutate('community', 'CheckInEmail', {
      'eventId': eventId,
      'sessionId': sessionId,
      'email': email.trim(),
    });
    return CheckInScanEntry.fromRpcJson(
      _decodeJsonObject(res),
      codeOrMethod: email.trim(),
    );
  }
}

final eventsRepositoryProvider = Provider<EventsRepository>((ref) {
  return EventsRepository(ref.watch(rpcClientProvider));
});
