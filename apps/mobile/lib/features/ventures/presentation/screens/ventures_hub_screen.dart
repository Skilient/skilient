import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers.dart';
import '../../../../core/theme/skilient_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../data/ventures_models.dart';
import '../controllers/ventures_controllers.dart';
import '../widgets/venture_status_badge.dart';

/// Ventures Hub tab screen (`/ventures`) with My Ventures and Discover segments.
class VenturesTabScreen extends ConsumerWidget {
  const VenturesTabScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(venturesHubProvider);
    final controller = ref.read(venturesHubProvider.notifier);
    final shellBadges = ref.watch(shellCountsProvider);
    final c = context.skl;

    final badgeCount = state.pendingRequestsCount > 0
        ? state.pendingRequestsCount
        : shellBadges.ventures;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ventures'),
        actions: [
          _RequestsHeaderButton(
            badgeCount: badgeCount,
            onPressed: () async {
              await context.push('/ventures/requests');
              controller.refreshPendingRequestsCount();
            },
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: SkilientButton(
              label: 'New',
              icon: SkilientIcons.add,
              size: SkilientButtonSize.compact,
              onPressed: () async {
                await context.push('/ventures/new');
                controller.refreshCurrentSegment();
              },
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: _SegmentSwitch(
              selected: state.segment,
              onChanged: controller.setSegment,
            ),
          ),
          if (state.segment == VenturesHubSegment.discover)
            _DiscoverFilterBar(
              state: state,
              controller: controller,
            ),
          Expanded(
            child: RefreshIndicator(
              color: c.accentFill,
              onRefresh: controller.refreshCurrentSegment,
              child: state.segment == VenturesHubSegment.my
                  ? _MyVenturesBody(state: state, controller: controller)
                  : _DiscoverBody(state: state, controller: controller),
            ),
          ),
        ],
      ),
    );
  }
}

class _RequestsHeaderButton extends StatelessWidget {
  const _RequestsHeaderButton({
    required this.badgeCount,
    required this.onPressed,
  });

  final int badgeCount;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          TextButton.icon(
            onPressed: onPressed,
            icon: const Icon(Icons.inbox_outlined, size: 18),
            label: const Text('Requests'),
          ),
          if (badgeCount > 0)
            Positioned(
              right: 2,
              top: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: c.signal,
                  borderRadius: SkilientRadii.pillBorder,
                ),
                child: Text(
                  badgeCount > 99 ? '99+' : '$badgeCount',
                  style: SkilientTypography.mono(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SegmentSwitch extends StatelessWidget {
  const _SegmentSwitch({
    required this.selected,
    required this.onChanged,
  });

  final VenturesHubSegment selected;
  final ValueChanged<VenturesHubSegment> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.surfaceSunk,
        borderRadius: SkilientRadii.pillBorder,
        border: Border.all(color: c.glassBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegmentButton(
              label: 'My Ventures',
              selected: selected == VenturesHubSegment.my,
              onTap: () => onChanged(VenturesHubSegment.my),
            ),
          ),
          Expanded(
            child: _SegmentButton(
              label: 'Discover',
              selected: selected == VenturesHubSegment.discover,
              onTap: () => onChanged(VenturesHubSegment.discover),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return Material(
      color: selected ? c.selectedSolid : Colors.transparent,
      borderRadius: SkilientRadii.pillBorder,
      child: InkWell(
        onTap: onTap,
        borderRadius: SkilientRadii.pillBorder,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Center(
            child: Text(
              label,
              style: SkilientTypography.ui(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : c.muted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DiscoverFilterBar extends StatelessWidget {
  const _DiscoverFilterBar({
    required this.state,
    required this.controller,
  });

  final VenturesHubState state;
  final VenturesHubController controller;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        children: [
          SkilientPill(
            label: 'Open roles',
            selected: state.openRolesOnly,
            icon: state.openRolesOnly ? SkilientIcons.check : null,
            onTap: controller.toggleOpenRoles,
          ),
          const SizedBox(width: 8),
          SkilientPill(
            label: 'My university',
            selected: state.myUniversityOnly,
            icon: state.myUniversityOnly ? SkilientIcons.check : null,
            onTap: controller.toggleMyUniversity,
          ),
          const SizedBox(width: 8),
          SkilientPill(
            label: 'Projects',
            selected: state.typeFilter == 'project',
            onTap: () => controller.setTypeFilter(
              state.typeFilter == 'project' ? '' : 'project',
            ),
          ),
          const SizedBox(width: 8),
          SkilientPill(
            label: 'Startups',
            selected: state.typeFilter == 'startup',
            onTap: () => controller.setTypeFilter(
              state.typeFilter == 'startup' ? '' : 'startup',
            ),
          ),
          const SizedBox(width: 8),
          SkilientPill(
            label: 'Recruiting',
            selected: state.statusFilter == 'recruiting',
            onTap: () => controller.setStatusFilter(
              state.statusFilter == 'recruiting' ? '' : 'recruiting',
            ),
          ),
          const SizedBox(width: 8),
          SkilientPill(
            label: 'In progress',
            selected: state.statusFilter == 'in_progress',
            onTap: () => controller.setStatusFilter(
              state.statusFilter == 'in_progress' ? '' : 'in_progress',
            ),
          ),
          const SizedBox(width: 8),
          SkilientPill(
            label: 'Completed',
            selected: state.statusFilter == 'completed',
            onTap: () => controller.setStatusFilter(
              state.statusFilter == 'completed' ? '' : 'completed',
            ),
          ),
          if (state.hasActiveDiscoverFilters) ...[
            const SizedBox(width: 8),
            TextButton(
              onPressed: controller.clearDiscoverFilters,
              child: const Text('Clear'),
            ),
          ],
        ],
      ),
    );
  }
}

class _MyVenturesBody extends StatelessWidget {
  const _MyVenturesBody({
    required this.state,
    required this.controller,
  });

  final VenturesHubState state;
  final VenturesHubController controller;

  @override
  Widget build(BuildContext context) {
    if (state.loadingMy && state.myVentures.isEmpty) {
      return ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        itemCount: 3,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, _) => const VentureCardSkeleton(),
      );
    }

    if (state.myError != null && state.myVentures.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          RefusalBanner(
            title: 'Could not load your ventures',
            message: state.myError!,
            onRetry: controller.loadMyVentures,
          ),
        ],
      );
    }

    if (state.myVentures.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          EmptyStateView(
            icon: SkilientIcons.ventures,
            title: 'No ventures yet',
            body:
                'Start a project or startup with classmates, or apply to an open role in Discover.',
            actionLabel: 'Start a venture',
            onAction: () => context.push('/ventures/new'),
          ),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      itemCount: state.myVentures.length + (state.myError != null ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        if (state.myError != null && index == 0) {
          return RefusalBanner(
            message: state.myError!,
            onRetry: controller.loadMyVentures,
          );
        }
        final item = state.myVentures[state.myError != null ? index - 1 : index];
        return _VentureListCard(
          item: item,
          onTap: () => context.push('/ventures/${item.id}'),
        );
      },
    );
  }
}

class _DiscoverBody extends StatelessWidget {
  const _DiscoverBody({
    required this.state,
    required this.controller,
  });

  final VenturesHubState state;
  final VenturesHubController controller;

  @override
  Widget build(BuildContext context) {
    if (state.loadingDiscover && state.discoverVentures.isEmpty) {
      return ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        itemCount: 4,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, _) => const VentureCardSkeleton(),
      );
    }

    if (state.discoverError != null && state.discoverVentures.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          RefusalBanner(
            title: 'Could not load ventures',
            message: state.discoverError!,
            onRetry: controller.loadDiscover,
          ),
        ],
      );
    }

    if (state.discoverVentures.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          EmptyStateView(
            icon: SkilientIcons.ventures,
            title: state.hasActiveDiscoverFilters
                ? 'No ventures match these filters'
                : 'No ventures to discover yet',
            body: state.hasActiveDiscoverFilters
                ? 'Clear a filter to see more student projects and startups.'
                : 'Be the first to start a venture and recruit teammates.',
            actionLabel: state.hasActiveDiscoverFilters
                ? 'Clear filters'
                : 'Start a venture',
            onAction: state.hasActiveDiscoverFilters
                ? controller.clearDiscoverFilters
                : () => context.push('/ventures/new'),
          ),
        ],
      );
    }

    final extraRows = (state.discoverError != null ? 1 : 0) +
        (state.hasMoreDiscover ? 1 : 0);

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      itemCount: state.discoverVentures.length + extraRows,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        var offset = index;
        if (state.discoverError != null) {
          if (offset == 0) {
            return RefusalBanner(
              message: state.discoverError!,
              onRetry: controller.loadDiscover,
            );
          }
          offset -= 1;
        }
        if (offset >= state.discoverVentures.length) {
          return Center(
            child: SkilientButton(
              label: 'Load more ventures',
              variant: SkilientButtonVariant.secondary,
              loading: state.loadingMoreDiscover,
              onPressed: controller.loadMoreDiscover,
            ),
          );
        }
        final item = state.discoverVentures[offset];
        return _VentureListCard(
          item: item,
          onTap: () => context.push('/ventures/${item.id}'),
        );
      },
    );
  }
}

class _VentureListCard extends StatelessWidget {
  const _VentureListCard({
    required this.item,
    required this.onTap,
  });

  final VentureCardItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return SkilientCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              VentureStatusBadge(status: item.status, compact: true),
              const SizedBox(width: 8),
              Text(
                VentureLabels.typeLabel(item.type).toUpperCase(),
                style: SkilientTypography.mono(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: c.muted,
                ),
              ),
              if (item.stage.isNotEmpty) ...[
                Text(
                  ' · ${VentureLabels.stageLabel(item.stage)}',
                  style: SkilientTypography.mono(
                    fontSize: 10.5,
                    color: c.muted,
                  ),
                ),
              ],
              const Spacer(),
              if (item.isOwner)
                Text(
                  'Owner',
                  style: SkilientTypography.mono(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: c.accentFill,
                  ),
                )
              else if (item.teamRole.isNotEmpty)
                Text(
                  VentureLabels.teamRoleLabel(item.teamRole),
                  style: SkilientTypography.mono(
                    fontSize: 10.5,
                    color: c.muted,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            item.title,
            style: context.sklText.titleLarge,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (item.summary.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              item.summary,
              style: context.sklText.bodyMedium?.copyWith(color: c.muted),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          if (item.universityName.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              item.universityName,
              style: context.sklText.bodySmall?.copyWith(color: c.faint),
            ),
          ],
          if (item.skillNames.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final skill in item.skillNames.take(4))
                  SkillChip(label: skill),
              ],
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              VentureAvatarStack(
                avatars: item.teamAvatars,
                totalMembers: item.memberCount,
              ),
              const SizedBox(width: 8),
              Text(
                '${item.memberCount}/${item.teamSize}',
                style: SkilientTypography.mono(
                  fontSize: 11.5,
                  color: c.muted,
                ),
              ),
              const Spacer(),
              if (item.openSlots > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: c.selectedBg,
                    borderRadius: SkilientRadii.tagBorder,
                  ),
                  child: Text(
                    '${item.openSlots} ${item.openSlots == 1 ? 'open role' : 'open roles'}',
                    style: SkilientTypography.mono(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: c.accentFill,
                    ),
                  ),
                ),
              if (item.verifiedProofCount > 0) ...[
                if (item.openSlots > 0) const SizedBox(width: 6),
                VerifiedChip(
                  label: '${item.verifiedProofCount} proof',
                  compact: true,
                ),
              ] else if (item.totalContributionsCount > 0) ...[
                if (item.openSlots > 0) const SizedBox(width: 6),
                Text(
                  '${item.totalContributionsCount} logged',
                  style: SkilientTypography.mono(
                    fontSize: 11,
                    color: c.muted,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
