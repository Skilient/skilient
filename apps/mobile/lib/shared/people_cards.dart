import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/gen/skilient/people/v1/people.pb.dart';
import 'package:skilient/gen/skilient/ranking/v1/ranking.pb.dart';
import 'package:skilient/providers.dart';

/// A person's name and face, for the ids other services send (web's `cardsFor`).
class PersonCard {
  const PersonCard({required this.userId, required this.name, this.username = '', this.avatarUrl, this.department = '', this.graduationYear = 0, this.university = '', this.universityId = ''});

  final String userId;
  final String name;

  /// Empty when their profile can't be opened.
  final String username;
  final String? avatarUrl;
  final String department;
  final int graduationYear;
  final String university;
  final String universityId;
}

/// Cards and tiers, asked for once and kept for a few minutes. Every id a screen needs goes in one call: collect them
/// first, never ask per row.
class PeopleCards {
  PeopleCards(this._ref);

  final Ref _ref;
  static const _keep = Duration(minutes: 5);
  static const _cardsAtOnce = 500, _tiersAtOnce = 200;

  final _cards = <String, (DateTime, PersonCard?)>{};
  final _tiers = <String, (DateTime, String?)>{};

  /// The cards that can be shown, by id. Someone who can't be (a deleted account) is missing.
  Future<Map<String, PersonCard>> cards(Iterable<String> userIds) => _load(_cards, userIds, _cardsAtOnce, (ids) async {
    final config = _ref.read(appConfigProvider) ?? await _ref.read(configRepositoryProvider).load();
    final reply = await _ref.read(apiClientProvider).people.profileCards(ProfileCardsRequest(userIds: ids));
    return {
      for (final u in reply.users)
        u.userId: PersonCard(
          userId: u.userId,
          name: u.fullName,
          username: u.username,
          avatarUrl: config.imageUrl('avatars', u.avatarPath),
          department: u.department,
          graduationYear: u.graduationYear,
          university: u.universityName,
          universityId: u.universityId,
        ),
    };
  });

  /// Tier names (`spark`, `flare`, ...) by id; someone without one is missing.
  Future<Map<String, String>> tiers(Iterable<String> userIds) => _load(_tiers, userIds, _tiersAtOnce, (ids) async {
    final reply = await _ref.read(apiClientProvider).ranking.tiersFor(TiersForRequest(userIds: ids));
    return {
      for (final t in reply.tiers)
        if (t.tier.isNotEmpty) t.userId: t.tier,
    };
  });

  /// After a profile changed: the next read asks again.
  void forget(String userId) {
    _cards.remove(userId);
    _tiers.remove(userId);
  }

  static Future<Map<String, T>> _load<T>(Map<String, (DateTime, T?)> kept, Iterable<String> userIds, int atOnce, Future<Map<String, T>> Function(List<String> ids) ask) async {
    final now = DateTime.now();
    final wanted = userIds.where((id) => id.isNotEmpty).toSet();
    bool fresh(String id) => switch (kept[id]) {
      (final at, _) => now.difference(at) < _keep,
      null => false,
    };
    final missing = wanted.where((id) => !fresh(id)).toList();
    await Future.wait([
      for (var i = 0; i < missing.length; i += atOnce)
        () async {
          final ids = missing.sublist(i, i + atOnce > missing.length ? missing.length : i + atOnce);
          final found = await ask(ids);
          for (final id in ids) {
            kept[id] = (now, found[id]);
          }
        }(),
    ]);
    return {
      for (final id in wanted)
        if (kept[id] case (_, final T value)) id: value,
    };
  }
}

/// Starts empty for each person who signs in: what can be seen differs between them.
final peopleCardsProvider = Provider<PeopleCards>((ref) {
  ref.watch(viewerIdProvider);
  return PeopleCards(ref);
});
