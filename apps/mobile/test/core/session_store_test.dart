import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/core/fakes/fakes.dart';
import 'package:skilient/core/session/secure_session_store.dart';
import 'package:skilient/core/session/session.dart';

import 'support/fakes.dart';

void main() {
  test('a saved session is there after a restart, and gone after signing out', () async {
    final storage = MemoryStore();
    final session = fakeSession();
    await SecureSessionStore(storage).save(session);

    final restarted = SecureSessionStore(storage);
    expect(restarted.current, isNull);
    final loaded = await restarted.load();
    expect((loaded!.accessToken, loaded.refreshToken), (session.accessToken, session.refreshToken));
    expect(loaded.expiresAt.difference(session.expiresAt).inSeconds, 0);

    await restarted.clear();
    expect(await SecureSessionStore(storage).load(), isNull);
  });

  test('a store that cannot be read, or holds nonsense, starts signed out and works again', () async {
    for (final storage in [
      MemoryStore()..failure = Exception('BadPaddingException'),
      MemoryStore({SecureSessionStore.sessionKey: '{"access":'}),
      MemoryStore({SecureSessionStore.sessionKey: '[1]'}),
    ]) {
      final store = SecureSessionStore(storage);
      expect(await store.load(), isNull);
      storage.failure = null;
      await store.save(fakeSession());
      expect(await SecureSessionStore(storage).load(), isNotNull);
    }
  });

  test('a store that cannot be written keeps the session in memory', () async {
    final store = SecureSessionStore(MemoryStore()..failure = Exception('full'));
    final seen = <Session?>[];
    store.changes.listen(seen.add);
    await store.save(fakeSession());
    expect(store.current, isNotNull);
    await store.clear();
    expect(store.current, isNull);
    expect(seen.map((s) => s != null), [true, false]);
  });

  test('a sign-out is not overtaken by a save that began before it', () async {
    final storage = MemoryStore();
    final store = SecureSessionStore(storage);
    final saving = store.save(fakeSession());
    await store.clear();
    await saving;
    expect(storage.values, isEmpty);
  });

  test('the install id is made once and outlives the session', () async {
    final storage = MemoryStore();
    final store = SecureSessionStore(storage);
    final ids = await Future.wait([store.installId(), store.installId()]);
    expect(ids.toSet(), hasLength(1));
    await store.clear();
    expect(await SecureSessionStore(storage).installId(), ids.first);
  });
}
