import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/features/me/shared/json_doc.dart';
import 'package:skilient/features/me/shared/phone_data.dart';

/// A ticket as community last sent it, and when that was.
typedef SavedTicket = ({String eventId, DateTime savedAt, Json doc});

final savedTicketsProvider = Provider<SavedTickets>((ref) => SavedTickets(ref.watch(personalDataProvider)));

/// The last 10 opened tickets, newest first, so a ticket opens at a door with no signal (docs/mobile/plan.md §8).
/// They are the person's own: see [PersonalData] for how they go at sign-out.
class SavedTickets {
  SavedTickets(this._data);

  static const most = 10;

  final PersonalData _data;

  Future<List<SavedTicket>> all() async => _parse(await _data.read(PersonalData.tickets));

  Future<SavedTicket?> of(String eventId) async => (await all()).where((t) => t.eventId == eventId).firstOrNull;

  /// Puts this one first; the one opened longest ago makes room for it.
  Future<void> keep(String eventId, Json doc, DateTime at) => _change((now) => [(eventId: eventId, savedAt: at, doc: doc), ...now.where((t) => t.eventId != eventId)].take(most));

  /// For a ticket that no longer exists.
  Future<void> drop(String eventId) => _change((now) => now.where((t) => t.eventId != eventId));

  Future<void> _change(Iterable<SavedTicket> Function(List<SavedTicket> now) change) => _data.update(
    PersonalData.tickets,
    (now) => [
      for (final t in change(_parse(now))) {'event': t.eventId, 'at': t.savedAt.toUtc().toIso8601String(), 'doc': t.doc},
    ],
  );

  static List<SavedTicket> _parse(Object? value) => [
    if (value is List)
      for (final item in value)
        if (item case {'event': final String event, 'at': final String at, 'doc': final Json doc})
          if (DateTime.tryParse(at) case final time?) (eventId: event, savedAt: time, doc: doc),
  ];
}
