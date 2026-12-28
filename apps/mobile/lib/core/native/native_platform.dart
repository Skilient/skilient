import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';

/// The app's own Kotlin, over Google's libraries (docs/mobile/gateway.md, "The app's native channel").
class NativePlatform {
  const NativePlatform([this._channel = const MethodChannel('com.skilient.app/platform')]);

  /// Play takes up to a minute for its first answer, which is longer than anyone waits to sign in. It keeps preparing
  /// meanwhile, so the next try is quick.
  static const integrityWithin = Duration(seconds: 15);

  final MethodChannel _channel;

  /// A Google ID token for [serverClientId] carrying the hash of [nonce]; null when the person closed the picker, and
  /// also when this build's signing key isn't registered with Google, which it reports the same way.
  /// Throws a [PlatformException] when the phone has no Google account or Play services.
  Future<String?> googleIdToken({required String serverClientId, required String nonce}) =>
      _channel.invokeMethod<String>('googleIdToken', {'serverClientId': serverClientId, 'nonce': sha256Hex(nonce)});

  /// Google's word that this is our app on a real phone, for one [action] by one [email]. Empty when no project is set
  /// up, or Play can't answer or takes too long: the server then decides without it.
  Future<String> integrityToken({required String cloudProjectNumber, required String email, required String action}) async {
    if (cloudProjectNumber.isEmpty) return '';
    try {
      final token = await _channel
          .invokeMethod<String>('integrityToken', {'cloudProjectNumber': cloudProjectNumber, 'requestHash': sha256Hex('${email.trim().toLowerCase()}:$action')})
          .timeout(integrityWithin);
      return token == null || token.isEmpty ? '' : 'pi1:$token';
    } on Exception {
      return '';
    }
  }

  /// Opens an https address in a named browser, over the app where it can. A plain intent for one of our own verified
  /// links (`/events/<uuid>`) would come straight back to the app. False when the phone has no browser.
  Future<bool> openInBrowser(Uri url) async {
    try {
      return await _channel.invokeMethod<bool>('openInBrowser', {'url': '$url'}) ?? false;
    } on Exception {
      return false;
    }
  }
}

String sha256Hex(String value) => '${sha256.convert(utf8.encode(value))}';
