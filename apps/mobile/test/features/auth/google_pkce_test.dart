import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:skilient_mobile/features/auth/data/google_pkce.dart';

String _hex(List<int> bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

void main() {
  group('sha256Bytes & PKCE S256', () {
    test('matches standard FIPS 180-4 SHA-256 vectors', () {
      expect(
        _hex(sha256Bytes(const [])),
        'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
      );
      expect(
        _hex(sha256Bytes(utf8.encode('abc'))),
        'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
      );
    });

    test('matches RFC 7636 Appendix B S256 code_challenge test vector', () {
      const verifier = 'dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk';
      expect(
        pkceCodeChallenge(verifier),
        'E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM',
      );
    });

    test('generates valid PKCE verifier, mob_ state, and authorize URI', () {
      final rng = Random(42);
      final verifier = generatePkceVerifier(random: rng);
      final state = generateMobileGoogleState(random: rng);

      expect(verifier.length, 64);
      expect(RegExp(r'^[A-Za-z0-9._~-]{43,128}$').hasMatch(verifier), isTrue);
      expect(RegExp(r'^mob_[0-9a-f]{32}$').hasMatch(state), isTrue);

      final uri = buildGoogleAuthorizeUri(
        clientId: '12345.apps.googleusercontent.com',
        redirectUri: 'https://skilient.com/auth/callback',
        state: state,
        codeVerifier: verifier,
        hostedDomain: 'seecs.edu.pk',
      );

      expect(uri.scheme, 'https');
      expect(uri.host, 'accounts.google.com');
      expect(uri.path, '/o/oauth2/v2/auth');
      expect(uri.queryParameters['client_id'], '12345.apps.googleusercontent.com');
      expect(
        uri.queryParameters['redirect_uri'],
        'https://skilient.com/auth/callback',
      );
      expect(uri.queryParameters['code_challenge_method'], 'S256');
      expect(
        uri.queryParameters['code_challenge'],
        pkceCodeChallenge(verifier),
      );
      expect(uri.queryParameters['state'], state);
      expect(uri.queryParameters['hd'], 'seecs.edu.pk');
      expect(uri.queryParameters['scope'], 'openid email profile');
    });
  });
}
