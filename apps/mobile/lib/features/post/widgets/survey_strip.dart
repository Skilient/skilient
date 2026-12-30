import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/post/post.dart';
import 'package:skilient/features/post/post_views.dart';
import 'package:skilient/features/post/posts.dart';

/// The micro-survey (apps/web/components/posts/survey-strip.tsx): one question for each reader of a post, a tick and a
/// cross, and no way to skip it. It appears once the post has been read; its space is kept from the start, so nothing
/// jumps.
class SurveyStrip extends ConsumerStatefulWidget {
  const SurveyStrip({super.key, required this.post, required this.qualified});

  final Post post;
  final bool qualified;

  @override
  ConsumerState<SurveyStrip> createState() => _SurveyStripState();
}

class _SurveyStripState extends ConsumerState<SurveyStrip> {
  bool _changing = false, _busy = false;
  Object? _problem;

  Future<void> _send(bool yes) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _problem = null;
    });
    final id = widget.post.id;
    try {
      await ref.read(postsProvider.notifier).answer(id, yes, latency: ref.read(viewTrackerProvider).sinceQualified(id));
      if (mounted) setState(() => _changing = false);
    } catch (error) {
      if (mounted) {
        setState(() {
          _problem = error;
          if (ApiFailure.from(error).reason == 'answer_final') _changing = false;
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final survey = widget.post.survey;
    if (survey == null) return const SizedBox.shrink();
    final text = context.skText;
    final answered = survey.answer != null && !_changing;
    final shown = answered || widget.qualified || _changing;
    final note = Text('Answers are final after 10 minutes', style: text.caption);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (answered) ...[
          if (widget.post.publicLine.isNotEmpty) Text(publicLineText(widget.post.publicLine), style: text.bodySm),
          Row(
            children: [
              Icon(Ph.checkCircle, size: 18, color: context.sk.success),
              const SizedBox(width: 6),
              Flexible(child: Text('You said ${survey.answer! ? 'Yes' : 'No'}', style: text.bodySm)),
              if (survey.canChange) TextButton(onPressed: () => setState(() => _changing = true), child: const Text('Change')) else const SizedBox(height: 48),
            ],
          ),
          note,
        ] else
          IgnorePointer(
            ignoring: !shown,
            child: ExcludeSemantics(
              excluding: !shown,
              child: AnimatedOpacity(
                opacity: shown ? 1 : 0,
                duration: context.reducedMotion ? Duration.zero : SkDurations.fast,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(survey.question, style: text.bodySm)),
                        for (final yes in const [true, false])
                          SkIconButton(
                            icon: yes ? Ph.check : Ph.x,
                            label: '${yes ? 'Yes' : 'No'}: ${survey.question}',
                            selected: _changing && survey.answer == yes,
                            onPressed: _busy ? null : () => _send(yes),
                          ),
                      ],
                    ),
                    if (_changing)
                      Row(
                        children: [
                          Expanded(child: note),
                          TextButton(
                            onPressed: () => setState(() {
                              _changing = false;
                              _problem = null;
                            }),
                            child: const Text('Cancel'),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        if (_problem != null)
          Semantics(
            liveRegion: true,
            child: Text(ApiFailure.from(_problem!).message, style: text.caption.copyWith(color: context.sk.textError)),
          ),
      ],
    );
  }
}
