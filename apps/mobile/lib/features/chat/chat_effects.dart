import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/push/push_client.dart';
import 'package:skilient/core/realtime/realtime_client.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/chat/data/chat_life.dart';
import 'package:skilient/features/chat/data/threads.dart';
import 'package:skilient/features/chat/data/visible.dart';
import 'package:skilient/providers.dart';

/// Chat's part in the whole app, around every screen: `chatLifeProvider`, and a word about a new message for someone
/// who is elsewhere in the app (web's `ChatToastListener`). With pushes on, the phone's own notification says it.
class ChatEffects extends ConsumerStatefulWidget {
  const ChatEffects({super.key, required this.child, required this.onOpen});

  final Widget child;

  /// Opens a chat's path.
  final void Function(String path) onOpen;

  @override
  ConsumerState<ChatEffects> createState() => _ChatEffectsState();
}

class _ChatEffectsState extends ConsumerState<ChatEffects> {
  StreamSubscription<RealtimeMessage>? _live;

  @override
  void initState() {
    super.initState();
    ref.listenManual(viewerIdProvider, (_, userId) {
      unawaited(_live?.cancel());
      _live = userId == null ? null : ref.read(realtimeClientProvider).subscribe(userTopic(userId)).listen(_receive);
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    unawaited(_live?.cancel());
    super.dispose();
  }

  Future<void> _receive(RealtimeMessage message) async {
    if (message case RealtimeMessage(event: 'badge', payload: {'key': 'chat', 'thread_id': final String id, 'muted': false} && final payload)) {
      final visible = ref.read(visibleChatProvider);
      if (visible.thread == id || visible.list || await ref.read(pushClientProvider).permission() == PushPermission.granted || !mounted) return;
      final thread = ref.read(threadsProvider.notifier).find(id);
      final text = payload['request'] == true
          ? 'New message request'
          : thread == null
          ? 'New message'
          : thread.isDm
          ? 'New message from ${thread.title}'
          : 'New message in ${thread.title}';
      showSkToast(context, text, actionLabel: 'Open', onAction: () => widget.onOpen('/chat/$id'));
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(chatLifeProvider);
    return widget.child;
  }
}
