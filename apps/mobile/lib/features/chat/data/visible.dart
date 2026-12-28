import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/push/push_client.dart';
import 'package:skilient/providers.dart';

/// What of chat is in front of the person right now: its messages need no push and no toast.
class VisibleChat {
  VisibleChat(this._push);

  final PushClient _push;
  String? _thread;

  String? get thread => _thread;

  /// The list is on screen.
  bool list = false;

  void show(String threadId) {
    _thread = threadId;
    _push
      ..setVisibleThread(threadId)
      ..clearThread(threadId).ignore();
  }

  /// Does nothing when another chat has opened over this one.
  void hide(String threadId) {
    if (_thread != threadId) return;
    _thread = null;
    _push.setVisibleThread(null);
  }
}

final visibleChatProvider = Provider<VisibleChat>((ref) => VisibleChat(ref.watch(pushClientProvider)));
