import 'package:flutter/material.dart';
import 'package:skilient/core/theme/theme.dart';

enum SkButtonVariant { primary, secondary, ghost, danger }

/// Web's pill button. One primary per view. At least 48 dp tall; while [loading] it keeps its size, can't be pressed
/// and shows progress.
class SkButton extends StatelessWidget {
  const SkButton({super.key, required this.label, required this.onPressed, this.variant = SkButtonVariant.primary, this.icon, this.loading = false, this.expand = false});

  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;
  final SkButtonVariant variant;
  final IconData? icon;
  final bool loading;

  /// Fills the width it is given.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final t = context.sk;
    final enabled = onPressed != null && !loading;
    final (Color ground, Color text, Color border) = switch (variant) {
      SkButtonVariant.primary => (t.accentFill, t.textOnPrimary, t.selectedBorder),
      SkButtonVariant.secondary => (t.bgElevated, t.textPrimary, t.glassBorder),
      SkButtonVariant.ghost => (Colors.transparent, t.textPrimary, Colors.transparent),
      SkButtonVariant.danger => (Colors.transparent, t.textError, t.error.withValues(alpha: 0.7)),
    };
    final off = onPressed == null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: loading ? '$label, working' : label,
      excludeSemantics: true,
      onTap: enabled ? onPressed : null,
      child: DecoratedBox(
        decoration: ShapeDecoration(shape: const StadiumBorder(), shadows: variant == SkButtonVariant.primary && enabled ? t.accentGlow : const []),
        child: Material(
          color: off ? t.bgSubtle : ground,
          shape: StadiumBorder(side: BorderSide(color: off ? Colors.transparent : border)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: enabled ? onPressed : null,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: 48, minWidth: expand ? double.infinity : 48),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (icon != null) ...[Icon(icon, size: 20, color: off ? t.textDisabled : text), const SizedBox(width: 8)],
                        Flexible(child: Text(label, textAlign: TextAlign.center, style: context.skText.body.copyWith(height: 1.25, fontWeight: FontWeight.w600, color: off ? t.textDisabled : text))),
                      ],
                    ),
                  ),
                  if (loading)
                    Positioned(left: 20, right: 20, bottom: 5, child: LinearProgressIndicator(value: context.reducedMotion ? 1 : null, minHeight: 3, color: text, backgroundColor: text.withValues(alpha: 0.25), borderRadius: BorderRadius.circular(2))),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A 48 dp icon button; [label] is read out and shown on long press.
class SkIconButton extends StatelessWidget {
  const SkIconButton({super.key, required this.icon, required this.label, required this.onPressed, this.selected = false, this.badge = 0});

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool selected;

  /// A count on the corner; above 99 it says "99+".
  final int badge;

  @override
  Widget build(BuildContext context) {
    final t = context.sk;
    final glyph = Icon(icon, size: 24, color: onPressed == null ? t.textDisabled : (selected ? t.accentFill : t.textPrimary));
    return IconButton(
      onPressed: onPressed,
      tooltip: badge > 0 ? '$label, $badge new' : label,
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      icon: badge > 0 ? Badge(label: ExcludeSemantics(child: Text(badge > 99 ? '99+' : '$badge')), backgroundColor: t.signal, textColor: t.textOnPrimary, child: glyph) : glyph,
    );
  }
}
