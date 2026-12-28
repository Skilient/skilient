import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';

/// The app's own Kotlin, over Google's libraries (docs/mobile/gateway.md, "The app's native channel").
class NativePlatform {
  const NativePlatform([this._channel = const MethodChannel('com.skilient.app/platform')]);

  final MethodChannel _channel;

  /// A Google ID token for [serverClientId] carrying the hash of [nonce]; null when the person closed the picker.
  /// Throws a [PlatformException] when the phone has no Google account or Play services.
  Future<String?> googleIdToken({required String serverClientId, required String nonce}) =>
      _channel.invokeMethod<String>('googleIdToken', {'serverClientId': serverClientId, 'nonce': sha256Hex(nonce)});

  /// Google's word that this is our app on a real phone, for one [action] by one [email]. Empty when no project is set
  /// up or Play can't answer: the server then decides without it.
  Future<String> integrityToken({required String cloudProjectNumber, required String email, required String action}) async {
    if (cloudProjectNumber.isEmpty) return '';
    try {
      final token = await _channel.invokeMethod<String>('integrityToken', {
        'cloudProjectNumber': cloudProjectNumber,
        'requestHash': sha256Hex('${email.trim().toLowerCase()}:$action'),
      });
      return token == null || token.isEmpty ? '' : 'pi1:$token';
    } on PlatformException {
      return '';
    } on MissingPluginException {
      return '';
    }
  }
}

String sha256Hex(String value) => '${sha256.convert(utf8.encode(value))}';
