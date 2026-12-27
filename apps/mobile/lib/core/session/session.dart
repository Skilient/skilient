import 'dart:convert';

/// The tokens identity gave this phone.
class Session {
  const Session({required this.accessToken, required this.refreshToken, required this.expiresAt});

  final String accessToken;
  final String refreshToken;
  final DateTime expiresAt;

  AccessClaims? get claims => AccessClaims.read(accessToken);
}

/// What the access token says, read without checking its signature: only for deciding what to show. Every rule is
/// enforced again by the gateway and the services.
class AccessClaims {
  const AccessClaims({required this.userId, required this.aal, required this.gate});

  final String userId;

  /// `aal1`, or `aal2` after two-factor.
  final String aal;

  /// Identity's gate state at minting (web's `TokenGate`).
  final Map<String, Object?>? gate;

  static AccessClaims? read(String token) {
    final parts = token.split('.');
    if (parts.length != 3) return null;
    try {
      final json = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))));
      if (json is! Map<String, Object?>) return null;
      final sub = json['sub'];
      if (sub is! String || sub.isEmpty) return null;
      final gate = json['gate'];
      return AccessClaims(userId: sub, aal: json['aal'] == 'aal2' ? 'aal2' : 'aal1', gate: gate is Map<String, Object?> ? gate : null);
    } on FormatException {
      return null;
    }
  }
}

/// Where the session is kept (the phone's encrypted storage).
abstract interface class SessionStore {
  Session? get current;

  /// The session after every change; null when it ends.
  Stream<Session?> get changes;

  /// Reads the saved session once, at start.
  Future<Session?> load();
  Future<void> save(Session session);
  Future<void> clear();

  /// A random id for this install; the gateway hashes it, as web does its device cookie.
  Future<String> installId();
}
