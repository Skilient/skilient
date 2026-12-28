import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/core/push/push_crypto.dart';
import 'package:skilient/core/push/push_notice.dart';

void main() {
  test("opens RFC 8291's own example", () async {
    final keys = PushKeys.decode(const {'private': 'q1dXpw3UpT5VOmu_cf_v6ih07Aems3njxI-JWgLcM94', 'auth': 'BTBZMqHH6r4Tts7J_aSIgg'})!;
    expect(toBase64Url(keys.publicKey), 'BCVxsr7N_eNgVRqvHtD0zTZsEc6-VV-JvLexhqUzORcxaOzi6-AYWXvTBHm4bjyPjs7Vd8pZGH6SRpkNtoIAiw4');
    final plain = await keys.decrypt(
      fromBase64Url(
        'DGv6ra1nlYgDCS1FRnbzlwAAEABBBP4z9KsN6nGRTbVYI_c7VJSPQTBtkgcy27mlmlMoZIIgDll6e3vCYLocInmYWAmS6TlzAC8wEqKK6PBru3jl7A_yl95bQpu6cVPTpK4Mqgkf1CXztLVBSt2Ks3oZwbuwXPXLWyouBWLVWGNWQexSgSxsj_Qulcy4a-fN',
      ),
    );
    expect(utf8.decode(plain), 'When I grow up, I want to be a watermelon');
  });

  final vectors = jsonDecode(File('test/core/push/push_vectors.json').readAsStringSync()) as Map<String, Object?>;
  final phone = vectors['phone']! as Map<String, Object?>;
  final keys = PushKeys.decode({'private': phone['d'], 'auth': phone['shared']})!;
  final pushes = (vectors['pushes']! as List<Object?>).cast<Map<String, Object?>>();

  test("opens what notify's encryptPayload makes", () async {
    expect(toBase64Url(keys.publicKey), phone['point']);
    for (final push in pushes) {
      final message = push['message']! as Map<String, Object?>;
      final notice = (await PushNotice.open({'v': '1', 'p': push['body']}, keys))!;
      expect((notice.title, notice.body, notice.path, notice.tag), (message['title'], message['body'], message['url'], message['tag']));
    }
    expect((await PushNotice.open({'v': '1', 'p': pushes.first['body']}, keys))!.threadId, '00000000-0000-4000-8000-0000000000c1');
    expect((await PushNotice.open({'v': '1', 'p': pushes[1]['body']}, keys))!.threadId, isNull);
  });

  test('refuses anything else without saying what it was', () async {
    final body = fromBase64Url(pushes.first['body']! as String);
    Uint8List changed(int at) => Uint8List.fromList(body)..[at] ^= 1;
    for (final bad in [Uint8List(0), body.sublist(0, 90), changed(3), changed(30), changed(100), changed(body.length - 1)]) {
      await expectLater(keys.decrypt(bad), throwsFormatException);
    }
    await expectLater(PushKeys.generate().decrypt(body), throwsFormatException);
    for (final data in <Map<String, Object?>>[
      {},
      {'v': '2', 'p': pushes.first['body']},
      {'v': '1', 'p': '***'},
    ]) {
      expect(await PushNotice.open(data, keys), isNull);
    }
  });

  test('new keys are different each time and survive being stored', () {
    final a = PushKeys.generate(), b = PushKeys.generate();
    expect(a.publicKey, isNot(b.publicKey));
    expect((a.publicKey.length, a.publicKey.first, a.auth.length), (65, 4, 16));
    final stored = PushKeys.decode(jsonDecode(jsonEncode(a.encode())))!;
    expect((toBase64Url(stored.publicKey), toBase64Url(stored.auth)), (toBase64Url(a.publicKey), toBase64Url(a.auth)));
    expect(PushKeys.decode({'private': '', 'auth': ''}), isNull);
    expect(PushKeys.decode('nonsense'), isNull);
  });
}
