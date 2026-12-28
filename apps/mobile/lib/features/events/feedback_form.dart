import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/auth/widgets/auth_fields.dart' show Submits;
import 'package:skilient/features/auth/widgets/auth_frame.dart' show AuthAlert;
import 'package:skilient/gen/skilient/community/v1/community.pb.dart' show SubmitEventFeedbackRequest;
import 'package:skilient/providers.dart';

/// "How was it?", for a week after the event (web's `FeedbackForm`): 1 to 5, and anything to add.
class FeedbackForm extends ConsumerStatefulWidget {
  const FeedbackForm(this.eventId, {super.key});

  final String eventId;

  @override
  ConsumerState<FeedbackForm> createState() => _FeedbackFormState();
}

class _FeedbackFormState extends ConsumerState<FeedbackForm> with Submits {
  final _action = UserAction();
  final _comment = TextEditingController();
  int _rating = 0;
  bool _sent = false, _noRating = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => _noRating = _rating == 0);
    if (_noRating) return;
    final community = ref.read(apiClientProvider).community;
    final sent = await submit(() async {
      try {
        await community.submitEventFeedback(
          SubmitEventFeedbackRequest(eventId: widget.eventId, rating: _rating, comment: _comment.text.trim()),
          headers: _action.headers,
        );
      } catch (error) {
        if (ApiFailure.from(error).reason != 'feedback_given') rethrow;
      }
    });
    if (sent) setState(() => _sent = true);
  }

  @override
  Widget build(BuildContext context) {
    final text = context.skText;
    if (_sent) {
      return SkCard(
        child: Semantics(
          liveRegion: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Thanks: the society sees the totals.', style: text.h4),
              const SizedBox(height: 4),
              Text('Your rating is anonymous. Officers only see totals, once at least 5 people answer.', style: text.bodySm),
            ],
          ),
        ),
      );
    }
    return SkCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: Text('How was it?', style: text.h4)),
          const SizedBox(height: 4),
          Text('Your rating (the society sees totals, not who said what)', style: text.bodySm),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var n = 1; n <= 5; n++)
                Semantics(
                  container: true,
                  label: '$n out of 5',
                  button: true,
                  inMutuallyExclusiveGroup: true,
                  selected: _rating == n,
                  excludeSemantics: true,
                  onTap: () => setState(() => _rating = n),
                  child: InkResponse(
                    onTap: () => setState(() => _rating = n),
                    radius: 26,
                    child: Container(
                      width: 48,
                      height: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _rating == n ? context.sk.selectedSolid : context.sk.bgSubtle,
                        border: Border.all(color: _rating == n ? context.sk.selectedBorder : context.sk.borderStrong),
                      ),
                      child: Text('$n', style: text.mono.copyWith(fontSize: 16, color: _rating == n ? context.sk.selectedText : context.sk.textPrimary)),
                    ),
                  ),
                ),
            ],
          ),
          if (_noRating && _rating == 0)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Semantics(
                liveRegion: true,
                child: Text('Pick a rating.', style: text.bodySm.copyWith(color: context.sk.textError)),
              ),
            ),
          const SizedBox(height: 14),
          SkField(label: 'Anything to add (optional)', controller: _comment, minLines: 2, maxLines: 5, maxLength: 1000, textCapitalization: TextCapitalization.sentences),
          const SizedBox(height: 8),
          if (problem != null) ...[AuthAlert.failure(ApiFailure.from(problem!)), const SizedBox(height: 12)],
          SkButton(label: 'Send feedback', loading: busy, onPressed: _send),
        ],
      ),
    );
  }
}
