import 'package:flutter/widgets.dart' show StringCharacters, immutable;
import 'package:skilient/core/realtime/realtime_client.dart';
import 'package:skilient/features/chat/data/message_log.dart';
import 'package:skilient/features/chat/data/models.dart';
import 'package:skilient/shared/time.dart';

/// The longest message messaging takes.
const longestMessage = 10000;

/// Chats one person can keep at the top.
const mostPinnedThreads = 3;

/// The reaction a double tap gives.
const heart = '❤️';

/// Offered first; the same six as on the web.
const quickReactions = ['👍', heart, '😂', '🎉', '😮', '🙏'];
const moreReactions = ['🔥', '🚀', '👏', '💯', '🙌', '🤩', '😭', '🤔', '👀', '🫡', '🤝', '⚡', '✅', '💡', '🎯', '🇵🇰', '💪', '✨'];

/// Where Unicode keeps its pictographs. Ranges, and not a regular expression with `\p{Extended_Pictographic}`: the
/// Dart tools disagree on whether that is one, and a phone that sided with the wrong one would fail on every reaction.
const _pictographs = [
  (0xA9, 0xA9), (0xAE, 0xAE), (0x203C, 0x203C), (0x2049, 0x2049), (0x2122, 0x2122), (0x2139, 0x2139), //
  (0x2194, 0x21AA), (0x231A, 0x23FF), (0x24C2, 0x24C2), (0x25AA, 0x25FE), (0x2600, 0x27BF), (0x2934, 0x2935),
  (0x2B05, 0x2B55), (0x3030, 0x3030), (0x303D, 0x303D), (0x3297, 0x3299), (0x1F000, 0x1F1E5), (0x1F200, 0x1FAFF),
];
bool _isPictograph(int rune) => _pictographs.any((range) => rune >= range.$1 && rune <= range.$2);
bool _isFlagLetter(int rune) => rune >= 0x1F1E6 && rune <= 0x1F1FF;

/// Messaging's own rule (services/messaging/src/domain/text.ts), which has the last word: one character that is a
/// pictograph or a flag.
bool isSingleEmoji(String text) =>
    text.isNotEmpty && text.length <= 16 && text.characters.length == 1 && (text.runes.any(_isPictograph) || text.runes.where(_isFlagLetter).length == 2);

/// The reactions after this person presses [emoji]: each person has one, and pressing it again takes it back.
List<ChatReaction> react(List<ChatReaction> before, String emoji) {
  final had = before.where((r) => r.mine).firstOrNull?.emoji;
  final counts = {for (final r in before) r.emoji: r.count - (r.mine ? 1 : 0)};
  if (had != emoji) counts[emoji] = (counts[emoji] ?? 0) + 1;
  return [
    for (final MapEntry(key: e, value: count) in counts.entries)
      if (count > 0) ChatReaction(e, count, mine: e == emoji && had != emoji),
  ]..sort((a, b) => b.count != a.count ? b.count - a.count : a.emoji.compareTo(b.emoji));
}

/// How far this person's own message got.
enum Tick { sending, failed, sent, delivered, seen }

Tick tickFor(DateTime sentAt, {DateTime? delivered, DateTime? read}) {
  if (read != null && !read.isBefore(sentAt)) return Tick.seen;
  if (delivered != null && !delivered.isBefore(sentAt)) return Tick.delivered;
  return Tick.sent;
}

/// "Online", "Active 5 min ago", or null when there is nothing to say (web's `presenceLabel`).
String? presenceLabel(Presence? presence, {DateTime? now}) {
  if (presence == null) return null;
  if (presence.online) return 'Online';
  final last = presence.lastActiveAt;
  if (last == null) return null;
  final away = (now ?? DateTime.now()).difference(last);
  if (away.inHours >= 24) return null;
  return away.inMinutes < 60 ? 'Active ${away.inMinutes < 1 ? 1 : away.inMinutes} min ago' : 'Active ${away.inHours}h ago';
}

/// "typing…" in a DM; names in a room. Null when nobody is.
String? typingLabel(Iterable<String> names, {required bool dm}) {
  final who = names.toList();
  if (who.isEmpty) return null;
  if (dm) return 'typing…';
  return switch (who) {
    [final one] => '$one is typing…',
    [final one, final two] => '$one and $two are typing…',
    _ => '${who.length} people are typing…',
  };
}

enum ThreadFilter {
  all('All', "You don't have any chats yet."),
  unread('Unread', "You're all caught up."),
  requests('Requests', 'No message requests.'),
  ventures('Ventures', 'No venture chats. You get one when you join a venture.'),
  events('Events', 'No event chats. You get one when you register for an event.'),
  societies('Societies', 'No society chats. You get one when you join a society.'),
  archived('Archived', 'No archived chats.');

  const ThreadFilter(this.label, this.empty);

  final String label, empty;

  bool shows(ChatThread t) {
    if (this == archived) return t.archived;
    if (t.archived) return false;
    if (this == requests) return t.requestIncoming;
    // A request lives in its own list until it is accepted.
    if (t.requestIncoming) return false;
    return switch (this) {
      unread => t.unread > 0,
      ventures => t.kind == ThreadKind.venture,
      events => t.kind == ThreadKind.event,
      societies => t.kind == ThreadKind.society,
      _ => true,
    };
  }
}

/// Pinned chats first, then the newest (messaging's order).
List<ChatThread> inOrder(Iterable<ChatThread> threads) {
  final never = DateTime.utc(1970);
  return [...threads]..sort((a, b) {
    if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
    if (a.pinned) return b.pinnedAt!.compareTo(a.pinnedAt!);
    return (b.lastMessageAt ?? never).compareTo(a.lastMessageAt ?? never);
  });
}

/// The oldest of the [unread] newest messages from other people; null when they aren't all held.
String? firstUnread(MessageLog log, {required int unread, required String me}) {
  if (unread <= 0) return null;
  var left = unread;
  for (final m in log.messages.reversed) {
    if (m.senderId == me || m.deleted) continue;
    if (--left == 0) return m.id;
    // Past a hole nothing can be counted.
    if (log.gaps.contains(m.id)) return null;
  }
  return null;
}

/// One line of a conversation, ready to draw.
sealed class ChatRow {
  const ChatRow();

  /// Stays the same while the row does, so the list can keep its place and its state.
  String get key;
}

@immutable
class DayRow extends ChatRow {
  const DayRow(this.day, this.label);

  final String day, label;

  @override
  String get key => 'day-$day';
}

class UnreadRow extends ChatRow {
  const UnreadRow(this.count);

  final int count;

  @override
  String get key => 'unread';
}

/// Messages may be missing here.
class GapRow extends ChatRow {
  const GapRow(this.after);

  /// The message before the hole.
  final ChatMessage after;

  @override
  String get key => 'gap-${after.id}';
}

class MessageRow extends ChatRow {
  const MessageRow(this.message, {required this.mine, required this.first, required this.last, this.outgoing});

  /// For one on its way, a message made from it.
  final ChatMessage message;
  final Outgoing? outgoing;
  final bool mine;

  /// The first or last of a run by one person.
  final bool first, last;

  @override
  String get key => message.key;
}

/// Puts days, the unread line and holes between the messages, and joins each person's runs. Oldest first; what is on
/// its way comes last, in the order it was written.
List<ChatRow> chatRows(MessageLog log, Iterable<Outgoing> outgoing, {required String me, String? unreadFrom, int unread = 0, DateTime? now}) {
  final all = <(ChatMessage, Outgoing?)>[
    for (final m in log.messages) (m, null),
    for (final o in outgoing)
      if (o.arrivedAs == null || !log.contains(o.arrivedAs!))
        (ChatMessage(id: o.id, senderId: me, createdAt: o.writtenAt, body: o.body, image: o.image, replyTo: o.replyTo, localId: o.id), o),
  ];
  String dayOf(DateTime time) {
    final pkt = toPkt(time);
    return '${pkt.year}-${pkt.month}-${pkt.day}';
  }

  const pause = Duration(minutes: 10);
  final days = [for (final (m, _) in all) dayOf(m.createdAt)];
  // Where a run is cut even though the same person goes on.
  bool cut(int i) =>
      i == 0 ||
      days[i] != days[i - 1] ||
      all[i].$1.senderId != all[i - 1].$1.senderId ||
      all[i].$1.id == unreadFrom ||
      log.gaps.contains(all[i - 1].$1.id) ||
      all[i].$1.createdAt.difference(all[i - 1].$1.createdAt) > pause;

  final rows = <ChatRow>[];
  for (final (i, (message, out)) in all.indexed) {
    // An unsent message's day is the phone's, which can be behind the last one's: it never starts an earlier day.
    if (i == 0 || (days[i] != days[i - 1] && !(out != null && message.createdAt.isBefore(all[i - 1].$1.createdAt)))) rows.add(DayRow(days[i], dayHeading(message.createdAt, now: now)));
    if (message.id == unreadFrom) rows.add(UnreadRow(unread));
    rows.add(MessageRow(message, outgoing: out, mine: message.senderId == me, first: cut(i), last: i + 1 == all.length || cut(i + 1)));
    if (log.gaps.contains(message.id)) rows.add(GapRow(message));
  }
  return rows;
}
