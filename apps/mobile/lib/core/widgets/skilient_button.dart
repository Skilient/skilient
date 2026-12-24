import 'package:flutter/material.dart';

import '../theme/skilient_theme.dart';

enum SkilientButtonVariant {
  /// Solid electric blue (`#1D4ED8` light / `#2563EB` dark), no gradient.
  primary,

  /// Brand crimson (`#D91B42` / `#E11D48`) for high-signal or destructive confirmations.
  signal,

  /// Translucent Liquid Glass pill with hairline border.
  secondary,

  /// Minimal text-only action.
  ghost,
}

enum SkilientButtonSize { compact, regular, large }

/// Full-pill Skilient button with 140ms press feedback and accessible hit targets.
class SkilientButton extends StatefulWidget {
  const SkilientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = SkilientButtonVariant.primary,
    this.size = SkilientButtonSize.regular,
    this.icon,
    this.loading = false,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final SkilientButtonVariant variant;
  final SkilientButtonSize size;
  final IconData? icon;
  final bool loading;
  final bool expand;

  @override
  State<SkilientButton> createState() => _SkilientButtonState();
}

class _SkilientButtonState extends State<SkilientButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final enabled = widget.onPressed != null && !widget.loading;

    final (Color bg, Color fg, BorderSide border) = switch (widget.variant) {
      SkilientButtonVariant.primary => (
          enabled ? c.accentFill : c.surfaceSunk,
          enabled ? Colors.white : c.faint,
          BorderSide.none,
        ),
      SkilientButtonVariant.signal => (
          enabled ? c.signal : c.surfaceSunk,
          enabled ? Colors.white : c.faint,
          BorderSide.none,
        ),
      SkilientButtonVariant.secondary => (
          c.glassBgElevated,
          enabled ? c.ink : c.faint,
          BorderSide(color: c.glassBorderHover),
        ),
      SkilientButtonVariant.ghost => (
          Colors.transparent,
          enabled ? c.accentFill : c.faint,
          BorderSide.none,
        ),
    };

    final (double minHeight, EdgeInsets pad, double fontSize, double iconSize) =
        switch (widget.size) {
      SkilientButtonSize.compact => (
          36.0,
          const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          13.0,
          16.0,
        ),
      SkilientButtonSize.regular => (
          46.0,
          const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          14.0,
          18.0,
        ),
      SkilientButtonSize.large => (
          52.0,
          const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          15.0,
          20.0,
        ),
    };

    final child = AnimatedScale(
      scale: _pressed && enabled ? 0.97 : 1.0,
      duration: SkilientMotion.press,
      curve: SkilientMotion.decelerate,
      child: Material(
        color: bg,
        shape: StadiumBorder(side: border),
        child: InkWell(
          onTap: enabled ? widget.onPressed : null,
          onHighlightChanged: (v) {
            if (mounted) setState(() => _pressed = v);
          },
          customBorder: const StadiumBorder(),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: minHeight,
              minWidth: widget.expand ? double.infinity : 0,
            ),
            child: Padding(
              padding: pad,
              child: Row(
                mainAxisSize:
                    widget.expand ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.loading) ...[
                    SizedBox(
                      width: iconSize,
                      height: iconSize,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(fg),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ] else if (widget.icon != null) ...[
                    Icon(widget.icon, size: iconSize, color: fg),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SkilientTypography.ui(
                        fontSize: fontSize,
                        fontWeight: FontWeight.w600,
                        color: fg,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    return widget.expand ? SizedBox(width: double.infinity, child: child) : child;
  }
}
