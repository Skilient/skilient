import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/push/push_client.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/providers.dart';

/// Whether to offer pushes on this phone: they can be turned on, and nobody has said "Not now" here.
final pushOfferProvider = AsyncNotifierProvider.autoDispose<PushOfferState, bool>(PushOfferState.new);

class PushOfferState extends AsyncNotifier<bool> {
  static const _answered = 'push_offer_answered';

  @override
  Future<bool> build() async {
    if (await ref.watch(pushClientProvider).permission() != PushPermission.notAsked) return false;
    try {
      return !((await SharedPreferences.getInstance()).getBool(_answered) ?? false);
    } on Object {
      // It just shows again next time.
      return true;
    }
  }

  /// Offered once: whatever the answer, it doesn't come back.
  Future<void> answered() async {
    state = const AsyncData(false);
    try {
      await (await SharedPreferences.getInstance()).setBool(_answered, true);
    } on Object {
      // The same.
    }
  }
}

/// "Get new messages on your phone?", after someone's first sent message and never on first sight (web's `PushOffer`).
class PushOffer extends ConsumerStatefulWidget {
  const PushOffer({super.key});

  @override
  ConsumerState<PushOffer> createState() => _PushOfferState();
}

class _PushOfferState extends ConsumerState<PushOffer> {
  bool _busy = false;
  String? _problem;

  Future<void> _turnOn() async {
    setState(() {
      _busy = true;
      _problem = null;
    });
    final offer = ref.read(pushOfferProvider.notifier);
    try {
      final permission = await ref.read(pushClientProvider).enable();
      if (!mounted) return;
      if (permission == PushPermission.granted) {
        showSkToast(context, 'Notifications are on.');
        return await offer.answered();
      }
      setState(() => _problem = permission == PushPermission.denied ? 'Your phone blocked notifications. You can allow them in its settings, under Skilient.' : "This phone can't receive notifications from Skilient.");
    } catch (error) {
      if (mounted) setState(() => _problem = ApiFailure.from(error).message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!(ref.watch(pushOfferProvider).value ?? false)) return const SizedBox.shrink();
    final text = context.skText;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      decoration: BoxDecoration(color: context.sk.bgElevated, border: Border(top: BorderSide(color: context.sk.borderDefault))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(child: Icon(Ph.bellRinging, size: 22, color: context.sk.signalInk)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Get new messages on your phone?', style: text.h4),
                    Text("Even when Skilient isn't open. You choose which kinds in Settings, Notifications.", style: text.bodySm),
                  ],
                ),
              ),
            ],
          ),
          if (_problem != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Semantics(liveRegion: true, child: Text(_problem!, style: text.bodySm.copyWith(color: context.sk.textError))),
            ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              SkButton(label: 'Turn on', loading: _busy, onPressed: _turnOn),
              SkButton(label: 'Not now', variant: SkButtonVariant.ghost, onPressed: _busy ? null : () => ref.read(pushOfferProvider.notifier).answered()),
            ],
          ),
        ],
      ),
    );
  }
}
