import 'dart:io';

import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/config/app_env.dart';
import 'package:skilient/core/fakes/fakes.dart';
import 'package:skilient/gen/skilient/messaging/v1/messaging.connect.spec.dart';
import 'package:skilient/gen/skilient/messaging/v1/messaging.pb.dart';

void main() {
  test("a refusal has the service's wording as a sentence", () async {
    final api = FakeApiClient((b) => b.unary(MessagingService.myThreads, (req, ctx) => throw fakeRefusal('people', 'already_friends', code: connect.Code.alreadyExists)));
    final failure = await api.messaging.myThreads(MyThreadsRequest()).then<ApiFailure?>((_) => null, onError: (Object e) => ApiFailure.from(e));
    expect(failure!.kind, FailureKind.refused);
    expect((failure.service, failure.reason), ('people', 'already_friends'));
    expect(failure.message, "You're already friends.");
  });

  test("the gateway's own refusals read as sentences", () {
    for (final reason in ['gate', 'use_website', 'not_available']) {
      final failure = ApiFailure.from(fakeRefusal('app', reason));
      expect((failure.kind, failure.reason), (FailureKind.refused, reason));
      expect(failure.message, isNot(ApiFailure.sentence(reason.replaceAll('_', ' '))));
    }
  });

  test('outages, lost connections and ended sessions are told apart', () {
    connect.ConnectException error(connect.Code code, [Object? cause]) => connect.ConnectException(code, 'x', cause: cause);
    expect(ApiFailure.from(error(connect.Code.unavailable)).kind, FailureKind.unavailable);
    expect(ApiFailure.from(error(connect.Code.unavailable, const SocketException('down'))).kind, FailureKind.offline);
    expect(ApiFailure.from(error(connect.Code.unauthenticated)).kind, FailureKind.signedOut);
    expect(ApiFailure.from(StateError('bug')).kind, FailureKind.unavailable);
  });

  test('a build only talks to its own hosts', () {
    AppEnv env(AppFlavor flavor, String url) => AppEnv(flavor: flavor, webUrl: Uri.parse(url));
    expect(env(AppFlavor.preview, 'https://pr-12.skilient.com').apiBase.toString(), 'https://pr-12.skilient.com/api/app');
    for (final host in ['https://skilient.com', 'https://realtime.skilient.com', 'https://staging.skilient.com', 'https://pr-1.skilient.com.evil.test']) {
      expect(() => env(AppFlavor.preview, host), throwsStateError, reason: host);
    }
    expect(() => env(AppFlavor.dev, 'https://skilient.com'), throwsStateError);
    expect(() => env(AppFlavor.prod, 'https://pr-1.skilient.com'), throwsStateError);
  });
}
