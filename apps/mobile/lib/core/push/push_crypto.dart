import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';
import 'package:pointycastle/ecc/api.dart' show ECPoint;
import 'package:pointycastle/ecc/curves/secp256r1.dart';

/// The key a push is encrypted to: a P-256 key pair and a shared secret, made on this phone and only half sent out.
class PushKeys {
  PushKeys._(this._private, this.publicKey, this.auth);

  factory PushKeys.generate([Random? random]) {
    final source = random ?? Random.secure();
    Uint8List bytes(int n) => Uint8List.fromList([for (var i = 0; i < n; i++) source.nextInt(256)]);
    BigInt scalar;
    do {
      scalar = _toInt(bytes(32));
    } while (scalar == BigInt.zero || scalar >= _curve.n);
    return PushKeys._(scalar, (_curve.G * scalar)!.getEncoded(false), bytes(16));
  }

  /// Null for anything [encode] didn't write.
  static PushKeys? decode(Object? json) {
    if (json case {'private': final String private, 'auth': final String auth}) {
      try {
        final scalar = _toInt(fromBase64Url(private));
        final secret = fromBase64Url(auth);
        if (scalar <= BigInt.zero || scalar >= _curve.n || secret.length != 16) return null;
        return PushKeys._(scalar, (_curve.G * scalar)!.getEncoded(false), secret);
      } on FormatException {
        return null;
      }
    }
    return null;
  }

  static final _curve = ECCurve_secp256r1();

  final BigInt _private;

  /// The uncompressed point, as Web Push's `p256dh`.
  final Uint8List publicKey;
  final Uint8List auth;

  Map<String, Object?> encode() => {'private': toBase64Url(_toBytes(_private)), 'auth': toBase64Url(auth)};

  /// Opens one `aes128gcm` body (RFC 8188, RFC 8291), as `encryptPayload` in services/notify/src/domain/webpush.ts
  /// makes it. Throws a [FormatException] for anything that wasn't encrypted to this phone.
  Future<Uint8List> decrypt(Uint8List body) async {
    const header = 16 + 4 + 1 + 65, macLength = 16;
    if (body.length <= header + macLength || body[20] != 65) throw const FormatException('Not a push');
    // A push is a single record.
    if (body.length - header > ByteData.sublistView(body).getUint32(16)) throw const FormatException('Not a push');
    final salt = body.sublist(0, 16);
    final senderKey = body.sublist(21, header);

    final keyInfo = [...utf8.encode('WebPush: info\u0000'), ...publicKey, ...senderKey];
    final secret = await _hkdf(_shared(senderKey), salt: auth, info: keyInfo, length: 32);
    final key = await _hkdf(secret, salt: salt, info: utf8.encode('Content-Encoding: aes128gcm\u0000'), length: 16);
    final nonce = await _hkdf(secret, salt: salt, info: utf8.encode('Content-Encoding: nonce\u0000'), length: 12);
    final List<int> plain;
    try {
      plain = await DartAesGcm(secretKeyLength: 16).decrypt(
        SecretBox(body.sublist(header, body.length - macLength), nonce: nonce, mac: Mac(body.sublist(body.length - macLength))),
        secretKey: SecretKeyData(key),
      );
    } on SecretBoxAuthenticationError {
      throw const FormatException('Not encrypted to this phone');
    }
    // The text, then 2 for the last record, then zeros.
    final end = plain.lastIndexWhere((byte) => byte != 0);
    if (end < 0 || plain[end] != 2) throw const FormatException('Not a push');
    return Uint8List.fromList(plain.sublist(0, end));
  }

  /// ECDH: the x of the shared point. A point off the curve would give the private key away bit by bit.
  Uint8List _shared(Uint8List senderKey) {
    final ECPoint? point;
    try {
      point = _curve.curve.decodePoint(senderKey);
    } on ArgumentError {
      throw const FormatException('Not a push');
    }
    final x = point?.x, y = point?.y;
    if (point == null || x == null || y == null || y.square() != x.square() * x + _curve.curve.a! * x + _curve.curve.b!) throw const FormatException('Not a push');
    return _toBytes((point * _private)!.x!.toBigInteger()!);
  }

  static Future<List<int>> _hkdf(List<int> secret, {required List<int> salt, required List<int> info, required int length}) async {
    final key = await DartHkdf(hmac: DartHmac.sha256(), outputLength: length).deriveKey(secretKey: SecretKeyData(secret), nonce: salt, info: info);
    return key.bytes;
  }

  static BigInt _toInt(List<int> bytes) => bytes.fold(BigInt.zero, (value, byte) => (value << 8) | BigInt.from(byte));

  static Uint8List _toBytes(BigInt value) {
    final out = Uint8List(32);
    for (var i = 31; i >= 0; i--) {
      out[i] = (value & BigInt.from(0xff)).toInt();
      value >>= 8;
    }
    return out;
  }
}

String toBase64Url(List<int> bytes) => base64Url.encode(bytes).replaceAll('=', '');

/// Throws a [FormatException] for anything else.
Uint8List fromBase64Url(String value) => base64Url.decode(base64Url.normalize(value));
