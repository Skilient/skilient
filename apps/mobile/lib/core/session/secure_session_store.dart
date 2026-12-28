import 'dart:async';
import 'dart:convert';

import 'package:skilient/core/session/session.dart';
import 'package:skilient/core/storage/key_value_store.dart';
import 'package:uuid/uuid.dart';

/// The session in the phone's encrypted storage. A store that can't be read (its key was lost with a restored backup,
/// say) counts as empty: the person signs in again. A store that can't be written leaves the session in memory.
class SecureSessionStore implements SessionStore {
  SecureSessionStore(this._storage);

  static const sessionKey = 'session';
  static const _installKey = 'install_id';

  final KeyValueStore _storage;
  final _changes = StreamController<Session?>.broadcast();
  Session? _current;
  bool _known = false;
  Future<String>? _installId;

  /// Writes happen one after another, so a sign-out is never overtaken by an earlier save.
  Future<void> _writes = Future.value();

  @override
  Session? get current => _current;
  @override
  Stream<Session?> get changes => _changes.stream;

  @override
  Future<Session?> load() async {
    if (_known) return _current;
    final raw = await _read(sessionKey);
    final saved = raw == null ? null : _decode(raw);
    if (_known) return _current;
    _known = true;
    if (saved == null) {
      if (raw != null) unawaited(_write(() => _storage.delete(sessionKey)));
      return null;
    }
    _changes.add(_current = saved);
    return saved;
  }

  @override
  Future<void> save(Session session) {
    _set(session);
    final raw = jsonEncode({'access': session.accessToken, 'refresh': session.refreshToken, 'expires': session.expiresAt.millisecondsSinceEpoch});
    return _write(() => _storage.write(sessionKey, raw));
  }

  @override
  Future<void> clear() {
    _set(null);
    return _write(() => _storage.delete(sessionKey));
  }

  @override
  Future<String> installId() => _installId ??= () async {
    final saved = await _read(_installKey);
    if (saved != null && Uuid.isValidUUID(fromString: saved)) return saved;
    final id = const Uuid().v4();
    await _write(() => _storage.write(_installKey, id));
    return id;
  }();

  void _set(Session? session) {
    _known = true;
    _changes.add(_current = session);
  }

  Future<void> _write(Future<void> Function() action) => _writes = _writes.then((_) => action()).then((_) {}, onError: (Object _) {});

  Future<String?> _read(String key) async {
    try {
      return await _storage.read(key);
    } on Exception {
      await _write(() => _storage.delete(key));
      return null;
    }
  }

  static Session? _decode(String raw) {
    try {
      if (jsonDecode(raw) case {'access': final String access, 'refresh': final String refresh, 'expires': final int expires} when access.isNotEmpty && refresh.isNotEmpty) {
        return Session(accessToken: access, refreshToken: refresh, expiresAt: DateTime.fromMillisecondsSinceEpoch(expires));
      }
    } on FormatException {
      // Not ours, or cut short: the same as no session.
    }
    return null;
  }
}
