import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/realtime/realtime_client.dart';
import 'package:skilient/providers.dart';

/// Who is typing in a chat, by user id. Each goes 5 seconds after their last signal, or when their message arrives.
final typingProvider = NotifierProvider.autoDispose.family<Typing, Set<String>, String>(Typing.new);

class Typing extends Notifier<Set<String>> {
  Typing(this.threadId);

  final String threadId;
  static const shownFor = Duration(seconds: 5);

  final _timers = <String, Timer>{};

  @override
  Set<String> build() {
    final me = ref.watch(viewerIdProvider);
    final live = ref.watch(realtimeClientProvider).subscribe(threadTopic(threadId)).listen((message) {
      switch (message) {
        case RealtimeMessage(event: 'typing', payload: {'user_id': final String who}) when who != me:
          _timers[who]?.cancel();
          _timers[who] = Timer(shownFor, () => _stopped(who));
          if (!state.contains(who)) state = {...state, who};
        case RealtimeMessage(event: 'message.sent', :final payload):
          final who = payload['sender_id'];
          // One too long to come with its sender: whoever it was, they stopped.
          who is String ? _stopped(who) : [...state].forEach(_stopped);
      }
    });
    ref.onDispose(() {
      live.cancel();
      for (final timer in _timers.values) {
        timer.cancel();
      }
      _timers.clear();
    });
    return const {};
  }

  void _stopped(String who) {
    _timers.remove(who)?.cancel();
    if (state.contains(who)) state = {...state}..remove(who);
  }
}

/// Whether someone is online, asked for again every 30 seconds while something on screen shows it.
final presenceOfProvider = Provider.autoDispose.family<Presence?, String>((ref, userId) {
  ref.watch(_shownProvider(userId));
  return ref.watch(_presenceProvider.select((known) => known[userId]));
});

final _shownProvider = Provider.autoDispose.family<void, String>((ref, userId) => ref.onDispose(ref.watch(_presenceProvider.notifier).show(userId)));

final _presenceProvider = NotifierProvider<_PresenceBook, Map<String, Presence>>(_PresenceBook.new);

class _PresenceBook extends Notifier<Map<String, Presence>> {
  static const _askEvery = Duration(seconds: 30);

  final _shown = <String>{};
  final _new = <String>{};
  Timer? _timer;

  @override
  Map<String, Presence> build() {
    ref.watch(viewerIdProvider);
    final realtime = ref.watch(realtimeClientProvider);
    final answers = realtime.presence.listen((users) {
      final changed = {
        for (final MapEntry(key: id, value: now) in users.entries)
          if (!_same(state[id], now)) id: now,
      };
      if (changed.isNotEmpty) state = {...state, ...changed};
    });
    final statuses = realtime.statuses.listen((status) {
      if (status == RealtimeStatus.online) _ask(_shown);
      // What was true before the connection went says nothing now.
      if (status == RealtimeStatus.offline && state.isNotEmpty) state = const {};
    });
    ref.onDispose(() {
      answers.cancel();
      statuses.cancel();
      _timer?.cancel();
      _timer = null;
    });
    if (_shown.isNotEmpty) _start();
    return const {};
  }

  static bool _same(Presence? a, Presence b) => a != null && a.online == b.online && a.lastActiveAt == b.lastActiveAt;

  /// Asks about [userId] until the returned function is called. A screenful asked for in one frame goes in one frame.
  VoidCallback show(String userId) {
    final ref = this.ref;
    _shown.add(userId);
    if (_new.isEmpty) {
      scheduleMicrotask(() {
        final asked = {..._new};
        _new.clear();
        if (ref.mounted) _ask(asked);
      });
    }
    _new.add(userId);
    _start();
    return () {
      _shown.remove(userId);
      if (_shown.isEmpty) {
        _timer?.cancel();
        _timer = null;
      }
    };
  }

  void _start() => _timer ??= Timer.periodic(_askEvery, (_) => _ask(_shown));

  void _ask(Set<String> users) {
    if (users.isNotEmpty) ref.read(realtimeClientProvider).requestPresence({...users});
  }
}
