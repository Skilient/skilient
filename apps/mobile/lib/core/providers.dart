import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import 'auth/session_controller.dart';
import 'auth/token_store.dart';
import 'models/shell_models.dart';
import 'network/api_config.dart';
import 'network/media_uploader.dart';
import 'network/pdf_downloader.dart';
import 'network/realtime_socket.dart';
import 'network/skilient_rpc_client.dart';
import 'storage/offline_cache.dart';

/// Environment configuration (`API_BASE_URL`, `REALTIME_URL`, `MEDIA_BASE_URL`).
final apiConfigProvider = Provider<ApiConfig>(
  (ref) => ApiConfig.fromEnvironment(),
);

/// Shared HTTP client disposed automatically with the ProviderContainer.
final httpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

/// Keystore-backed session token storage (overridable in tests with `MemoryTokenStore`).
final tokenStoreProvider = Provider<TokenStore>((ref) => SecureTokenStore());

/// Persistent offline cache for QR tickets, drafts, CV/Record snapshots, and theme.
final offlineCacheProvider = Provider<OfflineCache>(
  (ref) => SharedPreferencesOfflineCache(),
);

/// Stable 64-character lowercase hex device hash persisted per install
/// (required by `identity/SignInPassword`, `SignInWithCode`, `SignInWithGoogle`).
final deviceHashProvider = FutureProvider<String>(
  (ref) => ref.watch(offlineCacheProvider).getOrCreateDeviceHash(),
);

/// Central RPC client for `POST /api/mobile/rpc/{service}/{Method}`.
final rpcClientProvider = Provider<SkilientRpcClient>((ref) {
  final config = ref.watch(apiConfigProvider);
  final tokenStore = ref.watch(tokenStoreProvider);
  final httpClient = ref.watch(httpClientProvider);
  return SkilientRpcClient(
    config: config,
    tokenStore: tokenStore,
    httpClient: httpClient,
    onTokensRefreshed: (tokens) {
      ref.read(sessionProvider.notifier).onTokensRotated(tokens);
    },
    onSessionExpired: () {
      unawaited(
        ref.read(sessionProvider.notifier).clearLocalSession(
              errorMessage: 'Your session expired. Sign in again to continue.',
            ),
      );
    },
  );
});

/// Central Realtime WebSocket client for `user:`, `thread:`, `feed:`, and `event:` topics.
final realtimeSocketProvider = Provider<RealtimeSocket>((ref) {
  final config = ref.watch(apiConfigProvider);
  final rpc = ref.watch(rpcClientProvider);
  final socket = RealtimeSocket(
    url: config.realtimeUrl,
    tokenProvider: rpc.getFreshAccessToken,
  );
  ref.onDispose(() {
    unawaited(socket.dispose());
  });
  return socket;
});

/// Direct-to-SAS WebP image and PDF uploader.
final mediaUploaderProvider = Provider<MediaUploader>((ref) {
  return MediaUploader(
    rpcClient: ref.watch(rpcClientProvider),
    httpClient: ref.watch(httpClientProvider),
  );
});

/// Signed Verified CV and Record PDF downloader.
final pdfDownloaderProvider = Provider<PdfDownloader>((ref) {
  return PdfDownloader(
    config: ref.watch(apiConfigProvider),
    rpcClient: ref.watch(rpcClientProvider),
    httpClient: ref.watch(httpClientProvider),
  );
});

/// Session, tokens, gate state, and shell profile controller.
final sessionProvider = NotifierProvider<SessionController, SessionState>(
  SessionController.new,
);

/// Navigation dock live badge counts (`GetShell` + `user:` Realtime updates).
class ShellCountsController extends Notifier<ShellBadges> {
  StreamSubscription<RealtimeEvent>? _sub;

  @override
  ShellBadges build() {
    final socket = ref.watch(realtimeSocketProvider);
    _sub?.cancel();
    _sub = socket.events.listen(_onRealtimeEvent);
    ref.onDispose(() {
      _sub?.cancel();
      _sub = null;
    });
    return const ShellBadges();
  }

  void update(ShellBadges badges) {
    state = badges;
  }

  void setChatCount(int count) {
    state = state.copyWith(chat: count < 0 ? 0 : count);
  }

  void setNotificationCount(int count) {
    state = state.copyWith(notifications: count < 0 ? 0 : count);
  }

  void reset() {
    state = const ShellBadges();
  }

  void _onRealtimeEvent(RealtimeEvent event) {
    if (event is! RealtimeMessageEvent) return;
    if (!event.topic.startsWith('user:')) return;
    final payload = event.payload;
    if (event.event == 'chat_badge' && payload['unread'] is num) {
      setChatCount((payload['unread'] as num).toInt());
    } else if (event.event == 'notification' || event.event == 'notify_badge') {
      if (payload['unread'] is num) {
        setNotificationCount((payload['unread'] as num).toInt());
      } else {
        setNotificationCount(state.notifications + 1);
      }
    }
  }
}

final shellCountsProvider = NotifierProvider<ShellCountsController, ShellBadges>(
  ShellCountsController.new,
);

/// Theme mode (defaults to system; persists Light / Dark / System choice).
class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    unawaited(_load());
    return ThemeMode.system;
  }

  Future<void> _load() async {
    final saved = await ref.read(offlineCacheProvider).getThemeMode();
    if (saved != null) {
      state = saved;
    }
  }

  Future<void> setMode(ThemeMode mode) async {
    state = mode;
    await ref.read(offlineCacheProvider).saveThemeMode(mode);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);
