import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/auth/auth_repository.dart';
import 'package:skilient/core/config/app_config.dart';
import 'package:skilient/core/fakes/fakes.dart';
import 'package:skilient/core/gate/gate.dart';
import 'package:skilient/core/media/media_uploader.dart';
import 'package:skilient/core/push/push_client.dart';
import 'package:skilient/core/realtime/realtime_client.dart';
import 'package:skilient/core/session/session.dart';
import 'package:skilient/core/web/web_opener.dart';
import 'package:skilient/providers.dart';

/// A fresh fake for every provider a test doesn't override.
class FakeCore implements CoreDefaults {
  const FakeCore();

  @override
  ApiClient apiClient() => FakeApiClient();
  @override
  SessionStore sessionStore() => FakeSessionStore();
  @override
  AuthRepository authRepository(SessionStore store) => FakeAuthRepository(store);
  @override
  Gate gate() => FakeGate();
  @override
  ConfigRepository configRepository() => FakeConfigRepository();
  @override
  RealtimeClient realtimeClient() => FakeRealtimeClient();
  @override
  PushClient pushClient() => FakePushClient();
  @override
  MediaUploader mediaUploader() => FakeMediaUploader();
  @override
  WebOpener webOpener() => FakeWebOpener();
}
