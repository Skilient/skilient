import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/features/events/event_models.dart';
import 'package:skilient/features/me/shared/json_doc.dart';
import 'package:skilient/features/me/shared/phone_data.dart' show clockProvider;
import 'package:skilient/features/tickets/saved_tickets.dart';
import 'package:skilient/gen/skilient/community/v1/community.pb.dart' show EventTicketRequest, MyTicketsRequest;
import 'package:skilient/providers.dart';
import 'package:skilient/shared/time.dart';

/// A ticket (web's `TicketData`, apps/web/lib/data/events.ts). Its card's `status` is the registration's, so the
/// event's own is [eventStatus].
class Ticket {
  Ticket(Json r)
    : card = EventCard(r),
      status = r.text('status'),
      eventStatus = r.text('event_status').isEmpty ? r.text('status') : r.text('event_status'),
      cancelReason = r.text('cancel_reason'),
      waitlistPosition = r.whole('waitlist_position'),
      holdExpiresAt = r.time('hold_expires_at'),
      type = r.object('ticket_type').text('name'),
      price = r.object('ticket_type').whole('price_pkr'),
      payload = r.text('payload'),
      code = r.text('code'),
      name = r.text('name'),
      canCancel = r.flag('can_cancel'),
      sessions = [for (final s in r.objects('sessions')) EventSession(s)],
      checkedIn = {for (final c in r.objects('checked_in')) c.text('session_id'): c.time('at')},
      _refundDays = r.text('refund_policy') == 'until' ? r.whole('refund_days') : 0,
      _team = r.maybe('team');

  final EventCard card;

  /// confirmed, pending, waitlisted, held, cancelled or declined.
  final String status;
  final String eventStatus, cancelReason, type, code, name;

  /// What the QR code says, signed by community; empty until the place is confirmed.
  final String payload;
  final int waitlistPosition, price;
  final DateTime? holdExpiresAt;
  final bool canCancel;
  final List<EventSession> sessions;

  /// When they checked in, by session.
  final Map<String, DateTime?> checkedIn;
  final int _refundDays;
  final Json? _team;

  String get hostName => card.host?.name ?? 'The host';
  bool get eventCancelled => eventStatus == 'cancelled';

  /// The word on the ticket; null while there is no ticket yet (waiting for approval, or for the payment).
  StatusTag? get stamp {
    if (eventCancelled || status == 'cancelled' || status == 'declined') return (label: status == 'declined' && !eventCancelled ? 'Not accepted' : 'Cancelled', tone: _toneOff);
    return switch (status) {
      'confirmed' => checkedIn.isEmpty ? (label: 'Valid', tone: _toneOn) : (label: 'Checked in', tone: _toneOn),
      'waitlisted' => (label: 'Waitlisted', tone: registrationTag('waitlisted')!.tone),
      _ => null,
    };
  }

  static final _toneOn = registrationTag('confirmed')!.tone, _toneOff = registrationTag('declined')!.tone;

  String get cancelNote => _refundDays > 0 && price > 0
      ? 'Refunds until $_refundDays days before the event, paid back by $hostName.'
      : price > 0
      ? "This event doesn't refund paid tickets."
      : 'Cancelling frees your seat for the next person on the waitlist.';

  /// What cancelling does to a team (web's `ticketCancelConfirm`).
  String get cancelWarning {
    final team = _team;
    if (team == null) return 'Cancelling frees your seat for the next person on the waitlist.';
    final others = team.whole('other_members');
    if (!team.flag('is_captain')) return "You'll leave Team ${team.text('name')}, while your teammates stay registered. Your seat will be freed.";
    return others > 0
        ? 'Your ${others == 1 ? 'teammate stays' : '$others teammates stay'} registered on Team ${team.text('name')}, and another member becomes team captain. Your seat will be freed.'
        : "You're the only member on Team ${team.text('name')} so far. Cancelling frees your seat for the waitlist.";
  }

  /// Reminders are worth offering until the event is over or they are in every session (web's
  /// `shouldShowTicketPushOffer`).
  bool remindersHelp(DateTime now) =>
      !const {'cancelled', 'ended'}.contains(eventStatus) &&
      !const {'cancelled', 'declined'}.contains(status) &&
      (card.endsAt?.isAfter(now) ?? true) &&
      (sessions.isEmpty || !sessions.every((s) => checkedIn.containsKey(s.id)));
}

/// A ticket on screen. [failure] is why the copy shown is the phone's own rather than a fresh one.
typedef TicketView = ({Ticket ticket, DateTime updatedAt, bool saved, ApiFailure? failure});

final ticketProvider = AsyncNotifierProvider.autoDispose.family<TicketNotifier, TicketView, String>(TicketNotifier.new);

/// Shows the phone's copy at once when there is one, then the fresh ticket when it arrives.
class TicketNotifier extends AsyncNotifier<TicketView> {
  TicketNotifier(this.eventId);

  final String eventId;

  @override
  Future<TicketView> build() async {
    final saved = await ref.watch(savedTicketsProvider).of(eventId);
    if (saved == null) return _fetch();
    unawaited(Future.microtask(refresh));
    return (ticket: Ticket(saved.doc), updatedAt: saved.savedAt, saved: true, failure: null);
  }

  Future<TicketView> _fetch() async {
    final tickets = ref.read(savedTicketsProvider);
    final Json doc;
    try {
      doc = jsonDoc((await ref.read(apiClientProvider).community.eventTicket(EventTicketRequest(eventId: eventId))).json);
    } catch (error) {
      if (ApiFailure.from(error).reason == 'ticket_not_found') await tickets.drop(eventId);
      rethrow;
    }
    final now = ref.read(clockProvider)();
    await tickets.keep(eventId, doc, now);
    return (ticket: Ticket(doc), updatedAt: now, saved: false, failure: null);
  }

  /// Keeps what is on screen when it fails, and says so there.
  Future<void> refresh() async {
    if (!ref.mounted) return;
    try {
      final fresh = await _fetch();
      if (ref.mounted) state = AsyncData(fresh);
    } catch (error, stack) {
      if (!ref.mounted) return;
      final failure = ApiFailure.from(error);
      final shown = state.value;
      state = shown == null || failure.reason == 'ticket_not_found'
          ? AsyncError(error, stack)
          : AsyncData((ticket: shown.ticket, updatedAt: shown.updatedAt, saved: true, failure: failure));
    }
  }
}

typedef MyTickets = ({List<EventCard> upcoming, List<EventCard> past});

final myTicketsProvider = FutureProvider.autoDispose<MyTickets>((ref) async {
  final doc = jsonDoc((await ref.watch(apiClientProvider).community.myTickets(MyTicketsRequest())).json);
  return (upcoming: [for (final t in doc.objects('upcoming')) EventCard(t)], past: [for (final t in doc.objects('past')) EventCard(t)]);
});

/// The tickets kept on the phone, for when the list can't be loaded.
final ticketsOnPhoneProvider = FutureProvider.autoDispose<List<SavedTicket>>((ref) => ref.watch(savedTicketsProvider).all());

/// "Last updated 28 Dec, 14:30".
String updatedLabel(DateTime at) => 'Last updated ${dayAndTime(at)}';
