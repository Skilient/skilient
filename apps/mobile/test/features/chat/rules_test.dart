import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/core/realtime/realtime_client.dart';
import 'package:skilient/features/chat/data/message_log.dart';
import 'package:skilient/features/chat/data/models.dart';
import 'package:skilient/features/chat/data/rules.dart';

import 'support.dart';

ChatMessage _m(int n, String sender, DateTime at, {bool deleted = false}) => ChatMessage(id: uid(n), senderId: sender, createdAt: at, body: '$n', deleted: deleted);

String _draw(ChatRow row) => switch (row) {
  DayRow(:final label) => '-- $label',
  UnreadRow(:final count) => '** $count new',
  GapRow() => '...',
  MessageRow(:final message, :final first, :final last, :final mine, :final outgoing) => '${first ? '[' : ' '}${mine ? 'me' : 'them'} ${message.body}${outgoing == null ? '' : ' (${outgoing.status.name})'}${last ? ']' : ''}',
};

void main() {
  test('one emoji is a reaction; words, two emoji and digits are not', () {
    for (final ok in [...quickReactions, ...moreReactions, '👨‍👩‍👧', '👍🏽', '🫶']) {
      expect(isSingleEmoji(ok), isTrue, reason: ok);
    }
    for (final no in ['', 'a', '7', '👍👍', '👍 ', 'ok👍', ':)', '؟']) {
      expect(isSingleEmoji(no), isFalse, reason: no);
    }
    expect({...quickReactions, ...moreReactions}, hasLength(24));
  });

  test('each person has one reaction: a second switches it, and the same one takes it back', () {
    const others = [ChatReaction('👍', 2)];
    final one = react(others, '🎉');
    expect(one, const [ChatReaction('👍', 2), ChatReaction('🎉', 1, mine: true)]);
    final switched = react(one, '👍');
    expect(switched, const [ChatReaction('👍', 3, mine: true)]);
    expect(react(switched, '👍'), others);
  });

  test('ticks follow the other person: delivered, then seen', () {
    final sent = DateTime.utc(2026, 1, 1, 12);
    final later = sent.add(const Duration(seconds: 5)), earlier = sent.subtract(const Duration(seconds: 5));
    expect(tickFor(sent), Tick.sent);
    expect(tickFor(sent, delivered: earlier, read: earlier), Tick.sent);
    expect(tickFor(sent, delivered: later, read: earlier), Tick.delivered);
    expect(tickFor(sent, delivered: later, read: later), Tick.seen);
  });

  test('presence and typing are worded for people', () {
    final now = DateTime.utc(2026, 1, 1, 12);
    Presence away(Duration d) => Presence(online: false, lastActiveAt: now.subtract(d));
    expect(presenceLabel(const Presence(online: true), now: now), 'Online');
    expect(presenceLabel(away(const Duration(seconds: 10)), now: now), 'Active 1 min ago');
    expect(presenceLabel(away(const Duration(minutes: 59)), now: now), 'Active 59 min ago');
    expect(presenceLabel(away(const Duration(hours: 3)), now: now), 'Active 3h ago');
    expect(presenceLabel(away(const Duration(days: 2)), now: now), isNull);
    expect(presenceLabel(const Presence(online: false), now: now), isNull);
    expect(typingLabel(const [], dm: false), isNull);
    expect(typingLabel(['Ali'], dm: true), 'typing…');
    expect(typingLabel(['Ali'], dm: false), 'Ali is typing…');
    expect(typingLabel(['Ali', 'Sara'], dm: false), 'Ali and Sara are typing…');
    expect(typingLabel(['Ali', 'Sara', 'Usman'], dm: false), '3 people are typing…');
  });

  test('filters: a request stays in its own list, and an archived chat in its', () {
    ChatThread t(String id, {ThreadKind kind = ThreadKind.dm, int unread = 0, bool request = false, bool archived = false}) =>
        ChatThread(id: id, kind: kind, title: id, unread: unread, requestIncoming: request, archivedAt: archived ? DateTime(2026) : null);
    final threads = [t('a', unread: 1), t('b', request: true, unread: 1), t('c', kind: ThreadKind.event), t('d', kind: ThreadKind.society), t('e', kind: ThreadKind.venture), t('f', archived: true, unread: 3)];
    Map<String, String> shown() => {for (final f in ThreadFilter.values) f.name: threads.where(f.shows).map((t) => t.id).join()};
    expect(shown(), {'all': 'acde', 'unread': 'a', 'requests': 'b', 'ventures': 'e', 'events': 'c', 'societies': 'd', 'archived': 'f'});
  });

  test('pinned chats come first, the last pinned at the top, then the newest', () {
    ChatThread t(String id, int at, {int? pinned}) => ChatThread(id: id, kind: ThreadKind.dm, title: id, lastMessageAt: DateTime(2026, 1, at), pinnedAt: pinned == null ? null : DateTime(2026, 1, pinned));
    expect(inOrder([t('a', 9), t('b', 1, pinned: 2), t('c', 12), t('d', 2, pinned: 5)]).map((t) => t.id).join(), 'dbca');
  });

  test('rows: days, the unread line, holes, runs by one person, and unsent messages last', () {
    // 18:59 UTC is 23:59 in Pakistan, so the next minute is a new day.
    final night = DateTime.utc(2026, 12, 27, 18, 59);
    DateTime at(int minutes) => night.add(Duration(minutes: minutes));
    final log = MessageLog(
      messages: [_m(1, ali, at(0)), _m(2, ali, at(1)), _m(3, ali, at(2)), _m(4, me, at(3)), _m(5, me, at(30)), _m(6, ali, at(31)), _m(7, ali, at(32))],
      gaps: {uid(6)},
      hasOlder: false,
    );
    final rows = chatRows(
      log,
      [Outgoing(id: 'x', threadId: dm, writtenAt: at(33), body: 'x'), Outgoing(id: 'y', threadId: dm, writtenAt: at(33), body: 'y', arrivedAs: uid(7)), Outgoing(id: 'z', threadId: dm, writtenAt: at(33), body: 'z', status: SendStatus.failed)],
      me: me,
      unreadFrom: uid(3),
      unread: 3,
      now: DateTime.utc(2026, 12, 28, 9),
    );
    expect(rows.map(_draw), ['-- Yesterday', '[them 1]', '-- Today', '[them 2]', '** 3 new', '[them 3]', '[me 4]', '[me 5]', '[them 6]', '...', '[them 7]', '[me x (sending)', ' me z (failed)]']);
    expect(rows.map((r) => r.key).toSet(), hasLength(rows.length));
  });

  test("an unsent message from a phone whose clock is behind doesn't start an earlier day", () {
    final log = MessageLog(messages: [_m(1, ali, DateTime.utc(2026, 12, 28, 9))], hasOlder: false);
    final rows = chatRows(log, [Outgoing(id: 'x', threadId: dm, writtenAt: DateTime.utc(2026, 12, 20), body: 'x')], me: me);
    expect(rows.whereType<DayRow>(), hasLength(1));
  });

  test('the first unread message is counted back from the newest, over my own and deleted ones', () {
    final at = DateTime.utc(2026);
    final log = MessageLog(messages: [_m(1, ali, at), _m(2, ali, at), _m(3, me, at), _m(4, ali, at, deleted: true), _m(5, ali, at)]);
    expect(firstUnread(log, unread: 0, me: me), isNull);
    expect(firstUnread(log, unread: 1, me: me), uid(5));
    expect(firstUnread(log, unread: 2, me: me), uid(2));
    expect(firstUnread(log, unread: 9, me: me), isNull);
    expect(firstUnread(MessageLog(messages: log.messages, gaps: {uid(5)}), unread: 2, me: me), isNull);
  });

  test("an id made by the server says when, and an old one doesn't", () {
    expect(ChatMessage.timeOfId('019b6000-0000-7000-8000-000000000001'), DateTime.fromMillisecondsSinceEpoch(0x019b60000000, isUtc: true));
    expect(ChatMessage.timeOfId(uid(1)), isNull);
  });
}
