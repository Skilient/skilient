import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/core/live.dart';
import 'package:skilient/providers.dart';

import 'core/push/push_client_test.dart' show FakeShade, FakeTransport;
import 'core/support/fakes.dart';

void main() {
  final wired = <ProviderListenable<Object?>>[
    apiClientProvider,
    sessionStoreProvider,
    authRepositoryProvider,
    gateProvider,
    configRepositoryProvider,
    realtimeClientProvider,
    pushClientProvider,
    mediaUploaderProvider,
    webOpenerProvider,
  ];

  setUp(() {
    final before = testDefaults;
    testDefaults = null;
    addTearDown(() => testDefaults = before);
  });

  test('the app brings every real one, and would stop without it', () {
    final core = LiveCore(
      env: previewEnv,
      identity: testIdentity,
      secure: MemoryStore(),
      preferences: MemoryStore(),
      client: FakeGateway((_) => json({})).client,
      pushTransport: FakeTransport(),
      shade: FakeShade(),
    );
    addTearDown(core.dispose);
    final real = ProviderContainer(overrides: liveOverrides(core, links: const Stream.empty())), bare = ProviderContainer();
    addTearDown(real.dispose);
    addTearDown(bare.dispose);
    for (final provider in wired) {
      expect('${real.read(provider).runtimeType}', isNot(startsWith('Fake')));
      expect(() => bare.read(provider), throwsA(anything), reason: '$provider');
    }
    expect(real.read(appEnvProvider), same(core.env));
    expect(real.read(buildNumberProvider), int.parse(testIdentity.build));
  });

  test('nothing the app ships refers to the fakes', () {
    final users = [
      for (final file in Directory('lib').listSync(recursive: true).whereType<File>())
        if (file.path.endsWith('.dart') && !file.path.contains('/core/fakes/') && file.readAsStringSync().contains('core/fakes/')) file.path,
    ];
    expect(users, isEmpty);
  });
}
