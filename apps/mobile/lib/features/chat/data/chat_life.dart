import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/features/chat/data/drafts.dart';
import 'package:skilient/features/chat/data/models.dart';
import 'package:skilient/features/chat/data/outbox.dart';
import 'package:skilient/features/chat/data/threads.dart';
import 'package:skilient/features/chat/data/visible.dart';
import 'package:skilient/gen/skilient/messaging/v1/messaging.pb.dart' show MarkThreadDeliveredRequest;
import 'package:skilient/gen/skilient/people/v1/people.pb.dart' show GetMyProfileRequest;
import 'package:skilient/providers.dart';

/// What chat does whichever screen is open: sends what is waiting, tells people their messages reached this phone,
/// applies this person's "show when I'm active" choice, and at sign-out deletes the drafts and unsent messages.
/// Watched by both chat screens, and by `ChatEffects` for the whole app.
final chatLifeProvider = Provider<void>((ref) {
  ref
    ..listen(draftsProvider, (_, _) {})
    ..listen(outboxProvider, (_, _) {});
  if (ref.watch(viewerIdProvider) == null) return;
  final marks = _DeliveredMarks(ref);
  ref.listen(threadsProvider, (_, now) => marks.see(now.value ?? const []), fireImmediately: true);
  unawaited(_applyPresence(ref));
});

/// The hub shows everyone as active until it is told otherwise.
Future<void> _applyPresence(Ref ref) async {
  try {
    final me = await ref.read(apiClientProvider).people.getMyProfile(GetMyProfileRequest());
    if (ref.mounted) ref.read(realtimeClientProvider).setPresenceHidden(!me.showActive);
  } on Object {
    // Asked again at the next start.
  }
}

class _DeliveredMarks {
  _DeliveredMarks(this._ref);

  final Ref _ref;

  /// The newest message marked in each chat.
  final _marked = <String, DateTime>{};

  /// More than this many unread chats means someone who has been away for long: the newest are enough.
  static const _most = 20;

  void see(List<ChatThread> threads) {
    final visible = _ref.read(visibleChatProvider).thread;
    final due = [
      for (final t in threads)
        if (t.isDm && !t.requestIncoming && t.unread > 0 && t.id != visible)
          if (t.lastMessageAt case final at? when !at.isAtSameMomentAs(_marked[t.id] ?? DateTime(0))) (t.id, at),
    ];
    for (final (id, at) in due) {
      _marked[id] = at;
    }
    if (due.isNotEmpty) unawaited(_mark([for (final (id, _) in due.take(_most)) id]));
  }

  Future<void> _mark(List<String> ids) async {
    for (final id in ids) {
      if (!_ref.mounted) return;
      try {
        await _ref.read(apiClientProvider).messaging.markThreadDelivered(MarkThreadDeliveredRequest(threadId: id));
      } on Object {
        _marked.remove(id);
      }
    }
  }
}
