import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';

/// Pure-Dart FIPS 180-4 SHA-256 implementation (zero extra pub dependencies).
Uint8List sha256Bytes(List<int> input) {
  const k = <int>[
    0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1,
    0x923f82a4, 0xab1c5ed5, 0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3,
    0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174, 0xe49b69c1, 0xefbe4786,
    0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
    0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147,
    0x06ca6351, 0x14292967, 0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13,
    0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85, 0xa2bfe8a1, 0xa81a664b,
    0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
    0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a,
    0x5b9cca4f, 0x682e6ff3, 0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208,
    0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
  ];

  var h0 = 0x6a09e667;
  var h1 = 0xbb67ae85;
  var h2 = 0x3c6ef372;
  var h3 = 0xa54ff53a;
  var h4 = 0x510e527f;
  var h5 = 0x9b05688c;
  var h6 = 0x1f83d9ab;
  var h7 = 0x5be0cd19;

  final bitLength = input.length * 8;
  final paddedLength = ((input.length + 9 + 63) ~/ 64) * 64;
  final padded = Uint8List(paddedLength);
  for (var i = 0; i < input.length; i++) {
    padded[i] = input[i] & 0xff;
  }
  padded[input.length] = 0x80;

  final data = ByteData.sublistView(padded);
  // Write 64-bit big-endian bit length (upper 32 bits + lower 32 bits).
  data.setUint32(paddedLength - 8, (bitLength ~/ 0x100000000) & 0xffffffff);
  data.setUint32(paddedLength - 4, bitLength & 0xffffffff);

  final w = Uint32List(64);
  int rotr(int x, int n) => ((x >>> n) | (x << (32 - n))) & 0xffffffff;

  for (var offset = 0; offset < paddedLength; offset += 64) {
    for (var i = 0; i < 16; i++) {
      w[i] = data.getUint32(offset + i * 4);
    }
    for (var i = 16; i < 64; i++) {
      final s0 = rotr(w[i - 15], 7) ^ rotr(w[i - 15], 18) ^ (w[i - 15] >>> 3);
      final s1 = rotr(w[i - 2], 17) ^ rotr(w[i - 2], 19) ^ (w[i - 2] >>> 10);
      w[i] = (w[i - 16] + s0 + w[i - 7] + s1) & 0xffffffff;
    }

    var a = h0;
    var b = h1;
    var c = h2;
    var d = h3;
    var e = h4;
    var f = h5;
    var g = h6;
    var h = h7;

    for (var i = 0; i < 64; i++) {
      final s1 = rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25);
      final ch = (e & f) ^ ((~e & 0xffffffff) & g);
      final temp1 = (h + s1 + ch + k[i] + w[i]) & 0xffffffff;
      final s0 = rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22);
      final maj = (a & b) ^ (a & c) ^ (b & c);
      final temp2 = (s0 + maj) & 0xffffffff;

      h = g;
      g = f;
      f = e;
      e = (d + temp1) & 0xffffffff;
      d = c;
      c = b;
      b = a;
      a = (temp1 + temp2) & 0xffffffff;
    }

    h0 = (h0 + a) & 0xffffffff;
    h1 = (h1 + b) & 0xffffffff;
    h2 = (h2 + c) & 0xffffffff;
    h3 = (h3 + d) & 0xffffffff;
    h4 = (h4 + e) & 0xffffffff;
    h5 = (h5 + f) & 0xffffffff;
    h6 = (h6 + g) & 0xffffffff;
    h7 = (h7 + h) & 0xffffffff;
  }

  final out = Uint8List(32);
  final outView = ByteData.sublistView(out);
  outView.setUint32(0, h0);
  outView.setUint32(4, h1);
  outView.setUint32(8, h2);
  outView.setUint32(12, h3);
  outView.setUint32(16, h4);
  outView.setUint32(20, h5);
  outView.setUint32(24, h6);
  outView.setUint32(28, h7);
  return out;
}

/// Computes RFC 7636 S256 `code_challenge = BASE64URL-NO-PADDING(SHA256(verifier))`.
String pkceCodeChallenge(String codeVerifier) {
  final digest = sha256Bytes(ascii.encode(codeVerifier));
  return base64UrlEncode(digest).replaceAll('=', '');
}

@immutable
class PendingGoogleAuth {
  const PendingGoogleAuth({
    required this.state,
    required this.codeVerifier,
    required this.redirectUri,
    required this.agreementVersion,
    required this.createdAtMs,
  });

  final String state;
  final String codeVerifier;
  final String redirectUri;
  final int agreementVersion;
  final int createdAtMs;

  bool isExpired({DateTime? now}) {
    final currentMs = (now ?? DateTime.now().toUtc()).millisecondsSinceEpoch;
    // OAuth PKCE flow expires after 15 minutes.
    return currentMs - createdAtMs > const Duration(minutes: 15).inMilliseconds;
  }

  Map<String, dynamic> toJson() => {
        'state': state,
        'codeVerifier': codeVerifier,
        'redirectUri': redirectUri,
        'agreementVersion': agreementVersion,
        'createdAtMs': createdAtMs,
      };

  static PendingGoogleAuth? fromJsonString(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final map = jsonDecode(raw);
      if (map is! Map) return null;
      final state = map['state']?.toString() ?? '';
      final verifier = map['codeVerifier']?.toString() ?? '';
      final redirectUri = map['redirectUri']?.toString() ?? '';
      final version = (map['agreementVersion'] as num?)?.toInt() ?? 0;
      final created = (map['createdAtMs'] as num?)?.toInt() ?? 0;
      if (state.isEmpty || verifier.isEmpty || redirectUri.isEmpty) return null;
      return PendingGoogleAuth(
        state: state,
        codeVerifier: verifier,
        redirectUri: redirectUri,
        agreementVersion: version,
        createdAtMs: created,
      );
    } catch (_) {
      return null;
    }
  }
}

const String _kPkceChars =
    'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~';

String generatePkceVerifier({Random? random, int length = 64}) {
  final rng = random ?? Random.secure();
  return List<String>.generate(
    length,
    (_) => _kPkceChars[rng.nextInt(_kPkceChars.length)],
  ).join();
}

/// Generates a mobile OAuth state parameter matching `/^mob_[A-Za-z0-9_-]{16,128}$/`.
String generateMobileGoogleState({Random? random}) {
  final rng = random ?? Random.secure();
  final buf = StringBuffer('mob_');
  for (var i = 0; i < 16; i++) {
    buf.write(rng.nextInt(256).toRadixString(16).padLeft(2, '0'));
  }
  return buf.toString();
}

/// Builds the official Google OAuth 2.0 PKCE authorize URL reusing Skilient's
/// registered `https://skilient.com/auth/callback` redirect URI.
Uri buildGoogleAuthorizeUri({
  required String clientId,
  required String redirectUri,
  required String state,
  required String codeVerifier,
  String? hostedDomain,
}) {
  final challenge = pkceCodeChallenge(codeVerifier);
  return Uri.https('accounts.google.com', '/o/oauth2/v2/auth', {
    'client_id': clientId,
    'redirect_uri': redirectUri,
    'response_type': 'code',
    'scope': 'openid email profile',
    'state': state,
    'code_challenge': challenge,
    'code_challenge_method': 'S256',
    'prompt': 'select_account',
    'hd': (hostedDomain != null && hostedDomain.isNotEmpty)
        ? hostedDomain
        : '*',
  });
}
