import 'package:flutter/material.dart';
import '../theme/skilient_theme.dart';

/// Selectable or informational pill chip following Liquid Glass tokens
/// (solid electric blue when selected, translucent glass when unselected).
class SkilientPill extends StatelessWidget {
  const SkilientPill({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final bg = backgroundColor ??
        (selected ? c.selectedSolid : c.unselectedBg);
    final fg = foregroundColor ?? (selected ? Colors.white : c.muted);
    final border = borderColor ??
        (selected ? c.selectedSolid : c.unselectedBorder);

    return Material(
      color: bg,
      shape: StadiumBorder(side: BorderSide(color: border)),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 14, color: fg),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: SkilientTypography.ui(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Student tier badge (Raw -> Luminary) using exact WCAG AA tier text colors.
class TierBadge extends StatelessWidget {
  const TierBadge({
    super.key,
    required this.tier,
    this.compact = false,
  });

  final SkilientTier tier;
  final bool compact;

  static Widget? fromName(String? rawTier, {bool compact = false}) {
    final parsed = SkilientTier.tryParse(rawTier);
    if (parsed == null) return null;
    return TierBadge(tier: parsed, compact: compact);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final accent = c.tierColor(tier);
    final text = c.tierTextColor(tier);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 7 : 10,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: c.isDark ? 0.16 : 0.14),
        borderRadius: SkilientRadii.tagBorder,
        border: Border.all(color: accent.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            tier.label,
            style: SkilientTypography.mono(
              fontSize: compact ? 10.5 : 11.5,
              fontWeight: FontWeight.w600,
              color: text,
            ),
          ),
        ],
      ),
    );
  }
}

/// Verified proof chip. Uses Verified Teal (`#0B5F77` / `#22D3EE`) strictly for
/// verified proof, sealed Record entries, peer-verified work, and signed CVs.
class VerifiedChip extends StatelessWidget {
  const VerifiedChip({
    super.key,
    this.label = 'Verified',
    this.compact = false,
  });

  final String label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 7 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: c.verifiedInk.withValues(alpha: c.isDark ? 0.16 : 0.10),
        borderRadius: SkilientRadii.tagBorder,
        border: Border.all(color: c.verifiedInk.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            SkilientIcons.verified,
            size: compact ? 12 : 14,
            color: c.verifiedInk,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: SkilientTypography.mono(
              fontSize: compact ? 10.5 : 11.5,
              fontWeight: FontWeight.w600,
              color: c.verifiedInk,
            ),
          ),
        ],
      ),
    );
  }
}

/// Skill tag displaying a skill label and optional verification level (L0-L4).
class SkillChip extends StatelessWidget {
  const SkillChip({
    super.key,
    required this.label,
    this.level,
    this.onTap,
  });

  final String label;

  /// `0` (claimed) or `1..4` (verified levels). Null omits the level tag.
  final int? level;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final isVerified = level != null && level! >= 1;
    final bg = isVerified
        ? c.verifiedInk.withValues(alpha: c.isDark ? 0.14 : 0.08)
        : c.surfaceSunk;
    final border = isVerified
        ? c.verifiedInk.withValues(alpha: 0.35)
        : c.glassBorder;

    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: SkilientRadii.tagBorder,
        side: BorderSide(color: border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: SkilientRadii.tagBorder,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: SkilientTypography.ui(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: c.ink,
                ),
              ),
              if (level != null) ...[
                const SizedBox(width: 6),
                Text(
                  'L$level',
                  style: SkilientTypography.mono(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: isVerified ? c.verifiedInk : c.muted,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
