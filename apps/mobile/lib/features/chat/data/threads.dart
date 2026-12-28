import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/realtime/realtime_client.dart';
import 'package:skilient/features/chat/data/chat_api.dart';
import 'package:skilient/features/chat/data/models.dart';
import 'package:skilient/features/chat/data/rules.dart';
import 'package:skilient/features/chat/data/visible.dart';
import 'package:skilient/gen/skilient/messaging/v1/messaging.connect.client.dart';
import 'package:skilient/gen/skilient/messaging/v1/messaging.pb.dart' as pb;
import 'package:skilient/providers.dart';
import 'package:skilient/shared/badges.dart';
import 'package:skilient/shared/time.dart';

/// Every chat this person is in, pinned ones first. Read again whenever a message arrives anywhere, and after a lost
/// connection; what they do here shows at once and is put back if the server refuses it.
final threadsProvider = AsyncNotifierProvider<Threads, List<ChatThread>>(Threads.new);

class Threads extends AsyncNotifier<List<ChatThread>> {
  static const _soon = Duration(milliseconds: 250);

  /// A busy chat sends a badge for each message.
  static const _atMostEvery = Duration(seconds: 2);

  Timer? _timer;
  DateTime? _lastRead;

  /// This person's own changes, all and still out: a list read beside one may be from before it.
  int _changes = 0, _out = 0;
  bool _readBeside = false;

  @override
  Future<List<ChatThread>> build() async {
    final user = ref.watch(viewerIdProvider);
    if (user == null) return const [];
    final api = ref.watch(chatApiProvider);
    final live = ref.watch(realtimeClientProvider).subscribe(userTopic(user)).listen((message) {
      if (message.event == RealtimeMessage.subscribed || (message.event == 'badge' && message.payload['key'] == 'chat')) refreshSoon();
    });
    ref.onDispose(() {
      live.cancel();
      _timer?.cancel();
      _timer = null;
      _lastRead = null;
    });
    return inOrder(await api.threads());
  }

  ChatThread? find(String id) => state.value?.where((t) => t.id == id).firstOrNull;

  void refreshSoon() {
    if (_timer != null) return;
    final ref = this.ref;
    final last = _lastRead;
    final justNow = last != null && DateTime.now().difference(last) < _atMostEvery;
    _timer = Timer(justNow ? _atMostEvery : _soon, () async {
      _timer = null;
      _lastRead = DateTime.now();
      try {
        await refresh();
      } on Object {
        // The old list stays; the next message or reconnect reads it again.
        if (!ref.mounted) return;
      }
    });
  }

  /// Throws when it can't be read; the list stays as it was.
  Future<void> refresh() async {
    final ref = this.ref;
    int seen;
    List<ChatThread> threads;
    do {
      seen = _changes;
      threads = await ref.read(chatApiProvider).threads();
      if (!ref.mounted) return;
    } while (seen != _changes && _out == 0);
    if (_out > 0) {
      _readBeside = true;
      return;
    }
    state = AsyncData(inOrder(threads));
  }

  void put(String id, ChatThread? Function(ChatThread thread) change) {
    final threads = state.value;
    if (threads == null) return;
    state = AsyncData(inOrder([for (final t in threads) ?(t.id == id ? change(t) : t)]));
  }

  /// A live message on a chat whose row is on screen, before the list is read again.
  void received(String id, ChatMessage message, {required bool visible}) {
    final me = ref.read(viewerIdProvider);
    put(id, (t) {
      if (t.lastMessageAt != null && !message.createdAt.isAfter(t.lastMessageAt!)) return t;
      final mine = message.senderId == me;
      return t.copyWith(lastMessage: message.excerpt, lastMessageAt: message.createdAt, lastSenderIsMe: mine, unread: mine || visible ? 0 : t.unread + 1, archivedAt: () => null);
    });
  }

  /// The chat was opened and read.
  void read(String id) {
    final thread = find(id);
    if (thread == null || thread.unread == 0) return;
    put(id, (t) => t.copyWith(unread: 0));
    if (!thread.muted) _count(-thread.unread);
  }

  void _count(int by) {
    if (by != 0) ref.read(navBadgesProvider.notifier).set('chat', max(0, ref.read(navBadgesProvider).chat + by));
  }

  Future<void> _change(String id, ChatThread? Function(ChatThread thread) change, Future<void> Function(MessagingServiceClient messaging) call) async {
    final ref = this.ref;
    final before = find(id);
    _changes++;
    _out++;
    put(id, change);
    try {
      await call(ref.read(apiClientProvider).messaging);
    } catch (error) {
      if (ref.mounted && before != null && state.hasValue) state = AsyncData(inOrder([for (final t in state.requireValue) if (t.id != id) t, before]));
      throw ApiFailure.from(error);
    } finally {
      _changes++;
      if (--_out == 0 && _readBeside && ref.mounted) {
        _readBeside = false;
        refreshSoon();
      }
    }
  }

  Future<void> pin(String id, bool on) async {
    if (on && (state.value ?? const []).where((t) => t.pinned).length >= mostPinnedThreads) {
      throw ApiFailure(kind: FailureKind.refused, service: 'messaging', reason: 'thread_pins_full', message: ApiFailure.wording('messaging', 'thread_pins_full', const []));
    }
    await _change(id, (t) => t.copyWith(pinnedAt: () => on ? DateTime.now() : null), (m) => m.pinThread(pb.PinThreadRequest(threadId: id, pin: on)));
  }

  Future<void> archive(String id, bool on) => _change(
    id,
    (t) => t.copyWith(archivedAt: () => on ? DateTime.now() : null, pinnedAt: on ? () => null : null),
    (m) => m.archiveThread(pb.ArchiveThreadRequest(threadId: id, archive: on)),
  );

  /// Mutes for [hours]; a year or more is until they turn it back on, and 0 unmutes.
  Future<void> mute(String id, int hours) async {
    final before = find(id);
    await _change(id, (t) => t.copyWith(muted: hours > 0), (m) => m.muteThread(pb.MuteThreadRequest(threadId: id, hours: hours)));
    // A muted chat's unread messages aren't in the count on the tab.
    if (before != null && before.muted != hours > 0) _count(hours > 0 ? -before.unread : before.unread);
  }

  Future<void> respond(String id, {required bool accept}) async {
    final before = find(id);
    await _change(
      id,
      (t) => accept ? t.copyWith(requestState: 'accepted', requestIncoming: false, unread: 0) : null,
      (m) => m.respondDmRequest(pb.RespondDmRequestRequest(threadId: id, accept: accept)),
    );
    if (before != null && !before.muted) _count(-before.unread);
  }

  Future<void> leave(String id) => _change(id, (_) => null, (m) => m.leaveThread(pb.LeaveThreadRequest(threadId: id)));

  /// The DM with someone, made if there is none yet. Returns its id.
  Future<String> openDm(String username) async {
    try {
      return (await ref.read(apiClientProvider).messaging.getOrCreateDm(pb.GetOrCreateDmRequest(username: username))).threadId;
    } catch (error) {
      throw ApiFailure.from(error);
    }
  }
}

/// Keeps one row of the list current by itself while it is on screen, ahead of the list being read again. The hub also
/// sends typing only to those listening to that very chat.
final threadRowProvider = Provider.autoDispose.family<void, String>((ref, id) {
  final me = ref.watch(viewerIdProvider);
  final live = ref.watch(realtimeClientProvider).subscribe(threadTopic(id)).listen((message) {
    final threads = ref.read(threadsProvider.notifier);
    switch (message.event) {
      case 'message.sent':
        final sent = ChatMessage.fromLive(message.payload, (_) => null);
        if (sent != null) threads.received(id, sent, visible: ref.read(visibleChatProvider).thread == id);
      case 'delivered':
        final at = message.payload['at'];
        if (message.payload['user_id'] != me && at is String) threads.put(id, (t) => t.isDm ? t.copyWith(otherDeliveredAt: parseTime(at)) : t);
      case 'read':
        final thread = threads.find(id);
        if (thread != null && thread.lastSenderIsMe && tickOf(thread) != Tick.seen) threads.refreshSoon();
    }
  });
  ref.onDispose(live.cancel);
});

/// How far this person's own last message got, for its row; null when the last message is someone else's.
Tick? tickOf(ChatThread thread) => !thread.lastSenderIsMe || thread.lastMessageAt == null
    ? null
    : (thread.isDm ? tickFor(thread.lastMessageAt!, delivered: thread.otherDeliveredAt, read: thread.otherReadAt) : Tick.sent);
