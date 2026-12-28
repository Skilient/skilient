import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:connectrpc/connect.dart' as connect;
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/api/app_identity.dart';
import 'package:skilient/core/api/gateway_http.dart';
import 'package:skilient/core/config/app_env.dart';
import 'package:skilient/core/storage/key_value_store.dart';

final previewEnv = AppEnv(
  flavor: AppFlavor.preview,
  webUrl: Uri.parse('https://pr-7.skilient.com'),
  accessId: 'access-id',
  accessSecret: 'access-secret',
  googleClientId: 'web-client',
);
final testIdentity = AppIdentity(version: '0.1.0', build: '42', model: 'Pixel 8');

class MemoryStore implements KeyValueStore {
  MemoryStore([Map<String, String>? values]) : values = {...?values};

  final Map<String, String> values;

  /// Thrown by every call while it is set, as a store with a lost key does.
  Exception? failure;

  @override
  Future<String?> read(String key) async => failure == null ? values[key] : throw failure!;
  @override
  Future<void> write(String key, String value) async => failure == null ? values[key] = value : throw failure!;
  @override
  Future<void> delete(String key) async => values.remove(key);
}

/// The gateway's plain routes, answered by [handler]; every request is kept in [requests].
class FakeGateway {
  FakeGateway(this.handler, {AppEnv? env}) {
    http = GatewayHttp(
      env: env ?? previewEnv,
      identity: testIdentity,
      client: MockClient((request) async {
        requests.add(request);
        return handler(request);
      }),
    );
  }

  late final GatewayHttp http;
  final FutureOr<_Response> Function(_Request request) handler;
  final requests = <_Request>[];

  Iterable<String> get paths => requests.map((r) => r.url.path.replaceFirst('/api/app/', ''));
  Map<String, Object?> body(int i) => jsonDecode(requests[i].body) as Map<String, Object?>;
}

typedef _Request = http.Request;
typedef _Response = http.Response;

http.Response json(Object body, [int status = 200]) => http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json'});

http.Response sessionReply({String access = 'access-1', String refresh = 'refresh-1', int seconds = 600}) =>
    json({'session': {'access_token': access, 'refresh_token': refresh, 'expires_in_seconds': seconds}});

http.Response refusal(int status, String reason, {String service = 'identity', String message = 'Refused.', int retryAfter = 0}) => json({
  'error': {'service': service, 'reason': reason, 'message': message, 'values': <Object>[], 'retry_after_seconds': retryAfter},
  'request_id': 'gateway-request',
}, status);

/// One `rpc` request as the Connect client sent it.
class SentCall {
  SentCall(connect.HttpRequest request) : url = Uri.parse(request.url), headers = {for (final h in request.header.entries) h.name: h.value};

  final Uri url;
  final Map<String, String> headers;
}

/// The HTTP under the Connect client: [answers] in order, each a response or something to throw.
class FakeConnectHttp {
  FakeConnectHttp(this.answers);

  final List<FutureOr<connect.HttpResponse> Function(SentCall call)> answers;
  final calls = <SentCall>[];

  Future<connect.HttpResponse> call(connect.HttpRequest request) async {
    final call = SentCall(request);
    calls.add(call);
    return answers[calls.length <= answers.length ? calls.length - 1 : answers.length - 1](call);
  }
}

connect.HttpResponse protoReply([List<int> bytes = const []]) =>
    connect.HttpResponse(200, connect.Headers()..['content-type'] = 'application/proto', Stream.value(Uint8List.fromList(bytes)), connect.Headers());

connect.HttpResponse connectRefusal(int status, String code, String reason) => connect.HttpResponse(
  status,
  connect.Headers()
    ..['content-type'] = 'application/json'
    ..['x-refusal'] = reason
    ..['x-refusal-service'] = 'app',
  Stream.value(utf8.encode(jsonEncode({'code': code, 'message': reason}))),
  connect.Headers(),
);

Future<ApiFailure> failureOf(Future<Object?> call) => call.then((_) => throw StateError('It should have failed.'), onError: (Object e) => ApiFailure.from(e));
