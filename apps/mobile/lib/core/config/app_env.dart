import 'package:flutter/services.dart' show appFlavor;

enum AppFlavor { dev, preview, prod }

/// What this build may talk to, fixed when it is built (`--flavor` and `--dart-define`). Nothing in here is a secret
/// of ours: the Access token only opens the pull request previews, and only preview builds carry it.
class AppEnv {
  AppEnv({
    required this.flavor,
    required this.webUrl,
    this.accessId = '',
    this.accessSecret = '',
    this.googleClientId = '',
    this.firebaseApiKey = '',
    this.firebaseAppId = '',
    this.firebaseSenderId = '',
    this.firebaseProjectId = '',
    this.sentryDsn = '',
    this.integrityProject = '',
  }) {
    checkHost(flavor, webUrl.host);
  }

  factory AppEnv.fromDefines() => AppEnv(
    flavor: AppFlavor.values.asNameMap()[appFlavor] ?? AppFlavor.dev,
    webUrl: Uri.parse(const String.fromEnvironment('SK_WEB_URL', defaultValue: 'http://10.0.2.2:3000')),
    accessId: const String.fromEnvironment('SK_ACCESS_ID'),
    accessSecret: const String.fromEnvironment('SK_ACCESS_SECRET'),
    googleClientId: const String.fromEnvironment('SK_GOOGLE_CLIENT_ID'),
    firebaseApiKey: const String.fromEnvironment('SK_FIREBASE_API_KEY'),
    firebaseAppId: const String.fromEnvironment('SK_FIREBASE_APP_ID'),
    firebaseSenderId: const String.fromEnvironment('SK_FIREBASE_SENDER_ID'),
    firebaseProjectId: const String.fromEnvironment('SK_FIREBASE_PROJECT_ID'),
    sentryDsn: const String.fromEnvironment('SK_SENTRY_DSN'),
    integrityProject: const String.fromEnvironment('SK_INTEGRITY_PROJECT'),
  );

  final AppFlavor flavor;

  /// The web app's origin: the gateway is at `/api/app` on it, and out-of-scope areas open on it.
  final Uri webUrl;
  final String accessId;
  final String accessSecret;

  /// The web OAuth client id: the audience of the Google ID token.
  final String googleClientId;
  final String firebaseApiKey;
  final String firebaseAppId;
  final String firebaseSenderId;
  final String firebaseProjectId;
  final String sentryDsn;

  /// The Google Cloud project number Play Integrity answers for; empty until it is set up (docs/mobile/plan.md §4).
  final String integrityProject;

  /// A preview sleeps when nobody uses it, and its services and database need up to a minute to answer again. The
  /// gateway gives up a little sooner (apps/web/lib/app-gateway/patience.ts), so the app always hears why.
  static const previewDeadline = Duration(seconds: 90);

  Uri get apiBase => webUrl.replace(path: '/api/app');

  /// Cloudflare Access's headers for a pull request's preview; empty for every other build.
  Map<String, String> get accessHeaders =>
      flavor == AppFlavor.preview && accessId.isNotEmpty && accessSecret.isNotEmpty ? {'CF-Access-Client-Id': accessId, 'CF-Access-Client-Secret': accessSecret} : const {};

  static final _previewHost = RegExp(r'^pr-\d+(-rt)?\.skilient\.com$');
  static final _localHost = RegExp(r'^(localhost|127\.0\.0\.1|10\.0\.2\.2|192\.168\.\d+\.\d+)$');

  /// A preview build only ever reaches a pull request's preview, and a dev build only this computer
  /// (docs/mobile/plan.md §1). Also applied to the realtime address the gateway hands out.
  static void checkHost(AppFlavor flavor, String host) {
    final ok = switch (flavor) {
      AppFlavor.dev => _localHost.hasMatch(host),
      AppFlavor.preview => _previewHost.hasMatch(host),
      AppFlavor.prod => host == 'skilient.com' || host == 'realtime.skilient.com',
    };
    if (!ok) throw StateError('A ${flavor.name} build may not talk to "$host".');
  }
}
