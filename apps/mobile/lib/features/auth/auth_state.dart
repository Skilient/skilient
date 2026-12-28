import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/gate/gate.dart';
import 'package:skilient/providers.dart';

/// What the sign-in screens keep between them. All of it is forgotten when someone signs in or out.

/// The address being typed, so it is there on the next screen.
final typedEmailProvider = NotifierProvider<HeldText, String>(HeldText.new);

/// Where a sign-in code was sent; empty when none was asked for.
final signInCodeSentToProvider = NotifierProvider<HeldText, String>(HeldText.new);

class HeldText extends Notifier<String> {
  @override
  String build() {
    ref.watch(viewerIdProvider);
    return '';
  }

  void set(String text) => state = text;
}

/// An address waiting for its confirmation code. [notice] says why the person is here when they came from sign-in.
typedef PendingEmail = ({String email, String? notice});

final pendingEmailProvider = NotifierProvider<PendingEmailNotifier, PendingEmail?>(PendingEmailNotifier.new);

class PendingEmailNotifier extends Notifier<PendingEmail?> {
  @override
  PendingEmail? build() {
    ref.watch(viewerIdProvider);
    return null;
  }

  void set(String email, {String? notice}) => state = (email: email, notice: notice);
}

/// How long web waits before it offers another code.
const resendSeconds = 60;

/// Seconds left before something can be asked for again, by a name for it. Kept outside the screens, so leaving one
/// and coming back doesn't start the wait again.
final cooldownProvider = NotifierProvider.family<Cooldown, int, String>(Cooldown.new);

class Cooldown extends Notifier<int> {
  Cooldown(this.name);

  final String name;
  Timer? _timer;

  @override
  int build() {
    ref.onDispose(() => _timer?.cancel());
    return 0;
  }

  void start(int seconds) {
    final end = DateTime.now().add(Duration(seconds: seconds));
    _timer?.cancel();
    state = seconds;
    if (seconds <= 0) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      // The clock too: a phone may hold timers back while the person is reading the email.
      state = max(0, min(state - 1, (end.difference(DateTime.now()).inMilliseconds / 1000).ceil()));
      if (state == 0) timer.cancel();
    });
  }
}

/// Why the last session was ended for the person, shown on the pages they land on (web's `/signin?error=`).
final sessionEndedNoticeProvider = NotifierProvider<SessionEndedNotice, String?>(SessionEndedNotice.new);

class SessionEndedNotice extends Notifier<String?> {
  @override
  String? build() {
    ref.listen(stageProvider, (_, stage) {
      final reason = switch (stage.kind) {
        StageKind.emailNotAllowed => "Your email's domain is no longer on Skilient's university list. Contact support to move your account.",
        StageKind.portalClosed => "Recruiter and university accounts aren't open on Skilient right now. Talk to us on skilient.com.",
        _ => null,
      };
      if (reason != null) {
        state = reason;
        unawaited(ref.read(authRepositoryProvider).signOut());
      } else if (stage.kind != StageKind.signedOut) {
        state = null;
      }
    }, fireImmediately: true);
    return stateOrNull;
  }
}

/// How many seconds a `slow_down` asks for. Read from web's sentence ("Wait 12 seconds") until `ApiFailure` carries
/// the gateway's `retry_after_seconds`.
int waitSeconds(ApiFailure failure) => int.tryParse(RegExp(r'(\d+) second').firstMatch(failure.message)?.group(1) ?? '') ?? 10;
