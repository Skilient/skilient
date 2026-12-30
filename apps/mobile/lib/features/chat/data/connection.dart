import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/realtime/realtime_client.dart';
import 'package:skilient/providers.dart';

/// True once the live connection has been gone long enough to be worth saying. Coming back to the app reconnects in a
/// moment, which nobody needs to hear about.
final connectionLostProvider = NotifierProvider.autoDispose<_ConnectionLost, bool>(_ConnectionLost.new);

class _ConnectionLost extends Notifier<bool> {
  static const _worthSaying = Duration(seconds: 4);

  Timer? _timer;

  @override
  bool build() {
    final realtime = ref.watch(realtimeClientProvider);
    void follow(RealtimeStatus status) {
      if (status == RealtimeStatus.online) {
        _timer?.cancel();
        _timer = null;
        state = false;
      } else {
        _timer ??= Timer(_worthSaying, () => state = true);
      }
    }

    final statuses = realtime.statuses.listen(follow);
    ref.onDispose(() {
      statuses.cancel();
      _timer?.cancel();
      _timer = null;
    });
    if (realtime.status != RealtimeStatus.online) _timer = Timer(_worthSaying, () => state = true);
    return false;
  }
}
