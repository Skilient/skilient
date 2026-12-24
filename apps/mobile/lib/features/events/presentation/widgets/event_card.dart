import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers.dart';
import '../../../../core/theme/skilient_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../data/events_models_ext.dart';

/// Discovery card for a society, student, or campus event.
class EventCard extends ConsumerWidget {
  const EventCard({
    super.key,
    required this.event,
    required this.onTap,
  });

  final EventCardItem event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.skl;
    final coverUrl = ref.watch(apiConfigProvider).resolveMediaUrl(
          event.coverPath,
          bucket: 'society-media',
        );

    return SkilientCard(
      variant: SkilientCardVariant.glass,
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (coverUrl != null)
            AspectRatio(
              aspectRatio: 16 / 8.5,
              child: CachedNetworkImage(
                imageUrl: coverUrl,
                fit: BoxFit.cover,
                placeholder: (_, _) => Container(color: c.surfaceSunk),
                errorWidget: (_, _, _) => Container(
                  color: c.surfaceSunk,
                  alignment: Alignment.center,
                  child: Icon(
                    SkilientIcons.calendar,
                    size: 28,
                    color: c.faint,
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SkilientPill(
                      label: formatCategoryLabel(event.type),
                    ),
                    const SizedBox(width: 8),
                    SkilientPill(
                      label: event.isPaid ? 'Paid' : 'Free',
                      backgroundColor:
                          event.isPaid ? c.signalWash : c.surfaceSunk,
                      foregroundColor: event.isPaid ? c.signalInk : c.muted,
                      borderColor: event.isPaid
                          ? c.signal.withValues(alpha: 0.3)
                          : c.glassBorder,
                    ),
                    const Spacer(),
                    if (event.myStatus == 'confirmed')
                      const VerifiedChip(label: 'Registered', compact: true)
                    else if (event.myStatus.isNotEmpty &&
                        event.myStatus != 'cancelled')
                      SkilientPill(
                        label: formatCategoryLabel(event.myStatus),
                        backgroundColor: c.selectedBg,
                        foregroundColor: c.accentFill,
                        borderColor: c.selectedBorder,
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  event.title,
                  style: context.sklText.titleLarge,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(SkilientIcons.calendar, size: 15, color: c.muted),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        formatEventDateTime(event.startsAt),
                        style: SkilientTypography.mono(
                          fontSize: 12,
                          color: c.muted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.location_on_outlined, size: 15, color: c.muted),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        event.displayPlace,
                        style: context.sklText.bodySmall?.copyWith(
                          color: c.muted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Divider(color: c.hairline, height: 1),
                const SizedBox(height: 10),
                Row(
                  children: [
                    if (event.isVerifiedHost) ...[
                      Icon(
                        SkilientIcons.verified,
                        size: 15,
                        color: c.verifiedInk,
                      ),
                      const SizedBox(width: 5),
                    ],
                    Expanded(
                      child: Text(
                        event.displayHostName,
                        style: SkilientTypography.ui(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: c.ink,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      event.seatsLeft > 0
                          ? '${event.seatsLeft} seats left'
                          : 'Waitlist',
                      style: SkilientTypography.mono(
                        fontSize: 11.5,
                        color: event.seatsLeft > 0 ? c.muted : c.warningInk,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
