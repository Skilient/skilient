import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test("the design tokens match web's (node tool/tokens.mjs)", () async {
    final result = await Process.run('node', ['tool/tokens.mjs', '--check']);
    expect(result.exitCode, 0, reason: '${result.stderr}');
  });
}
