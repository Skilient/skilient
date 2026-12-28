import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/core/gate/gate.dart';
import 'package:skilient/core/gate/web_gate.dart';
import 'package:skilient/core/session/session.dart';

void main() {
  const gate = WebGate();

  test("the stage is web's for every recorded case", () {
    final vectors = (jsonDecode(File('test/fixtures/gate_vectors.json').readAsStringSync()) as List<Object?>).cast<Map<String, Object?>>();
    expect(vectors, isNotEmpty);
    for (final vector in vectors) {
      final claims = vector['claims']! as Map<String, Object?>;
      final stage = gate.stage(AccessClaims(userId: 'u', aal: claims['aal']! as String, gate: claims['gate'] as Map<String, Object?>?));
      expect(stage, AppStage.parse(vector['stage']! as String), reason: '${vector['name']}');
    }
  });

  test('no claims means signed out', () => expect(gate.stage(null), AppStage.signedOut));
}
