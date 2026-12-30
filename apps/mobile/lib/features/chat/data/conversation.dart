import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/realtime/realtime_client.dart';
import 'package:skilient/features/chat/data/chat_api.dart';
import 'package:skilient/features/chat/data/message_log.dart';
import 'package:skilient/features/chat/data/models.dart';
import 'package:skilient/features/chat/data/outbox.dart';
import 'package:skilient/features/chat/data/rules.dart';
import 'package:skilient/features/chat/data/threads.dart';
import 'package:skilient/gen/skilient/messaging/v1/messaging.connect.client.dart';
import 'package:skilient/gen/skilient/messaging/v1/messaging.pb.dart' as pb;
import 'package:skilient/providers.dart';
import 'package:skilient/shared/time.dart';
import 'package:uuid/uuid.dart';

enum Filling { loading, failed }

@immutable
class ConversationState {
  const ConversationState({
    this.thread,
    this.people = const {},
    this.log = const MessageLog(),
    this.pins = const [],
    this.canPin = false,
    this.loaded = false,
    this.error,
    this.gone = false,
    this.unread = 0,
    this.unreadFrom,
    this.filling = const {},
  });

  /// Null until the chat is known.
  final ChatThread? thread;
  final Map<String, ChatPerson> people;
  final MessageLog log;
  final List<ChatPin> pins;
  final bool canPin;

  /// The newest messages have been read at least once.
  final bool loaded;

  /// Why the first read failed.
  final Object? error;

  /// The chat isn't this person's to open: they left it, it closed, or one of the two blocked the other.
  final bool gone;

  /// How many messages were new when the chat opened, and the first of them once it is held.
  final int unread;
  final String? unreadFrom;

  /// Reads of older messages that are out or failed: a hole's by the message before it, [older] at the very top.
  final Map<String, Filling> filling;

  static const older = '';

  /// A DM whose other member deleted their account: only this person is left in it.
  bool get partnerGone => thread != null && thread!.isDm && (thread!.otherId.isEmpty || (people.isNotEmpty && people.values.every((p) => p.isMe)));

  ConversationState copyWith({
    ChatThread? thread,
    Map<String, ChatPerson>? people,
    MessageLog? log,
    List<ChatPin>? pins,
    bool? canPin,
    bool? loaded,
    Object? Function()? error,
    bool? gone,
    int? unread,
    String? Function()? unreadFrom,
    Map<String, Filling>? filling,
  }) => ConversationState(
    thread: thread ?? this.thread,
    people: people ?? this.people,
    log: log ?? this.log,
    pins: pins ?? this.pins,
    canPin: canPin ?? this.canPin,
    loaded: loaded ?? this.loaded,
    error: error == null ? this.error : error(),
    gone: gone ?? this.gone,
    unread: unread ?? this.unread,
    unreadFrom: unreadFrom == null ? this.unreadFrom : unreadFrom(),
    filling: filling ?? this.filling,
  );
}

/// The chats opened lately, so that opening one again shows it at once.
class ConversationMemory {
  static const _chats = 20, _messages = 100;
  final _kept = <String, ConversationState>{};

  ConversationState? operator [](String id) => _kept[id];

  void keep(String id, ConversationState state) {
    _kept.remove(id);
    if (state.gone) return;
    if (_kept.length >= _chats) _kept.remove(_kept.keys.first);
    _kept[id] = state;
  }

  /// As it is when opened again: the newest messages, with nothing marked as new.
  ConversationState? reopen(String id) {
    final state = _kept[id];
    return state?.copyWith(log: state.log.newest(_messages), unread: 0, unreadFrom: () => null, filling: const {}, error: () => null);
  }
}

final conversationMemoryProvider = Provider<ConversationMemory>((ref) {
  ref.watch(viewerIdProvider);
  return ConversationMemory();
});

/// One open chat: its messages as they are read and as they arrive, and what this person does to them.
final conversationProvider = NotifierProvider.autoDispose.family<Conversation, ConversationState, String>(Conversation.new);

class Conversation extends Notifier<ConversationState> {
  Conversation(this.threadId);

  final String threadId;

  static const pageSize = 50, bigPage = 100;

  /// How far back a jump looks for a message whose time isn't known.
  static const _pagesBack = 10;

  /// How often the others are told this person is typing, at most.
  static const typingEvery = Duration(seconds: 2);

  late String _me;
  final _timers = <String, Timer>{};
  final _reactionsOf = <String>{}, _reacting = <String>{};

  /// Nothing can have been missed since the newest message held.
  bool _joined = false;
  bool _reading = false, _readAgain = false;
  DateTime? _peopleRead;

  /// On screen, with the app in front.
  bool _visible = false;

  /// The newest message is in view, so what is far above can be dropped and read again later.
  bool _atNewest = true;

  /// There may be something the server doesn't know this person has read.
  bool _unmarked = true;

  @override
  ConversationState build() {
    final ref = this.ref;
    _peopleRead = null;
    _me = ref.watch(viewerIdProvider) ?? '';
    final memory = ref.watch(conversationMemoryProvider);
    final realtime = ref.watch(realtimeClientProvider);
    final subscriptions = <StreamSubscription<Object?>>[
      realtime.subscribe(threadTopic(threadId)).listen(_receive),
      realtime.statuses.listen((status) {
        if (status != RealtimeStatus.online) _joined = false;
      }),
      ref.read(outboxProvider.notifier).sent.listen((sent) {
        if (sent.outgoing.threadId == threadId) _add(sent.message);
      }),
    ];
    ref.onDispose(() {
      for (final subscription in subscriptions) {
        subscription.cancel();
      }
      for (final timer in _timers.values) {
        timer.cancel();
      }
      _timers.clear();
    });
    ref.listen(outboxProvider, (before, now) {
      // Refused for what the chat has become (closed, read-only, left): see what it is now.
      int refused(List<Outgoing>? messages) => (messages ?? const []).where((m) => m.threadId == threadId && m.problem != null).length;
      if (refused(now) > refused(before)) unawaited(_read());
    });
    scheduleMicrotask(() => ref.mounted ? _read() : null);
    return memory.reopen(threadId) ?? ConversationState(thread: ref.read(threadsProvider.notifier).find(threadId));
  }

  void _set(ConversationState next) {
    state = next;
    ref.read(conversationMemoryProvider).keep(threadId, next);
  }

  void _after(String what, Duration delay, void Function() then) {
    _timers[what]?.cancel();
    _timers[what] = Timer(delay, () {
      _timers.remove(what);
      then();
    });
  }

  // ---- Reading ----

  /// Reads the chat and its newest messages: when it opens, and after every (re)connection, because nothing that was
  /// sent meanwhile comes again by itself.
  Future<void> _read() async {
    final ref = this.ref;
    if (_reading) {
      _readAgain = true;
      return;
    }
    _reading = true;
    try {
      do {
        _readAgain = false;
        await _readOnce(ref);
      } while (ref.mounted && _readAgain);
    } finally {
      _reading = false;
    }
  }

  Future<void> _readOnce(Ref ref) async {
    final api = ref.read(chatApiProvider);
    final page = api.page(threadId, limit: pageSize);
    // Opening reads twice, before and after the chat goes live; who is in it is the same both times.
    final justNow = _peopleRead != null && DateTime.now().difference(_peopleRead!) < const Duration(minutes: 1);
    final people = justNow ? null : api.people(threadId);
    // Each is awaited below, unless one before it fails.
    people?.ignore();
    page.ignore();
    try {
      final found = await api.thread(threadId);
      final messages = await page;
      if (!ref.mounted) return;
      var log = state.log.withPage(_mine(messages, live: false), full: messages.length >= pageSize);
      // Older pages may have changed while this phone wasn't listening: read again when someone scrolls there.
      if (_atNewest) log = log.newest(pageSize);
      final unread = found.thread.unread;
      _joined = !_readAgain;
      _set(
        state.copyWith(
          thread: found.thread,
          canPin: found.canPin,
          log: log,
          loaded: true,
          gone: false,
          error: () => null,
          unread: unread > 0 ? unread : null,
          unreadFrom: unread > 0 ? () => firstUnread(log, unread: unread, me: _me) : null,
        ),
      );
      if (unread > 0) _unmarked = true;
      _mark();
    } catch (error) {
      if (!ref.mounted) return;
      final failure = ApiFailure.from(error);
      if (failure.reason == 'not_in_chat') {
        _set(ConversationState(thread: state.thread, gone: true));
        ref.read(threadsProvider.notifier).refreshSoon();
      } else if (!state.loaded) {
        _set(state.copyWith(error: () => failure));
      }
      return;
    }
    if (people != null) await _readPeople(ref, people);
    if (ref.mounted && !(state.thread?.isDm ?? true)) await _readPins();
  }

  Future<void> _readPeople(Ref ref, Future<List<ChatPerson>> asked) async {
    try {
      final people = await asked;
      if (!ref.mounted) return;
      _peopleRead = DateTime.now();
      _set(state.copyWith(people: {for (final p in people) p.userId: p}));
    } on Object {
      // Names fill in with the next read.
    }
  }

  Future<void> _readPins() async {
    final ref = this.ref;
    try {
      final pins = await ref.read(chatApiProvider).pins(threadId);
      if (!ref.mounted) return;
      final ids = {for (final p in pins) p.messageId};
      _set(state.copyWith(pins: pins, log: state.log.updateAll((m) => m.pinned == ids.contains(m.id) ? m : m.copyWith(pinned: !m.pinned))));
    } on Object {
      // The old ones stay.
    }
  }

  /// Gives this person's own messages the bubbles they were written in, when their replies haven't come yet.
  List<ChatMessage> _mine(List<ChatMessage> messages, {required bool live}) => [
    for (final m in messages)
      if (m.senderId != _me || m.deleted || state.log.contains(m.id))
        m
      else
        switch (ref.read(outboxProvider.notifier).claim(threadId, m, live: live)) {
          final String bubble => m.copyWith(localId: bubble),
          null => m,
        },
  ];

  /// Tries the first read again.
  void retry() {
    _set(state.copyWith(error: () => null));
    unawaited(_read());
  }

  Future<void> loadOlder() => _fill(ConversationState.older, () async {
    final oldest = state.log.messages.firstOrNull;
    if (oldest == null || !state.log.hasOlder) return;
    await _page(before: MessageLog.before(oldest), limit: pageSize);
    _findUnread();
  });

  /// Reads what may be missing after [after], from the side the reader comes from.
  Future<void> fillGap(ChatMessage after, {required bool fromOlder}) => _fill(after.id, () async {
    final next = state.log.messages.elementAtOrNull(state.log.indexOf(after.id) + 1);
    if (next == null || !state.log.gaps.contains(after.id)) return;
    fromOlder ? await _pageAfter(after, next) : await _page(before: MessageLog.before(next), limit: bigPage);
  });

  /// One read at a time for each place, and what became of it.
  Future<void> _fill(String place, Future<void> Function() read) async {
    final ref = this.ref;
    if (state.filling[place] == Filling.loading) return;
    void show(Filling? now) => _set(state.copyWith(filling: {for (final MapEntry(:key, :value) in state.filling.entries) if (key != place) key: value, place: ?now}));
    show(Filling.loading);
    try {
      await read();
      if (ref.mounted) show(null);
    } on Object {
      if (ref.mounted) show(Filling.failed);
    }
  }

  Future<List<ChatMessage>> _page({required DateTime before, required int limit}) async {
    final ref = this.ref;
    final messages = await ref.read(chatApiProvider).page(threadId, before: before, limit: limit);
    if (ref.mounted) _set(state.copyWith(log: state.log.withPage(_mine(messages, live: false), before: before, full: messages.length >= limit)));
    return messages;
  }

  /// Messaging only pages backwards, so what follows a message is found by asking for what came before a moment a
  /// little later. The moment is a guess from how busy the chat was: too far and the page starts after [after], too
  /// near and it holds nothing new.
  Future<void> _pageAfter(ChatMessage after, ChatMessage next) async {
    final ref = this.ref;
    final log = state.log;
    final at = log.indexOf(after.id), from = max(0, at - bigPage ~/ 2);
    final busy = at > from ? after.createdAt.difference(log.messages[from].createdAt) * ((bigPage ~/ 2) / (at - from)) : const Duration(hours: 1);
    var ahead = Duration(microseconds: busy.inMicroseconds.clamp(const Duration(seconds: 1).inMicroseconds, const Duration(days: 60).inMicroseconds));
    for (var tries = 0; ; tries++) {
      final reachesNext = !after.createdAt.add(ahead).isBefore(next.createdAt);
      final before = reachesNext ? MessageLog.before(next) : after.createdAt.add(ahead);
      final page = await ref.read(chatApiProvider).page(threadId, before: before, limit: bigPage);
      if (!ref.mounted) return;
      final oldest = page.lastOrNull;
      final overshot = page.length >= bigPage && oldest != null && oldest.createdAt.isAfter(after.createdAt);
      final nothingNew = !reachesNext && page.every((m) => state.log.contains(m.id));
      if (tries < 8 && overshot) {
        ahead = ahead ~/ 4;
      } else if (tries < 8 && nothingNew) {
        ahead *= 6;
      } else {
        _set(state.copyWith(log: state.log.withPage(_mine(page, live: false), before: before, full: page.length >= bigPage)));
        return;
      }
    }
  }

  /// Makes sure a message is held, reading back to it if need be. False when it isn't there any more.
  Future<bool> find(String id, {DateTime? at}) async {
    final ref = this.ref;
    if (state.log.contains(id)) return true;
    // The reader is on their way there: a catch-up meanwhile mustn't drop what this reads.
    _atNewest = false;
    final sent = at ?? ChatMessage.timeOfId(id);
    if (sent != null) await _page(before: sent.add(const Duration(milliseconds: 1)), limit: pageSize);
    for (var i = 0; sent == null && i < _pagesBack && ref.mounted && !state.log.contains(id); i++) {
      // It may be in a hole: those come first, the newest before the others.
      final hole = state.log.messages.lastIndexWhere((m) => state.log.gaps.contains(m.id));
      final next = hole >= 0 ? state.log.messages[hole + 1] : (state.log.hasOlder ? state.log.messages.firstOrNull : null);
      if (next == null) break;
      await _page(before: MessageLog.before(next), limit: bigPage);
    }
    return ref.mounted && state.log.contains(id);
  }

  /// The first message that was new when the chat opened, reading back to it if need be.
  Future<String?> findFirstUnread() async {
    final ref = this.ref;
    _atNewest = false;
    for (var i = 0; i < _pagesBack && ref.mounted && state.unreadFrom == null && state.unread > 0 && state.log.hasOlder; i++) {
      final oldest = state.log.messages.firstOrNull;
      if (oldest == null) break;
      await _page(before: MessageLog.before(oldest), limit: bigPage);
      _findUnread();
    }
    return ref.mounted ? state.unreadFrom : null;
  }

  void _findUnread() {
    if (state.unread > 0 && state.unreadFrom == null) _set(state.copyWith(unreadFrom: () => firstUnread(state.log, unread: state.unread, me: _me)));
  }

  /// One message as it is now: a change that was too long to come live.
  Future<void> _reread(String id) async {
    final held = state.log[id];
    if (held == null) return;
    try {
      await _page(before: MessageLog.before(held), limit: 1);
    } on Object {
      // The next read brings it.
    }
  }

  // ---- What arrives ----

  void _receive(RealtimeMessage message) {
    final payload = message.payload;
    final id = switch (payload['id'] ?? payload['message_id']) {
      final String id => id,
      _ => '',
    };
    switch (message.event) {
      case RealtimeMessage.subscribed:
        _joined = false;
        unawaited(_read());
      case 'message.sent':
        final sent = ChatMessage.fromLive(payload, (id) => state.log[id]);
        if (sent == null) return unawaited(_read());
        _add(_mine([sent], live: true).single);
        if (sent.senderId != _me) {
          _unmarked = true;
          _after('mark', const Duration(milliseconds: 300), _mark);
          if (!state.people.containsKey(sent.senderId) && state.loaded) _after('people', const Duration(seconds: 1), () => unawaited(_readPeople(ref, ref.read(chatApiProvider).people(threadId))));
        }
        // Content reads the page behind a link after the message is sent.
        if (sent.body.contains('://')) _after('link', const Duration(seconds: 4), () => unawaited(_reread(sent.id)));
      case 'message.edited':
        payload['body'] is String ? _edited(id, payload['body']! as String) : unawaited(_reread(id));
      case 'message.deleted':
        _deleted(id);
      case 'message.removed':
        _set(state.copyWith(log: state.log.without(id)));
      case 'reaction.changed':
        _reactionsOf.add(id);
        _after('reactions', const Duration(milliseconds: 150), () => unawaited(_readReactions()));
      case 'pins.changed':
        unawaited(_readPins());
      case 'read':
        unawaited(_readReceipt());
      case 'delivered':
        // The hub sends this person's own mark back to them too.
        final at = payload['at'];
        if (payload['user_id'] != _me && at is String && (state.thread?.isDm ?? false)) _set(state.copyWith(thread: state.thread!.copyWith(otherDeliveredAt: parseTime(at))));
      case 'request.accepted':
        final thread = state.thread;
        if (thread != null) _set(state.copyWith(thread: thread.copyWith(requestState: 'accepted', requestIncoming: false)));
    }
  }

  void _add(ChatMessage message) => _set(state.copyWith(log: state.log.withLive(message, joined: _joined || !state.loaded)));

  void _edited(String id, String body) => _set(
    state.copyWith(
      log: state.log.update(id, (m) => m.copyWith(body: body, edited: true, link: m.link != null && !body.contains(m.link!.url) ? () => null : null)),
    ),
  );

  void _deleted(String id) => _set(
    state.copyWith(
      log: state.log.update(id, (m) => m.blanked()).updateAll(
        (m) => m.replyTo?.id == id ? m.copyWith(replyTo: ReplyTo(id: id, senderId: m.replyTo!.senderId, excerpt: ChatMessage.deletedExcerpt)) : m,
      ),
      pins: [for (final p in state.pins) if (p.messageId != id) p],
    ),
  );

  Future<void> _readReactions() async {
    final ref = this.ref;
    // One this person is changing right now is read once that is done.
    final ids = _reactionsOf.where((id) => state.log.contains(id) && !_reacting.contains(id)).take(100).toList();
    _reactionsOf.clear();
    if (ids.isEmpty) return;
    try {
      final now = await ref.read(chatApiProvider).reactions(ids);
      if (!ref.mounted) return;
      _set(state.copyWith(log: state.log.updateAll((m) => ids.contains(m.id) && !_reacting.contains(m.id) ? m.copyWith(reactions: now[m.id] ?? const []) : m)));
    } on Object {
      // The next change, or the next read, brings them.
    }
  }

  Future<void> _readReceipt() async {
    final ref = this.ref;
    final thread = state.thread;
    final mine = state.log.messages.where((m) => m.senderId == _me && !m.deleted).lastOrNull;
    // The signal doesn't say who read: with nothing of this person's left to be seen, it says nothing new.
    if (thread == null || !thread.isDm || mine == null || tickFor(mine.createdAt, read: thread.otherReadAt) == Tick.seen) return;
    try {
      final at = await ref.read(chatApiProvider).readAt(threadId);
      if (ref.mounted && at != null) _set(state.copyWith(thread: state.thread!.copyWith(otherReadAt: at)));
    } on Object {
      // Shown as delivered until the next one.
    }
  }

  // ---- What this person sees and does ----

  void setVisible(bool visible) {
    _visible = visible;
    if (visible) _mark();
  }

  void setAtNewest(bool atNewest) => _atNewest = atNewest;

  /// Tells the server what has been seen. Whether the other person learns of it follows both people's read-receipt
  /// setting, which messaging applies. A request says nothing to its sender until it is accepted.
  void _mark() {
    final thread = state.thread;
    if (!_visible || !_unmarked || !state.loaded || state.gone || thread == null || thread.requestIncoming) return;
    _unmarked = false;
    ref.read(threadsProvider.notifier).read(threadId);
    final messaging = ref.read(apiClientProvider).messaging;
    Future<void> send() async {
      try {
        // Reading implies delivery, but with receipts off nobody is told of the reading.
        if (thread.isDm) await messaging.markThreadDelivered(pb.MarkThreadDeliveredRequest(threadId: threadId));
        await messaging.markThreadRead(pb.MarkThreadReadRequest(threadId: threadId));
      } on Object {
        _unmarked = true;
      }
    }

    unawaited(send());
  }

  /// Someone wrote something new here.
  void typed() {
    if (_timers.containsKey('typing') || (state.thread?.requestOutgoing ?? false)) return;
    ref.read(realtimeClientProvider).typing(threadId);
    _after('typing', typingEvery, () {});
  }

  void send(String body, {ReplyTo? replyTo, ChatImage? image, Uint8List? photo}) {
    _timers.remove('typing')?.cancel();
    final message = Outgoing(
      id: const Uuid().v4(),
      threadId: threadId,
      body: body.trim(),
      writtenAt: DateTime.now(),
      image: image,
      replyTo: replyTo,
      after: state.log.messages.lastOrNull?.createdAt,
    );
    if (state.unread > 0) _set(state.copyWith(unread: 0, unreadFrom: () => null));
    unawaited(ref.read(outboxProvider.notifier).add(message, photo: photo));
  }

  Future<void> _optimistic(String id, ChatMessage Function(ChatMessage message) change, Future<void> Function(MessagingServiceClient messaging) call) async {
    final ref = this.ref;
    final before = state.log[id];
    if (before == null) return;
    _set(state.copyWith(log: state.log.update(id, change)));
    try {
      await call(ref.read(apiClientProvider).messaging);
    } catch (error) {
      if (ref.mounted) _set(state.copyWith(log: state.log.update(id, (_) => before)));
      throw ApiFailure.from(error);
    }
  }

  Future<void> edit(String id, String body) => _optimistic(id, (m) => m.copyWith(body: body.trim(), edited: true), (m) => m.editMessage(pb.EditMessageRequest(messageId: id, body: body.trim())));

  Future<void> delete(String id) async {
    final ref = this.ref;
    await _optimistic(id, (m) => m.blanked(), (m) => m.deleteMessage(pb.DeleteMessageRequest(messageId: id)));
    if (ref.mounted) _deleted(id);
  }

  Future<void> toggleReaction(String id, String emoji) async {
    final ref = this.ref;
    if (!_reacting.add(id)) return;
    try {
      await _optimistic(id, (m) => m.copyWith(reactions: react(m.reactions, emoji)), (m) => m.toggleReaction(pb.ToggleReactionRequest(messageId: id, emoji: emoji)));
    } finally {
      _reacting.remove(id);
      // Others may have reacted meanwhile.
      if (ref.mounted) {
        _reactionsOf.add(id);
        _after('reactions', const Duration(milliseconds: 150), () => unawaited(_readReactions()));
      }
    }
  }

  Future<void> pin(String id, bool on) async {
    final ref = this.ref;
    await _optimistic(id, (m) => m.copyWith(pinned: on), (m) => m.pinMessage(pb.PinMessageRequest(messageId: id, pin: on)));
    if (ref.mounted) await _readPins();
  }

  Future<void> mute(int hours) async {
    final ref = this.ref;
    await ref.read(threadsProvider.notifier).mute(threadId, hours);
    if (ref.mounted && state.thread != null) _set(state.copyWith(thread: state.thread!.copyWith(muted: hours > 0)));
  }

  Future<void> respond({required bool accept}) async {
    final ref = this.ref;
    await ref.read(threadsProvider.notifier).respond(threadId, accept: accept);
    if (!ref.mounted || !accept) return;
    _set(state.copyWith(thread: state.thread!.copyWith(requestState: 'accepted', requestIncoming: false)));
    _unmarked = true;
    _mark();
  }
}
