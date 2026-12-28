import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'latency.dart';

/// Skipped unless a stack is given. From `apps/mobile`, against the local one (docs/mobile/README.md, "Run it against
/// the local stack"):
///
///     flutter test test/features/chat/live/latency_test.dart --dart-define=SK_WEB_URL=http://localhost:3000 \
///       --dart-define=SK_LATENCY_FROM=<email> --dart-define=SK_LATENCY_TO=<email> --dart-define=SK_LATENCY_PASSWORD=<theirs>
void main() {
  test(
    'a message reaches the other phone within the budget, at the 95th percentile',
    () async {
      // Flutter's tests answer every request with a 400 otherwise.
      HttpOverrides.global = null;
      final report = await measureChatLatency();
      debugPrint('$report');
      expect(report.at(0.95), lessThan(latencyBudget), reason: '$report');
    },
    skip: latencyUrl.isEmpty ? 'Needs a running stack: see above.' : null,
    timeout: const Timeout(Duration(minutes: 6)),
  );
}
