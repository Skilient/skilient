import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/skilient_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../data/ventures_models.dart';

/// Formats an ISO-8601 timestamp into a concise readable date (`23 Dec 2026`).
String formatVentureDate(String iso) {
  if (iso.trim().isEmpty) return '';
  final dt = DateTime.tryParse(iso);
  if (dt == null) return '';
  return DateFormat('d MMM y').format(dt.toLocal());
}

/// Venture lifecycle status badge. Never uses verified teal (teal is strictly
/// reserved for verified proof elements).
class VentureStatusBadge extends StatelessWidget {
  const VentureStatusBadge({
    super.key,
    required this.status,
    this.compact = false,
  });

  final String status;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final (Color accent, Color bg) = switch (status) {
      'recruiting' => (
          c.accentFill,
          c.accentFill.withValues(alpha: c.isDark ? 0.18 : 0.10),
        ),
      'in_progress' => (
          c.warningInk,
          c.warningInk.withValues(alpha: c.isDark ? 0.18 : 0.12),
        ),
      'completed' => (
          c.successInk,
          c.successInk.withValues(alpha: c.isDark ? 0.18 : 0.12),
        ),
      _ => (c.muted, c.surfaceSunk),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: SkilientRadii.tagBorder,
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Text(
        VentureLabels.statusLabel(status),
        style: SkilientTypography.mono(
          fontSize: compact ? 10.5 : 11.5,
          fontWeight: FontWeight.w600,
          color: accent,
        ),
      ),
    );
  }
}

/// Application or invite status badge.
class RequestStatusBadge extends StatelessWidget {
  const RequestStatusBadge({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final (String label, Color fg, Color bg) = switch (status) {
      'pending' => (
          'Pending',
          c.warningInk,
          c.warningInk.withValues(alpha: c.isDark ? 0.18 : 0.12),
        ),
      'accepted' => (
          'Accepted',
          c.successInk,
          c.successInk.withValues(alpha: c.isDark ? 0.18 : 0.12),
        ),
      'declined' => (
          'Declined',
          c.errorInk,
          c.signalWash,
        ),
      'withdrawn' => ('Withdrawn', c.muted, c.surfaceSunk),
      'closed' => ('Closed', c.muted, c.surfaceSunk),
      _ => (status, c.muted, c.surfaceSunk),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: SkilientRadii.tagBorder,
        border: Border.all(color: fg.withValues(alpha: 0.32)),
      ),
      child: Text(
        label,
        style: SkilientTypography.mono(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}

/// Overlapping circular team member avatars stack.
class VentureAvatarStack extends StatelessWidget {
  const VentureAvatarStack({
    super.key,
    required this.avatars,
    required this.totalMembers,
    this.size = 28,
  });

  final List<VentureAvatarChip> avatars;
  final int totalMembers;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final visible = avatars.take(4).toList();
    if (visible.isEmpty) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(SkilientIcons.people, size: 15, color: c.muted),
          const SizedBox(width: 5),
          Text(
            '$totalMembers ${totalMembers == 1 ? 'member' : 'members'}',
            style: SkilientTypography.ui(
              fontSize: 12.5,
              color: c.muted,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      );
    }

    final overlap = size * 0.68;
    final extra = totalMembers - visible.length;
    final totalWidth = size +
        (visible.length - 1) * overlap +
        (extra > 0 ? overlap : 0);

    return SizedBox(
      height: size,
      width: totalWidth,
      child: Stack(
        children: [
          for (var i = 0; i < visible.length; i++)
            Positioned(
              left: i * overlap,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: c.surfaceHi, width: 1.5),
                ),
                child: SkilientAvatar(
                  name: visible[i].name,
                  imageUrl: visible[i].avatarUrl,
                  size: size - 3,
                ),
              ),
            ),
          if (extra > 0)
            Positioned(
              left: visible.length * overlap,
              child: Container(
                width: size,
                height: size,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: c.surfaceSunk,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.surfaceHi, width: 1.5),
                ),
                child: Text(
                  '+$extra',
                  style: SkilientTypography.mono(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: c.muted,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Shimmer-style skeleton placeholder matching Venture cards.
class VentureCardSkeleton extends StatelessWidget {
  const VentureCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const SkilientCard(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SkeletonLoader(width: 72, height: 22, radius: 6),
              SizedBox(width: 8),
              SkeletonLoader(width: 84, height: 22, radius: 6),
            ],
          ),
          SizedBox(height: 12),
          SkeletonLoader(width: 210, height: 18),
          SizedBox(height: 8),
          SkeletonLoader(height: 14),
          SizedBox(height: 6),
          SkeletonLoader(width: 180, height: 14),
          SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SkeletonLoader(width: 96, height: 26, radius: 13),
              SkeletonLoader(width: 110, height: 22, radius: 6),
            ],
          ),
        ],
      ),
    );
  }
}
