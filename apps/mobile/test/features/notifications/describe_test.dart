import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/features/notifications/describe.dart';

void main() {
  final file = jsonDecode(File('test/features/notifications/notice_vectors.json').readAsStringSync()) as Map<String, Object?>;
  final vectors = (file['vectors']! as List<Object?>).cast<Map<String, Object?>>();

  test('every notice says what web says and opens the same page', () {
    for (final v in vectors) {
      final data = {if (v['full'] == true) ...file['full']! as Map<String, Object?>, ...v['data']! as Map<String, Object?>};
      final said = describeNotice(type: v['type']! as String, actorName: v['actor']! as String, entityId: 'e1', data: data);
      expect((said.text, said.href), (v['text'], v['href']), reason: '${v['type']} ${jsonEncode(v['data'])}');
    }
  });

  test('the vectors cover every type notify has today', () {
    final source = File('../../services/notify/src/domain/describe.ts').readAsStringSync();
    final types = RegExp(
      r'^ {4}case "([a-z_]+)":',
      multiLine: true,
    ).allMatches(source.substring(source.indexOf('export function describeNotification'))).map((m) => m.group(1)).toList();
    expect(types, isNotEmpty);
    expect(file['types'], types, reason: 'run make_vectors.mjs again, and word the new notice in describe.dart');
  });
}
