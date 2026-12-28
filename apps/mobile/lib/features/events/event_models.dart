import 'package:skilient/features/me/shared/json_doc.dart';
import 'package:skilient/features/me/shared/parts.dart' show Tone, pkr;
import 'package:skilient/shared/time.dart';

/// Community's event documents, as web reads them (apps/web/lib/data/events.ts, lib/societies/constants.ts).

const eventTypes = {
  'talk': 'Talk',
  'workshop': 'Workshop',
  'hackathon': 'Hackathon',
  'competition': 'Competition',
  'social': 'Social',
  'volunteering': 'Volunteering',
  'other': 'Other',
};

String eventTypeLabel(String type) => eventTypes[type] ?? type;

const _recordKinds = {'attended': 'Attended', 'completed': 'Completed', 'result': 'Result'};

typedef StatusTag = ({String label, Tone tone});

StatusTag? registrationTag(String? status) => switch (status) {
  'confirmed' => (label: 'Confirmed', tone: Tone.success),
  'pending' => (label: 'Waiting for approval', tone: Tone.info),
  'waitlisted' => (label: 'Waitlisted', tone: Tone.warning),
  'held' => (label: 'Seat held: pay to confirm', tone: Tone.warning),
  'cancelled' => (label: 'Cancelled', tone: Tone.neutral),
  'declined' => (label: 'Not accepted', tone: Tone.error),
  _ => null,
};

StatusTag? eventTag(String status) => switch (status) {
  'draft' => (label: 'Draft', tone: Tone.neutral),
  'live' => (label: 'Live', tone: Tone.success),
  'ended' => (label: 'Ended', tone: Tone.neutral),
  'cancelled' => (label: 'Cancelled', tone: Tone.error),
  _ => null,
};

/// Who runs an event: a society, a student as themself, or an organisation.
class EventHost {
  const EventHost({required this.name, this.username = '', this.slug = '', this.bucket = '', this.imagePath = ''});

  final String name;

  /// A student host's profile.
  final String username;

  /// A society's page, on the website.
  final String slug;
  final String bucket, imagePath;

  static EventHost? from(Json card) {
    if (card.maybe('society') case final s?) {
      return EventHost(name: s.text('name'), slug: s.text('slug'), bucket: 'society-media', imagePath: s.text('logo_path'));
    }
    final host = card.object('host');
    return switch (host.text('type')) {
      'user' => EventHost(name: host.text('name').isEmpty ? 'A student' : host.text('name'), username: host.text('username'), bucket: 'avatars', imagePath: host.text('avatar')),
      'org' when host.text('name').isNotEmpty => EventHost(name: host.text('name')),
      _ => null,
    };
  }
}

class EventCard {
  EventCard(Json r)
    : id = r.text('id'),
      title = r.text('title'),
      type = r.text('type'),
      status = r.text('status'),
      startsAt = r.time('starts_at'),
      endsAt = r.time('ends_at'),
      location = r.text('location'),
      link = r.text('link'),
      coverPath = r.text('cover_path'),
      society = r.maybe('society') != null,
      host = EventHost.from(r),
      university = r.text('university'),
      ownUniversity = r.flag('own_university'),
      seatsLeft = r.whole('seats_left'),
      paid = r.flag('paid'),
      friendsGoing = r.whole('friends_going'),
      registrationClosesAt = r.time('registration_closes_at'),
      blockReason = r.text('block_reason'),
      // On the ticket list the card's own status is the event's.
      myStatus = r.text('registration_status').isEmpty ? r.text('my_status') : r.text('registration_status'),
      waitlistPosition = r.whole('waitlist_position');

  final String id, title, type, status, location, link, coverPath, university, blockReason, myStatus;
  final DateTime? startsAt, endsAt, registrationClosesAt;
  final bool society, ownUniversity, paid;
  final EventHost? host;
  final int seatsLeft, friendsGoing;

  /// 0 when not on the waiting list.
  final int waitlistPosition;

  String get startsLabel => startsAt == null ? '' : eventTime(startsAt!);

  /// Why there are no seats to talk about, and whether to count them at all (web's `cardAvailability`).
  ({StatusTag? tag, bool showSeats}) availability(DateTime now) {
    if (const {'cancelled', 'ended', 'draft'}.contains(status)) return (tag: null, showSeats: false);
    String sentence(String s) => s.endsWith('.') ? s.substring(0, s.length - 1) : s;
    final StatusTag? tag = switch (blockReason) {
      'This event was cancelled.' => (label: 'Cancelled', tone: Tone.error),
      'This event has ended.' => (label: 'Ended', tone: Tone.neutral),
      _ when blockReason == 'Registration has closed.' || (registrationClosesAt != null && !registrationClosesAt!.isAfter(now)) => (
        label: 'Registration closed',
        tone: Tone.neutral,
      ),
      final r when r.startsWith('Registration opens') => (label: sentence(r), tone: Tone.info),
      final r when r.startsWith('For ') || r.startsWith('Only ') => (label: sentence(r), tone: Tone.warning),
      _ => null,
    };
    return (tag: tag, showSeats: tag == null);
  }
}

class EventSession {
  EventSession(Json r) : id = r.text('id'), title = r.text('title'), startsAt = r.time('starts_at'), endsAt = r.time('ends_at');

  final String id, title;
  final DateTime? startsAt, endsAt;

  String get label => startsAt == null ? '' : eventTime(startsAt!);
}

class TicketType {
  TicketType(Json r) : id = r.text('id'), name = r.text('name'), price = r.whole('price_pkr'), left = r.whole('left');

  final String id, name;

  /// 0 for a free one.
  final int price;
  final int left;

  String get priceLabel => price > 0 ? pkr(price) : 'Free';
}

class EventQuestion {
  EventQuestion(Json r) : label = r.text('label'), kind = r.text('kind'), options = r.texts('options'), required = r.flag('required');

  final String label;

  /// short, long, single or multi.
  final String kind;
  final List<String> options;
  final bool required;
}

typedef EventTeam = ({String name, String code, int members});

/// Everything on `/events/{id}`.
class EventPage {
  EventPage(Json r)
    : card = EventCard(r),
      description = r.text('description'),
      _eligibility = r.object('eligibility'),
      manualApproval = r.text('approval_mode') == 'manual',
      closesAt = r.time('registration_closes_at'),
      _recordKindsOf = r.texts('record_kinds'),
      volunteerHours = r.flag('volunteer_hours'),
      teamSize = switch (r.maybe('team')) {
        final team? => (min: team.whole('min'), max: team.whole('max')),
        null => null,
      },
      _refundDays = r.text('refund_policy') == 'until' ? r.whole('refund_days') : 0,
      cancelReason = r.text('cancel_reason'),
      officer = r.flag('officer'),
      staff = r.flag('staff'),
      blockReason = r.text('block_reason'),
      cohosts = [
        for (final c in [...r.objects('cohosts'), ...r.objects('cohost_users')])
          if (c.text('name').isNotEmpty) c.text('name'),
      ],
      askedToCohost = r.flag('my_cohost_invite') || r.objects('cohost_invites').isNotEmpty,
      sessions = [for (final s in r.objects('sessions')) EventSession(s)],
      ticketTypes = [for (final t in r.objects('ticket_types')) TicketType(t)],
      questions = [for (final q in r.objects('questions')) EventQuestion(q)],
      feedbackOpen = r.flag('feedback_open'),
      _registration = r.object('registration');

  final EventCard card;
  final String description, cancelReason, blockReason;
  final bool manualApproval, volunteerHours, officer, staff, askedToCohost, feedbackOpen;
  final DateTime? closesAt;
  final ({int min, int max})? teamSize;
  final List<String> cohosts;
  final List<EventSession> sessions;
  final List<TicketType> ticketTypes;
  final List<EventQuestion> questions;
  final Json _eligibility, _registration;
  final List<String> _recordKindsOf;
  final int _refundDays;

  String get id => card.id;
  String get hostName => card.host?.name ?? 'The host';

  /// The reader's live registration; null when there is none, or it was cancelled or declined.
  String? get registered => switch (_registration.text('status')) {
    '' || 'cancelled' || 'declined' => null,
    final status => status,
  };
  int get waitlistPosition => _registration.whole('waitlist_position');
  EventTeam? get team => switch (_registration.maybe('team')) {
    final team? => (name: team.text('name'), code: team.text('code'), members: team.whole('members')),
    null => null,
  };

  String? get refundLine {
    if (!card.paid) return null;
    return _refundDays > 0 ? 'Refunds until $_refundDays ${_refundDays == 1 ? 'day' : 'days'} before the event, paid back by the society.' : 'No refunds.';
  }

  /// Who can come, and how registration works.
  String get rules => [
    switch (_eligibility.text('scope')) {
      'public' => 'Open to everyone: people without an account register with their email.',
      'all' => 'Open to students at any university on Skilient.',
      'universities' => 'Open to students at the universities the host chose.',
      'groups' => 'For ${[..._eligibility.texts('departments'), ..._eligibility.texts('batches')].join(', ')} at ${card.university}.',
      _ => 'For students at ${card.university}.',
    },
    if (manualApproval) 'An officer approves each registration.',
    if (teamSize case final size?) 'Register as a team of ${size.min}–${size.max}.',
    if (closesAt case final at?) 'Registration closes ${eventTime(at)}.',
  ].join(' ');

  String get recordLine => card.society
      ? 'On your Record after the event: ${[for (final k in _recordKindsOf) _recordKinds[k] ?? k, if (volunteerHours) 'volunteer hours'].join(', ')}.'
      : "Events hosted by students don't issue certificates. Verified societies and organisations do.";
}
