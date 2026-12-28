import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/api/app_identity.dart';
import 'package:skilient/core/config/live_config_repository.dart';
import 'package:skilient/core/media/live_media_uploader.dart';
import 'package:skilient/core/media/media_uploader.dart';
import 'package:skilient/core/native/native_platform.dart';
import 'package:skilient/core/web/live_web_opener.dart';

import 'support/fake_time.dart';
import 'support/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the user agent is plain text whatever the phone is called', () {
    expect(AppIdentity(version: '1.2.3', build: '4', model: 'Xiaomi 红米\r\nX: y').userAgent, 'Skilient Android 1.2.3 (Xiaomi X: y)');
    expect(AppIdentity(version: '1', build: '4', model: '').userAgent, 'Skilient Android 1 (unknown)');
  });

  group('config', () {
    const answer = {
      'realtime_url': 'https://pr-7-rt.skilient.com',
      'media_url': 'https://media.test/files/',
      'min_build': 12,
      'portals': {'recruiter': true, 'university': false},
    };

    test('is fetched, and still known after a restart without a connection', () async {
      final storage = MemoryStore();
      final online = LiveConfigRepository(gateway: FakeGateway((_) => json(answer)).gateway, storage: storage);
      expect(online.current, isNull);
      final config = await online.load();
      expect(('${config.realtimeUrl}', config.minBuild, config.recruiterPortal, config.universityPortal), ('https://pr-7-rt.skilient.com', 12, true, false));
      expect(config.imageUrl('avatars', 'u 1/a.webp'), 'https://media.test/files/avatars/u%201/a.webp');

      final offline = LiveConfigRepository(gateway: FakeGateway((_) => throw http.ClientException('gone')).gateway, storage: storage);
      await offline.restore();
      expect(offline.current!.minBuild, 12);
      expect((await offline.load()).minBuild, 12);
    });

    test('without any, says why; a broken copy on disk is ignored', () async {
      final repository = LiveConfigRepository(
        gateway: FakeGateway((_) => refusal(503, 'unavailable', message: '')).gateway,
        storage: MemoryStore({LiveConfigRepository.storageKey: '{"realtime_url":1}'}),
      );
      await repository.restore();
      expect(repository.current, isNull);
      expect((await failureOf(repository.load())).kind, FailureKind.unavailable);
    });
  });

  group('upload', () {
    Future<ShrunkImage?> small(Uint8List bytes, UploadKind kind) async => (bytes: bytes, contentType: 'image/webp');
    Future<String?> token({bool forceRefresh = false}) async => forceRefresh ? 'new' : 'old';

    test('sends the bytes with the token and reports progress', () async {
      final gateway = FakeGateway((_) => json({'path': 'a/b.webp', 'width': 1200, 'height': 800}));
      final progress = <double>[];
      final bytes = Uint8List.fromList(List.generate(100000, (i) => i % 251));
      final uploader = LiveMediaUploader(gateway: gateway.gateway, accessToken: token, shrink: small);
      final image = await uploader.upload(bytes, kind: UploadKind.chat, threadId: 't1', onProgress: progress.add);
      expect((image.path, image.width, image.height), ('a/b.webp', 1200, 800));
      final request = gateway.requests.single;
      expect('${request.url}', 'https://pr-7.skilient.com/api/app/upload?kind=chat&thread=t1');
      expect(request.headers, containsPair('content-type', 'image/webp'));
      expect(request.headers, containsPair('authorization', 'Bearer old'));
      expect(request.bodyBytes, bytes);
      expect(progress, orderedEquals([...progress]..sort()));
      expect((progress.length, progress.last), (4, 1));
    });

    test('a refused token is replaced once', () async {
      final gateway = FakeGateway((r) => r.headers['authorization'] == 'Bearer new' ? json({'path': 'p', 'width': 1, 'height': 1}) : refusal(401, 'token_invalid', service: 'app'));
      await LiveMediaUploader(gateway: gateway.gateway, accessToken: token, shrink: small).upload(Uint8List(1), kind: UploadKind.avatar);
      expect(gateway.requests.map((r) => r.headers['authorization']), ['Bearer old', 'Bearer new']);
    });

    test('what is not an image, or is still too large, is refused here', () async {
      final gateway = FakeGateway((_) => json({}));
      final uploader = LiveMediaUploader(
        gateway: gateway.gateway,
        accessToken: token,
        shrink: (bytes, _) async => bytes.isEmpty ? null : (bytes: Uint8List(5 * 1024 * 1024 + 1), contentType: 'image/jpeg'),
      );
      expect((await failureOf(uploader.upload(Uint8List(0), kind: UploadKind.post))).reason, 'not_an_image');
      expect((await failureOf(uploader.upload(Uint8List(1), kind: UploadKind.post))).reason, 'too_large');
      expect(gateway.requests, isEmpty);
    });

    test('images shrink to what the server keeps, whichever way up they are', () {
      expect(shortSideFor(UploadKind.post, 4000, 3000), 1500);
      expect(shortSideFor(UploadKind.post, 3000, 4000), 1500);
      expect(shortSideFor(UploadKind.chat, 2000, 1000), isNull);
      expect(shortSideFor(UploadKind.avatar, 4000, 3000), 512);
      expect(shortSideFor(UploadKind.avatar, 400, 400), isNull);
      expect(shortSideFor(UploadKind.cover, 6000, 4000), 1000);
      expect(shortSideFor(UploadKind.cover, 1500, 500), isNull);
    });

    test('a small image goes as it is; something else is not one', () async {
      final png = base64.decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==');
      expect((await shrinkImage(png, UploadKind.post))!.contentType, 'image/png');
      expect(await shrinkImage(utf8.encode('%PDF-1.7'), UploadKind.post), isNull);
    });
  });

  group('the website', () {
    final opened = <String>[];
    LiveWebOpener opener({bool works = true, Uri? webUrl}) => LiveWebOpener(
      webUrl ?? previewEnv.webUrl,
      launch: (url, {required overApp}) async {
        opened.add('$url ${overApp ? 'over the app' : 'in the browser'}');
        return works;
      },
    );
    void browser(Object? Function(String url)? answer) => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('com.skilient.app/platform'),
      answer == null ? null : (call) async => call.method == 'openInBrowser' ? answer((call.arguments as Map<Object?, Object?>)['url']! as String) : null,
    );
    setUp(opened.clear);
    tearDown(() => browser(null));

    test('a named browser gets our own pages, so a verified link does not come straight back', () async {
      final named = <String>[];
      browser((url) {
        named.add(url);
        return true;
      });
      const event = '/events/00000000-0000-4000-8000-0000000000e1';
      await opener().open(event);
      await opener().openExternal(previewEnv.webUrl.resolve(event));
      expect(named, List.filled(2, 'https://pr-7.skilient.com$event'));
      expect(opened, isEmpty);
      await opener().openExternal(Uri.parse('https://github.com/x'));
      expect(named, hasLength(2));
      expect(opened, ['https://github.com/x in the browser']);
    });

    test('without one, or without the method, the launcher tries', () async {
      browser((_) => false);
      await opener().open('/openings');
      browser((_) => throw PlatformException(code: 'x'));
      await opener().open('/openings');
      await opener(webUrl: Uri.parse('http://10.0.2.2:3000')).open('/openings');
      expect(opened, ['https://pr-7.skilient.com/openings over the app', 'https://pr-7.skilient.com/openings over the app', 'http://10.0.2.2:3000/openings over the app']);
    });

    test('our pages open over the app, and nothing else can', () async {
      await opener().open('/openings?tab=jobs#top');
      for (final path in ['//evil.test/x', 'https://evil.test', 'javascript:alert(1)', 'http://pr-7.skilient.com/x']) {
        await opener().open(path);
      }
      expect(opened, ['https://pr-7.skilient.com/openings?tab=jobs#top over the app']);
    });

    test('other sites open in the browser, over https only', () async {
      await opener().openExternal(Uri.parse('https://github.com/x'));
      await opener().openExternal(Uri.parse('http://example.com/y'));
      for (final url in ['intent://x', 'file:///etc/hosts', 'tel:123', 'http://10.0.0.1:8080/']) {
        await opener().openExternal(Uri.parse(url));
      }
      expect(opened, ['https://github.com/x in the browser', 'https://example.com/y in the browser']);
    });

    test('a phone with no browser says so', () async {
      expect((await failureOf(opener(works: false).open('/openings'))).reason, 'no_browser');
    });
  });

  group('the native channel', () {
    const channel = MethodChannel('com.skilient.app/platform');
    void answer(Future<Object?> Function(MethodCall call)? handler) => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, handler);
    tearDown(() => answer(null));

    test('no project set up, or no answer from Play, is an empty token', () async {
      const native = NativePlatform();
      expect(await native.integrityToken(cloudProjectNumber: '', email: 'a@b.pk', action: 'sign_in'), '');
      expect(await native.integrityToken(cloudProjectNumber: '1', email: 'a@b.pk', action: 'sign_in'), '');
      answer((_) async => throw PlatformException(code: 'unavailable'));
      expect(await native.integrityToken(cloudProjectNumber: '1', email: 'a@b.pk', action: 'sign_in'), '');
      fakeAsync((async) {
        answer((_) => Completer<Object?>().future);
        String? token;
        native.integrityToken(cloudProjectNumber: '1', email: 'a@b.pk', action: 'sign_in').then((t) => token = t);
        async.elapse(NativePlatform.integrityWithin);
        expect(token, '');
      });
      answer((_) async => 'token');
      expect(await native.integrityToken(cloudProjectNumber: '1', email: 'a@b.pk', action: 'sign_in'), 'pi1:token');
    });
  });
}
