import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:skilient/features/chat/data/models.dart';

/// The messages of one chat held in memory, oldest first, and where some may be missing between them.
///
/// Messaging pages backwards from a time, and nothing is replayed after a lost connection. So what is held can have
/// holes: each is remembered here by the message before it, shown in the conversation, and filled from there.
@immutable
class MessageLog {
  const MessageLog({this.messages = const [], this.gaps = const {}, this.hasOlder = true});

  final List<ChatMessage> messages;

  /// Ids of the messages after which some may be missing.
  final Set<String> gaps;

  /// There may be messages before the first one held.
  final bool hasOlder;

  static int _order(ChatMessage a, ChatMessage b) {
    final byTime = a.createdAt.compareTo(b.createdAt);
    return byTime != 0 ? byTime : a.id.compareTo(b.id);
  }

  int indexOf(String id) => messages.lastIndexWhere((m) => m.id == id);
  bool contains(String id) => indexOf(id) >= 0;

  ChatMessage? operator [](String id) {
    final i = indexOf(id);
    return i < 0 ? null : messages[i];
  }

  /// The `before` that asks for everything older than [message]. Times come in milliseconds while the database keeps
  /// finer ones, so this includes [message]'s own millisecond: a second message in it would be lost otherwise.
  static DateTime before(ChatMessage message) => message.createdAt.add(const Duration(milliseconds: 1));

  /// Adds a page: the newest messages older than [before] (null: the newest of all), in any order. [full] when the
  /// page came back full, so older ones may follow it.
  MessageLog withPage(Iterable<ChatMessage> page, {DateTime? before, required bool full}) {
    final incoming = [...page]..sort(_order);
    if (incoming.isEmpty) {
      // Nothing is older than [before].
      if (before == null) return MessageLog(messages: messages, hasOlder: false);
      final kept = [for (final m in messages) if (!m.createdAt.isBefore(before)) m];
      return MessageLog(messages: kept, gaps: {for (final m in kept) if (this.gaps.contains(m.id)) m.id}, hasOlder: false);
    }
    final first = incoming.first, last = incoming.last;
    final held = {for (final m in messages) m.id: m};
    final ids = {for (final m in incoming) m.id};
    final merged = [
      for (final m in messages)
        // One that should be in this page and isn't was taken back (an undone share).
        if (!ids.contains(m.id) && !(m.createdAt.isAfter(first.createdAt) && m.createdAt.isBefore(last.createdAt)) && (full || !m.createdAt.isBefore(first.createdAt))) m,
      for (final m in incoming) _over(held[m.id], m),
    ]..sort(_order);
    final firstAt = merged.indexWhere((m) => m.id == first.id), lastAt = merged.indexWhere((m) => m.id == last.id);

    final gaps = {
      for (final (i, m) in merged.indexed)
        // From the page's first message up to [before], everything is now known.
        if (this.gaps.contains(m.id) && (i < firstAt || (before != null && !m.createdAt.isBefore(before)))) m.id,
    };
    if (full && firstAt > 0 && !held.containsKey(first.id)) gaps.add(merged[firstAt - 1].id);
    if (before != null && lastAt + 1 < merged.length && !before.isAfter(merged[lastAt + 1].createdAt)) {
      final joined = held.containsKey(last.id) && !this.gaps.contains(last.id);
      if (!joined) gaps.add(last.id);
    }
    return MessageLog(messages: merged, gaps: gaps, hasOlder: full && (held.containsKey(first.id) || firstAt > 0 ? hasOlder : true));
  }

  /// Adds a message that arrived live. [joined] when nothing can have been missed since the newest one held.
  MessageLog withLive(ChatMessage message, {required bool joined}) {
    final at = indexOf(message.id);
    if (at >= 0) return MessageLog(messages: [...messages]..[at] = _over(messages[at], message), gaps: gaps, hasOlder: hasOlder);
    final newest = messages.lastOrNull;
    return MessageLog(
      messages: [...messages, message]..sort(_order),
      gaps: joined || newest == null || _order(newest, message) > 0 ? gaps : {...gaps, newest.id},
      hasOlder: hasOlder,
    );
  }

  /// What only this phone knows about a message outlives a fresh copy of it.
  static ChatMessage _over(ChatMessage? held, ChatMessage fresh) {
    if (held == null) return fresh;
    final file = held.image?.file;
    return fresh.copyWith(
      localId: held.localId,
      image: file == null || fresh.image == null || fresh.image!.file != null
          ? null
          : () => ChatImage(path: fresh.image!.path, width: fresh.image!.width, height: fresh.image!.height, file: file),
    );
  }

  MessageLog update(String id, ChatMessage Function(ChatMessage message) change) {
    final at = indexOf(id);
    return at < 0 ? this : MessageLog(messages: [...messages]..[at] = change(messages[at]), gaps: gaps, hasOlder: hasOlder);
  }

  MessageLog updateAll(ChatMessage Function(ChatMessage message) change) => MessageLog(messages: [for (final m in messages) change(m)], gaps: gaps, hasOlder: hasOlder);

  MessageLog without(String id) {
    final at = indexOf(id);
    if (at < 0) return this;
    final gap = gaps.contains(id);
    return MessageLog(
      messages: [...messages]..removeAt(at),
      gaps: {for (final g in gaps) if (g != id) g, if (gap && at > 0) messages[at - 1].id},
      hasOlder: hasOlder || (gap && at == 0),
    );
  }

  /// Only the newest [count]: what is older is read again when someone scrolls to it.
  MessageLog newest(int count) {
    if (messages.length <= count) return this;
    final kept = messages.sublist(messages.length - max(count, 0));
    return MessageLog(messages: kept, gaps: {for (final m in kept) if (gaps.contains(m.id)) m.id});
  }
}
