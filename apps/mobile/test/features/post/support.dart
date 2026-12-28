import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:skilient/core/config/app_env.dart';
import 'package:skilient/core/fakes/fakes.dart';
import 'package:skilient/core/storage/key_value_store.dart';
import 'package:skilient/core/theme/theme.dart';
import 'package:skilient/core/ui/image_source.dart';
import 'package:skilient/features/feed/feed_cache.dart';
import 'package:skilient/features/feed/routes.dart';
import 'package:skilient/features/notifications/routes.dart';
import 'package:skilient/features/post/composer.dart';
import 'package:skilient/features/post/links.dart';
import 'package:skilient/features/post/routes.dart';
import 'package:skilient/features/post/share_sheet.dart';
import 'package:skilient/features/profile/routes.dart';
import 'package:skilient/gen/skilient/content/v1/content.connect.spec.dart' show ContentService;
import 'package:skilient/gen/skilient/content/v1/content.pb.dart';
import 'package:skilient/gen/skilient/messaging/v1/messaging.connect.spec.dart' show MessagingService;
import 'package:skilient/gen/skilient/messaging/v1/messaging.pb.dart' hide Media;
import 'package:skilient/gen/skilient/people/v1/people.connect.spec.dart' show PeopleService;
import 'package:skilient/gen/skilient/people/v1/people.pb.dart';
import 'package:skilient/gen/skilient/ranking/v1/ranking.connect.spec.dart' show RankingService;
import 'package:skilient/gen/skilient/ranking/v1/ranking.pb.dart';
import 'package:skilient/providers.dart';

import '../../support/pump.dart';
import '../auth/support.dart' show Api;

/// Every label on these screens is written against this moment: 14:30 on Monday 28 December 2026 in Pakistan.
final now = DateTime.utc(2026, 12, 28, 9, 30);
String ago(Duration time) => now.subtract(time).toIso8601String();

/// Ids are readable, so a failing test says which post it was about.
String id(int n) => '00000000-0000-4000-8000-${'$n'.padLeft(12, '0')}';

const webHost = 'https://pr-1.skilient.com';

PostCard card(
  int n, {
  String type = 'general',
  String body = 'Finished the first version of our timetable planner tonight. It reads the PDF every department publishes.',
  String author = 'Hira Malik',
  String username = 'hira',
  bool mine = false,
  bool canEdit = false,
  bool global = false,
  String editedAt = '',
  String pinnedUntil = '',
  int comments = 0,
  List<Media> media = const [],
  PostCard_Event? event,
  PostCard_Poll? poll,
  PostCard_Link? link,
  Map<String, Object?>? venture,
  Map<String, Object?>? society,
  Duration age = const Duration(hours: 3),
}) => PostCard(
  id: id(n),
  type: type,
  audience: global ? 'global' : 'university',
  body: body,
  createdAt: ago(age),
  editedAt: editedAt,
  pinnedUntil: pinnedUntil,
  authorId: mine ? fakeUserId : 'user-$username',
  authorName: mine ? 'Ayesha Khan' : author,
  authorUsername: mine ? 'ayesha' : username,
  isMine: mine,
  canEdit: canEdit,
  commentCount: comments,
  media: media,
  event: event,
  poll: poll,
  link: link,
  ventureJson: venture == null ? '' : jsonEncode(venture),
  societyJson: society == null ? '' : jsonEncode(society),
);

PostCard_Poll openPoll({int myVote = 0, bool closed = false}) => PostCard_Poll(
  closesAt: '2026-12-30T09:30:00Z',
  closed: closed,
  myVote: myVote,
  total: 12,
  options: [
    PostCard_PollOption(position: 1, label: 'Main library', votes: myVote > 0 || closed ? 7 : -1),
    PostCard_PollOption(position: 2, label: 'Cafe near Gate 2', votes: myVote > 0 || closed ? 5 : -1),
  ],
);

PostCard_Event someEvent({String mine = ''}) =>
    PostCard_Event(startsAt: '2027-01-08T12:00:00Z', place: 'Auditorium, Block C', url: 'https://example.com/ideathon', going: 24, interested: 9, mine: mine);

const someInvite = {
  'id': 'v1',
  'title': 'Campus Rides',
  'type': 'startup',
  'status': 'recruiting',
  'members': 3,
  'team_size': 5,
  'is_member': false,
  'my_application': null,
  'roles': [
    {'title': 'Flutter developer', 'open': 1},
    {'title': 'Designer', 'open': 1},
  ],
  'team': null,
};

const shippedVenture = {
  'id': 'v2',
  'title': 'Timetable Planner',
  'type': 'project',
  'status': 'completed',
  'members': 3,
  'team_size': 3,
  'roles': <Object>[],
  'team': [
    {'name': 'Hira Malik', 'username': 'hira'},
    {'name': 'Bilal Ahmed', 'username': null},
    {'name': 'Sana Tariq', 'username': 'sana'},
  ],
};

SurveyForPostsResponse_Entry question(int n, {String answer = '', bool canChange = false, int informative = 0}) => SurveyForPostsResponse_Entry(
  postId: id(n),
  questionId: 1,
  question: 'Did you learn something?',
  dimension: 'informative',
  myAnswer: answer,
  canChange: canChange,
  publicLine: [if (informative > 0) SurveyForPostsResponse_PublicPart(dimension: 'informative', count: informative, phrase: 'find this informative')],
);

PostCommentsResponse_Comment comment(
  int n,
  String body, {
  String author = 'Bilal Ahmed',
  String username = 'bilal',
  int? parent,
  bool pinned = false,
  bool deleted = false,
  bool mine = false,
  bool canDelete = false,
}) => PostCommentsResponse_Comment(
  id: id(n),
  parentId: parent == null ? '' : id(parent),
  body: body,
  pinned: pinned,
  deleted: deleted,
  createdAt: ago(const Duration(minutes: 40)),
  authorName: mine ? 'Ayesha Khan' : author,
  authorUsername: mine ? 'ayesha' : username,
  isMine: mine,
  canDelete: canDelete || mine,
);

/// Content, and the parts of messaging, people and ranking a post needs, in memory. Writes behave as the services' do:
/// one action's key is carried out once, however often it arrives.
class FakePosts {
  FakePosts([List<PostCard> posts = const []]) : posts = {for (final p in posts) p.id: p}, ranked = [for (final p in posts) p.id];

  final Map<String, PostCard> posts;

  /// The feed's order; a page is [pageSize] of them.
  List<String> ranked;
  int pageSize = 20;
  String pinnedByUniversity = '', pinnedBySkilient = '';
  final surveys = <String, SurveyForPostsResponse_Entry>{};
  List<PostCommentsResponse_Comment> comments = [];
  Map<String, String> tiers = {'user-hira': 'flare'};
  List<ShareTargetsResponse_Target> chats = [
    ShareTargetsResponse_Target(id: 't1', type: 'dm', title: 'Hira Malik'),
    ShareTargetsResponse_Target(id: 't2', type: 'group', title: 'Campus Rides'),
    ShareTargetsResponse_Target(id: 't3', type: 'dm', title: 'Bilal Ahmed'),
  ];

  /// Reads and writes in order, with what matters in each.
  final calls = <String>[];

  /// Thrown by calls with this name until removed.
  final failures = <String, connect.ConnectException>{};

  /// Names of writes that are carried out while their answer is lost on the way.
  final lost = <String>{};
  final _done = <String, Object>{};

  static connect.ConnectException get offline => connect.ConnectException(connect.Code.unavailable, 'lost', cause: const SocketException('no network'));

  Iterable<String> named(String name) => calls.where((c) => c == name || c.startsWith('$name '));

  void _read(String name, [String detail = '']) {
    calls.add(detail.isEmpty ? name : '$name $detail');
    if (failures[name] case final f?) throw f;
  }

  Future<T> _write<T extends Object>(String name, String detail, connect.Headers headers, T Function() change) async {
    // The transport makes one for a write that brings none.
    final action = headers['idempotency-key'] ?? 'fresh ${calls.length}';
    if (_done['$name $action'] case final T first) return first;
    if (failures[name] case final f?) {
      calls.add('$name $detail refused');
      throw f;
    }
    calls.add('$name $detail'.trim());
    final reply = change();
    _done['$name $action'] = reply;
    if (lost.remove(name)) throw offline;
    return reply;
  }

  void _edit(String postId, void Function(PostCard card) change) {
    final copy = posts[postId]!.deepCopy();
    change(copy);
    posts[postId] = copy;
  }

  void register(Api b) {
    b
      ..unary(ContentService.feedPage, (req, ctx) async {
        _read('feedPage', '${req.audience} ${req.filter} ${req.cursor}'.trim());
        final from = req.cursor.isEmpty ? 0 : int.parse(req.cursor);
        final page = ranked.skip(from).take(pageSize).toList();
        final next = from + page.length;
        return FeedPageResponse(
          items: [for (final (i, postId) in page.indexed) FeedPageResponse_Item(postId: postId, rank: from + i + 1)],
          cards: [for (final postId in page) ?posts[postId]],
          nextCursor: next < ranked.length ? '$next' : '',
        );
      })
      ..unary(ContentService.listPosts, (req, ctx) async {
        _read('listPosts', '${req.scope} ${req.authorId} ${req.beforeId}'.trim());
        final own = [
          for (final p in posts.values)
            if (p.authorId == req.authorId) p,
        ];
        final from = req.beforeId.isEmpty ? 0 : own.indexWhere((p) => p.id == req.beforeId) + 1;
        return ListPostsResponse(
          posts: [for (final p in own.skip(from).take(req.limit)) ListPostsResponse_Entry(id: p.id, createdAt: p.createdAt)],
        );
      })
      ..unary(ContentService.postCards, (req, ctx) async {
        _read('postCards', req.postIds.map((i) => int.parse(i.substring(24))).join('+'));
        return PostCardsResponse(cards: [for (final postId in req.postIds) ?posts[postId]]);
      })
      ..unary(ContentService.pinnedUniversityAnnouncement, (req, ctx) async => PinnedUniversityAnnouncementResponse(postId: pinnedByUniversity))
      ..unary(ContentService.pinnedAnnouncement, (req, ctx) async => PinnedAnnouncementResponse(postId: pinnedBySkilient))
      ..unary(ContentService.surveyForPosts, (req, ctx) async {
        _read('surveyForPosts', '${req.postIds.length}');
        return SurveyForPostsResponse(entries: [for (final postId in req.postIds) ?surveys[postId]]);
      })
      ..unary(ContentService.recordViews, (req, ctx) => _write('recordViews', '${req.postIds.length}', ctx.requestHeaders, () => RecordViewsResponse(recorded: req.postIds.length)))
      ..unary(ContentService.answerSurvey, (req, ctx) => _write('answerSurvey', '${req.answer}', ctx.requestHeaders, AnswerSurveyResponse.new))
      ..unary(
        ContentService.votePoll,
        (req, ctx) => _write('votePoll', '${req.position}', ctx.requestHeaders, () {
          _edit(
            req.postId,
            (c) => c.poll
              ..myVote = req.position
              ..total += 1
              ..options.clear()
              ..options.addAll([
                PostCard_PollOption(position: 1, label: 'Main library', votes: 7 + (req.position == 1 ? 1 : 0)),
                PostCard_PollOption(position: 2, label: 'Cafe near Gate 2', votes: 5 + (req.position == 2 ? 1 : 0)),
              ]),
          );
          return VotePollResponse();
        }),
      )
      ..unary(ContentService.rsvpEvent, (req, ctx) => _write('rsvpEvent', req.status.isEmpty ? 'none' : req.status, ctx.requestHeaders, RsvpEventResponse.new))
      ..unary(ContentService.hidePost, (req, ctx) => _write('hidePost', '${req.hide}', ctx.requestHeaders, HidePostResponse.new))
      ..unary(
        ContentService.editPost,
        (req, ctx) => _write('editPost', req.body, ctx.requestHeaders, () {
          _edit(
            req.postId,
            (c) => c
              ..body = req.body
              ..editedAt = ago(Duration.zero),
          );
          return EditPostResponse();
        }),
      )
      ..unary(
        ContentService.deletePost,
        (req, ctx) => _write('deletePost', '', ctx.requestHeaders, () {
          posts.remove(req.postId);
          return DeletePostResponse();
        }),
      )
      ..unary(
        ContentService.createPost,
        (req, ctx) =>
            _write('createPost', '${req.type} ${req.audience} ${req.body} ${req.media.map((m) => m.path).join('+')}${req.poll.options.join('|')}'.trim(), ctx.requestHeaders, () {
              final n = 900 + posts.length;
              posts[id(n)] = card(n, mine: true, body: req.body, age: Duration.zero, type: req.type, global: req.audience == 'global');
              return CreatePostResponse(postId: id(n));
            }),
      )
      ..unary(ContentService.postComments, (req, ctx) async {
        _read('postComments');
        return PostCommentsResponse(comments: comments);
      })
      ..unary(
        ContentService.addComment,
        (req, ctx) => _write('addComment', '${req.body}${req.parentId.isEmpty ? '' : ' under ${int.parse(req.parentId.substring(24))}'}', ctx.requestHeaders, () {
          final n = 500 + comments.length;
          comments = [...comments, comment(n, req.body, mine: true, parent: req.parentId.isEmpty ? null : int.parse(req.parentId.substring(24)))];
          return AddCommentResponse(commentId: id(n));
        }),
      )
      ..unary(
        ContentService.deleteComment,
        (req, ctx) => _write('deleteComment', '', ctx.requestHeaders, () {
          comments = [for (final c in comments) c.id == req.commentId ? (c.deepCopy()..deleted = true) : c];
          return DeleteCommentResponse();
        }),
      )
      ..unary(
        ContentService.pinComment,
        (req, ctx) => _write('pinComment', '${req.pin}', ctx.requestHeaders, () {
          comments = [for (final c in comments) c.id == req.commentId ? (c.deepCopy()..pinned = req.pin) : c];
          return PinCommentResponse();
        }),
      )
      ..unary(ContentService.postInsights, (req, ctx) async {
        _read('postInsights');
        return PostInsightsResponse(
          rows: [PostInsightsResponse_Row(dimension: 'informative', label: 'Informative', ticks: 14, crosses: 2)],
        );
      })
      ..unary(MessagingService.shareTargets, (req, ctx) async {
        _read('shareTargets', req.q);
        return ShareTargetsResponse(targets: chats.where((t) => t.title.toLowerCase().contains(req.q.toLowerCase())));
      })
      ..unary(
        MessagingService.sharePost,
        (req, ctx) => _write(
          'sharePost',
          '${req.threadIds.join('+')} ${req.note}'.trim(),
          ctx.requestHeaders,
          () => SharePostResponse(messageIds: [for (final t in req.threadIds) 'message-$t']),
        ),
      )
      ..unary(MessagingService.undoShare, (req, ctx) => _write('undoShare', req.messageIds.join('+'), ctx.requestHeaders, () => UndoShareResponse(removed: req.messageIds.length)))
      ..unary(PeopleService.muteUser, (req, ctx) => _write('muteUser', '${req.username} ${req.mute}', ctx.requestHeaders, MuteUserResponse.new))
      ..unary(PeopleService.blockUser, (req, ctx) => _write('blockUser', req.username, ctx.requestHeaders, BlockUserResponse.new))
      ..unary(
        PeopleService.listFriends,
        (req, ctx) async => ListFriendsResponse(
          friends: [
            ListFriendsResponse_Friend(
              person: PersonCard(username: 'sana', fullName: 'Sana Tariq'),
            ),
          ],
        ),
      )
      ..unary(RankingService.tiersFor, (req, ctx) async {
        _read('tiersFor', '${req.userIds.length}');
        return TiersForResponse(
          tiers: [
            for (final userId in req.userIds)
              if (tiers[userId] case final tier?) UserTier(userId: userId, tier: tier),
          ],
        );
      });
  }
}

/// A draft, or anything else kept by name.
class MemoryStore implements KeyValueStore {
  final kept = <String, String>{};

  @override
  Future<String?> read(String key) async => kept[key];
  @override
  Future<void> write(String key, String value) async => kept[key] = value;
  @override
  Future<void> delete(String key) async => kept.remove(key);
}

class MemoryFeedCache implements FeedCache {
  final kept = <String, FeedPageResponse>{};

  @override
  Future<FeedPageResponse?> read(String userId) async => kept[userId];
  @override
  Future<void> write(String userId, FeedPageResponse page) async => kept[userId] = page;
  @override
  Future<void> clear() async => kept.clear();
}

/// A signed-in student over [api], with time standing still and nothing outside this process.
class Phone {
  Phone({required this.api, Map<String, Object?>? gate, this.overrides = const []}) : session = FakeSessionStore(fakeSession(gate: gate));

  final void Function(Api b) api;
  final List<Override> overrides;
  final FakeSessionStore session;
  final realtime = FakeRealtimeClient();
  final web = FakeWebOpener();
  final uploader = FakeMediaUploader();
  final drafts = MemoryStore();
  final feed = MemoryFeedCache();
  final sharedOutside = <Uri>[];
  late GoRouter router;

  List<Override> get all => [
    sessionStoreProvider.overrideWithValue(session),
    appEnvProvider.overrideWithValue(AppEnv(flavor: AppFlavor.preview, webUrl: Uri.parse(webHost))),
    apiClientProvider.overrideWithValue(FakeApiClient(api)),
    realtimeClientProvider.overrideWithValue(realtime),
    webOpenerProvider.overrideWithValue(web),
    mediaUploaderProvider.overrideWithValue(uploader),
    nowProvider.overrideWithValue(() => now),
    draftStoreProvider.overrideWithValue(drafts),
    feedCacheProvider.overrideWithValue(feed),
    systemShareProvider.overrideWithValue((url) async => sharedOutside.add(url)),
    ...overrides,
  ];

  String get location => router.state.uri.toString();

  /// These features' own routes at [at]; any other page says its address.
  Future<void> open(WidgetTester tester, String at, {Brightness brightness = Brightness.light, double textScale = 1, bool settle = true}) async {
    picturesFromHere();
    // A tap that lands on nothing is a broken test, not a warning.
    WidgetController.hitTestWarningShouldBeFatal = true;
    router = GoRouter(
      initialLocation: at,
      routes: [
        ...feedTabRoutes,
        ...postRoutes,
        ...notificationRoutes,
        ...profileRoutes,
        for (final path in ['/chat/:id', '/events', '/me', '/me/score', '/settings/notifications', '/settings/github', '/friends', '/explore'])
          GoRoute(
            path: path,
            builder: (context, state) => Scaffold(appBar: AppBar(), body: Text('page ${state.uri}')),
          ),
      ],
      onException: (context, state, router) {
        unawaited(web.open('${state.uri}'));
        if (router.routerDelegate.currentConfiguration.isEmpty) router.go('/me');
      },
    );
    addTearDown(router.dispose);
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = phone;
    addTearDown(tester.view.reset);
    tester.platformDispatcher
      ..accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true)
      ..textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        retry: (_, _) => null,
        overrides: all,
        child: MaterialApp.router(debugShowCheckedModeBanner: false, theme: skTheme(brightness), routerConfig: router),
      ),
    );
    if (settle) await tester.pumpAndSettle();
  }

  ProviderContainer container(WidgetTester tester) => ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
}

/// Photos come from the app's own pictures instead of the network.
void picturesFromHere() {
  SkImages.provider = (url) => AssetImage(switch (url.codeUnits.fold(0, (sum, c) => sum + c) % 3) {
    0 => 'assets/objects/campus.webp',
    1 => 'assets/objects/chai.webp',
    _ => 'assets/objects/bulb.webp',
  });
  addTearDown(() => SkImages.provider = SkImages.plain);
}

/// Presses something, first bringing it to the middle of the screen: at the edge it can be under a bar.
Future<void> tap(WidgetTester tester, Finder target) async {
  // A field being typed in keeps scrolling itself back into view.
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  await Scrollable.ensureVisible(tester.element(target), alignment: 0.5);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

/// Loads the pictures on screen, which a test otherwise leaves blank.
Future<void> settlePictures(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.runAsync(() async {
    for (final element in find.byType(Image).evaluate().toList()) {
      await precacheImage((element.widget as Image).image, element);
    }
  });
  await tester.pumpAndSettle();
}

/// A screen's state in light and dark, readable by TalkBack, and with text at 1.3.
void screenStates(String name, String golden, Phone Function() phone, String at, {Future<void> Function(WidgetTester tester)? then}) {
  Future<void> ready(WidgetTester tester) async {
    await then?.call(tester);
    await settlePictures(tester);
  }

  for (final brightness in Brightness.values) {
    testWidgets('$name (${brightness.name})', (tester) async {
      await phone().open(tester, at, brightness: brightness);
      await ready(tester);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/${golden}_${brightness.name}.png'));
      await tester.pumpWidget(const SizedBox());
    });
  }
  testWidgets('$name is accessible, and fits text at 1.3', (tester) async {
    await phone().open(tester, at);
    await ready(tester);
    await expectAccessible(tester);
    await tester.pumpWidget(const SizedBox());
    await phone().open(tester, at, textScale: 1.3);
    await ready(tester);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
