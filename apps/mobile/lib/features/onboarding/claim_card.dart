import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/auth/widgets/auth_fields.dart';
import 'package:skilient/gen/skilient/credentials/v1/credentials.pb.dart' show ClaimRecordEntriesRequest, RecordWaitingRequest;
import 'package:skilient/providers.dart';

/// Certificates issued to this email before its owner joined.
final recordWaitingProvider = FutureProvider.autoDispose<int>((ref) async => (await ref.watch(apiClientProvider).credentials.recordWaiting(RecordWaitingRequest())).count);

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
            if (problem != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Semantics(
                  liveRegion: true,
                  child: Text(ApiFailure.from(problem!).message, style: text.bodySm.copyWith(color: context.sk.textError)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
