import 'package:connectrpc/connect.dart' as connect;
import 'package:skilient/gen/skilient/community/v1/community.connect.client.dart';
import 'package:skilient/gen/skilient/content/v1/content.connect.client.dart';
import 'package:skilient/gen/skilient/credentials/v1/credentials.connect.client.dart';
import 'package:skilient/gen/skilient/identity/v1/identity.connect.client.dart';
import 'package:skilient/gen/skilient/messaging/v1/messaging.connect.client.dart';
import 'package:skilient/gen/skilient/notify/v1/notify.connect.client.dart';
import 'package:skilient/gen/skilient/people/v1/people.connect.client.dart';
import 'package:skilient/gen/skilient/ranking/v1/ranking.connect.client.dart';
import 'package:skilient/gen/skilient/trust/v1/trust.connect.client.dart';
import 'package:skilient/gen/skilient/work/v1/work.connect.client.dart';
import 'package:uuid/uuid.dart';

/// Typed calls to the services through the app gateway (`/api/app/rpc`). The transport adds the access token (and
/// refreshes it once when it is refused), a request id, an idempotency key on writes, and Access's headers in a
/// preview build. A call that fails throws: turn it into an `ApiFailure` with `ApiFailure.from`.
///
/// Only the methods in the gateway's allowlist answer (`apps/web/lib/app-gateway/allowlist.ts`).
abstract interface class ApiClient {
  connect.Transport get transport;
}

extension ApiServices on ApiClient {
  IdentityServiceClient get identity => IdentityServiceClient(transport);
  PeopleServiceClient get people => PeopleServiceClient(transport);
  ContentServiceClient get content => ContentServiceClient(transport);
  MessagingServiceClient get messaging => MessagingServiceClient(transport);
  WorkServiceClient get work => WorkServiceClient(transport);
  RankingServiceClient get ranking => RankingServiceClient(transport);
  CommunityServiceClient get community => CommunityServiceClient(transport);
  CredentialsServiceClient get credentials => CredentialsServiceClient(transport);
  NotifyServiceClient get notify => NotifyServiceClient(transport);
  TrustServiceClient get trust => TrustServiceClient(transport);
}

/// One thing a person did (sent this message, pressed this button). Keep the key and pass it again when the same
/// action is retried: the service then does it once. Without one, the transport makes a fresh key for each call.
class UserAction {
  UserAction([String? key]) : key = key ?? const Uuid().v4();

  final String key;

  connect.Headers get headers => connect.Headers()..['idempotency-key'] = key;
}
