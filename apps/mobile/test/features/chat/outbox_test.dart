import 'dart:async';
import 'dart:typed_data';

import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/fakes/fakes.dart';
import 'package:skilient/features/chat/data/chat_life.dart';
import 'package:skilient/features/chat/data/drafts.dart';
import 'package:skilient/features/chat/data/models.dart';
import 'package:skilient/features/chat/data/outbox.dart';

import 'support.dart';

Outgoing _m(String id, {String? body, String? thread, ChatImage? image, DateTime? at}) => Outgoing(id: id, threadId: thread ?? dm, writtenAt: at ?? DateTime.now(), body: body ?? id, image: image);

void main() {
  /// Runs [body] with an outbox over the fakes, on a clock the test moves.
  void run(FakeChat chat, void Function(FakeAsync time, ProviderContainer container, Outbox outbox) body) => fakeAsync((time) {
    final container = ProviderContainer(overrides: chat.overrides)..listen(outboxProvider, (_, _) {});
    final outbox = container.read(outboxProvider.notifier);
    time.flushMicrotasks();
    body(time, container, outbox);
    container.dispose();
    time.flushMicrotasks();
  });

  String shown(ProviderContainer container) => container.read(outboxProvider).map((m) => '${m.id}:${m.status.name}${m.problem == null ? '' : ' ${m.problem}'}').join(', ');

  test('messages leave one at a time, in the order they were written', () {
    final chat = FakeChat();
    run(chat, (time, container, outbox) {
      final gate = chat.holds['sendMessage'] = Completer<void>();
      for (final id in ['one', 'two', 'three']) {
        unawaited(outbox.add(_m(id)));
      }
      time.flushMicrotasks();
      expect(chat.attempts, ['one']);
      expect(shown(container), 'one:sending, two:sending, three:sending');
      chat.holds.clear();
      gate.complete();
      time.flushMicrotasks();
      expect(chat.sends.map((s) => s.body), ['one', 'two', 'three']);
      expect(container.read(outboxProvider), isEmpty);
    });
  });

  test('offline, a message waits as sending and goes by itself after the reconnect, under the same key', () {
    final chat = FakeChat()..failures['sendMessage'] = FakeChat.offline;
    run(chat, (time, container, outbox) {
      unawaited(outbox.add(_m('one')));
      unawaited(outbox.add(_m('two')));
      time.elapse(const Duration(seconds: 10));
      expect(shown(container), 'one:sending, two:sending');
      expect(chat.attempts, ['one']);
      chat.failures.clear();
      chat.realtime.reconnect();
      time.flushMicrotasks();
      expect(chat.attempts, ['one', 'one', 'two']);
      expect(chat.sends.map((s) => s.body), ['one', 'two']);
      expect(container.read(outboxProvider), isEmpty);
    });
  });

  test('it says it failed only after the reconnect has been tried, and a tap sends it and those behind it in order', () {
    final chat = FakeChat()..failures['sendMessage'] = FakeChat.offline;
    run(chat, (time, container, outbox) {
      unawaited(outbox.add(_m('one')));
      unawaited(outbox.add(_m('two')));
      time.flushMicrotasks();
      chat.realtime.reconnect();
      time.flushMicrotasks();
      expect(shown(container), 'one:sending, two:sending');
      time.elapse(const Duration(seconds: 5));
      expect(shown(container), 'one:failed, two:failed');
      expect(chat.attempts.toSet(), {'one'});
      chat.failures.clear();
      outbox.retry('two');
      time.flushMicrotasks();
      expect(chat.sends.map((s) => s.body), ['one', 'two']);
    });
  });

  test("a refused message says why and doesn't hold up the next", () {
    final chat = FakeChat();
    run(chat, (time, container, outbox) {
      chat.failures['sendMessage'] = fakeRefusal('messaging', 'reply_gone');
      unawaited(outbox.add(_m('one')));
      time.flushMicrotasks();
      chat.failures.clear();
      unawaited(outbox.add(_m('two')));
      time.flushMicrotasks();
      expect(shown(container), 'one:failed That message is no longer here to reply to.');
      expect(chat.sends.map((s) => s.body), ['two']);
      outbox.discard('one');
      expect(container.read(outboxProvider), isEmpty);
    });
  });

  test('sending too fast stops the ones behind it too, so none overtakes another', () {
    final chat = FakeChat()..failures['sendMessage'] = fakeRefusal('messaging', 'chat_rate_limited', code: connect.Code.resourceExhausted);
    run(chat, (time, container, outbox) {
      unawaited(outbox.add(_m('one')));
      unawaited(outbox.add(_m('two')));
      time.flushMicrotasks();
      expect(shown(container), "one:failed You're sending messages too fast., two:failed");
      expect(chat.attempts, ['one']);
    });
  });

  test('a photo shows its progress, is uploaded once, and goes with the same request on a retry', () {
    final chat = FakeChat()..failures['sendMessage'] = FakeChat.offline;
    run(chat, (time, container, outbox) {
      final progress = <double?>[];
      container.listen(outboxProvider, (_, now) => progress.add(now.firstOrNull?.progress));
      unawaited(outbox.add(_m('one', image: const ChatImage(width: 30, height: 20)), photo: Uint8List(8)));
      unawaited(outbox.add(_m('two')));
      time.flushMicrotasks();
      expect(progress, contains(0.5));
      chat.failures.clear();
      chat.realtime.reconnect();
      time.flushMicrotasks();
      expect(chat.media.uploads, hasLength(1));
      expect(chat.sends.map((s) => s.media.path), ['$dm/1.webp', '']);
    });
  });

  test('a photo that fails to upload is kept, and can be tried again', () {
    final chat = FakeChat()..media.failure = const ApiFailure(kind: FailureKind.refused, service: 'app', reason: 'too_large', message: 'That image is too large. Choose a smaller one.');
    run(chat, (time, container, outbox) {
      unawaited(outbox.add(_m('one', image: const ChatImage(width: 30, height: 20)), photo: Uint8List(8)));
      time.flushMicrotasks();
      expect(shown(container), 'one:failed That image is too large. Choose a smaller one.');
      chat.media.failure = null;
      outbox.retry('one');
      time.flushMicrotasks();
      expect(chat.sends.single.media.path, isNotEmpty);
    });
  });

  test('what is unsent survives the app being closed, and goes at the next start', () {
    final chat = FakeChat()..failures['sendMessage'] = FakeChat.offline;
    run(chat, (time, container, outbox) {
      unawaited(outbox.add(_m('one', image: const ChatImage(width: 30, height: 20)), photo: Uint8List(8)));
      unawaited(outbox.add(_m('two')));
      time.flushMicrotasks();
    });
    chat.failures.clear();
    run(chat, (time, container, outbox) {
      expect(chat.sends.map((s) => (s.body, s.media.path.isNotEmpty)), [('one', true), ('two', false)]);
      expect(chat.media.uploads, hasLength(1));
      expect(chat.disk.states['outbox']!['messages'], isEmpty);
    });
  });

  test("one from too long ago is shown as not sent: the server may no longer know it's a repeat", () {
    final chat = FakeChat()..failures['sendMessage'] = FakeChat.offline;
    run(chat, (time, container, outbox) {
      unawaited(outbox.add(_m('old', at: DateTime.now().subtract(const Duration(days: 2)))));
      time.flushMicrotasks();
    });
    chat.failures.clear();
    run(chat, (time, container, outbox) {
      expect(shown(container), 'old:failed This was written a while ago and never sent.');
      expect(chat.sends, isEmpty);
    });
  });

  test("signing out deletes the drafts, the unsent messages and their photos; the next person never sees another's", () async {
    final chat = FakeChat()..failures['sendMessage'] = FakeChat.offline;
    final container = chat.container()..listen(chatLifeProvider, (_, _) {});
    container.read(draftsProvider.notifier)
      ..set(dm, 'half a thought')
      ..save();
    unawaited(container.read(outboxProvider.notifier).add(_m('one', image: const ChatImage(width: 3, height: 2)), photo: Uint8List(8)));
    await pumpEventQueue();
    expect(chat.disk.states.keys, unorderedEquals(['drafts', 'outbox']));
    expect(chat.disk.images, isNotEmpty);
    await chat.session.clear();
    await pumpEventQueue();
    expect((chat.disk.states.isEmpty, chat.disk.images.isEmpty), (true, true));
    expect(container.read(draftsProvider), isEmpty);
    expect(container.read(outboxProvider), isEmpty);

    // Left behind by someone whose sign-out never finished.
    chat.disk.states['drafts'] = {'user': ali, 'drafts': {dm: 'not yours'}};
    await chat.session.save(fakeSession());
    await pumpEventQueue();
    expect(await container.read(draftsProvider.notifier).of(dm), '');
  });

  test('a draft is kept for each chat, and an empty one is forgotten', () {
    final chat = FakeChat();
    fakeAsync((time) {
      final container = ProviderContainer(overrides: chat.overrides)..listen(draftsProvider, (_, _) {});
      final drafts = container.read(draftsProvider.notifier)
        ..set(dm, 'one')
        ..set(room, 'two')
        ..set(dm, '  ');
      time.elapse(const Duration(seconds: 1));
      expect(chat.disk.states['drafts']!['drafts'], {room: 'two'});
      expect(drafts.of(room), completion('two'));
      time.flushMicrotasks();
      container.dispose();
    });
  });
}
