import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/io_client.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/app_identity.dart';
import 'package:skilient/core/config/app_env.dart';
import 'package:skilient/core/live.dart';
import 'package:skilient/core/push/notification_shade.dart';
import 'package:skilient/core/realtime/realtime_client.dart';
import 'package:skilient/core/storage/key_value_store.dart';
import 'package:skilient/features/chat/data/chat_disk.dart';
import 'package:skilient/features/chat/data/conversation.dart';
import 'package:skilient/gen/skilient/messaging/v1/messaging.pb.dart';
import 'package:skilient/gen/skilient/people/v1/people.pb.dart' show GetMyProfileRequest;
import 'package:skilient/providers.dart';

/// The stack to measure and two students in it, from `--dart-define`s. They must be allowed to write to each other
/// (friends, or at the same university).
const latencyUrl = String.fromEnvironment('SK_WEB_URL');
const _from = String.fromEnvironment('SK_LATENCY_FROM'), _to = String.fromEnvironment('SK_LATENCY_TO'), _password = String.fromEnvironment('SK_LATENCY_PASSWORD');

/// The plan's budget from sending to the other phone (docs/mobile/plan.md §5).
const latencyBudget = Duration(milliseconds: 300);

@immutable
class LatencyReport {
  const LatencyReport(this.times);

  /// Shortest first.
  final List<Duration> times;

  Duration at(double share) => times[(times.length * share).ceil() - 1];

  @override
  String toString() => 'chat latency over ${times.length} messages: p50 ${at(0.5).inMilliseconds} ms, p95 ${at(0.95).inMilliseconds} ms, longest ${times.last.inMilliseconds} ms';
}

/// Sends [messages] from one signed-in client to another, one at a time, over the app's real core and chat's own
/// code, and times each from pressing Send until the other's conversation holds it.
Future<LatencyReport> measureChatLatency({int messages = 40}) async {
  if (latencyUrl.isEmpty || _from.isEmpty || _to.isEmpty || _password.isEmpty) throw StateError('Give SK_WEB_URL, SK_LATENCY_FROM, SK_LATENCY_TO and SK_LATENCY_PASSWORD.');
  final from = await _Client.signIn(_from), to = await _Client.signIn(_to);
  try {
    final username = (await to.core.api.people.getMyProfile(GetMyProfileRequest())).username;
    final thread = (await from.core.api.messaging.getOrCreateDm(GetOrCreateDmRequest(username: username))).threadId;
    final asked = (await to.core.api.messaging.getThread(GetThreadRequest(threadId: thread))).thread.requestIncoming;
    if (asked) await to.core.api.messaging.respondDmRequest(RespondDmRequestRequest(threadId: thread, accept: true));
    final sender = await from.open(thread);
    final waiting = <String, Completer<void>>{};
    await to.open(thread, onChange: (state) {
      for (final m in state.log.messages.reversed.take(5)) {
        final arrived = waiting[m.body];
        if (arrived != null && !arrived.isCompleted) arrived.complete();
      }
    });
    final run = DateTime.now().millisecondsSinceEpoch, times = <Duration>[];
    for (var i = 0; i < messages; i++) {
      final body = 'latency $run $i';
      final arrived = waiting[body] = Completer<void>();
      final clock = Stopwatch()..start();
      sender.send(body);
      await arrived.future.timeout(const Duration(seconds: 20));
      times.add(clock.elapsed);
      // Messaging takes 30 messages a minute from one person.
      await Future<void>.delayed(const Duration(milliseconds: 2100));
    }
    return LatencyReport(times..sort());
  } finally {
    await from.close();
    await to.close();
  }
}

/// One phone's worth of the app, without the phone.
class _Client {
  _Client(this.core) : container = ProviderContainer(overrides: [...liveOverrides(core, links: const Stream.empty()), chatDiskProvider.overrideWithValue(FileChatDisk(() async => throw StateError('no disk')))]);

  final LiveCore core;
  final ProviderContainer container;

  static Future<_Client> signIn(String email) async {
    final url = Uri.parse(latencyUrl);
    final core = LiveCore(
      env: AppEnv(
        flavor: url.host.startsWith('pr-') ? AppFlavor.preview : AppFlavor.dev,
        webUrl: url,
        accessId: const String.fromEnvironment('SK_ACCESS_ID'),
        accessSecret: const String.fromEnvironment('SK_ACCESS_SECRET'),
      ),
      identity: AppIdentity(version: '0', build: '0', model: 'latency test'),
      secure: _Memory(),
      preferences: _Memory(),
      client: IOClient(HttpClient()),
      pushTransport: null,
      shade: LocalNotificationShade(),
    );
    await core.config.load();
    await core.auth.signInWithPassword(email: email, password: _password);
    final client = _Client(core);
    await core.realtime.connect();
    if (core.realtime.status != RealtimeStatus.online) await core.realtime.statuses.firstWhere((s) => s == RealtimeStatus.online).timeout(const Duration(seconds: 60));
    return client;
  }

  /// Opens the conversation and waits until it is live.
  Future<Conversation> open(String thread, {void Function(ConversationState state)? onChange}) async {
    final live = core.realtime.subscribe(threadTopic(thread)).firstWhere((m) => m.event == RealtimeMessage.subscribed);
    final loaded = Completer<void>();
    container.listen(conversationProvider(thread), (_, now) {
      if (now.loaded && !loaded.isCompleted) loaded.complete();
      onChange?.call(now);
    });
    await Future.wait([live, loaded.future]).timeout(const Duration(seconds: 60));
    return container.read(conversationProvider(thread).notifier);
  }

  Future<void> close() async {
    await core.realtime.close();
    await core.auth.signOut();
    container.dispose();
    core.dispose();
  }
}

class _Memory implements KeyValueStore {
  final _values = <String, String>{};

  @override
  Future<String?> read(String key) async => _values[key];
  @override
  Future<void> write(String key, String value) async => _values[key] = value;
  @override
  Future<void> delete(String key) async => _values.remove(key);
}
