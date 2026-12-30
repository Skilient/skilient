import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/features/chat/data/message_log.dart';
import 'package:skilient/features/chat/data/models.dart';

import 'support.dart';

final _start = DateTime.utc(2026, 12, 28, 9);

ChatMessage _m(int n, {String? body, DateTime? at}) => ChatMessage(id: uid(n), senderId: ali, createdAt: at ?? _start.add(Duration(seconds: n)), body: body ?? '$n');
List<int> _numbers(MessageLog log) => [for (final m in log.messages) int.parse(m.id.substring(24))];

/// What messaging answers from [all]: the newest [limit] before [before].
({List<ChatMessage> page, bool full}) _ask(List<ChatMessage> all, {DateTime? before, required int limit}) {
  final page = [for (final m in all) if (before == null || m.createdAt.isBefore(before)) m].reversed.take(limit).toList();
  return (page: page, full: page.length >= limit);
}

void main() {
  test('pages join in order whichever way they come, and one message is held once', () {
    final log = const MessageLog().withPage([_m(6), _m(5), _m(4)], full: true).withPage([_m(4), _m(3), _m(2)], before: MessageLog.before(_m(4)), full: true).withLive(_m(7), joined: true).withLive(_m(6), joined: true);
    expect(_numbers(log), [2, 3, 4, 5, 6, 7]);
    expect(log.gaps, isEmpty);
    expect(log.hasOlder, isTrue);
    final first = log.withPage([_m(2), _m(1)], before: MessageLog.before(_m(2)), full: false);
    expect(_numbers(first), [1, 2, 3, 4, 5, 6, 7]);
    expect(first.hasOlder, isFalse);
  });

  test('more than a page missed while away leaves a hole that says so, and fills', () {
    final all = [for (var n = 1; n <= 40; n++) _m(n)];
    var log = const MessageLog().withPage(all.sublist(0, 10), full: true);
    final newest = _ask(all, limit: 10);
    log = log.withPage(newest.page, full: newest.full);
    expect(log.gaps, {uid(10)});
    expect(_numbers(log), [for (var n = 1; n <= 10; n++) n, for (var n = 31; n <= 40; n++) n]);
    for (var i = 0; log.gaps.isNotEmpty && i < 5; i++) {
      final next = log.messages[log.indexOf(uid(10)) + 1];
      final page = _ask(all, before: MessageLog.before(next), limit: 10);
      log = log.withPage(page.page, before: MessageLog.before(next), full: page.full);
    }
    expect(log.gaps, isEmpty);
    expect(_numbers(log), [for (var n = 1; n <= 40; n++) n]);
  });

  test('a page that reaches what is held leaves no hole', () {
    final log = const MessageLog().withPage([_m(1), _m(2), _m(3)], full: true).withPage([_m(3), _m(4), _m(5)], full: true);
    expect(log.gaps, isEmpty);
  });

  test('a live message before the catch-up marks what may be missing before it, until the page comes', () {
    var log = const MessageLog().withPage([_m(1), _m(2)], full: true).withLive(_m(9), joined: false);
    expect(log.gaps, {uid(2)});
    // The page starts at the live message itself: what is before it is still unknown.
    expect(log.withPage([_m(9), _m(10)], full: true).gaps, {uid(2)});
    log = log.withPage([_m(2), _m(5), _m(9)], full: true);
    expect(log.gaps, isEmpty);
    expect(_numbers(log), [1, 2, 5, 9]);
  });

  test('a jump far back leaves a hole after the page it lands on', () {
    final log = const MessageLog().withPage([_m(90), _m(91)], full: true).withPage([_m(10), _m(11)], before: MessageLog.before(_m(11)), full: true);
    expect(log.gaps, {uid(11)});
    expect(log.hasOlder, isTrue);
    // A short page: nothing is older than it.
    final whole = log.withPage([_m(8), _m(9), _m(10)], before: MessageLog.before(_m(10)), full: false);
    expect(whole.gaps, {uid(11)});
    expect(whole.hasOlder, isFalse);
  });

  test('two messages in one millisecond are both kept across pages', () {
    // The database keeps finer times than it sends: these come as the same one.
    final same = _start.add(const Duration(seconds: 5));
    final log = const MessageLog().withPage([_m(6), _m(5, at: same)], full: true);
    final before = MessageLog.before(log.messages.first);
    expect(same.isBefore(before), isTrue);
    expect(_numbers(log.withPage([_m(5, at: same), _m(4, at: same)], before: before, full: true)), [4, 5, 6]);
  });

  test('a share taken back while this phone was away goes from the page it was in', () {
    final log = const MessageLog().withPage([_m(1), _m(2), _m(3)], full: true).withPage([_m(1), _m(3)], full: true);
    expect(_numbers(log), [1, 3]);
  });

  test("a removed message hands its hole to the one before it, and a fresh copy keeps the bubble's own id and photo", () {
    var log = const MessageLog().withPage([_m(1), _m(2)], full: false).withLive(_m(5), joined: false);
    log = log.without(uid(2));
    expect(log.gaps, {uid(1)});
    log = log.without(uid(1));
    expect(log.gaps, isEmpty);
    expect(log.hasOlder, isTrue);

    final sent = _m(7).copyWith(localId: 'bubble', image: () => const ChatImage(path: 'p', width: 2, height: 1, file: 'here'));
    log = log.withLive(sent, joined: true).withLive(_m(7, body: 'edited').copyWith(image: () => const ChatImage(path: 'p', width: 2, height: 1)), joined: true);
    expect((log[uid(7)]!.body, log[uid(7)]!.key, log[uid(7)]!.image!.file), ('edited', 'bubble', 'here'));
  });

  test('whatever happens, what is held is in order, once, and every missing message has a hole marked', () {
    final random = Random(7);
    for (var run = 0; run < 200; run++) {
      final server = [for (var n = 1; n <= 30; n++) _m(n)];
      var log = const MessageLog();
      var next = 31, joined = false;
      for (var step = 0; step < 40; step++) {
        switch (random.nextInt(5)) {
          case 0:
            // The connection goes, and messages are sent that this phone never hears of.
            joined = false;
            for (var i = random.nextInt(12); i > 0; i--) {
              server.add(_m(next++));
            }
          case 1:
            final page = _ask(server, limit: 5);
            log = log.withPage(page.page, full: page.full);
            joined = true;
          case 2:
            server.add(_m(next++));
            log = log.withLive(server.last, joined: joined || log.messages.isEmpty);
          case 3 when log.messages.isNotEmpty:
            final at = log.gaps.isEmpty ? log.messages.first : log.messages[log.indexOf(log.gaps.first) + 1];
            final page = _ask(server, before: MessageLog.before(at), limit: 5);
            log = log.withPage(page.page, before: MessageLog.before(at), full: page.full);
          case 4 when log.messages.isNotEmpty:
            final before = MessageLog.before(server[random.nextInt(server.length)]);
            final page = _ask(server, before: before, limit: 5);
            log = log.withPage(page.page, before: before, full: page.full);
        }
        final held = _numbers(log);
        expect(held, [...held]..sort());
        expect(held.toSet(), hasLength(held.length));
        for (var i = 0; i + 1 < held.length; i++) {
          final marked = log.gaps.contains(uid(held[i]));
          if (held[i + 1] != held[i] + 1) expect(marked, isTrue, reason: 'run $run step $step: nothing says ${held[i] + 1} is missing');
        }
        if (!log.hasOlder && held.isNotEmpty) expect(held.first, 1);
      }
    }
  });
}
