import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
import 'package:skilient_mobile/core/storage/offline_cache.dart';
import 'package:skilient_mobile/core/theme/skilient_theme.dart';
import 'package:skilient_mobile/features/chat/chat_feature.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

const kChatTestConfig = ApiConfig(
  apiBaseUrl: 'https://api.skilient.test',
  realtimeUrl: 'wss://rt.skilient.test/realtime',
  mediaBaseUrl: 'https://media.skilient.test',
);

SessionTokens makeChatTestTokens() => SessionTokens(
      accessToken: 'at-chat-test',
      refreshToken: 'rt-chat-test',
      expiresAt: DateTime.utc(2028, 1, 1),
      sessionId: 'sess-chat-1',
      aal: 'aal1',
    );

class RecordedRpc {
  const RecordedRpc({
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

class FakeWebSocketSink implements WebSocketSink {
  FakeWebSocketSink(this.onAdd);

  final void Function(Map<String, dynamic> frame) onAdd;
  final List<Map<String, dynamic>> sentFrames = [];
  bool closed = false;

  @override
  void add(dynamic data) {
    final decoded = jsonDecode(data.toString());
    if (decoded is Map) {
      final frame = Map<String, dynamic>.from(decoded);
      sentFrames.add(frame);
      onAdd(frame);
    }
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

class FakeWebSocketChannel implements WebSocketChannel {
  FakeWebSocketChannel() {
    _sink = FakeWebSocketSink((frame) {
      if (frame['type'] == 'auth') {
        incoming.add(jsonEncode({'type': 'ready'}));
      } else if (frame['type'] == 'subscribe') {
        final topic = frame['topic']?.toString() ?? '';
        if (topic.isNotEmpty) {
          incoming.add(jsonEncode({'type': 'subscribed', 'topic': topic}));
        }
      }
    });
  }

  final StreamController<dynamic> incoming =
      StreamController<dynamic>.broadcast();
  late final FakeWebSocketSink _sink;

  List<Map<String, dynamic>> get sentFrames => _sink.sentFrames;

  void pushFrame(Map<String, dynamic> frame) {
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

class PassthroughImageEncoder implements ImageEncoder {
  @override
  Future<EncodedImage> encodeWebp(
    Uint8List input, {
    int maxDimension = 1920,
    int quality = 82,
  }) async {
    return EncodedImage(bytes: input, width: 640, height: 480);
  }
}

typedef RpcHandler = Future<http.Response> Function(
  String service,
  String method,
  Map<String, dynamic> body,
  http.Request request,
);

http.Response jsonOk(Map<String, dynamic> body) => http.Response(
      jsonEncode(body),
      200,
      headers: {'content-type': 'application/json'},
    );

http.Response jsonRefusal(
  int status,
  String code,
  String reason,
  String message,
) =>
    http.Response(
      jsonEncode({
        'error': {
          'code': code,
          'reason': reason,
          'message': message,
        },
      }),
      status,
      headers: {'content-type': 'application/json'},
    );

class ChatTestHarness {
  ChatTestHarness({
    required RpcHandler onRpc,
    MemoryOfflineCache? cache,
    this.imagePicker,
  }) : cache = cache ?? MemoryOfflineCache() {
    tokenStore = MemoryTokenStore()..write(makeChatTestTokens());
    httpClient = MockClient((req) async {
      if (req.method == 'PUT' && req.url.host == 'blob.skilient.test') {
        uploadedPutCount++;
        return http.Response('', 201);
      }
      final segs = req.url.pathSegments;
      final service = segs[segs.length - 2];
      final method = segs.last;
      final decoded = req.body.trim().isEmpty
          ? <String, dynamic>{}
          : Map<String, dynamic>.from(jsonDecode(req.body) as Map);
      recorded.add(
        RecordedRpc(
          service: service,
          method: method,
          body: decoded,
          headers: Map<String, String>.from(req.headers),
        ),
      );
      return onRpc(service, method, decoded, req);
    });
    rpcClient = SkilientRpcClient(
      config: kChatTestConfig,
      tokenStore: tokenStore,
      httpClient: httpClient,
    );
    wsChannel = FakeWebSocketChannel();
    socket = RealtimeSocket(
      url: kChatTestConfig.realtimeUrl,
      tokenProvider: rpcClient.getFreshAccessToken,
      channelFactory: (_) => wsChannel,
    );
    mediaUploader = MediaUploader(
      rpcClient: rpcClient,
      encoder: PassthroughImageEncoder(),
      httpClient: httpClient,
    );
  }

  late final MemoryTokenStore tokenStore;
  final MemoryOfflineCache cache;
  late final MockClient httpClient;
  late final SkilientRpcClient rpcClient;
  late final FakeWebSocketChannel wsChannel;
  late final RealtimeSocket socket;
  late final MediaUploader mediaUploader;
  final ChatImagePickFn? imagePicker;

  final List<RecordedRpc> recorded = [];
  int uploadedPutCount = 0;

  List<dynamic> get overrides => [
        apiConfigProvider.overrideWithValue(kChatTestConfig),
        tokenStoreProvider.overrideWithValue(tokenStore),
        offlineCacheProvider.overrideWithValue(cache),
        rpcClientProvider.overrideWithValue(rpcClient),
        realtimeSocketProvider.overrideWithValue(socket),
        mediaUploaderProvider.overrideWithValue(mediaUploader),
        if (imagePicker != null)
          chatImagePickerProvider.overrideWithValue(imagePicker!),
      ];

  Widget buildApp({String initialLocation = '/chat'}) {
    SkilientTypography.useSystemFallback = true;
    final router = GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          path: '/chat',
          builder: (_, _) => const ChatTabScreen(),
        ),
        ...chatRoutes(),
      ],
    );
    return ProviderScope(
      overrides: overrides.cast(),
      child: MaterialApp.router(
        theme: SkilientTheme.light(),
        routerConfig: router,
      ),
    );
  }
}
