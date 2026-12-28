import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/features/feed/feed_copy.dart';
import 'package:skilient/features/feed/feed_state.dart';
import 'package:skilient/features/feed/progress.dart';
import 'package:skilient/features/post/mentions.dart';
import 'package:skilient/features/post/post.dart';
import 'package:skilient/features/post/post_views.dart';
import 'package:skilient/features/post/retry.dart';
import 'package:skilient/features/post/share_sheet.dart';
import 'package:skilient/features/profile/profile_state.dart';
import 'package:skilient/features/profile/skill_levels.dart';
import 'package:skilient/gen/skilient/content/v1/content.pb.dart';
import 'package:skilient/gen/skilient/people/v1/people.pb.dart' show TodoCountsResponse;

void main() {
  group('views', () {
    late List<List<String>> sent;
    late bool online;
    late ViewTracker tracker;
    setUp(() {
      sent = [];
      online = true;
      tracker = ViewTracker((ids) async {
        if (!online) throw StateError('offline');
        sent.add(ids);
      });
    });
    tearDown(() => tracker.dispose());

    test('go together ten seconds after the first, once each', () {
      fakeAsync((time) {
        tracker
          ..qualify('a')
          ..qualify('b')
          ..qualify('a');
        time.elapse(const Duration(seconds: 9));
        expect(sent, isEmpty);
        time.elapse(const Duration(seconds: 1));
        expect(sent, [
          ['a', 'b'],
        ]);
        tracker.qualify('a');
        time.elapse(const Duration(seconds: 30));
        expect(sent, hasLength(1));
      });
    });

    test('that could not be sent go with the next ones', () {
      fakeAsync((time) {
        online = false;
        tracker.qualify('a');
        time.elapse(const Duration(seconds: 10));
        online = true;
        tracker.qualify('b');
        time.elapse(const Duration(seconds: 10));
        expect(sent, [
          ['b', 'a'],
        ]);
      });
    });

    test('at most a hundred at once', () {
      fakeAsync((time) {
        for (var i = 0; i < 130; i++) {
          tracker.qualify('$i');
        }
        unawaited(tracker.flush());
        time.flushMicrotasks();
        expect(sent.single, hasLength(100));
      });
    });

    test("an answer sends its post's view first, and only once", () async {
      tracker.qualify('a');
      await tracker.ensureSent('a');
      await tracker.ensureSent('a');
      expect(sent, [
        ['a'],
      ]);
    });
  });

  test('a retry keeps its key until it goes through or says something else', () {
    final retry = RetryKey();
    final first = retry.of('hello').key;
    expect(retry.of('hello').key, first);
    final second = retry.of('hello there').key;
    expect(second, isNot(first));
    retry.done();
    expect(retry.of('hello there').key, isNot(second));
  });

  test('mentions follow the cursor as on the web', () {
    expect(findActiveMention('hi @hi', 6), (start: 3, end: 6, query: 'hi'));
    expect(findActiveMention('@', 1), (start: 0, end: 1, query: ''));
    expect(findActiveMention('mail me@hira', 12), isNull);
    expect(findActiveMention('hi @hira there', 14), isNull);
    expect(applyMention('hi @hi, ok', (start: 3, end: 6, query: 'hi'), 'hira'), (text: 'hi @hira , ok', caret: 9));
    const sana = (username: 'sana', name: 'Sana Tariq', avatarUrl: null, inThread: true);
    const hira = (username: 'hira', name: 'Hira Malik', avatarUrl: null, inThread: false);
    const twin = (username: 'Sana', name: 'Sana Tariq', avatarUrl: null, inThread: false);
    expect(mergeMentions([sana, hira, twin]), [sana, hira]);
    expect(filterMentions([sana, hira], 'ira'), [hira]);
    expect(filterMentions([hira, sana], 'tar'), [sana]);
    expect(filterMentions([hira, sana], ''), [hira, sana]);
  });

  test('the public line, share and progress words match web', () {
    SurveyForPostsResponse_PublicPart part(int count, String phrase) => SurveyForPostsResponse_PublicPart(count: count, phrase: phrase);
    expect(publicLineText([part(12, 'find this informative'), part(8, 'find this interesting')]), '12 people find this informative · 8 find this interesting');
    expect(publicLineText([part(1, 'finds this informative')]), '1 person finds this informative');
    expect(sentTo(['Hira']), 'Sent to Hira');
    expect(sentTo(['Hira', 'Ali']), 'Sent to Hira and Ali');
    expect(sentTo(['Hira', 'Ali', 'Sana']), 'Sent to Hira and 2 others');
    expect(
      todoLine(TodoCountsResponse(applications: 2, invites: 1, requests: 1, confirm: 3, endorse: 1)),
      '2 join requests, 1 invite, 1 friend request, 3 contributions to confirm, 1 venture to endorse',
    );
    expect([grouped(999), grouped(1240), grouped(1234567)], ['999', '1,240', '1,234,567']);
    expect(feedEmpty((scope: FeedScope.global, filter: FeedFilter.all)).title, 'Nothing in the Global Feed yet');
  });

  test("a post's address is on the website this build talks to", () {
    expect('${postAddress(Uri.parse('https://pr-7.skilient.com'), 'p1')}', 'https://pr-7.skilient.com/post/p1');
  });

  test('levels say how to reach the next one', () {
    String? next(int level, String category, int days, int lines, int hits) => nextSkillStep(level, category, activeDays: days, lines: lines, hits: hits);
    expect(next(1, 'language', 2, 149, 0), "To reach L2, commit it on 1 more day (2 of 3) and write 1 more line of code (149 of 150). Held commits count once they're reviewed.");
    expect(next(1, 'library', 3, 0, 1), "To reach L2, import or add it in 2 more commits (1 of 3). Held commits count once they're reviewed.");
    expect(next(1, 'tool', 3, 0, 3), "You've met L2's rules; it updates at your next sync.");
    expect(next(4, 'tool', 9, 0, 9), isNull);
  });

  test('Record titles name their kind once', () {
    expect(recordTitle('result', 'Ideathon 2026'), 'Result: Ideathon 2026');
    expect(recordTitle('attended', 'Attended Spring Hackathon'), 'Attended Spring Hackathon');
    expect(recordTitle('result', 'Results night'), 'Result: Results night');
    expect(recordCode('ABCDEFGHIJ'), 'ABCDE-FGHIJ');
  });
}
