import 'dart:async';
import 'dart:ui' as ui;

import 'package:connectrpc/connect.dart' as connect;
import 'package:connectrpc/test.dart' as connect_test;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:skilient/core/fakes/fakes.dart';
import 'package:skilient/core/realtime/realtime_client.dart';
import 'package:skilient/core/theme/theme.dart';
import 'package:skilient/core/ui/image_source.dart';
import 'package:skilient/features/chat/data/chat_disk.dart';
import 'package:skilient/features/chat/data/models.dart' show ChatMessage;
import 'package:skilient/features/chat/data/rules.dart' show react;
import 'package:skilient/features/chat/routes.dart';
import 'package:skilient/features/chat/widgets/composer.dart' show PickedPhoto, pickPhotoProvider;
import 'package:skilient/gen/skilient/content/v1/content.connect.spec.dart' show ContentService;
import 'package:skilient/gen/skilient/content/v1/content.pb.dart' show PostCard, PostCardsResponse;
import 'package:skilient/gen/skilient/messaging/v1/messaging.connect.spec.dart';
import 'package:skilient/gen/skilient/messaging/v1/messaging.pb.dart' as pb;
import 'package:skilient/gen/skilient/people/v1/people.connect.spec.dart' show PeopleService;
import 'package:skilient/gen/skilient/people/v1/people.pb.dart' show GetMyProfileResponse, ListFriendsResponse, ListFriendsResponse_Friend, PersonCard;
import 'package:skilient/providers.dart';

import '../../support/pump.dart' show phone;

export '../../core/support/fake_time.dart';

String uid(int n) => '00000000-0000-4000-8000-${'$n'.padLeft(12, '0')}';

const me = fakeUserId;
final ali = uid(1), sara = uid(2), usman = uid(3);
final dm = uid(101), room = uid(102), eventChat = uid(103), request = uid(104);

/// Messaging in memory, with the live events it publishes. Everything it says is by its own clock, which starts at
/// [now] and moves a second with each message.
class FakeChat {
  FakeChat({DateTime? now}) : now = now ?? DateTime.utc(2026, 12, 28, 9, 30) {
    addThread(pb.Thread(id: dm, type: 'dm', title: 'Ali Raza', username: 'ali', otherId: ali, requestState: 'accepted'), {ali: 'Ali Raza'});
  }

  DateTime now;
  final realtime = FakeRealtimeClient();
  final push = FakePushClient();
  final media = FakeMediaUploader();
  final web = FakeWebOpener();
  final disk = MemoryChatDisk();
  final session = FakeSessionStore(fakeSession());

  final threads = <String, pb.Thread>{};
  final people = <String, Map<String, String>>{};
  final messages = <String, List<pb.Message>>{};
  final pins = <String, List<pb.ThreadPinsResponse_Pin>>{};
  final posts = <PostCard>[];
  final friends = <PersonCard>[];
  bool showActive = true;

  /// What the gallery gives.
  PickedPhoto? photo;

  /// Every call by name, in order, with its main argument.
  final calls = <String>[];

  /// Thrown by calls with this name until removed.
  final failures = <String, Object>{};

  /// Awaited by calls with this name.
  final holds = <String, Completer<void>>{};
  final sends = <pb.SendMessageRequest>[];

  /// The idempotency key of every try to send, in order.
  final attempts = <String>[];
  final _done = <String, String>{};
  int _ids = 1000;

  /// Whether the live copy of a sent message arrives, before its reply.
  bool echo = true;

  static final offline = connect.ConnectException(connect.Code.unavailable, 'down');

  Iterable<String> named(String name) => calls.where((c) => c.split(' ').first == name);

  void addThread(pb.Thread thread, Map<String, String> others) {
    threads[thread.id] = thread;
    messages[thread.id] = [];
    people[thread.id] = {me: 'Ayesha Khan', ...others};
  }

  void addRoom() => addThread(pb.Thread(id: room, type: 'group', title: 'Solar Dryer', ventureId: uid(900)), {ali: 'Ali Raza', sara: 'Sara Malik', usman: 'Usman Tariq'});

  /// Puts a message in a chat without telling anyone.
  pb.Message put(String thread, String sender, String body, {DateTime? at, void Function(pb.Message m)? change}) {
    now = at ?? now.add(const Duration(seconds: 1));
    final m = pb.Message(id: uid(_ids++), senderId: sender, body: body, createdAt: now.toIso8601String());
    change?.call(m);
    messages[thread]!.add(m);
    final t = threads[thread]!
      ..lastMessage = ChatMessage.fromProto(m).excerpt
      ..lastMessageAt = m.createdAt
      ..lastSenderIsMe = sender == me;
    if (sender == me) {
      t.unread = 0;
    } else {
      t.unread += 1;
    }
    return m;
  }

  void publish(String thread, pb.Message m) => realtime.emit(threadTopic(thread), 'message.sent', {
    'id': m.id,
    'thread_id': thread,
    'sender_id': m.senderId,
    'body': m.body,
    'media_path': m.hasMedia() ? m.media.path : null,
    'media_width': m.hasMedia() ? m.media.width : null,
    'media_height': m.hasMedia() ? m.media.height : null,
    'reply_to_id': m.replyToId.isEmpty ? null : m.replyToId,
    'shared_post_id': m.sharedPostId.isEmpty ? null : m.sharedPostId,
    'shared': m.shared,
    'created_at': m.createdAt,
  });

  /// Someone else's message, live.
  pb.Message receive(String thread, String sender, String body, {void Function(pb.Message m)? change}) {
    final m = put(thread, sender, body, change: change);
    publish(thread, m);
    badge(thread);
    return m;
  }

  void badge(String thread) => realtime.emit(userTopic(me), 'badge', {
    'key': 'chat',
    'count': threads.values.fold<int>(0, (sum, t) => sum + t.unread),
    'thread_id': thread,
    'muted': threads[thread]!.muted,
    'request': false,
  });

  Future<void> _call(String name, [String detail = '']) async {
    calls.add(detail.isEmpty ? name : '$name $detail');
    if (holds[name] case final hold?) await hold.future;
    if (failures[name] case final failure?) throw failure;
  }

  pb.Message _message(String id) => messages.values.expand((m) => m).firstWhere((m) => m.id == id);
  String _threadOf(String id) => messages.entries.firstWhere((e) => e.value.any((m) => m.id == id)).key;

  void register(connect_test.FakeTransportBuilder b) {
    b
      ..unary(MessagingService.myThreads, (_, _) async {
        await _call('myThreads');
        return pb.MyThreadsResponse(threads: [for (final t in threads.values) if (t.type != 'dm' || messages[t.id]!.isNotEmpty) t.deepCopy()]);
      })
      ..unary(MessagingService.getThread, (r, _) async {
        await _call('getThread');
        final t = threads[r.threadId];
        if (t == null) throw fakeRefusal('messaging', 'not_in_chat', code: connect.Code.permissionDenied);
        return pb.GetThreadResponse(thread: t.deepCopy(), canPin: t.type != 'dm');
      })
      ..unary(MessagingService.threadPeople, (r, _) async {
        await _call('threadPeople');
        return pb.ThreadPeopleResponse(
          people: [
            for (final MapEntry(key: id, value: name) in (people[r.threadId] ?? const <String, String>{}).entries)
              pb.ThreadPeopleResponse_Person(userId: id, name: name, username: name.split(' ').first.toLowerCase(), isMe: id == me),
          ],
        );
      })
      ..unary(MessagingService.threadMessages, (r, _) async {
        await _call('threadMessages', '${r.before.isEmpty ? 'newest' : r.before} ${r.limit}');
        final before = r.before.isEmpty ? null : DateTime.parse(r.before);
        final found = [for (final m in messages[r.threadId] ?? const <pb.Message>[]) if (before == null || DateTime.parse(m.createdAt).isBefore(before)) m.deepCopy()];
        return pb.ThreadMessagesResponse(messages: found.reversed.take(r.limit));
      })
      ..unary(MessagingService.sendMessage, (r, context) async {
        final attempt = context.requestHeaders['idempotency-key']!;
        attempts.add(attempt);
        await _call('sendMessage', r.body);
        if (_done[attempt] case final id?) return pb.SendMessageResponse(messageId: id);
        sends.add(r);
        final m = put(
          r.threadId,
          me,
          r.body,
          change: (m) {
            if (r.hasMedia()) m.media = r.media;
            if (r.replyToId.isNotEmpty) {
              m
                ..replyToId = r.replyToId
                ..replySenderId = _message(r.replyToId).senderId
                ..replyExcerpt = _message(r.replyToId).body;
            }
          },
        );
        _done[attempt] = m.id;
        if (echo) publish(r.threadId, m);
        return pb.SendMessageResponse(messageId: m.id);
      })
      ..unary(MessagingService.editMessage, (r, _) async {
        await _call('editMessage', r.body);
        _message(r.messageId)
          ..body = r.body
          ..editedAt = now.toIso8601String();
        realtime.emit(threadTopic(_threadOf(r.messageId)), 'message.edited', {'id': r.messageId, 'body': r.body});
        return pb.EditMessageResponse();
      })
      ..unary(MessagingService.deleteMessage, (r, _) async {
        await _call('deleteMessage', r.messageId);
        _message(r.messageId)
          ..body = ''
          ..deleted = true
          ..clearMedia();
        realtime.emit(threadTopic(_threadOf(r.messageId)), 'message.deleted', {'id': r.messageId});
        return pb.DeleteMessageResponse();
      })
      ..unary(MessagingService.toggleReaction, (r, _) async {
        await _call('toggleReaction', r.emoji);
        final m = _message(r.messageId);
        final next = react(ChatMessage.reactionsFrom(m.reactions), r.emoji);
        m.reactions
          ..clear()
          ..addAll([for (final x in next) pb.Reaction(emoji: x.emoji, count: x.count, mine: x.mine)]);
        realtime.emit(threadTopic(_threadOf(r.messageId)), 'reaction.changed', {'message_id': r.messageId});
        return pb.ToggleReactionResponse(on: next.any((x) => x.mine));
      })
      ..unary(MessagingService.reactionSummary, (r, _) async {
        await _call('reactionSummary', '${r.messageIds.length}');
        return pb.ReactionSummaryResponse(messages: [for (final id in r.messageIds) if (_message(id).reactions.isNotEmpty) pb.ReactionSummaryResponse_Entry(messageId: id, reactions: _message(id).reactions)]);
      })
      ..unary(MessagingService.pinMessage, (r, _) async {
        await _call('pinMessage', '${r.pin}');
        final thread = _threadOf(r.messageId), m = _message(r.messageId)..pinned = r.pin;
        pins[thread] = [
          ...?pins[thread]?.where((p) => p.messageId != r.messageId),
          if (r.pin) pb.ThreadPinsResponse_Pin(messageId: r.messageId, senderId: m.senderId, excerpt: m.body),
        ];
        return pb.PinMessageResponse();
      })
      ..unary(MessagingService.threadPins, (r, _) async {
        await _call('threadPins');
        return pb.ThreadPinsResponse(pins: pins[r.threadId] ?? const []);
      })
      ..unary(MessagingService.markThreadRead, (r, _) async {
        await _call('markThreadRead', r.threadId);
        threads[r.threadId]!.unread = 0;
        return pb.MarkThreadReadResponse();
      })
      ..unary(MessagingService.markThreadDelivered, (r, _) async {
        await _call('markThreadDelivered', r.threadId);
        return pb.MarkThreadDeliveredResponse();
      })
      ..unary(MessagingService.dmReceipt, (r, _) async {
        await _call('dmReceipt');
        return pb.DmReceiptResponse(readAt: threads[r.threadId]!.otherReadAt);
      })
      ..unary(MessagingService.muteThread, (r, _) async {
        await _call('muteThread', '${r.hours}');
        threads[r.threadId]!.muted = r.hours > 0;
        return pb.MuteThreadResponse();
      })
      ..unary(MessagingService.pinThread, (r, _) async {
        await _call('pinThread', '${r.pin}');
        threads[r.threadId]!.pinnedAt = r.pin ? now.toIso8601String() : '';
        return pb.PinThreadResponse();
      })
      ..unary(MessagingService.archiveThread, (r, _) async {
        await _call('archiveThread', '${r.archive}');
        threads[r.threadId]!.archivedAt = r.archive ? now.toIso8601String() : '';
        return pb.ArchiveThreadResponse();
      })
      ..unary(MessagingService.respondDmRequest, (r, _) async {
        await _call('respondDmRequest', '${r.accept}');
        if (r.accept) {
          threads[r.threadId]!
            ..requestState = 'accepted'
            ..requestIncoming = false;
        } else {
          threads.remove(r.threadId);
        }
        return pb.RespondDmRequestResponse();
      })
      ..unary(MessagingService.leaveThread, (r, _) async {
        await _call('leaveThread');
        threads.remove(r.threadId);
        return pb.LeaveThreadResponse();
      })
      ..unary(MessagingService.getOrCreateDm, (r, _) async {
        await _call('getOrCreateDm', r.username);
        return pb.GetOrCreateDmResponse(threadId: dm);
      })
      ..unary(MessagingService.searchChats, (r, _) async {
        await _call('searchChats', r.q);
        return pb.SearchChatsResponse(
          hits: [
            for (final MapEntry(key: thread, value: list) in messages.entries)
              for (final m in list)
                if ((r.threadId.isEmpty || r.threadId == thread) && m.body.toLowerCase().contains(r.q.toLowerCase()))
                  pb.SearchChatsResponse_Hit(messageId: m.id, threadId: thread, threadTitle: threads[thread]!.title, senderName: people[thread]![m.senderId], excerpt: m.body, createdAt: m.createdAt),
          ],
        );
      })
      ..unary(MessagingService.unreadChatCount, (_, _) => pb.UnreadChatCountResponse(count: threads.values.fold<int>(0, (sum, t) => sum + t.unread)))
      ..unary(MessagingService.imageLinks, (r, _) async {
        await _call('imageLinks', '${r.paths.length}');
        return pb.ImageLinksResponse(links: [for (final path in r.paths) pb.ImageLinksResponse_Link(path: path, url: 'https://media.example/$path')]);
      })
      ..unary(ContentService.postCards, (r, _) async {
        await _call('postCards', '${r.postIds.length}');
        return PostCardsResponse(cards: [for (final p in posts) if (r.postIds.contains(p.id)) p]);
      })
      ..unary(PeopleService.listFriends, (_, _) async {
        await _call('listFriends');
        return ListFriendsResponse(friends: [for (final f in friends) ListFriendsResponse_Friend(person: f)]);
      })
      ..unary(PeopleService.getMyProfile, (_, _) async {
        await _call('getMyProfile');
        return GetMyProfileResponse(showActive: showActive);
      });
  }

  late final api = FakeApiClient(register);

  List<Override> get overrides => [
    sessionStoreProvider.overrideWithValue(session),
    apiClientProvider.overrideWithValue(api),
    realtimeClientProvider.overrideWithValue(realtime),
    pushClientProvider.overrideWithValue(push),
    mediaUploaderProvider.overrideWithValue(media),
    webOpenerProvider.overrideWithValue(web),
    chatDiskProvider.overrideWithValue(disk),
    pickPhotoProvider.overrideWithValue(() async => photo),
  ];

  ProviderContainer container() {
    final container = ProviderContainer(overrides: overrides, retry: (_, _) => null);
    addTearDown(container.dispose);
    return container;
  }
}

/// [FileChatDisk] without the files.
class MemoryChatDisk implements ChatDisk {
  final states = <String, Map<String, Object?>>{};
  final images = <String, Uint8List>{};
  int cleared = 0;
  bool full = false;

  @override
  Future<Map<String, Object?>?> read(String name) async => states[name];
  @override
  Future<void> write(String name, Map<String, Object?> state) async => states[name] = state;
  @override
  Future<String> keepImage(String id, Uint8List bytes) async {
    if (full) throw StateError('full');
    images[id] = bytes;
    return id;
  }

  @override
  Future<Uint8List?> readImage(String address) async => images[address];
  @override
  ImageProvider imageAt(String address) => const DrawnImage();
  @override
  Future<void> dropImages({Set<String> keep = const {}}) async => images.removeWhere((id, _) => !keep.contains(id));
  @override
  Future<void> clear() async {
    cleared++;
    states.clear();
    images.clear();
  }
}

/// A photo that needs no network and no decoding.
class DrawnImage extends ImageProvider<DrawnImage> {
  const DrawnImage();

  @override
  Future<DrawnImage> obtainKey(ImageConfiguration configuration) => SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(DrawnImage key, ImageDecoderCallback decode) {
    final recorder = ui.PictureRecorder();
    Canvas(recorder)
      ..drawColor(const Color(0xFF5B8DB8), BlendMode.src)
      ..drawCircle(const Offset(90, 24), 12, Paint()..color = const Color(0xFFF2D06B))
      ..drawRect(const Rect.fromLTWH(0, 54, 120, 26), Paint()..color = const Color(0xFF4F7D4F));
    return OneFrameImageStreamCompleter(SynchronousFuture(ImageInfo(image: recorder.endRecording().toImageSync(120, 80))));
  }
}

/// Every photo by address is [DrawnImage], for this test.
void drawPhotos() {
  SkImages.provider = (_) => const DrawnImage();
  addTearDown(() => SkImages.provider = SkImages.plain);
}

/// The chat routes over a bar of tabs, with a page that names itself for every other path.
Future<GoRouter> pumpChat(WidgetTester tester, FakeChat chat, {String at = '/chat', double textScale = 1, Brightness brightness = Brightness.light}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = phone;
  addTearDown(tester.view.reset);
  await chat.realtime.connect();
  Widget page(GoRouterState state) => Scaffold(appBar: AppBar(), body: Text('page ${state.uri}'));
  final router = GoRouter(
    initialLocation: at,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => shell,
        branches: [
          StatefulShellBranch(routes: chatTabRoutes),
          StatefulShellBranch(routes: [GoRoute(path: '/me', builder: (_, state) => page(state))]),
        ],
      ),
      ...chatRoutes,
      for (final path in ['/post/:id', '/profile/:name', '/events/:id', '/friends', '/ventures/:id']) GoRoute(path: path, builder: (_, state) => page(state)),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: chat.overrides,
      retry: (_, _) => null,
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: skTheme(brightness),
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQueryData(size: phone, textScaler: TextScaler.linear(textScale), disableAnimations: true),
          child: child!,
        ),
      ),
    ),
  );
  await settle(tester);
  return router;
}

/// Lets reads, their small delays and the frames after them finish. The clock moves by a second.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
