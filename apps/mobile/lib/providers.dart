import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/auth/auth_repository.dart';
import 'package:skilient/core/config/app_config.dart';
import 'package:skilient/core/config/app_env.dart';
import 'package:skilient/core/gate/gate.dart';
import 'package:skilient/core/live.dart';
import 'package:skilient/core/media/media_uploader.dart';
import 'package:skilient/core/push/push_client.dart';
import 'package:skilient/core/realtime/realtime_client.dart';
import 'package:skilient/core/session/session.dart';
import 'package:skilient/core/web/web_opener.dart';

/// What the providers below are in a test that doesn't override them.
abstract interface class CoreDefaults {
  ApiClient apiClient();
  SessionStore sessionStore();
  AuthRepository authRepository(SessionStore store);
  Gate gate();
  ConfigRepository configRepository();
  RealtimeClient realtimeClient();
  PushClient pushClient();
  MediaUploader mediaUploader();
  WebOpener webOpener();
}

/// The fakes, set by test/flutter_test_config.dart. Null in the app, which must bring every real one: one left out
/// stops it at once instead of quietly running on a fake.
@visibleForTesting
CoreDefaults? testDefaults;

CoreDefaults get _defaults => testDefaults ?? (throw StateError('Not wired: add it to liveOverrides in lib/providers.dart.'));

/// Everything a feature takes from lib/core. Features read these and never build one themselves, so a test replaces
/// any of them with an override; `main` replaces every one with [liveOverrides].
final appEnvProvider = Provider<AppEnv>((ref) => AppEnv.fromDefines());
final apiClientProvider = Provider<ApiClient>((ref) => _defaults.apiClient());
final sessionStoreProvider = Provider<SessionStore>((ref) => _defaults.sessionStore());
final authRepositoryProvider = Provider<AuthRepository>((ref) => _defaults.authRepository(ref.watch(sessionStoreProvider)));
final gateProvider = Provider<Gate>((ref) => _defaults.gate());
final configRepositoryProvider = Provider<ConfigRepository>((ref) => _defaults.configRepository());
final realtimeClientProvider = Provider<RealtimeClient>((ref) => _defaults.realtimeClient());
final pushClientProvider = Provider<PushClient>((ref) => _defaults.pushClient());
final mediaUploaderProvider = Provider<MediaUploader>((ref) => _defaults.mediaUploader());
final webOpenerProvider = Provider<WebOpener>((ref) => _defaults.webOpener());

/// This build's number, compared with the oldest one that still works.
final buildNumberProvider = Provider<int>((ref) => 0);

/// Addresses Android hands the app: App Links on our own site.
final incomingLinksProvider = Provider<Stream<Uri>>((ref) => const Stream.empty());

/// The real implementation of every provider above.
List<Override> liveOverrides(LiveCore core, {required Stream<Uri> links}) => [
  appEnvProvider.overrideWithValue(core.env),
  apiClientProvider.overrideWithValue(core.api),
  sessionStoreProvider.overrideWithValue(core.session),
  authRepositoryProvider.overrideWithValue(core.auth),
  gateProvider.overrideWithValue(core.gate),
  configRepositoryProvider.overrideWithValue(core.config),
  realtimeClientProvider.overrideWithValue(core.realtime),
  pushClientProvider.overrideWithValue(core.push),
  mediaUploaderProvider.overrideWithValue(core.media),
  webOpenerProvider.overrideWithValue(core.web),
  buildNumberProvider.overrideWithValue(int.tryParse(core.identity.build) ?? 0),
  incomingLinksProvider.overrideWithValue(links),
];

/// The signed-in session; null when signed out. Rebuilds whatever watches it on sign-in, refresh and sign-out.
final sessionProvider = NotifierProvider<SessionNotifier, Session?>(SessionNotifier.new);

class SessionNotifier extends Notifier<Session?> {
  @override
  Session? build() {
    final store = ref.watch(sessionStoreProvider);
    final sub = store.changes.listen((session) => state = session);
    ref.onDispose(sub.cancel);
    return store.current;
  }
}

/// The signed-in person's id; null when signed out. Watch this rather than the session where only the person matters:
/// it doesn't change when a token is refreshed.
final viewerIdProvider = Provider<String?>((ref) => ref.watch(sessionProvider.select((s) => s?.claims?.userId)));

/// What this person must do next; the router follows it.
final stageProvider = Provider<AppStage>((ref) => ref.watch(gateProvider).stage(ref.watch(sessionProvider)?.claims));

/// What the gateway said at start; null until the first answer on a new install. Turns a stored image path into its
/// address with `imageUrl`.
final appConfigProvider = NotifierProvider<AppConfigNotifier, AppConfig?>(AppConfigNotifier.new);

class AppConfigNotifier extends Notifier<AppConfig?> {
  @override
  AppConfig? build() {
    final repository = ref.watch(configRepositoryProvider);
    unawaited(_load(repository));
    return repository.current;
  }

  Future<void> _load(ConfigRepository repository) async {
    try {
      final config = await repository.load();
      if (ref.mounted) state = config;
    } on Object {
      // Offline on a new install: asked again when someone signs in.
    }
  }

  /// Asks again when there is still no config.
  Future<void> ensure() async {
    if (state == null) await _load(ref.read(configRepositoryProvider));
  }
}

/// True when this build is too old for the server.
final updateRequiredProvider = Provider<bool>((ref) => (ref.watch(appConfigProvider)?.minBuild ?? 0) > ref.watch(buildNumberProvider));

/// A read that failed for want of a connection or on our side is tried twice more by itself. A refusal never is: asking
/// again would only get the same answer, or hold off a limit from clearing.
Duration? retryRead(int count, Object error) => count < 2 && ApiFailure.from(error).canRetry ? Duration(seconds: 1 + 2 * count) : null;

/// Bridges a provider to go_router's `refreshListenable`.
class ProviderRefresh<T> extends ChangeNotifier {
  ProviderRefresh(Ref ref, Provider<T> provider) {
    ref.listen(provider, (_, _) => notifyListeners());
  }
}
