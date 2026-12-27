import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/auth/auth_repository.dart';
import 'package:skilient/core/config/app_config.dart';
import 'package:skilient/core/config/app_env.dart';
import 'package:skilient/core/fakes/fakes.dart';
import 'package:skilient/core/gate/gate.dart';
import 'package:skilient/core/media/media_uploader.dart';
import 'package:skilient/core/push/push_client.dart';
import 'package:skilient/core/realtime/realtime_client.dart';
import 'package:skilient/core/session/session.dart';
import 'package:skilient/core/web/web_opener.dart';

/// Everything a feature takes from lib/core. Features read these and never build one themselves, so a test replaces
/// any of them with an override. They hold the fakes until the real ones are wired in (docs/mobile/status.md).
final appEnvProvider = Provider<AppEnv>((ref) => AppEnv.fromDefines());
final apiClientProvider = Provider<ApiClient>((ref) => FakeApiClient());
final sessionStoreProvider = Provider<SessionStore>((ref) => FakeSessionStore());
final authRepositoryProvider = Provider<AuthRepository>((ref) => FakeAuthRepository(ref.watch(sessionStoreProvider)));
final gateProvider = Provider<Gate>((ref) => FakeGate());
final configRepositoryProvider = Provider<ConfigRepository>((ref) => FakeConfigRepository());
final realtimeClientProvider = Provider<RealtimeClient>((ref) => FakeRealtimeClient());
final pushClientProvider = Provider<PushClient>((ref) => FakePushClient());
final mediaUploaderProvider = Provider<MediaUploader>((ref) => FakeMediaUploader());
final webOpenerProvider = Provider<WebOpener>((ref) => FakeWebOpener());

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

/// Turns a stored image path into its address; empty until the config has loaded.
final appConfigProvider = Provider<AppConfig?>((ref) => ref.watch(configRepositoryProvider).current);

/// Bridges a provider to go_router's `refreshListenable`.
class ProviderListenable<T> extends ChangeNotifier {
  ProviderListenable(Ref ref, Provider<T> provider) {
    ref.listen(provider, (_, _) => notifyListeners());
  }
}
