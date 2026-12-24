import 'package:flutter/material.dart';
import '../models/feed_models.dart';
import '../theme/skilient_theme.dart';

/// Unboxed post-qualified-view micro-survey strip (tick or cross; editable for 10 min).
/// Intentionally unboxed so it never reads like a like/vote bar.
class SurveyStrip extends StatelessWidget {
  const SurveyStrip({
    super.key,
    required this.question,
    required this.onAnswer,
  });

  final SurveyQuestion question;
  final void Function(bool positive) onAnswer;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              question.prompt,
              style: SkilientTypography.ui(
                fontSize: 12.5,
                color: c.muted,
              ),
            ),
          ),
          const SizedBox(width: 8),
          _SurveyChoiceButton(
            icon: SkilientIcons.check,
            tooltip: 'Yes',
            selected: question.answer == true,
            activeColor: c.successInk,
            onTap: question.canChange ? () => onAnswer(true) : null,
          ),
          const SizedBox(width: 6),
          _SurveyChoiceButton(
            icon: SkilientIcons.close,
            tooltip: 'No',
            selected: question.answer == false,
            activeColor: c.errorInk,
            onTap: question.canChange ? () => onAnswer(false) : null,
          ),
        ],
      ),
    );
  }
}

class _SurveyChoiceButton extends StatelessWidget {
  const _SurveyChoiceButton({
    required this.icon,
    required this.tooltip,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool selected;
  final Color activeColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: selected
            ? activeColor.withValues(alpha: 0.16)
            : Colors.transparent,
        shape: CircleBorder(
          side: BorderSide(
            color: selected ? activeColor : c.glassBorder,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 34,
            height: 34,
            child: Icon(
              icon,
              size: 16,
              color: selected ? activeColor : c.muted,
            ),
          ),
        ),
      ),
    );
  }
}
