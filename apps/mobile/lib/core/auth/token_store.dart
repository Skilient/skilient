import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/auth_models.dart';

/// Persistence boundary for Skilient access/refresh tokens.
abstract class TokenStore {
  Future<SessionTokens?> read();
  Future<void> write(SessionTokens tokens);
  Future<void> clear();
}

/// Hardware-backed Android Keystore storage via `flutter_secure_storage`.
class SecureTokenStore implements TokenStore {
  SecureTokenStore({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const _storageKey = 'skilient_session_tokens_v1';
  final FlutterSecureStorage _storage;

  @override
  Future<SessionTokens?> read() async {
    try {
      final raw = await _storage.read(key: _storageKey);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final map = Map<String, dynamic>.from(decoded);
      final tokens = SessionTokens.fromRpcSession(map);
      if (tokens.accessToken.isEmpty || tokens.refreshToken.isEmpty) {
        return null;
      }
      return tokens;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(SessionTokens tokens) async {
    await _storage.write(
      key: _storageKey,
      value: jsonEncode(tokens.toJson()),
    );
  }

  @override
  Future<void> clear() async {
    await _storage.delete(key: _storageKey);
  }
}

/// In-memory token store for unit and widget tests.
class MemoryTokenStore implements TokenStore {
  MemoryTokenStore([this._tokens]);

  SessionTokens? _tokens;

  @override
  Future<SessionTokens?> read() async => _tokens;

  @override
  Future<void> write(SessionTokens tokens) async {
    _tokens = tokens;
  }

  @override
  Future<void> clear() async {
    _tokens = null;
  }
}
