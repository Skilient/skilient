import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers.dart';
import '../../../../core/theme/skilient_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../data/events_models_ext.dart';

/// Directory card for a campus society with verified badge, category, and member count.
class SocietyCard extends ConsumerWidget {
  const SocietyCard({
    super.key,
    required this.society,
    required this.onTap,
  });

  final SocietyCardItem society;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.skl;
    final logoUrl = ref.watch(apiConfigProvider).resolveMediaUrl(
          society.logoPath,
          bucket: 'society-media',
        );

    return SkilientCard(
      variant: SkilientCardVariant.glass,
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkilientAvatar(
                name: society.name,
                imageUrl: logoUrl,
                size: 48,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            society.name,
                            style: context.sklText.titleMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (society.isVerified) ...[
                          const SizedBox(width: 8),
                          const VerifiedChip(
                            label: 'Verified',
                            compact: true,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      [
                        if (society.university.isNotEmpty) society.university,
                        formatCategoryLabel(society.category),
                      ].join(' · '),
                      style: context.sklText.bodySmall?.copyWith(color: c.muted),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (society.about.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              society.about,
              style: context.sklText.bodyMedium?.copyWith(color: c.muted),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              SkilientPill(
                label: '${society.members} members',
                icon: SkilientIcons.people,
              ),
              if (society.openRounds > 0)
                SkilientPill(
                  label: society.openRounds == 1
                      ? '1 open induction'
                      : '${society.openRounds} open inductions',
                  icon: SkilientIcons.badge,
                  backgroundColor: c.selectedBg,
                  foregroundColor: c.accentFill,
                  borderColor: c.selectedBorder,
                ),
              if (society.isMember)
                SkilientPill(
                  label: 'Member',
                  icon: SkilientIcons.check,
                  backgroundColor: c.surfaceSunk,
                  foregroundColor: c.ink,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
