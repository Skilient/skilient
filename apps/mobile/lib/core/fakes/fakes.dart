/// In-memory stand-ins for everything in lib/core, for tests and for building a screen before its backend exists.
/// They keep the real ones' behaviour where a screen can tell the difference.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:connectrpc/connect.dart' as connect;
import 'package:connectrpc/test.dart' as connect_test;
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/auth/auth_repository.dart';
import 'package:skilient/core/config/app_config.dart';
import 'package:skilient/core/gate/gate.dart';
import 'package:skilient/core/media/media_uploader.dart';
import 'package:skilient/core/push/push_client.dart';
import 'package:skilient/core/realtime/realtime_client.dart';
import 'package:skilient/core/session/session.dart';
import 'package:skilient/core/web/web_opener.dart';

/// A service refusal as the gateway sends it, to throw from a fake handler.
connect.ConnectException fakeRefusal(String service, String reason, {connect.Code code = connect.Code.failedPrecondition, List<Object> values = const []}) =>
    connect.ConnectException(
      code,
      reason,
      metadata: connect.Headers()
        ..['x-refusal'] = reason
        ..['x-refusal-service'] = service
        ..['x-refusal-values'] = jsonEncode(values)
        ..['x-request-id'] = '00000000-0000-4000-8000-0000000000ff',
    );

/// Calls answered by handlers in this process. Register them by the generated spec:
///
/// ```dart
/// FakeApiClient((b) => b.unary(MessagingService.myThreads, (req, ctx) => MyThreadsResponse(threads: [...])));
/// ```
///
/// A method with no handler fails as `unimplemented`.
class FakeApiClient implements ApiClient {
  FakeApiClient([void Function(connect_test.FakeTransportBuilder builder)? register]) : transport = _build(register);

  static connect.Transport _build(void Function(connect_test.FakeTransportBuilder)? register) {
    final builder = connect_test.FakeTransportBuilder();
    register?.call(builder);
    return builder.build();
  }

  @override
  final connect.Transport transport;
}

/// A session whose token carries [gate], unsigned. Defaults to a finished student.
Session fakeSession({String userId = fakeUserId, String aal = 'aal1', Map<String, Object?>? gate}) {
  String part(Object value) => base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
  final claims = {'sub': userId, 'aal': aal, 'gate': gate ?? fakeGate()};
  return Session(
    accessToken: '${part({'alg': 'none'})}.${part(claims)}.fake',
    refreshToken: 'fake-refresh',
    expiresAt: DateTime.now().add(const Duration(minutes: 10)),
  );
}

const fakeUserId = '00000000-0000-4000-8000-0000000000aa';

Map<String, Object?> fakeGate({bool onboarded = true, int step = 6, bool agreed = true}) => {
  'has_profile': true,
  'role': 'student',
  'university_id': '00000000-0000-4000-8000-000000000001',
  'onboarding_complete': onboarded,
  'onboarding_step': step,
  'agreement_version': 1,
  'agreement_accepted': agreed,
  'email_allowed': true,
  'status': 'active',
  'has_factor': false,
};

class FakeSessionStore implements SessionStore {
  FakeSessionStore([this._current]);

  Session? _current;
  final _changes = StreamController<Session?>.broadcast();

  @override
  Session? get current => _current;
  @override
  Stream<Session?> get changes => _changes.stream;
  @override
  Future<Session?> load() async => _current;
  @override
  Future<void> save(Session session) async => _changes.add(_current = session);
  @override
  Future<void> clear() async => _changes.add(_current = null);
  @override
  Future<String> installId() async => '00000000-0000-4000-8000-0000000000bb';
}

/// Signs anyone in. The password `wrong` and the code `000000` are refused, as is anything while [failure] is set.
/// A sign-up starts at the first onboarding step once its email is verified.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository(this.store, {this.googleAvailable = true});

  final SessionStore store;
  ApiFailure? failure;

  /// Every method called, with its main argument, in order.
  final calls = <String>[];
  bool _signingUp = false;

  @override
  final bool googleAvailable;

  Future<void> _call(String name) async {
    calls.add(name);
    if (failure case final f?) throw f;
  }

  static ApiFailure refused(String reason, String message) => ApiFailure(kind: FailureKind.refused, service: 'identity', reason: reason, message: message);

  void _checkCode(String code) {
    if (code == '000000') throw refused('invalid_code', "That code isn't right. Check the email and try again.");
  }

  Future<void> _start() async {
    await store.save(fakeSession(gate: _signingUp ? fakeGate(onboarded: false, step: 1) : null));
    _signingUp = false;
  }

  @override
  Future<void> signInWithPassword({required String email, required String password}) async {
    await _call('signInWithPassword $email');
    if (password == 'wrong') throw refused('invalid_credentials', "That email and password don't match.");
    await _start();
  }

  @override
  Future<void> requestSignInCode(String email) => _call('requestSignInCode $email');

  @override
  Future<void> signInWithCode({required String email, required String code}) async {
    await _call('signInWithCode $email');
    _checkCode(code);
    await _start();
  }

  @override
  Future<void> signUp({required String fullName, required String email, required String password, String universityId = ''}) async {
    await _call('signUp $email');
    _signingUp = true;
  }

  @override
  Future<void> verifyEmail({required String email, required String code}) async {
    await _call('verifyEmail $email');
    _checkCode(code);
    await _start();
  }

  @override
  Future<void> resendVerification(String email) => _call('resendVerification $email');

  @override
  Future<bool> signInWithGoogle({required bool acceptAgreement}) async {
    await _call('signInWithGoogle $acceptAgreement');
    await _start();
    return true;
  }

  @override
  Future<void> requestPasswordReset(String email) => _call('requestPasswordReset $email');

  @override
  Future<void> resetPassword({required String token, required String newPassword}) async {
    await _call('resetPassword');
    await _start();
  }

  @override
  Future<void> verifyTwoFactor(String code) async {
    await _call('verifyTwoFactor');
    _checkCode(code);
    await store.save(fakeSession(aal: 'aal2'));
  }

  @override
  Future<void> useBackupCode(String code) async {
    await _call('useBackupCode');
    await store.save(fakeSession(aal: 'aal2'));
  }

  @override
  Future<String?> accessToken({bool forceRefresh = false}) async => store.current?.accessToken;

  @override
  Future<void> refreshGate() => _call('refreshGate');

  @override
  Future<void> signOut() async {
    await _call('signOut');
    await store.clear();
  }
}

/// Always the same stage, or signed out without a session when none is given.
class FakeGate implements Gate {
  FakeGate([this.fixed]);

  final AppStage? fixed;

  @override
  AppStage stage(AccessClaims? claims) => fixed ?? (claims == null ? AppStage.signedOut : AppStage.ready);
}

class FakeConfigRepository implements ConfigRepository {
  FakeConfigRepository([AppConfig? config])
    : current = config ?? AppConfig(realtimeUrl: Uri.parse('http://localhost:8082'), mediaUrl: Uri.parse('http://localhost:8083'));

  @override
  final AppConfig current;

  @override
  Future<AppConfig> load() async => current;
}

/// Push messages in with [emit]; [drop] and [reconnect] act out a lost connection (every live topic gets
/// `subscribed` again, as the real client does).
class FakeRealtimeClient implements RealtimeClient {
  final _topics = <String, StreamController<RealtimeMessage>>{};
  final _statuses = StreamController<RealtimeStatus>.broadcast();
  final _presence = StreamController<Map<String, Presence>>.broadcast();

  /// Threads this person was seen typing in, one entry for each signal.
  final typed = <String>[];
  final presenceRequests = <Set<String>>[];
  bool? presenceHidden;

  @override
  RealtimeStatus status = RealtimeStatus.offline;
  @override
  Stream<RealtimeStatus> get statuses => _statuses.stream;

  Iterable<String> get topics => _topics.keys;

  void _set(RealtimeStatus next) {
    status = next;
    _statuses.add(next);
  }

  void emit(String topic, String event, [Map<String, Object?> payload = const {}, String id = '']) =>
      _topics[topic]?.add(RealtimeMessage(topic: topic, event: event, payload: payload, id: id));

  void emitPresence(Map<String, Presence> users) => _presence.add(users);

  void drop() => _set(RealtimeStatus.offline);

  void reconnect() {
    _set(RealtimeStatus.online);
    for (final topic in _topics.keys.toList()) {
      emit(topic, RealtimeMessage.subscribed);
    }
  }

  @override
  Stream<RealtimeMessage> subscribe(String topic) {
    late final StreamController<RealtimeMessage> controller;
    controller = _topics.putIfAbsent(
      topic,
      () => StreamController<RealtimeMessage>.broadcast(
        onListen: () {
          if (status == RealtimeStatus.online) scheduleMicrotask(() => emit(topic, RealtimeMessage.subscribed));
        },
        onCancel: () => _topics.remove(topic),
      ),
    );
    return controller.stream;
  }

  @override
  void typing(String threadId) => typed.add(threadId);
  @override
  void requestPresence(Iterable<String> userIds) => presenceRequests.add(userIds.toSet());
  @override
  Stream<Map<String, Presence>> get presence => _presence.stream;
  @override
  void setPresenceHidden(bool hidden) => presenceHidden = hidden;
  @override
  Future<void> connect() async {
    if (status != RealtimeStatus.online) reconnect();
  }

  @override
  Future<void> close() async => drop();
}

class FakePushClient implements PushClient {
  FakePushClient([this.current = PushPermission.notAsked]);

  PushPermission current;
  String? visibleThread;
  final cleared = <String>[];
  final openController = StreamController<String>.broadcast();

  @override
  Future<PushPermission> permission() async => current;
  @override
  Future<PushPermission> enable() async => current = current == PushPermission.notAsked ? PushPermission.granted : current;
  @override
  Future<void> disable() async => current = PushPermission.notAsked;
  @override
  Stream<String> get opens => openController.stream;
  @override
  Future<String?> initialOpen() async => null;
  @override
  void setVisibleThread(String? threadId) => visibleThread = threadId;
  @override
  Future<void> clearThread(String threadId) async => cleared.add(threadId);
}

class FakeMediaUploader implements MediaUploader {
  ApiFailure? failure;
  final uploads = <({UploadKind kind, String? threadId, int bytes})>[];

  @override
  Future<UploadedImage> upload(Uint8List bytes, {required UploadKind kind, String? threadId, void Function(double progress)? onProgress}) async {
    uploads.add((kind: kind, threadId: threadId, bytes: bytes.length));
    onProgress?.call(0.5);
    if (failure case final f?) throw f;
    onProgress?.call(1);
    return UploadedImage(path: '${threadId ?? fakeUserId}/${uploads.length}.webp', width: 1200, height: 800);
  }
}

class FakeWebOpener implements WebOpener {
  final opened = <String>[];

  @override
  Future<void> open(String path) async => opened.add(path);
  @override
  Future<void> openExternal(Uri url) async => opened.add('$url');
}
