import 'package:flutter/foundation.dart';

import 'json_helpers.dart';

@immutable
class SocietySummary {
  const SocietySummary({
    required this.id,
    required this.name,
    required this.slug,
    this.category = '',
    this.about = '',
    this.logoPath = '',
    this.universityName = '',
    this.membershipMode = 'open',
    this.memberCount = 0,
    this.verified = true,
    this.isMember = false,
    this.isOfficer = false,
  });

  final String id;
  final String name;
  final String slug;
  final String category;
  final String about;
  final String logoPath;
  final String universityName;
  final String membershipMode;
  final int memberCount;
  final bool verified;
  final bool isMember;
  final bool isOfficer;

  factory SocietySummary.fromJson(Map<String, dynamic> json) => SocietySummary(
        id: readString(json, 'id'),
        name: readString(json, 'name'),
        slug: readString(json, 'slug'),
        category: readString(json, 'category'),
        about: readString(json, 'about'),
        logoPath: readString(json, 'logoPath', snake: 'logo_path'),
        universityName: readString(
          json,
          'universityName',
          snake: 'university_name',
        ),
        membershipMode: readString(
          json,
          'membershipMode',
          snake: 'membership_mode',
          fallback: 'open',
        ),
        memberCount: readInt(json, 'memberCount', snake: 'member_count'),
        verified: readBool(json, 'verified', fallback: true),
        isMember: readBool(json, 'isMember', snake: 'is_member'),
        isOfficer: readBool(json, 'isOfficer', snake: 'is_officer'),
      );
}

@immutable
class EventSummary {
  const EventSummary({
    required this.id,
    required this.title,
    required this.startsAt,
    this.endsAt = '',
    this.place = '',
    this.hostName = '',
    this.societyId = '',
    this.coverPath = '',
    this.status = 'published',
    this.visibility = 'university',
    this.isPaid = false,
    this.registeredCount = 0,
    this.capacity = 0,
    this.myStatus = '',
  });

  final String id;
  final String title;
  final String startsAt;
  final String endsAt;
  final String place;
  final String hostName;
  final String societyId;
  final String coverPath;
  final String status;
  final String visibility;
  final bool isPaid;
  final int registeredCount;
  final int capacity;
  final String myStatus;

  factory EventSummary.fromJson(Map<String, dynamic> json) => EventSummary(
        id: readString(json, 'id'),
        title: readString(json, 'title'),
        startsAt: readString(json, 'startsAt', snake: 'starts_at'),
        endsAt: readString(json, 'endsAt', snake: 'ends_at'),
        place: readString(json, 'place', snake: 'venue'),
        hostName: readString(json, 'hostName', snake: 'host_name'),
        societyId: readString(json, 'societyId', snake: 'society_id'),
        coverPath: readString(json, 'coverPath', snake: 'cover_path'),
        status: readString(json, 'status', fallback: 'published'),
        visibility: readString(json, 'visibility', fallback: 'university'),
        isPaid: readBool(json, 'isPaid', snake: 'is_paid'),
        registeredCount: readInt(
          json,
          'registeredCount',
          snake: 'registered_count',
        ),
        capacity: readInt(json, 'capacity'),
        myStatus: readString(json, 'myStatus', snake: 'my_status'),
      );
}

@immutable
class EventTicket {
  const EventTicket({
    required this.registrationId,
    required this.eventId,
    required this.eventTitle,
    required this.status,
    required this.qrPayload,
    this.ticketType = '',
    this.holderName = '',
    this.startsAt = '',
    this.place = '',
    this.hostName = '',
    this.checkedInAt = '',
  });

  final String registrationId;
  final String eventId;
  final String eventTitle;

  /// `confirmed` | `held` | `pending` | `waitlisted` | `cancelled`
  final String status;

  /// Cryptographically signed QR payload rendered offline via `qr_flutter`.
  final String qrPayload;
  final String ticketType;
  final String holderName;
  final String startsAt;
  final String place;
  final String hostName;
  final String checkedInAt;

  bool get isConfirmed => status == 'confirmed' && qrPayload.isNotEmpty;

  factory EventTicket.fromJson(Map<String, dynamic> json) => EventTicket(
        registrationId: readString(
          json,
          'registrationId',
          snake: 'registration_id',
        ).isNotEmpty
            ? readString(json, 'registrationId', snake: 'registration_id')
            : readString(json, 'id'),
        eventId: readString(json, 'eventId', snake: 'event_id'),
        eventTitle: readString(json, 'eventTitle', snake: 'event_title'),
        status: readString(json, 'status'),
        qrPayload: readString(
          json,
          'qrPayload',
          snake: 'qr_payload',
        ).isNotEmpty
            ? readString(json, 'qrPayload', snake: 'qr_payload')
            : readString(json, 'signedPayload', snake: 'signed_payload'),
        ticketType: readString(json, 'ticketType', snake: 'ticket_type'),
        holderName: readString(json, 'holderName', snake: 'holder_name'),
        startsAt: readString(json, 'startsAt', snake: 'starts_at'),
        place: readString(json, 'place', snake: 'venue'),
        hostName: readString(json, 'hostName', snake: 'host_name'),
        checkedInAt: readString(json, 'checkedInAt', snake: 'checked_in_at'),
      );

  Map<String, dynamic> toJson() => {
        'registrationId': registrationId,
        'eventId': eventId,
        'eventTitle': eventTitle,
        'status': status,
        'qrPayload': qrPayload,
        'ticketType': ticketType,
        'holderName': holderName,
        'startsAt': startsAt,
        'place': place,
        'hostName': hostName,
        'checkedInAt': checkedInAt,
      };
}

@immutable
class CheckInResult {
  const CheckInResult({
    required this.outcome,
    required this.attendeeName,
    this.ticketType = '',
    this.firstCheckedInAt = '',
    this.message = '',
  });

  /// `ok` | `already_checked_in` | `invalid`
  final String outcome;
  final String attendeeName;
  final String ticketType;
  final String firstCheckedInAt;
  final String message;

  factory CheckInResult.fromJson(Map<String, dynamic> json) => CheckInResult(
        outcome: readString(json, 'outcome', snake: 'status'),
        attendeeName: readString(json, 'attendeeName', snake: 'attendee_name'),
        ticketType: readString(json, 'ticketType', snake: 'ticket_type'),
        firstCheckedInAt: readString(
          json,
          'firstCheckedInAt',
          snake: 'first_checked_in_at',
        ),
        message: readString(json, 'message'),
      );
}

@immutable
class EventHeadcount {
  const EventHeadcount({
    required this.eventId,
    required this.checkedIn,
    required this.registered,
    this.walkIns = 0,
  });

  final String eventId;
  final int checkedIn;
  final int registered;
  final int walkIns;

  factory EventHeadcount.fromJson(Map<String, dynamic> json) => EventHeadcount(
        eventId: readString(json, 'eventId', snake: 'event_id'),
        checkedIn: readInt(json, 'checkedIn', snake: 'checked_in'),
        registered: readInt(json, 'registered'),
        walkIns: readInt(json, 'walkIns', snake: 'walk_ins'),
      );
}
