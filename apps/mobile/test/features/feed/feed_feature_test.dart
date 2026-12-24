import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:skilient_mobile/core/auth/token_store.dart';
import 'package:skilient_mobile/core/models/auth_models.dart';
import 'package:skilient_mobile/core/network/api_config.dart';
import 'package:skilient_mobile/core/network/media_uploader.dart';
import 'package:skilient_mobile/core/network/realtime_socket.dart';
import 'package:skilient_mobile/core/network/skilient_rpc_client.dart';
import 'package:skilient_mobile/core/providers.dart';
import 'package:skilient_mobile/core/theme/skilient_theme.dart';
import 'package:skilient_mobile/core/widgets/widgets.dart';
import 'package:skilient_mobile/features/feed/feed_controller.dart';
import 'package:skilient_mobile/features/feed/feed_feature.dart';
import 'package:skilient_mobile/features/feed/feed_models_ext.dart';
import 'package:skilient_mobile/features/feed/leaderboard_screen.dart';
import 'package:skilient_mobile/features/feed/post_composer_screen.dart';
import 'package:skilient_mobile/features/feed/post_detail_screen.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

const _testConfig = ApiConfig(
  apiBaseUrl: 'https://api.skilient.test',
  realtimeUrl: 'wss://rt.skilient.test/realtime',
  mediaBaseUrl: 'https://media.skilient.test',
);

SessionTokens _makeTokens() => SessionTokens(
      accessToken: 'at-feed-test',
      refreshToken: 'rt-feed-test',
      expiresAt: DateTime.utc(2027, 1, 1),
      sessionId: 'sess-1',
      aal: 'aal1',
    );

class _FakeWebSocketSink implements WebSocketSink {
  _FakeWebSocketSink(this.onAdd);

  final void Function(dynamic data) onAdd;
  final List<Map<String, dynamic>> sentFrames = [];
  bool closed = false;

  @override
  void add(dynamic data) {
    final decoded = jsonDecode(data.toString());
    if (decoded is Map) {
      sentFrames.add(Map<String, dynamic>.from(decoded));
    }
    onAdd(data);
  }

  @override
  void addError(Object error, [StackTrace? stackTrace]) {}

  @override
  Future<void> addStream(Stream<dynamic> stream) async {
    await for (final item in stream) {
      add(item);
    }
  }

  @override
  Future<void> close([int? closeCode, String? closeReason]) async {
    closed = true;
  }

  @override
  Future<void> get done => Future.value();
}

class _FakeWebSocketChannel implements WebSocketChannel {
  _FakeWebSocketChannel() {
    _sink = _FakeWebSocketSink((data) {
      final map = jsonDecode(data.toString()) as Map<String, dynamic>;
      if (map['type'] == 'auth') {
        incoming.add(jsonEncode({'type': 'ready'}));
      }
    });
  }

  final StreamController<dynamic> incoming =
      StreamController<dynamic>.broadcast();
  late final _FakeWebSocketSink _sink;

  void pushServerFrame(Map<String, dynamic> frame) {
    incoming.add(jsonEncode(frame));
  }

  @override
  int? get closeCode => null;

  @override
  String? get closeReason => null;

  @override
  String? get protocol => null;

  @override
  Future<void> get ready => Future.value();

  @override
  WebSocketSink get sink => _sink;

  @override
  Stream<dynamic> get stream => incoming.stream;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _PassthroughEncoder implements ImageEncoder {
  @override
  Future<EncodedImage> encodeWebp(
    Uint8List input, {
    int maxDimension = 1920,
    int quality = 82,
  }) async {
    return EncodedImage(bytes: input, width: 640, height: 480);
  }
}

class _RecordedRpcCall {
  const _RecordedRpcCall({
    required this.service,
    required this.method,
    required this.body,
    required this.headers,
  });

  final String service;
  final String method;
  final Map<String, dynamic> body;
  final Map<String, String> headers;
}

/// Builds a mock RPC client recording every call and delegating to [handler].
SkilientRpcClient _makeMockRpc(
  List<_RecordedRpcCall> recorded,
  Future<http.Response> Function(String service, String method, Map<String, dynamic> body, http.Request req) handler,
) {
  final httpClient = MockClient((req) async {
    final segments = req.url.pathSegments;
    // /api/mobile/rpc/{service}/{method}
    final service = segments[segments.length - 2];
    final method = segments.last;
    final body = req.body.isEmpty
        ? <String, dynamic>{}
        : Map<String, dynamic>.from(jsonDecode(req.body) as Map);
    recorded.add(
      _RecordedRpcCall(
        service: service,
        method: method,
        body: body,
        headers: Map<String, String>.from(req.headers),
      ),
    );
    return handler(service, method, body, req);
  });

  return SkilientRpcClient(
    config: _testConfig,
    tokenStore: MemoryTokenStore(_makeTokens()),
    httpClient: httpClient,
    clock: () => DateTime.utc(2026, 12, 23, 10, 0, 0),
  );
}

Widget _buildRoutedTestApp({
  required SkilientRpcClient rpc,
  RealtimeSocket? socket,
  MediaUploader? uploader,
  PostPhotoPicker? photoPicker,
  String initialLocation = '/feed',
  List<String>? navigatedPaths,
}) {
  final router = GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/feed',
        builder: (_, _) => const FeedTabScreen(),
      ),
      ...feedRoutes(),
      GoRoute(
        path: '/u/:username',
        builder: (_, state) {
          final username = state.pathParameters['username'] ?? '';
          navigatedPaths?.add('/u/$username');
          return Scaffold(body: Text('Profile @$username'));
        },
      ),
    ],
  );

  return ProviderScope(
    overrides: [
      apiConfigProvider.overrideWithValue(_testConfig),
      rpcClientProvider.overrideWithValue(rpc),
      if (socket != null) realtimeSocketProvider.overrideWithValue(socket),
      if (uploader != null) mediaUploaderProvider.overrideWithValue(uploader),
      if (photoPicker != null)
        postPhotoPickerProvider.overrideWithValue(photoPicker),
    ],
    child: MaterialApp.router(
      theme: SkilientTheme.light(),
      routerConfig: router,
    ),
  );
}

Map<String, dynamic> _samplePollPost({
  int myVote = 0,
  int opt1Votes = -1,
  int opt2Votes = -1,
  int total = 12,
}) =>
    {
      'id': 'post-poll-1',
      'type': 'poll',
      'audience': 'university',
      'body': 'Which lab workshop should we run before finals?',
      'createdAt': '2026-12-23T08:00:00Z',
      'authorId': 'user-ayesha',
      'authorUsername': 'ayesha_k',
      'authorName': 'Ayesha Khan',
      'isMine': false,
      'canEdit': false,
      'commentCount': 3,
      'poll': {
        'closesAt': '2026-12-25T08:00:00Z',
        'closed': false,
        'myVote': myVote,
        'total': total,
        'options': [
          {'position': 1, 'label': 'Systems design', 'votes': opt1Votes},
          {'position': 2, 'label': 'Flutter perf', 'votes': opt2Votes},
        ],
      },
    };

Map<String, dynamic> _sampleEventPost() => {
      'id': 'post-event-1',
      'type': 'event',
      'audience': 'university',
      'body': 'LUMS Builder Demo Night in SDSB Auditorium',
      'createdAt': '2026-12-23T07:00:00Z',
      'authorId': 'user-bilal',
      'authorUsername': 'bilal_m',
      'authorName': 'Bilal Malik',
      'isMine': true,
      'canEdit': true,
      'commentCount': 1,
      'event': {
        'startsAt': '2026-12-28T14:00:00Z',
        'place': 'SDSB Auditorium',
        'url': 'https://skilient.com/events/demo-night',
        'going': 18,
        'interested': 9,
        'mine': '',
      },
    };

void main() {
  setUpAll(() {
    SkilientTypography.useSystemFallback = true;
  });

  group('FeedTabScreen & FeedController', () {
    testWidgets(
        'renders ranked feed, hydrates tiers & SurveyStrip, and NEVER renders likes/saves',
        (tester) async {
      final calls = <_RecordedRpcCall>[];
      final rpc = _makeMockRpc(calls, (service, method, body, _) async {
        if (service == 'content' && method == 'FeedPage') {
          return http.Response(
            jsonEncode({
              'items': [
                {'postId': 'post-poll-1', 'rank': 1},
                {'postId': 'post-event-1', 'rank': 2},
              ],
              'nextCursor': '',
              'cards': [_samplePollPost(), _sampleEventPost()],
            }),
            200,
          );
        }
        if (service == 'ranking' && method == 'TiersFor') {
          return http.Response(
            jsonEncode({
              'tiers': [
                {'userId': 'user-ayesha', 'tier': 'radiant'},
                {'userId': 'user-bilal', 'tier': 'flare'},
              ],
            }),
            200,
          );
        }
        if (service == 'content' && method == 'SurveyForPosts') {
          return http.Response(
            jsonEncode({
              'entries': [
                {
                  'postId': 'post-poll-1',
                  'questionId': 7,
                  'question': 'Was this post informative?',
                  'dimension': 'informative',
                  'myAnswer': '',
                  'canChange': true,
                  'publicLine': [
                    {
                      'dimension': 'informative',
                      'count': 6,
                      'phrase': 'people find this informative',
                    },
                  ],
                },
              ],
            }),
            200,
          );
        }
        return http.Response(jsonEncode({}), 200);
      });

      final socket = RealtimeSocket(
        url: _testConfig.realtimeUrl,
        tokenProvider: () async => 'at-feed-test',
        channelFactory: (_) => _FakeWebSocketChannel(),
      );
      addTearDown(socket.dispose);

      await tester.pumpWidget(_buildRoutedTestApp(rpc: rpc, socket: socket));
      await tester.pumpAndSettle();

      expect(find.text('Ayesha Khan'), findsOneWidget);
      expect(find.text('Radiant'), findsOneWidget);
      expect(
        find.text('Which lab workshop should we run before finals?'),
        findsOneWidget,
      );
      expect(find.text('Was this post informative?'), findsOneWidget);
      expect(find.text('6 people find this informative'), findsOneWidget);
      expect(find.text('Share to chat'), findsWidgets);

      // Strict Skilient product ban: ZERO likes, saves, upvotes, bookmarks, or reactions on posts.
      expect(find.textContaining('Like'), findsNothing);
      expect(find.textContaining('Save'), findsNothing);
      expect(find.textContaining('Bookmark'), findsNothing);
      expect(find.textContaining('Upvote'), findsNothing);
      expect(find.textContaining('React'), findsNothing);
      expect(find.byIcon(Icons.favorite), findsNothing);
      expect(find.byIcon(Icons.favorite_border), findsNothing);
      expect(find.byIcon(Icons.thumb_up), findsNothing);
      expect(find.byIcon(Icons.thumb_up_outlined), findsNothing);
      expect(find.byIcon(Icons.bookmark), findsNothing);
      expect(find.byIcon(Icons.bookmark_border), findsNothing);

      // Tap SurveyStrip "Yes" -> calls content/AnswerSurvey with lowerCamelCase payload.
      await tester.tap(find.byTooltip('Yes'));
      await tester.pumpAndSettle();

      final surveyCall = calls.where(
        (c) => c.service == 'content' && c.method == 'AnswerSurvey',
      );
      expect(surveyCall.length, 1);
      expect(surveyCall.first.body['postId'], 'post-poll-1');
      expect(surveyCall.first.body['answer'], isTrue);
    });

    testWidgets(
        'switches University to Global scope, filters by Shipped, and shows Realtime New Posts pill',
        (tester) async {
      final calls = <_RecordedRpcCall>[];
      final fakeChannel = _FakeWebSocketChannel();
      final socket = RealtimeSocket(
        url: _testConfig.realtimeUrl,
        tokenProvider: () async => 'at-feed-test',
        channelFactory: (_) => fakeChannel,
      );
      addTearDown(socket.dispose);
      await socket.connect();

      final rpc = _makeMockRpc(calls, (service, method, body, _) async {
        if (service == 'content' && method == 'FeedPage') {
          final audience = body['audience'] as String;
          final filter = body['filter'] as String;
          return http.Response(
            jsonEncode({
              'items': [
                {'postId': 'post-$audience-$filter', 'rank': 1},
              ],
              'nextCursor': '',
              'cards': [
                {
                  'id': 'post-$audience-$filter',
                  'type': filter == 'shipped' ? 'shipped' : 'general',
                  'audience': audience,
                  'body': 'Body for $audience/$filter',
                  'createdAt': '2026-12-23T09:00:00Z',
                  'authorId': 'u-1',
                  'authorUsername': 'zain',
                  'authorName': 'Zain Ali',
                  'commentCount': 0,
                },
              ],
            }),
            200,
          );
        }
        return http.Response(jsonEncode({}), 200);
      });

      await tester.pumpWidget(_buildRoutedTestApp(rpc: rpc, socket: socket));
      await tester.pumpAndSettle();

      expect(find.text('Body for university/all'), findsOneWidget);

      // Switch to Global scope.
      await tester.tap(find.byKey(const Key('feed-scope-global')));
      await tester.pumpAndSettle();

      expect(find.text('Body for global/all'), findsOneWidget);
      expect(
        socket.subscribedTopics.contains('feed:$kGlobalFeedTopicId'),
        isTrue,
      );

      // Filter by Shipped.
      await tester.scrollUntilVisible(
        find.byKey(const Key('feed-filter-shipped')),
        120,
        scrollable: find.byType(Scrollable).at(1),
      );
      await tester.tap(find.byKey(const Key('feed-filter-shipped')));
      await tester.pumpAndSettle();

      expect(find.text('Body for global/shipped'), findsOneWidget);

      // Push a Realtime `post.created` frame on the Global feed topic.
      fakeChannel.pushServerFrame({
        'type': 'message',
        'topic': 'feed:$kGlobalFeedTopicId',
        'event': 'post.created',
        'id': 'msg-1',
        'payload': {'post_id': 'new-post-99', 'author_id': 'other-student'},
      });
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('feed-new-posts-pill')), findsOneWidget);
      expect(find.text('1 new post available'), findsOneWidget);

      final feedCallsBeforeTap = calls
          .where((c) => c.service == 'content' && c.method == 'FeedPage')
          .length;
      await tester.tap(find.byKey(const Key('feed-new-posts-pill')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('feed-new-posts-pill')), findsNothing);
      final feedCallsAfterTap = calls
          .where((c) => c.service == 'content' && c.method == 'FeedPage')
          .length;
      expect(feedCallsAfterTap, feedCallsBeforeTap + 1);
    });

    testWidgets('votes on poll and reconciles vote counts', (tester) async {
      final calls = <_RecordedRpcCall>[];
      var voted = false;
      final rpc = _makeMockRpc(calls, (service, method, body, _) async {
        if (service == 'content' && method == 'FeedPage') {
          return http.Response(
            jsonEncode({
              'items': [
                {'postId': 'post-poll-1', 'rank': 1},
              ],
              'nextCursor': '',
              'cards': [_samplePollPost()],
            }),
            200,
          );
        }
        if (service == 'content' && method == 'VotePoll') {
          voted = true;
          return http.Response(jsonEncode({}), 200);
        }
        if (service == 'content' && method == 'PostCards') {
          return http.Response(
            jsonEncode({
              'cards': [
                _samplePollPost(
                  myVote: voted ? 1 : 0,
                  opt1Votes: 9,
                  opt2Votes: 4,
                  total: 13,
                ),
              ],
            }),
            200,
          );
        }
        return http.Response(jsonEncode({}), 200);
      });

      final socket = RealtimeSocket(
        url: _testConfig.realtimeUrl,
        tokenProvider: () async => 'at-feed-test',
        channelFactory: (_) => _FakeWebSocketChannel(),
      );
      addTearDown(socket.dispose);

      await tester.pumpWidget(_buildRoutedTestApp(rpc: rpc, socket: socket));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Systems design'));
      await tester.pumpAndSettle();

      final voteCalls = calls
          .where((c) => c.service == 'content' && c.method == 'VotePoll')
          .toList();
      expect(voteCalls.length, 1);
      expect(voteCalls.first.body['postId'], 'post-poll-1');
      expect(voteCalls.first.body['position'], 1);
      expect(find.text('13 votes'), findsOneWidget);
      expect(find.text('69%'), findsOneWidget);
    });

    testWidgets('displays RefusalBanner when FeedPage returns server refusal',
        (tester) async {
      final calls = <_RecordedRpcCall>[];
      final rpc = _makeMockRpc(calls, (service, method, body, _) async {
        if (service == 'content' && method == 'FeedPage') {
          return http.Response(
            jsonEncode({
              'error': {
                'code': 'rate_limited',
                'reason': 'feed_throttled',
                'message': 'Slow down for a moment and refresh again.',
              },
            }),
            429,
          );
        }
        return http.Response(jsonEncode({}), 200);
      });

      final socket = RealtimeSocket(
        url: _testConfig.realtimeUrl,
        tokenProvider: () async => 'at-feed-test',
        channelFactory: (_) => _FakeWebSocketChannel(),
      );
      addTearDown(socket.dispose);

      await tester.pumpWidget(_buildRoutedTestApp(rpc: rpc, socket: socket));
      await tester.pumpAndSettle();

      expect(find.byType(RefusalBanner), findsOneWidget);
      expect(
        find.text('Slow down for a moment and refresh again.'),
        findsOneWidget,
      );
      expect(find.text('Try again'), findsOneWidget);
    });
  });

  group('PostDetailScreen (/post/:id)', () {
    testWidgets('loads 1-level comments and submits a new comment',
        (tester) async {
      final calls = <_RecordedRpcCall>[];
      final comments = <Map<String, dynamic>>[
        {
          'id': 'c-1',
          'parentId': '',
          'body': 'Count me in for the Flutter session.',
          'pinned': true,
          'deleted': false,
          'createdAt': '2026-12-23T08:15:00Z',
          'authorUsername': 'hamza',
          'authorName': 'Hamza Tariq',
          'isMine': false,
          'canDelete': false,
        },
        {
          'id': 'c-2',
          'parentId': 'c-1',
          'body': 'Same here, bringing my laptop.',
          'pinned': false,
          'deleted': false,
          'createdAt': '2026-12-23T08:20:00Z',
          'authorUsername': 'sara',
          'authorName': 'Sara Noor',
          'isMine': true,
          'canDelete': true,
        },
      ];

      final rpc = _makeMockRpc(calls, (service, method, body, _) async {
        if (service == 'content' && method == 'PostCards') {
          return http.Response(
            jsonEncode({'cards': [_sampleEventPost()]}),
            200,
          );
        }
        if (service == 'content' && method == 'PostComments') {
          return http.Response(jsonEncode({'comments': comments}), 200);
        }
        if (service == 'content' && method == 'AddComment') {
          comments.add({
            'id': 'c-3',
            'parentId': body['parentId'] ?? '',
            'body': body['body'],
            'pinned': false,
            'deleted': false,
            'createdAt': '2026-12-23T09:00:00Z',
            'authorUsername': 'me_user',
            'authorName': 'Current Student',
            'isMine': true,
            'canDelete': true,
          });
          return http.Response(jsonEncode({'commentId': 'c-3'}), 200);
        }
        return http.Response(jsonEncode({}), 200);
      });

      final socket = RealtimeSocket(
        url: _testConfig.realtimeUrl,
        tokenProvider: () async => 'at-feed-test',
        channelFactory: (_) => _FakeWebSocketChannel(),
      );
      addTearDown(socket.dispose);

      await tester.pumpWidget(
        _buildRoutedTestApp(
          rpc: rpc,
          socket: socket,
          initialLocation: '/post/post-event-1',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(PostDetailScreen), findsOneWidget);
      expect(find.text('Count me in for the Flutter session.'), findsOneWidget);
      expect(find.text('Same here, bringing my laptop.'), findsOneWidget);
      expect(find.text('Pinned'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('comment-input')),
        'See everyone at SDSB!',
      );
      await tester.tap(find.byKey(const Key('comment-submit-button')));
      await tester.pumpAndSettle();

      final addCalls = calls
          .where((c) => c.service == 'content' && c.method == 'AddComment')
          .toList();
      expect(addCalls.length, 1);
      expect(addCalls.first.body['postId'], 'post-event-1');
      expect(addCalls.first.body['body'], 'See everyone at SDSB!');
      expect(find.text('See everyone at SDSB!'), findsOneWidget);
    });
  });

  group('PostComposerScreen (/post/new)', () {
    testWidgets(
        'creates a poll post with Idempotency-Key and uploads WebP photo on general post',
        (tester) async {
      final calls = <_RecordedRpcCall>[];
      final uploadPuts = <http.Request>[];

      final rpc = _makeMockRpc(calls, (service, method, body, _) async {
        if (service == 'media' && method == 'CreateUpload') {
          return http.Response(
            jsonEncode({
              'path': 'user-1/photo-1.webp',
              'url': 'https://blob.skilient.test/post-media/user-1/photo-1.webp',
              'headers': {'x-ms-blob-type': 'BlockBlob'},
            }),
            200,
          );
        }
        if (service == 'content' && method == 'CreatePost') {
          return http.Response(jsonEncode({'postId': 'new-post-1'}), 200);
        }
        if (service == 'content' && method == 'FeedPage') {
          return http.Response(
            jsonEncode({'items': [], 'nextCursor': '', 'cards': []}),
            200,
          );
        }
        return http.Response(jsonEncode({}), 200);
      });

      final blobHttp = MockClient((req) async {
        uploadPuts.add(req);
        return http.Response('', 201);
      });
      final uploader = MediaUploader(
        rpcClient: rpc,
        encoder: _PassthroughEncoder(),
        httpClient: blobHttp,
      );

      final socket = RealtimeSocket(
        url: _testConfig.realtimeUrl,
        tokenProvider: () async => 'at-feed-test',
        channelFactory: (_) => _FakeWebSocketChannel(),
      );
      addTearDown(socket.dispose);

      await tester.pumpWidget(
        _buildRoutedTestApp(
          rpc: rpc,
          socket: socket,
          uploader: uploader,
          photoPicker: () async => Uint8List.fromList([1, 2, 3, 4]),
          initialLocation: '/post/new',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(PostComposerScreen), findsOneWidget);

      // Upload a WebP photo first.
      await tester.tap(find.byKey(const Key('composer-add-photo-button')));
      await tester.pumpAndSettle();

      expect(uploadPuts.length, 1);
      expect(uploadPuts.first.headers['Content-Type'], 'image/webp');
      expect(find.text('Add photo (1/4)'), findsOneWidget);

      // Switch to Poll kind, fill question and 2 options, switch to Global, publish.
      await tester.tap(find.byKey(const Key('composer-scope-global')));
      await tester.tap(find.byKey(const Key('composer-kind-poll')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('composer-body-input')),
        'Best weekend slot for hackathon kickoff?',
      );
      await tester.enterText(
        find.byKey(const Key('composer-poll-option-0')),
        'Saturday morning',
      );
      await tester.enterText(
        find.byKey(const Key('composer-poll-option-1')),
        'Sunday afternoon',
      );

      await tester.tap(find.byKey(const Key('composer-publish-button')));
      await tester.pumpAndSettle();

      final createCalls = calls
          .where((c) => c.service == 'content' && c.method == 'CreatePost')
          .toList();
      expect(createCalls.length, 1);
      expect(createCalls.first.headers['Idempotency-Key'], isNotEmpty);
      expect(createCalls.first.body['type'], 'poll');
      expect(createCalls.first.body['audience'], 'global');
      expect(
        createCalls.first.body['body'],
        'Best weekend slot for hackathon kickoff?',
      );
      expect(
        (createCalls.first.body['poll'] as Map)['options'],
        ['Saturday morning', 'Sunday afternoon'],
      );
    });
  });

  group('LeaderboardScreen (/leaderboard)', () {
    testWidgets(
        'renders University/Global rankings hydrated with ProfileCards and navigates to /u/:username',
        (tester) async {
      final calls = <_RecordedRpcCall>[];
      final navigated = <String>[];

      final rpc = _makeMockRpc(calls, (service, method, body, _) async {
        if (service == 'ranking' && method == 'Leaderboard') {
          final scope = body['scope'] as String;
          return http.Response(
            jsonEncode({
              'rows': [
                {
                  'place': '1',
                  'rank': '1',
                  'weeklyChange': '3',
                  'userId': scope == 'global' ? 'u-global-1' : 'u-uni-1',
                  'universityId': 'uni-lums',
                  'tier': 'luminary',
                  'isMe': false,
                },
              ],
            }),
            200,
          );
        }
        if (service == 'ranking' && method == 'LeaderboardMe') {
          return http.Response(
            jsonEncode({
              'optedOut': false,
              'ranked': true,
              'scored': true,
              'total': 420.0,
              'tier': 'shine',
              'held': false,
              'rank': '4',
              'place': '4',
              'weeklyChange': '2',
              'size': '120',
            }),
            200,
          );
        }
        if (service == 'ranking' && method == 'LeaderboardFilters') {
          return http.Response(
            jsonEncode({'departmentHashes': [], 'batches': [2026, 2027]}),
            200,
          );
        }
        if (service == 'people' && method == 'ProfileCards') {
          return http.Response(
            jsonEncode({
              'users': [
                {
                  'userId': 'u-uni-1',
                  'username': 'fatima_r',
                  'fullName': 'Fatima Raza',
                  'department': 'Computer Science',
                  'universityName': 'LUMS',
                },
                {
                  'userId': 'u-global-1',
                  'username': 'usman_s',
                  'fullName': 'Usman Siddiqui',
                  'department': 'Software Engineering',
                  'universityName': 'NUST',
                },
              ],
            }),
            200,
          );
        }
        return http.Response(jsonEncode({}), 200);
      });

      await tester.pumpWidget(
        _buildRoutedTestApp(
          rpc: rpc,
          initialLocation: '/leaderboard',
          navigatedPaths: navigated,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(LeaderboardScreen), findsOneWidget);
      expect(find.text('Fatima Raza'), findsOneWidget);
      expect(find.text('Luminary'), findsOneWidget);
      expect(find.text('#1'), findsOneWidget);
      expect(find.text('+3'), findsOneWidget);
      expect(find.text('Rank #4 of 120 ranked students'), findsOneWidget);
      expect(find.text('Score 420 (private to you)'), findsOneWidget);

      // Switch to Global scope.
      await tester.tap(find.byKey(const Key('leaderboard-scope-global')));
      await tester.pumpAndSettle();

      expect(find.text('Usman Siddiqui'), findsOneWidget);
      expect(find.text('@usman_s · NUST'), findsOneWidget);

      // Tap row -> navigates to /u/usman_s.
      await tester.tap(find.text('Usman Siddiqui'));
      await tester.pumpAndSettle();

      expect(navigated, ['/u/usman_s']);
      expect(find.text('Profile @usman_s'), findsOneWidget);
    });
  });

  group('FeedController unit checks', () {
    test('parseSurveyEntry handles proto3 lowerCamelCase myAnswer and phrase',
        () {
      final parsed = parseSurveyEntry({
        'postId': 'p-1',
        'questionId': 3,
        'question': 'Did this teach you something useful?',
        'dimension': 'informative',
        'myAnswer': 'yes',
        'canChange': true,
        'publicLine': [
          {
            'dimension': 'informative',
            'count': 8,
            'phrase': 'people find this informative',
          },
        ],
      });

      expect(parsed, isNotNull);
      expect(parsed!.answer, isTrue);
      expect(parsed.prompt, 'Did this teach you something useful?');
      expect(parsed.publicLines.length, 1);
      expect(parsed.publicLines.first.label, 'people find this informative');
      expect(parsed.publicLines.first.count, 8);
    });

    test('FeedController tracks shell university topic for Realtime feed:', () async {
      final fakeChannel = _FakeWebSocketChannel();
      final socket = RealtimeSocket(
        url: _testConfig.realtimeUrl,
        tokenProvider: () async => 'at-feed-test',
        channelFactory: (_) => fakeChannel,
      );
      addTearDown(socket.dispose);
      await socket.connect();

      final calls = <_RecordedRpcCall>[];
      final rpc = _makeMockRpc(calls, (service, method, body, _) async {
        if (service == 'content' && method == 'FeedPage') {
          return http.Response(
            jsonEncode({'items': [], 'nextCursor': '', 'cards': []}),
            200,
          );
        }
        return http.Response(jsonEncode({}), 200);
      });

      final container = ProviderContainer(
        overrides: [
          apiConfigProvider.overrideWithValue(_testConfig),
          rpcClientProvider.overrideWithValue(rpc),
          realtimeSocketProvider.overrideWithValue(socket),
        ],
      );
      addTearDown(container.dispose);

      // Seed shell university id via FeedScope.global switch verification.
      container.read(feedControllerProvider);
      await container.read(feedControllerProvider.notifier).setScope(FeedScope.global);

      expect(
        socket.subscribedTopics.contains('feed:$kGlobalFeedTopicId'),
        isTrue,
      );
      expect(container.read(feedControllerProvider).scope, FeedScope.global);
    });
  });
}
