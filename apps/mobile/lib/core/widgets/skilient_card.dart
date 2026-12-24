import 'package:flutter/material.dart';

import '../theme/skilient_theme.dart';

enum SkilientCardVariant {
  glass,
  elevated,
  subtle,
  sunk,
}

/// Liquid Glass card surface matching Skilient's Obsidian & Cool Alabaster
/// design tokens (card radius 24dp, hairline border, subtle top specular rim).
class SkilientCard extends StatelessWidget {
  const SkilientCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.radius = SkilientRadii.card,
    this.variant = SkilientCardVariant.glass,
    this.onTap,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double radius;
  final SkilientCardVariant variant;
  final VoidCallback? onTap;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final bg = switch (variant) {
      SkilientCardVariant.glass => c.glassBg,
      SkilientCardVariant.elevated => c.glassBgElevated,
      SkilientCardVariant.subtle => c.glassBgSubtle,
      SkilientCardVariant.sunk => c.surfaceSunk,
    };

    final borderRadius = BorderRadius.circular(radius);
    final decoration = BoxDecoration(
      color: bg,
      borderRadius: borderRadius,
      border: Border.all(color: borderColor ?? c.glassBorder, width: 1),
      boxShadow: variant == SkilientCardVariant.sunk
          ? null
          : [
              BoxShadow(
                color: c.glassShadow,
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
    );

    Widget content = Container(
      margin: margin,
      decoration: decoration,
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Material(
          color: Colors.transparent,
          child: onTap != null
              ? InkWell(
                  onTap: onTap,
                  borderRadius: borderRadius,
                  child: Padding(padding: padding, child: child),
                )
              : Padding(padding: padding, child: child),
        ),
      ),
    );

    return content;
  }
}
