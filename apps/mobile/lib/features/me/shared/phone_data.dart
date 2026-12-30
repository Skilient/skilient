import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/session/session.dart';
import 'package:skilient/core/storage/key_value_store.dart';
import 'package:skilient/providers.dart';

/// The time, so that a test can say what it is.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Ordinary settings of this phone (the theme). Kept when someone signs out.
final phoneSettingsProvider = Provider<KeyValueStore>((ref) => PreferencesStore());

/// The phone's encrypted storage, for [personalDataProvider].
final personalStoreProvider = Provider<KeyValueStore>((ref) => const SecureKeyValueStore());

/// What the phone keeps for the person who is signed in. From the first read on it listens to the session itself, so
/// reading it once at start is enough for everything to go when the session ends.
final personalDataProvider = Provider<PersonalData>((ref) {
  final data = PersonalData(ref.watch(personalStoreProvider), ref.watch(sessionStoreProvider));
  ref.onDispose(data.dispose);
  return data;
});

/// Tickets to show without a connection, and recent searches: encrypted, marked with whose they are, and deleted when
/// the session ends. One thing at a time, so a copy saved while someone signs out can't outlive them.
class PersonalData {
  PersonalData(this._store, SessionStore session) : _owner = session.current?.claims?.userId {
    _session = session.changes.listen((next) {
      final before = _owner;
      _owner = next?.claims?.userId;
      if (before != null && before != _owner) unawaited(forget());
    });
  }

  static const tickets = 'my_tickets', searches = 'my_searches';
  static const _keys = [tickets, searches];

  final KeyValueStore _store;
  late final StreamSubscription<Session?> _session;
  String? _owner;
  Future<void> _last = Future.value();

  Future<T> _inTurn<T>(Future<T> Function() work) {
    final result = _last.then((_) => work());
    _last = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  /// Null when there is nothing, or it is someone else's.
  Future<Object?> read(String key) => _inTurn(() => _read(key));

  Future<Object?> _read(String key) async {
    try {
      final saved = await _store.read(key);
      if (saved == null) return null;
      if (jsonDecode(saved) case {'owner': final String owner, 'value': final Object value} when owner == _owner) return value;
      await _store.delete(key);
    } on Object {
      // Storage that can't be read costs the saved copy, nothing else.
    }
    return null;
  }

  /// Replaces what is kept under [key] with what [change] makes of it.
  Future<void> update(String key, Object Function(Object? now) change) {
    final owner = _owner;
    return _inTurn(() async {
      // Signed out, or someone else, since this was asked for.
      if (owner == null || owner != _owner) return;
      final next = change(await _read(key));
      try {
        await _store.write(key, jsonEncode({'owner': owner, 'value': next}));
      } on Object {
        // As above.
      }
    });
  }

  Future<void> forget() => _inTurn(() async {
    for (final key in _keys) {
      try {
        await _store.delete(key);
      } on Object {
        // Whoever reads it next isn't its owner, and deletes it then.
      }
    }
  });

  void dispose() => unawaited(_session.cancel());
}
