import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers.dart';
import '../../../../core/theme/skilient_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../data/events_models_ext.dart';
import '../controllers/societies_controller.dart';
import '../widgets/event_card.dart';
import '../widgets/induction_apply_sheet.dart';
import '../widgets/society_manage_sheet.dart';

/// Society detail screen (`/societies/:slug`): overview, officers/members,
/// open inductions with Apply sheet, upcoming events, society chat link,
/// Join/Leave action, and Officer Manage sheet.
class SocietyDetailScreen extends ConsumerWidget {
  const SocietyDetailScreen({
    super.key,
    required this.slug,
  });

  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.skl;
    final state = ref.watch(societyDetailProvider(slug));
    final controller = ref.read(societyDetailProvider(slug).notifier);
    final apiConfig = ref.watch(apiConfigProvider);
    final detail = state.detail;

    return Scaffold(
      appBar: AppBar(
        title: Text(detail?.name ?? 'Society'),
        actions: [
          if (detail?.isOfficer == true)
            TextButton.icon(
              key: const ValueKey('society_manage_button'),
              onPressed: () {
                showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => SocietyManageSheet(
                    societySlug: slug,
                    rounds: detail!.rounds,
                  ),
                );
              },
              icon: const Icon(SkilientIcons.settings, size: 18),
              label: const Text('Manage'),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: controller.load,
        child: _buildBody(context, ref, state, controller, apiConfig, c),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    SocietyDetailState state,
    SocietyDetailController controller,
    dynamic apiConfig,
    SkilientColors c,
  ) {
    if (state.loading && state.detail == null) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          SkeletonLoader(height: 150, radius: SkilientRadii.card),
          SizedBox(height: 14),
          SkeletonLoader(height: 96, radius: SkilientRadii.card),
          SizedBox(height: 14),
          SkeletonLoader(height: 120, radius: SkilientRadii.card),
        ],
      );
    }

    if (state.error != null && state.detail == null) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          RefusalBanner(
            message: state.error!,
            onRetry: controller.load,
          ),
        ],
      );
    }

    final detail = state.detail;
    if (detail == null) {
      return const EmptyStateView(
        icon: SkilientIcons.people,
        title: 'Society not found',
        body: 'This society could not be loaded.',
      );
    }

    final logoUrl = apiConfig.resolveMediaUrl(
      detail.card.logoPath,
      bucket: 'society-media',
    ) as String?;
    final coverUrl = apiConfig.resolveMediaUrl(
      detail.card.coverPath,
      bucket: 'society-media',
    ) as String?;
    final openRounds =
        detail.rounds.where((r) => r.status == 'open').toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        if (state.actionError != null) ...[
          RefusalBanner(message: state.actionError!),
          const SizedBox(height: 12),
        ],
        if (state.actionNotice != null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.selectedBg,
              borderRadius: SkilientRadii.wellBorder,
              border: Border.all(color: c.selectedBorder),
            ),
            child: Text(
              state.actionNotice!,
              style: SkilientTypography.ui(fontSize: 13.5, color: c.ink),
            ),
          ),
          const SizedBox(height: 12),
        ],
        SkilientCard(
          variant: SkilientCardVariant.elevated,
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (coverUrl != null)
                AspectRatio(
                  aspectRatio: 16 / 6.5,
                  child: CachedNetworkImage(
                    imageUrl: coverUrl,
                    fit: BoxFit.cover,
                    placeholder: (_, _) => Container(color: c.surfaceSunk),
                    errorWidget: (_, _, _) => Container(color: c.surfaceSunk),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SkilientAvatar(
                          name: detail.name,
                          imageUrl: logoUrl,
                          size: 56,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                detail.name,
                                style: context.sklText.headlineSmall,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                [
                                  if (detail.card.university.isNotEmpty)
                                    detail.card.university,
                                  formatCategoryLabel(detail.card.category),
                                ].join(' · '),
                                style: context.sklText.bodySmall?.copyWith(
                                  color: c.muted,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  if (detail.card.isVerified)
                                    const VerifiedChip(
                                      label: 'Verified society',
                                      compact: true,
                                    ),
                                  SkilientPill(
                                    label: '${detail.card.members} members',
                                    icon: SkilientIcons.people,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (detail.card.about.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Text(
                        detail.card.about,
                        style: context.sklText.bodyMedium,
                      ),
                    ],
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        if (detail.isMember)
                          SkilientButton(
                            key: const ValueKey('society_leave_button'),
                            label: 'Leave society',
                            variant: SkilientButtonVariant.secondary,
                            loading: state.mutating,
                            onPressed: detail.isPresident
                                ? null
                                : controller.leaveSociety,
                          )
                        else if (detail.joinRequested)
                          const SkilientButton(
                            label: 'Request pending',
                            variant: SkilientButtonVariant.secondary,
                            onPressed: null,
                          )
                        else if (detail.card.membershipMode != 'inductions')
                          SkilientButton(
                            key: const ValueKey('society_join_button'),
                            label: detail.card.membershipMode == 'request'
                                ? 'Request to join'
                                : 'Join society',
                            icon: SkilientIcons.add,
                            loading: state.mutating,
                            onPressed: controller.joinSociety,
                          ),
                        SkilientButton(
                          label: detail.following ? 'Following' : 'Follow',
                          variant: SkilientButtonVariant.secondary,
                          onPressed:
                              state.mutating ? null : controller.toggleFollow,
                        ),
                        if (state.chatThreadId != null)
                          SkilientButton(
                            key: const ValueKey('society_chat_button'),
                            label: 'Society chat',
                            icon: SkilientIcons.chat,
                            variant: SkilientButtonVariant.secondary,
                            onPressed: () =>
                                context.push('/chat/${state.chatThreadId}'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (openRounds.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text('Open inductions', style: context.sklText.titleLarge),
          const SizedBox(height: 10),
          for (final round in openRounds) ...[
            SkilientCard(
              variant: SkilientCardVariant.glass,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(round.title, style: context.sklText.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          '${round.seats} seats open · Closes ${formatEventDateTime(round.deadline)}',
                          style: SkilientTypography.mono(
                            fontSize: 11.5,
                            color: c.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  SkilientButton(
                    key: ValueKey('apply_induction_${round.id}'),
                    label: 'Apply',
                    size: SkilientButtonSize.compact,
                    onPressed: () async {
                      final applied = await showModalBottomSheet<bool>(
                        context: context,
                        isScrollControlled: true,
                        builder: (_) => InductionApplySheet(
                          societySlug: slug,
                          roundId: round.id,
                          roundTitle: round.title,
                        ),
                      );
                      if (applied == true && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Induction application submitted.'),
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
        if (detail.rollCall.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text('Officers & Leadership', style: context.sklText.titleLarge),
          const SizedBox(height: 10),
          SkilientCard(
            variant: SkilientCardVariant.glass,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Column(
              children: [
                for (var i = 0; i < detail.rollCall.length; i++) ...[
                  _OfficerTile(
                    officer: detail.rollCall[i],
                    avatarUrl: apiConfig.resolveMediaUrl(
                      detail.rollCall[i].avatarPath,
                    ) as String?,
                  ),
                  if (i < detail.rollCall.length - 1)
                    Divider(color: c.hairline, height: 14),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: 20),
        Text('Society events', style: context.sklText.titleLarge),
        const SizedBox(height: 10),
        if (state.events.isEmpty)
          const EmptyStateView(
            icon: SkilientIcons.calendar,
            title: 'No upcoming events',
            body: 'Events hosted or co-hosted by this society appear here.',
          )
        else
          for (final event in state.events) ...[
            EventCard(
              event: event,
              onTap: () => context.push('/events/${event.id}'),
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}

class _OfficerTile extends StatelessWidget {
  const _OfficerTile({
    required this.officer,
    required this.avatarUrl,
  });

  final SocietyOfficer officer;
  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final tierBadge = TierBadge.fromName(officer.tier, compact: true);

    return Row(
      children: [
        SkilientAvatar(
          name: officer.name,
          imageUrl: avatarUrl,
          tier: SkilientTier.tryParse(officer.tier),
          size: 40,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(officer.name, style: context.sklText.titleSmall),
              Text(
                officer.title.isNotEmpty
                    ? officer.title
                    : formatCategoryLabel(officer.role),
                style: context.sklText.bodySmall?.copyWith(color: c.muted),
              ),
            ],
          ),
        ),
        ?tierBadge,
      ],
    );
  }
}
