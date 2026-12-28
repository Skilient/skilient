import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/gate/gate.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/auth/widgets/auth_fields.dart';
import 'package:skilient/gen/skilient/credentials/v1/credentials.pb.dart' show ClaimRecordEntriesRequest, RecordWaitingRequest;
import 'package:skilient/providers.dart';

/// The gateway's answer to a token from before onboarding was finished: not yet, rather than an error.
bool _notYet(Object error) => ApiFailure.from(error).reason == 'gate';

/// Certificates issued to this email before its owner joined. Asked for once the token says onboarding is finished, and
/// again for a few seconds while the gateway says "not yet".
final recordWaitingProvider = FutureProvider.autoDispose<int>((ref) async {
  final credentials = ref.watch(apiClientProvider).credentials;
  if (ref.watch(stageProvider).kind != StageKind.ready) return 0;
  for (var i = 0; ; i++) {
    try {
      return (await credentials.recordWaiting(RecordWaitingRequest())).count;
    } catch (error) {
      if (!_notYet(error) || i == 5) rethrow;
    }
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!ref.mounted) return 0;
  }
});

/// "You have 2 certificates waiting" (web's `ClaimCard`). Nothing at all when there are none, or when it can't be
/// known: the Record has the same card.
class ClaimCard extends ConsumerStatefulWidget {
  const ClaimCard({super.key});

  @override
  ConsumerState<ClaimCard> createState() => _ClaimCardState();
}

class _ClaimCardState extends ConsumerState<ClaimCard> with Submits {
  int? _claimed;
  final _action = UserAction();

  Future<void> _claim() async {
    final credentials = ref.read(apiClientProvider).credentials;
    var claimed = 0;
    if (await submit(() async => claimed = (await credentials.claimRecordEntries(ClaimRecordEntriesRequest(), headers: _action.headers)).claimed)) {
      setState(() => _claimed = claimed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final waiting = ref.watch(recordWaitingProvider).value ?? 0;
    final claimed = _claimed;
    if (waiting <= 0 && claimed == null) return const SizedBox.shrink();
    final text = context.skText;
    String certificates(int n) => '$n ${n == 1 ? 'certificate' : 'certificates'}';
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: SkCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              liveRegion: claimed != null,
              child: Text(
                claimed != null ? '${certificates(claimed)} added to your Record' : 'You have ${certificates(waiting)} waiting',
                style: text.belief.copyWith(fontSize: 20),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              claimed != null
                  ? "They're being signed now and will appear on your Record and profile Credentials in a minute."
                  : 'A verified host issued certificates for this email before you joined. Claim them onto your Record and profile.',
              style: text.bodySm,
            ),
            if (claimed == null) ...[const SizedBox(height: 12), SkButton(label: 'Claim', loading: busy, onPressed: _claim)],
            if (problem case final error?)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Semantics(
                  liveRegion: true,
                  child: _notYet(error)
                      ? Text('Your Record is still being set up. Try again in a moment.', style: text.bodySm)
                      : Text(ApiFailure.from(error).message, style: text.bodySm.copyWith(color: context.sk.textError)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
