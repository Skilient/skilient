import 'package:flutter/material.dart';
import 'package:skilient/core/theme/icons.g.dart';
import 'package:skilient/core/theme/theme.dart';
import 'package:skilient/core/theme/tokens.g.dart';
import 'package:skilient/core/ui/image_source.dart';

/// Web's card: one raised surface. Give [onTap] when the whole card opens something.
class SkCard extends StatelessWidget {
  const SkCard({super.key, required this.child, this.onTap, this.padding = const EdgeInsets.all(16), this.radius = SkRadii.card});

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final t = context.sk;
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius), side: BorderSide(color: t.cardBorder));
    return DecoratedBox(
      decoration: ShapeDecoration(shape: shape, shadows: t.glassShadow),
      child: Material(
        color: t.surfaceHi,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
      ),
    );
  }
}

/// A small status tag. Never colour alone: the words carry the meaning.
class SkTag extends StatelessWidget {
  const SkTag(this.label, {super.key, this.icon, this.color});

  final String label;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final t = context.sk;
    final ink = color ?? t.textSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: t.bgSubtle, borderRadius: BorderRadius.circular(SkRadii.tag)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 14, color: ink), const SizedBox(width: 4)],
          Flexible(child: Text(label, overflow: TextOverflow.ellipsis, style: context.skText.caption.copyWith(fontSize: 12, height: 1.3, color: ink))),
        ],
      ),
    );
  }
}

/// A pill that can be on or off (filters, choices). 48 dp to touch.
class SkChoice extends StatelessWidget {
  const SkChoice({super.key, required this.label, required this.selected, required this.onChanged, this.icon});

  final String label;
  final bool selected;
  final ValueChanged<bool>? onChanged;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final t = context.sk;
    final ink = selected ? t.selectedText : t.unselectedText;
    return Semantics(
      button: true,
      selected: selected,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Material(
            color: selected ? t.selectedSolid : t.surfaceHi,
            shape: StadiumBorder(side: BorderSide(color: selected ? t.selectedBorder : t.unselectedBorder)),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onChanged == null ? null : () => onChanged!(!selected),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[Icon(icon, size: 16, color: ink), const SizedBox(width: 6)],
                    Flexible(child: Text(label, overflow: TextOverflow.ellipsis, style: context.skText.label.copyWith(color: ink))),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A person: their photo, or their initials.
class SkAvatar extends StatelessWidget {
  const SkAvatar({super.key, required this.name, this.imageUrl, this.size = 40, this.online = false, this.decorative = false, this.image});

  final String name;
  final String? imageUrl;
  final double size;
  final bool online;

  /// Inside a control that already names the person: hidden from TalkBack.
  final bool decorative;

  /// Overrides how the photo is loaded (tests).
  final ImageProvider? image;

  static String initials(String? name) {
    final parts = (name ?? '').trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    final first = parts.first.characters.first;
    return (parts.length > 1 ? '$first${parts.last.characters.first}' : first).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sk;
    final provider = image ?? (imageUrl == null || imageUrl!.isEmpty ? null : SkImages.provider(imageUrl!));
    final fallback = Center(child: Text(initials(name), style: context.skText.label.copyWith(fontSize: size * 0.36, height: 1, color: t.textSecondary)));
    final avatar = Semantics(
      label: online ? '$name, online' : name,
      image: true,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          children: [
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(shape: BoxShape.circle, color: t.bgMuted),
              foregroundDecoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: t.cardBorder)),
              child: provider == null
                  ? fallback
                  : Image(image: ResizeImage(provider, width: (size * MediaQuery.devicePixelRatioOf(context)).round()), fit: BoxFit.cover, width: size, height: size, errorBuilder: (_, _, _) => fallback),
            ),
            if (online)
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(width: size * 0.28, height: size * 0.28, decoration: BoxDecoration(shape: BoxShape.circle, color: t.success, border: Border.all(color: t.bgPage, width: 2))),
              ),
          ],
        ),
      ),
    );
    // Left out altogether, or a control that merges what is in it would say the name twice.
    return decorative ? ExcludeSemantics(child: avatar) : avatar;
  }
}

/// A photo at the shape it is given: a still well while it loads, and a broken picture when it can't. Give
/// [aspectRatio] when the size is known, so the page doesn't move when the photo arrives.
class SkPhoto extends StatelessWidget {
  const SkPhoto({super.key, required this.url, required this.label, this.aspectRatio, this.fit = BoxFit.cover, this.radius = SkRadii.md, this.onTap, this.image});

  final String url;

  /// What TalkBack says: the photo's description, or something like "Photo 2 of 4".
  final String label;
  final double? aspectRatio;
  final BoxFit fit;
  final double radius;
  final VoidCallback? onTap;

  /// Overrides how the photo is loaded (tests).
  final ImageProvider? image;

  @override
  Widget build(BuildContext context) {
    final t = context.sk;
    final photo = LayoutBuilder(
      builder: (context, box) => Image(
        // Decoded no larger than it is shown: a feed of full-size photos doesn't fit in memory.
        image: ResizeImage.resizeIfNeeded(box.maxWidth.isFinite ? (box.maxWidth * MediaQuery.devicePixelRatioOf(context)).round() : null, null, image ?? SkImages.provider(url)),
        fit: fit,
        width: double.infinity,
        excludeFromSemantics: true,
        frameBuilder: (context, child, frame, loadedAtOnce) => loadedAtOnce || context.reducedMotion
            ? child
            : AnimatedOpacity(opacity: frame == null ? 0 : 1, duration: SkDurations.base, child: child),
        errorBuilder: (context, _, _) => Center(child: Icon(Ph.imageBroken, size: 28, color: t.textSecondary)),
      ),
    );
    return Semantics(
      image: true,
      button: onTap != null,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: t.borderMuted,
        borderRadius: BorderRadius.circular(radius),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            if (aspectRatio case final ratio?) AspectRatio(aspectRatio: ratio, child: photo) else photo,
            if (onTap != null) Positioned.fill(child: Material(type: MaterialType.transparency, child: InkWell(onTap: onTap))),
          ],
        ),
      ),
    );
  }
}
