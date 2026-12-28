import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/realtime/realtime_client.dart';
import 'package:skilient/features/chat/data/chat_life.dart';
import 'package:skilient/features/chat/data/conversation.dart';
import 'package:skilient/features/chat/data/models.dart';
import 'package:skilient/features/chat/data/outbox.dart';
import 'package:skilient/features/chat/data/presence.dart';
import 'package:skilient/features/chat/data/rules.dart';
import 'package:skilient/features/chat/data/threads.dart';
import 'package:skilient/gen/skilient/messaging/v1/messaging.pb.dart' as pb;
import 'package:skilient/providers.dart';
import 'package:skilient/shared/badges.dart';

import 'support.dart';

/// A chat that is open, on a clock the test moves.
class Open {
  Open(this.chat, this.time, this.container, this.id) {
    subscription = container.listen(conversationProvider(id), (_, _) {});
    time.flushMicrotasks();
  }

  final FakeChat chat;
  final FakeAsync time;
  final ProviderContainer container;
  final String id;
  late final ProviderSubscription<ConversationState> subscription;

  ConversationState get state => container.read(conversationProvider(id));
  Conversation get talk => container.read(conversationProvider(id).notifier);
  List<String> get bodies => [for (final m in state.log.messages) m.deleted ? 'deleted' : m.body];

  /// What the person sees: each bubble once, whether it has been sent or not.
  List<String> get bubbles => [for (final r in chatRows(state.log, container.read(outboxProvider).where((m) => m.threadId == id), me: me)) if (r is MessageRow) r.message.body];

  void settle([Duration by = Duration.zero]) {
    time.flushMicrotasks();
    if (by > Duration.zero) time.elapse(by);
  }
}

void main() {
  void open(FakeChat chat, void Function(Open o) body, {String? thread, bool online = true}) => fakeAsync((time) {
    final container = ProviderContainer(overrides: chat.overrides)..listen(threadsProvider, (_, _) {});
    if (online) unawaited(chat.realtime.connect());
    time.flushMicrotasks();
    body(Open(chat, time, container, thread ?? dm));
    container.dispose();
    time.flushMicrotasks();
  });

  group('sending', () {
    test('a message shows at once, and is one bubble when its live copy comes before the reply', () {
      final chat = FakeChat()..put(dm, ali, 'Hi');
      open(chat, (o) {
        final gate = chat.holds['sendMessage'] = Completer<void>();
        o.talk.send('  Hello  ');
        expect(o.bubbles, ['Hi', 'Hello']);
        final keys = [for (final r in chatRows(o.state.log, o.container.read(outboxProvider), me: me)) r.key];
        gate.complete();
        // The live copy lands first, and the reply after it.
        o.settle();
        expect(o.bubbles, ['Hi', 'Hello']);
        expect(o.container.read(outboxProvider), isEmpty);
        // The bubble on screen is still the same one.
        expect([for (final r in chatRows(o.state.log, const [], me: me)) r.key], keys);
      });
    });

    test('a live copy whose reply is lost stays one bubble, and the retry makes no second message', () {
      final chat = FakeChat();
      open(chat, (o) {
        final gate = chat.holds['sendMessage'] = Completer<void>();
        o.talk.send('Hello');
        o.settle();
        final sent = chat.put(dm, me, 'Hello');
        chat.publish(dm, sent);
        o.settle();
        expect(o.bubbles, ['Hello']);
        chat.failures['sendMessage'] = FakeChat.offline;
        gate.complete();
        o.settle();
        expect(o.bubbles, ['Hello']);
      });
    });

    test('without the live copy, the reply alone makes the message', () {
      final chat = FakeChat()..echo = false;
      open(chat, (o) {
        o.talk.send('Hello');
        o.settle();
        expect(o.bodies, ['Hello']);
        expect(o.container.read(outboxProvider), isEmpty);
      });
    });

    test('the same words twice are two messages', () {
      final chat = FakeChat();
      open(chat, (o) {
        o.talk
          ..send('ok')
          ..send('ok');
        o.settle();
        expect(o.bubbles, ['ok', 'ok']);
        expect(chat.attempts.toSet(), hasLength(2));
      });
    });

    test("an old message with the same words isn't taken for the one on its way", () {
      final chat = FakeChat()..put(dm, me, 'ok');
      open(chat, (o) {
        chat.holds['sendMessage'] = Completer<void>();
        o.talk.send('ok');
        o.settle();
        chat.realtime.reconnect();
        o.settle();
        expect(o.bubbles, ['ok', 'ok']);
      });
    });

    test('messages sent and received at the same time each show once, in the order the server gave them', () {
      final chat = FakeChat();
      open(chat, (o) {
        for (var i = 0; i < 5; i++) {
          o.talk.send('mine $i');
          chat.receive(dm, ali, 'theirs $i');
        }
        o.settle(const Duration(seconds: 1));
        expect(o.bodies, [for (final m in chat.messages[dm]!) m.body]);
        expect(o.bodies.toSet(), hasLength(10));
      });
    });
  });

  group('no gaps', () {
    test('what was sent while the phone was away arrives after the reconnect, and the list is read again', () {
      final chat = FakeChat()..put(dm, ali, 'Before');
      open(chat, (o) {
        chat.realtime.drop();
        chat
          ..put(dm, ali, 'Missed 1')
          ..put(dm, ali, 'Missed 2')
          ..calls.clear();
        chat.realtime.reconnect();
        o.settle(const Duration(seconds: 3));
        expect(o.bodies, ['Before', 'Missed 1', 'Missed 2']);
        expect(chat.named('myThreads'), isNotEmpty);
      });
    });

    test('more than a page missed while reading further up: the hole is marked, and closes from where the reader is', () {
      final chat = FakeChat();
      for (var i = 0; i < 60; i++) {
        chat.put(dm, ali, 'a$i');
      }
      open(chat, (o) {
        o.talk.setAtNewest(false);
        chat.realtime.drop();
        for (var i = 0; i < 400; i++) {
          chat.put(dm, ali, 'b$i');
        }
        chat.realtime.reconnect();
        o.settle(const Duration(seconds: 1));
        final hole = o.state.log.gaps.single;
        expect(o.state.log[hole]!.body, 'a59');
        // Reading on from the hole brings what comes right after it.
        unawaited(o.talk.fillGap(o.state.log[hole]!, fromOlder: true));
        o.settle();
        final at = o.state.log.indexOf(hole);
        expect(o.state.log.messages[at + 1].body, 'b0');
        for (var i = 0; i < 10 && o.state.log.gaps.isNotEmpty; i++) {
          unawaited(o.talk.fillGap(o.state.log[o.state.log.gaps.single]!, fromOlder: true));
          o.settle();
        }
        expect(o.state.log.gaps, isEmpty);
        expect(o.bodies.sublist(o.bodies.indexOf('b0')), [for (var i = 0; i < 400; i++) 'b$i']);
      });
    });

    test('more than a page missed while at the newest: older messages are read again when scrolled to', () {
      final chat = FakeChat()..put(dm, ali, 'old');
      open(chat, (o) {
        chat.realtime.drop();
        for (var i = 0; i < 80; i++) {
          chat.put(dm, ali, 'b$i');
        }
        chat.realtime.reconnect();
        o.settle(const Duration(seconds: 1));
        expect(o.state.log.gaps, isEmpty);
        expect(o.bodies, [for (var i = 30; i < 80; i++) 'b$i']);
        unawaited(o.talk.loadOlder());
        o.settle();
        expect(o.bodies, ['old', for (var i = 0; i < 80; i++) 'b$i']);
        expect(o.state.log.hasOlder, isFalse);
      });
    });

    test('a message too long to come live is read', () {
      final chat = FakeChat();
      open(chat, (o) {
        final m = chat.put(dm, ali, 'x' * 9000);
        chat.realtime.emit(threadTopic(dm), 'message.sent', {'too_large': true, 'id': m.id, 'thread_id': dm});
        o.settle();
        expect(o.bodies.single, hasLength(9000));
      });
    });

    test('a failed read of older messages says so and can be tried again', () {
      final chat = FakeChat();
      for (var i = 0; i < 60; i++) {
        chat.put(dm, ali, '$i');
      }
      open(chat, (o) {
        chat.failures['threadMessages'] = FakeChat.offline;
        unawaited(o.talk.loadOlder());
        o.settle();
        expect(o.state.filling, {ConversationState.older: Filling.failed});
        chat.failures.clear();
        unawaited(o.talk.loadOlder());
        o.settle();
        expect(o.state.filling, isEmpty);
        expect(o.bodies, hasLength(60));
      });
    });

    test('a message far back is found by its time, or by reading back to it', () {
      final chat = FakeChat();
      final all = [for (var i = 0; i < 300; i++) chat.put(dm, ali, '$i')];
      open(chat, (o) {
        expect(o.talk.find(all[20].id, at: DateTime.parse(all[20].createdAt)), completion(isTrue));
        o.settle();
        expect(chat.named('threadMessages'), hasLength(3));
        expect(o.state.log.gaps, {all[20].id});
        expect(o.talk.find(all[100].id), completion(isTrue));
        expect(o.talk.find(uid(999999)), completion(isFalse));
        o.settle();
      });
    });
  });

  group('what others do', () {
    test('edits, deletions and undone shares show, and a quote of a deleted message is blanked', () {
      final chat = FakeChat();
      final first = chat.put(dm, ali, 'First'), second = chat.put(dm, ali, 'Second'), third = chat.put(dm, ali, 'Third');
      chat.put(dm, me, 'Reply', change: (m) => m
        ..replyToId = first.id
        ..replySenderId = ali
        ..replyExcerpt = 'First');
      open(chat, (o) {
        chat.realtime
          ..emit(threadTopic(dm), 'message.edited', {'id': second.id, 'body': 'Second, corrected'})
          ..emit(threadTopic(dm), 'message.deleted', {'id': first.id})
          ..emit(threadTopic(dm), 'message.removed', {'id': third.id});
        o.settle();
        expect(o.bodies, ['deleted', 'Second, corrected', 'Reply']);
        expect(o.state.log[second.id]!.edited, isTrue);
        expect(o.state.log.messages.last.replyTo!.excerpt, 'Message deleted');
      });
    });

    test('their reactions are read once for a burst of changes', () {
      final chat = FakeChat();
      final m = chat.put(dm, me, 'Done');
      open(chat, (o) {
        m.reactions.add(pb.Reaction(emoji: '🎉', count: 1));
        for (var i = 0; i < 4; i++) {
          chat.realtime.emit(threadTopic(dm), 'reaction.changed', {'message_id': m.id});
        }
        o.settle(const Duration(seconds: 1));
        expect(o.state.log[m.id]!.reactions, const [ChatReaction('🎉', 1)]);
        expect(chat.named('reactionSummary'), hasLength(1));
      });
    });

    test("delivered and seen come from the other person only, not from this phone's own marks", () {
      final chat = FakeChat()..put(dm, me, 'Hello');
      open(chat, (o) {
        final later = chat.now.add(const Duration(minutes: 1));
        Tick tick() => tickFor(o.state.log.messages.last.createdAt, delivered: o.state.thread!.otherDeliveredAt, read: o.state.thread!.otherReadAt);
        chat.realtime.emit(threadTopic(dm), 'delivered', {'user_id': me, 'at': later.toIso8601String()});
        o.settle();
        expect(tick(), Tick.sent);
        chat.realtime.emit(threadTopic(dm), 'delivered', {'user_id': ali, 'at': later.toIso8601String()});
        o.settle();
        expect(tick(), Tick.delivered);
        chat.threads[dm]!.otherReadAt = later.toIso8601String();
        chat.realtime.emit(threadTopic(dm), 'read');
        o.settle();
        expect(tick(), Tick.seen);
        // Nothing of mine is left to be seen: the next signal isn't worth a call.
        chat.realtime.emit(threadTopic(dm), 'read');
        o.settle();
        expect(chat.named('dmReceipt'), hasLength(1));
      });
    });

    test('a chat this person can no longer open says so, and an accepted request opens up', () {
      final chat = FakeChat();
      chat.threads[dm]!.requestState = 'pending';
      open(chat, (o) {
        expect(o.state.thread!.requestOutgoing, isTrue);
        chat.realtime.emit(threadTopic(dm), 'request.accepted', {'user_id': ali});
        o.settle();
        expect(o.state.thread!.requestOutgoing, isFalse);
        chat.threads.remove(dm);
        chat.realtime.reconnect();
        o.settle();
        expect(o.state.gone, isTrue);
      });
    });
  });

  group('marks', () {
    test('a chat is marked read only while it is on screen, and the count on the tab falls', () {
      final chat = FakeChat()..put(dm, ali, 'One');
      open(chat, (o) {
        o.container.listen(navBadgesProvider, (_, _) {});
        o.settle(const Duration(seconds: 1));
        expect(o.container.read(navBadgesProvider).chat, 1);
        expect(chat.named('markThreadRead'), isEmpty);
        o.talk.setVisible(true);
        o.settle();
        expect(chat.named('markThreadRead'), hasLength(1));
        expect(o.container.read(navBadgesProvider).chat, 0);
        expect(o.container.read(threadsProvider).requireValue.single.unread, 0);
        // A burst is one mark, and coming back with nothing new is none.
        chat
          ..receive(dm, ali, 'Two')
          ..receive(dm, ali, 'Three');
        o.settle(const Duration(seconds: 1));
        o.talk
          ..setVisible(false)
          ..setVisible(true);
        o.settle();
        expect(chat.named('markThreadRead'), hasLength(2));
        o.talk.setVisible(false);
        chat.receive(dm, ali, 'Four');
        o.settle(const Duration(seconds: 1));
        expect(chat.named('markThreadRead'), hasLength(2));
      });
    });

    test("a request isn't marked until it is accepted: its sender must not learn it was read", () {
      final chat = FakeChat();
      chat.threads[dm]!
        ..requestState = 'pending'
        ..requestIncoming = true;
      chat.put(dm, ali, 'Hello, can I ask something?');
      open(chat, (o) {
        o.container.listen(chatLifeProvider, (_, _) {});
        o.talk.setVisible(true);
        o.settle(const Duration(seconds: 1));
        expect([...chat.named('markThreadRead'), ...chat.named('markThreadDelivered')], isEmpty);
        unawaited(o.talk.respond(accept: true));
        o.settle();
        expect(chat.named('markThreadRead'), hasLength(1));
        expect(o.state.thread!.requestIncoming, isFalse);
      });
    });

    test('messages that reach the phone are marked delivered from any screen, once for each', () {
      final chat = FakeChat()..put(dm, ali, 'One');
      fakeAsync((time) {
        final container = ProviderContainer(overrides: chat.overrides)..listen(chatLifeProvider, (_, _) {});
        unawaited(chat.realtime.connect());
        time.elapse(const Duration(seconds: 5));
        expect(chat.named('markThreadDelivered'), hasLength(1));
        chat.receive(dm, ali, 'Two');
        time.elapse(const Duration(seconds: 5));
        expect(chat.named('markThreadDelivered'), hasLength(2));
        expect(chat.named('markThreadRead'), isEmpty);
        container.dispose();
      });
    });

    test('someone who hides when they are active is hidden as soon as the app starts', () async {
      final chat = FakeChat()..showActive = false;
      chat.container().listen(chatLifeProvider, (_, _) {});
      await pumpEventQueue();
      expect(chat.realtime.presenceHidden, isTrue);
    });

    test('new messages are counted and the first of them found, further back than one page', () {
      final chat = FakeChat();
      for (var i = 0; i < 10; i++) {
        chat.put(dm, me, 'mine $i');
      }
      final first = chat.put(dm, ali, 'new 0');
      for (var i = 1; i < 120; i++) {
        chat.put(dm, ali, 'new $i');
      }
      open(chat, (o) {
        expect((o.state.unread, o.state.unreadFrom), (120, null));
        expect(o.talk.findFirstUnread(), completion(first.id));
        o.settle();
        expect(o.state.unreadFrom, first.id);
        o.talk.send('Reply');
        expect((o.state.unread, o.state.unreadFrom), (0, null));
        o.settle();
      });
    });
  });

  group('typing', () {
    test('this person typing is sent at most every two seconds, and not into an unanswered request', () {
      final chat = FakeChat();
      open(chat, (o) {
        for (var i = 0; i < 50; i++) {
          o.talk.typed();
          o.settle(const Duration(milliseconds: 100));
        }
        // 5 seconds of typing: at 0, 2 and 4.
        expect(chat.realtime.typed, [dm, dm, dm]);
        o.settle(const Duration(seconds: 10));
        expect(chat.realtime.typed, hasLength(3));
        // Sending ends it: the next word after it is news again.
        o.talk
          ..typed()
          ..send('Hello')
          ..typed();
        expect(chat.realtime.typed, hasLength(5));
        o.settle(const Duration(seconds: 5));
      });
      chat.threads[dm]!.requestState = 'pending';
      open(chat, (o) {
        o.talk.typed();
        expect(chat.realtime.typed, hasLength(5));
      });
    });

    test("someone's typing goes 5 seconds after the last signal, or when their message arrives", () {
      final chat = FakeChat()..addRoom();
      fakeAsync((time) {
        final container = ProviderContainer(overrides: chat.overrides)..listen(typingProvider(room), (_, _) {});
        Set<String> typing() => container.read(typingProvider(room));
        void signal(String who) {
          chat.realtime.emit(threadTopic(room), 'typing', {'user_id': who});
          time.flushMicrotasks();
        }

        signal(ali);
        signal(me);
        expect(typing(), {ali});
        time.elapse(const Duration(seconds: 3));
        signal(ali);
        time.elapse(const Duration(seconds: 4, milliseconds: 900));
        expect(typing(), {ali});
        time.elapse(const Duration(milliseconds: 100));
        expect(typing(), isEmpty);
        signal(ali);
        signal(sara);
        chat.receive(room, ali, 'Here it is');
        time.flushMicrotasks();
        expect(typing(), {sara});
        container.dispose();
      });
    });

    test('everyone on screen is asked about in one go, and again every 30 seconds while shown', () {
      final chat = FakeChat();
      fakeAsync((time) {
        final container = ProviderContainer(overrides: chat.overrides);
        final shown = [for (final id in [ali, sara]) container.listen(presenceOfProvider(id), (_, _) {})];
        time.flushMicrotasks();
        expect(chat.realtime.presenceRequests, [{ali, sara}]);
        chat.realtime.emitPresence({ali: const Presence(online: true)});
        time.flushMicrotasks();
        expect(container.read(presenceOfProvider(ali))!.online, isTrue);
        time.elapse(const Duration(seconds: 30));
        expect(chat.realtime.presenceRequests, hasLength(2));
        for (final s in shown) {
          s.close();
        }
        time.elapse(const Duration(minutes: 2));
        expect(chat.realtime.presenceRequests, hasLength(2));
        container.dispose();
      });
    });
  });

  group('what this person does', () {
    test('a reaction shows at once, and goes back when it is refused', () {
      final chat = FakeChat();
      final m = chat.put(dm, ali, 'Done');
      open(chat, (o) {
        unawaited(o.talk.toggleReaction(m.id, '🎉'));
        expect(o.state.log[m.id]!.reactions, const [ChatReaction('🎉', 1, mine: true)]);
        o.settle(const Duration(seconds: 1));
        expect(o.state.log[m.id]!.reactions, const [ChatReaction('🎉', 1, mine: true)]);
        chat.failures['toggleReaction'] = FakeChat.offline;
        Object? failure;
        o.talk.toggleReaction(m.id, '👍').catchError((Object e) => failure = e).ignore();
        expect(o.state.log[m.id]!.reactions, const [ChatReaction('👍', 1, mine: true)]);
        o.settle(const Duration(seconds: 1));
        expect(o.state.log[m.id]!.reactions, const [ChatReaction('🎉', 1, mine: true)]);
        expect(failure, isA<ApiFailure>());
      });
    });

    test('an edit and a deletion show at once and go back when they fail', () {
      final chat = FakeChat();
      final m = chat.put(dm, me, 'Helo');
      open(chat, (o) {
        unawaited(o.talk.edit(m.id, 'Hello'));
        expect(o.bodies, ['Hello']);
        o.settle();
        chat.failures['deleteMessage'] = FakeChat.offline;
        o.talk.delete(m.id).catchError((Object _) {}).ignore();
        expect(o.bodies, ['deleted']);
        o.settle();
        expect(o.bodies, ['Hello']);
        chat.failures.clear();
        unawaited(o.talk.delete(m.id));
        o.settle();
        expect(o.bodies, ['deleted']);
      });
    });

    test('opening a chat again shows what it held at once, and reads behind it', () {
      final chat = FakeChat()..put(dm, ali, 'Hi');
      open(chat, (o) {
        o.subscription.close();
        o.settle(const Duration(seconds: 1));
        chat.put(dm, ali, 'Later');
        chat.holds['threadMessages'] = Completer<void>();
        o.container.listen(conversationProvider(dm), (_, _) {});
        expect((o.state.loaded, o.bodies), (true, isA<List<String>>()));
        expect(o.bodies, ['Hi']);
        chat.holds.remove('threadMessages')!.complete();
        o.settle();
        expect(o.bodies, ['Hi', 'Later']);
      });
    });
  });

  group('the list', () {
    test('pins stop at three, and a refused change goes back', () async {
      final chat = FakeChat();
      for (var i = 0; i < 4; i++) {
        chat
          ..addThread(pb.Thread(id: uid(200 + i), type: 'society', title: 'Society $i', pinnedAt: i < 3 ? chat.now.toIso8601String() : ''), const {})
          ..put(uid(200 + i), ali, 'Hi');
      }
      final container = chat.container()..listen(threadsProvider, (_, _) {});
      final threads = container.read(threadsProvider.notifier);
      await container.read(threadsProvider.future);
      await expectLater(threads.pin(uid(203), true), throwsA(isA<ApiFailure>().having((f) => f.reason, 'reason', 'thread_pins_full')));
      expect(chat.named('pinThread'), isEmpty);
      chat.failures['archiveThread'] = FakeChat.offline;
      final archiving = threads.archive(uid(203), true);
      expect(threads.find(uid(203))!.archived, isTrue);
      await expectLater(archiving, throwsA(isA<ApiFailure>()));
      expect(threads.find(uid(203))!.archived, isFalse);
    });

    test('a list read before a change of mine never undoes it', () {
      final chat = FakeChat()..put(dm, ali, 'Hi');
      fakeAsync((time) {
        final container = ProviderContainer(overrides: chat.overrides)..listen(threadsProvider, (_, _) {});
        time.flushMicrotasks();
        final threads = container.read(threadsProvider.notifier);
        // Read by the server before the change, and answered after it.
        final slow = chat.holds['muteThread'] = Completer<void>();
        unawaited(threads.mute(dm, 8));
        unawaited(threads.refresh());
        time.flushMicrotasks();
        slow.complete();
        time.flushMicrotasks();
        expect(threads.find(dm)!.muted, isTrue);
        container.dispose();
      });
    });

    test('a message anywhere reads the list again, and a busy chat only every two seconds', () {
      final chat = FakeChat()..put(dm, ali, 'Hi');
      fakeAsync((time) {
        final container = ProviderContainer(overrides: chat.overrides)..listen(threadsProvider, (_, _) {});
        unawaited(chat.realtime.connect());
        time.elapse(const Duration(seconds: 1));
        chat.calls.clear();
        for (var i = 0; i < 20; i++) {
          chat.receive(dm, ali, 'Message $i');
          time.elapse(const Duration(milliseconds: 10));
        }
        time.elapse(const Duration(seconds: 2));
        expect(chat.named('myThreads'), hasLength(1));
        expect(container.read(threadsProvider).requireValue.single.lastMessage, 'Message 19');
        container.dispose();
      });
    });
  });
}
