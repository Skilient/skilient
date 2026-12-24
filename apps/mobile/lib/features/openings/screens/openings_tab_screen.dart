import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/skilient_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../controllers/openings_hub_controller.dart';
import '../data/openings_dto.dart';
import '../widgets/idea_widgets.dart';

/// Openings Hub tab screen (`/openings`).
/// Displays a Liquid Glass Bento grid (This Week banner + 4 category cards),
/// quick navigation pills to Explore & PYMK, and the live Openings feed.
class OpeningsTabScreen extends ConsumerWidget {
  const OpeningsTabScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(openingsHubProvider);
    final controller = ref.read(openingsHubProvider.notifier);
    final c = context.skl;

    final overview = state.overview;
    final university = overview?.university ?? 'your university';
    final thisWeekCard = overview?.cardFor(OpeningCategoryKey.thisWeek);
    final rolesCard = overview?.cardFor(OpeningCategoryKey.ventureRoles);
    final ideasCard = overview?.cardFor(OpeningCategoryKey.ideas);
    final inductionsCard = overview?.cardFor(OpeningCategoryKey.inductions);
    final eventsCard = overview?.cardFor(OpeningCategoryKey.events);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Openings'),
        actions: [
          IconButton(
            tooltip: 'Explore',
            icon: const Icon(SkilientIcons.search),
            onPressed: () => context.push('/explore'),
          ),
          IconButton(
            tooltip: 'Post project idea',
            icon: const Icon(SkilientIcons.add),
            onPressed: () => context.push('/ideas/new'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: controller.refreshAll,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Everything you can join or apply to at $university.',
                      style:
                          context.sklText.bodyMedium?.copyWith(color: c.muted),
                    ),
                    const SizedBox(height: 12),
                    // Quick navigation pills: Explore, PYMK, Project Ideas
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          SkilientPill(
                            label: 'Explore',
                            icon: SkilientIcons.search,
                            onTap: () => context.push('/explore'),
                          ),
                          const SizedBox(width: 8),
                          SkilientPill(
                            label: 'People you may know',
                            icon: SkilientIcons.people,
                            onTap: () => context.push('/pymk'),
                          ),
                          const SizedBox(width: 8),
                          SkilientPill(
                            label: 'Project ideas',
                            icon: SkilientIcons.idea,
                            onTap: () => context.push('/ideas'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (state.overviewError != null) ...[
                      RefusalBanner(
                        message: state.overviewError!,
                        onRetry: controller.loadOverview,
                      ),
                      const SizedBox(height: 14),
                    ],
                    // Full-width "This Week" highlight banner
                    _ThisWeekBanner(
                      loading: state.loadingOverview && overview == null,
                      university: university,
                      card: thisWeekCard,
                      digest: state.thisWeek,
                      onTap: () {
                        final digest = state.thisWeek ?? const ThisWeekDigest();
                        showModalBottomSheet<void>(
                          context: context,
                          isScrollControlled: true,
                          builder: (_) => ThisWeekSheet(
                            digest: digest,
                            university: university,
                            onNavigate: (route) => context.push(route),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    // 2x2 Liquid Glass Bento grid of 4 core categories
                    if (state.loadingOverview && overview == null)
                      const _BentoGridSkeleton()
                    else
                      _BentoGrid(
                        selectedCategory: state.selectedCategory,
                        rolesCard: rolesCard,
                        ideasCard: ideasCard,
                        inductionsCard: inductionsCard,
                        eventsCard: eventsCard,
                        onSelectCategory: controller.selectCategory,
                        onNavigate: (route) => context.push(route),
                      ),
                    const SizedBox(height: 22),
                    // Live openings feed header + filter controls
                    Row(
                      children: [
                        Text('Live openings', style: context.sklText.titleLarge),
                        const Spacer(),
                        if (state.feedPage != null)
                          Text(
                            '${state.feedPage!.total} open',
                            style: SkilientTypography.mono(
                              fontSize: 12,
                              color: c.muted,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _CategoryChip(
                            label: 'Venture roles',
                            selected: state.selectedCategory ==
                                OpeningCategoryKey.ventureRoles,
                            onTap: () => controller.selectCategory(
                              OpeningCategoryKey.ventureRoles,
                            ),
                          ),
                          const SizedBox(width: 8),
                          _CategoryChip(
                            label: 'Project ideas',
                            selected: state.selectedCategory ==
                                OpeningCategoryKey.ideas,
                            onTap: () => controller.selectCategory(
                              OpeningCategoryKey.ideas,
                            ),
                          ),
                          const SizedBox(width: 8),
                          _CategoryChip(
                            label: 'Inductions',
                            selected: state.selectedCategory ==
                                OpeningCategoryKey.inductions,
                            onTap: () => controller.selectCategory(
                              OpeningCategoryKey.inductions,
                            ),
                          ),
                          const SizedBox(width: 8),
                          _CategoryChip(
                            label: 'Events',
                            selected: state.selectedCategory ==
                                OpeningCategoryKey.events,
                            onTap: () => controller.selectCategory(
                              OpeningCategoryKey.events,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        SkilientPill(
                          label: 'Newest',
                          selected: state.sort == 'newest',
                          onTap: () => controller.setSort('newest'),
                        ),
                        SkilientPill(
                          label: 'Deadline soonest',
                          selected: state.sort == 'deadline',
                          onTap: () => controller.setSort('deadline'),
                        ),
                        if (state.isMatchableCategory)
                          SkilientPill(
                            label: 'Matches my skills',
                            icon: SkilientIcons.verified,
                            selected: state.matchedOnly,
                            onTap: controller.toggleMatchedOnly,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (state.feedError != null)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverToBoxAdapter(
                  child: RefusalBanner(
                    message: state.feedError!,
                    onRetry: controller.loadFeed,
                  ),
                ),
              )
            else if (state.loadingFeed && state.feedPage == null)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList.separated(
                  itemCount: 3,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, _) => const SkilientCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SkeletonLoader(width: 180, height: 16),
                        SizedBox(height: 8),
                        SkeletonLoader(height: 13),
                        SizedBox(height: 6),
                        SkeletonLoader(width: 110, height: 12),
                      ],
                    ),
                  ),
                ),
              )
            else if (state.feedPage == null || state.feedPage!.items.isEmpty)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                sliver: SliverToBoxAdapter(
                  child: _EmptyOpeningsCategoryCard(
                    category: state.selectedCategory,
                    matchedOnly: state.matchedOnly,
                    onClearMatched: controller.toggleMatchedOnly,
                    onAction: (route) => context.push(route),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                sliver: SliverList.separated(
                  itemCount: state.feedPage!.items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = state.feedPage!.items[index];
                    return _OpeningFeedCard(
                      item: item,
                      onTap: () => context.push(item.mobileRoute),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ThisWeekBanner extends StatelessWidget {
  const _ThisWeekBanner({
    required this.loading,
    required this.university,
    required this.card,
    required this.digest,
    required this.onTap,
  });

  final bool loading;
  final String university;
  final OpeningCategoryCard? card;
  final ThisWeekDigest? digest;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    if (loading) {
      return const SkilientCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkeletonLoader(width: 120, height: 14),
            SizedBox(height: 10),
            SkeletonLoader(height: 18),
            SizedBox(height: 6),
            SkeletonLoader(width: 220, height: 13),
          ],
        ),
      );
    }

    final count = card?.count ?? digest?.totalHighlights ?? 0;
    final latestTitle = card?.latest?.title ?? '';
    final summary = latestTitle.isNotEmpty
        ? latestTitle
        : count > 0
            ? '$count highlights across events, inductions, and new ventures.'
            : 'See upcoming events, new inductions, and fresh ventures at $university.';

    return SkilientCard(
      onTap: onTap,
      variant: SkilientCardVariant.elevated,
      borderColor: c.signal.withValues(alpha: 0.35),
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: c.signalWash,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: c.signal.withValues(alpha: 0.38)),
            ),
            child: Icon(SkilientIcons.openingsFill, size: 22, color: c.signal),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'THIS WEEK',
                      style: SkilientTypography.mono(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: c.signalInk,
                      ),
                    ),
                    const Spacer(),
                    if (card?.isNew ?? false)
                      Text(
                        'Updated',
                        style: SkilientTypography.mono(
                          fontSize: 11,
                          color: c.accentFill,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Campus pulse at $university',
                  style: context.sklText.titleMedium,
                ),
                const SizedBox(height: 3),
                Text(
                  summary,
                  style: context.sklText.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BentoGrid extends StatelessWidget {
  const _BentoGrid({
    required this.selectedCategory,
    required this.rolesCard,
    required this.ideasCard,
    required this.inductionsCard,
    required this.eventsCard,
    required this.onSelectCategory,
    required this.onNavigate,
  });

  final String selectedCategory;
  final OpeningCategoryCard? rolesCard;
  final OpeningCategoryCard? ideasCard;
  final OpeningCategoryCard? inductionsCard;
  final OpeningCategoryCard? eventsCard;
  final Future<void> Function(String category) onSelectCategory;
  final void Function(String route) onNavigate;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: OpeningsCategoryBentoCard(
                title: 'Venture roles',
                icon: SkilientIcons.ventures,
                accentColor: c.signal,
                count: rolesCard?.count ?? 0,
                subtitle: 'Open seats on student builds',
                latestTitle: rolesCard?.latest?.title,
                isNew: rolesCard?.isNew ?? false,
                selected: selectedCategory == OpeningCategoryKey.ventureRoles,
                onTap: () => onSelectCategory(OpeningCategoryKey.ventureRoles),
                secondaryLabel: 'Ventures',
                onSecondaryTap: () => onNavigate('/ventures'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OpeningsCategoryBentoCard(
                title: 'Project ideas',
                icon: SkilientIcons.idea,
                accentColor: c.accentFill,
                count: ideasCard?.count ?? 0,
                subtitle: 'Global ideas worth building',
                latestTitle: ideasCard?.latest?.title,
                isNew: ideasCard?.isNew ?? false,
                selected: selectedCategory == OpeningCategoryKey.ideas,
                onTap: () => onNavigate('/ideas'),
                secondaryLabel: 'Browse',
                onSecondaryTap: () => onNavigate('/ideas'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: OpeningsCategoryBentoCard(
                title: 'Society inductions',
                icon: SkilientIcons.people,
                accentColor: c.warningInk,
                count: inductionsCard?.count ?? 0,
                subtitle: 'Open rounds and teams',
                latestTitle: inductionsCard?.latest?.title,
                isNew: inductionsCard?.isNew ?? false,
                selected: selectedCategory == OpeningCategoryKey.inductions,
                onTap: () => onSelectCategory(OpeningCategoryKey.inductions),
                secondaryLabel: 'Societies',
                onSecondaryTap: () => onNavigate('/societies'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OpeningsCategoryBentoCard(
                title: 'Campus events',
                icon: SkilientIcons.calendar,
                accentColor: c.verifiedInk,
                count: eventsCard?.count ?? 0,
                subtitle: 'Workshops and hackathons',
                latestTitle: eventsCard?.latest?.title,
                isNew: eventsCard?.isNew ?? false,
                selected: selectedCategory == OpeningCategoryKey.events,
                onTap: () => onSelectCategory(OpeningCategoryKey.events),
                secondaryLabel: 'Events',
                onSecondaryTap: () => onNavigate('/events'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _BentoGridSkeleton extends StatelessWidget {
  const _BentoGridSkeleton();

  @override
  Widget build(BuildContext context) {
    Widget card() => const Expanded(
          child: SkilientCard(
            radius: SkilientRadii.tile,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonLoader(width: 36, height: 36, radius: 10),
                SizedBox(height: 14),
                SkeletonLoader(width: 90, height: 15),
                SizedBox(height: 6),
                SkeletonLoader(height: 12),
                SizedBox(height: 12),
                SkeletonLoader(width: 60, height: 11),
              ],
            ),
          ),
        );
    return Column(
      children: [
        Row(children: [card(), const SizedBox(width: 10), card()]),
        const SizedBox(height: 10),
        Row(children: [card(), const SizedBox(width: 10), card()]),
      ],
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SkilientPill(
      label: label,
      selected: selected,
      onTap: onTap,
    );
  }
}

class _OpeningFeedCard extends StatelessWidget {
  const _OpeningFeedCard({
    required this.item,
    required this.onTap,
  });

  final OpeningFeedItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final deadlineText = item.deadline.isNotEmpty
        ? (item.category == OpeningCategoryKey.events
            ? 'Register by ${formatShortDate(item.deadline)}'
            : 'Closes ${formatShortDate(item.deadline)}')
        : '';

    return SkilientCard(
      onTap: onTap,
      radius: SkilientRadii.tile,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.title,
                  style: context.sklText.titleMedium,
                ),
              ),
              if (item.matched) ...[
                const SizedBox(width: 8),
                const VerifiedChip(label: 'Skill match', compact: true),
              ],
            ],
          ),
          if (item.host.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              item.host,
              style: context.sklText.bodyMedium?.copyWith(color: c.muted),
            ),
          ],
          if (item.detail.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              item.detail,
              style: context.sklText.bodySmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          if (deadlineText.isNotEmpty || item.createdAt.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                if (deadlineText.isNotEmpty) ...[
                  Icon(SkilientIcons.clock, size: 13, color: c.muted),
                  const SizedBox(width: 4),
                  Text(
                    deadlineText,
                    style: SkilientTypography.mono(
                      fontSize: 11.5,
                      color: c.muted,
                    ),
                  ),
                ],
                const Spacer(),
                if (item.createdAt.isNotEmpty)
                  Text(
                    formatShortDate(item.createdAt),
                    style: SkilientTypography.mono(
                      fontSize: 11,
                      color: c.faint,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptyOpeningsCategoryCard extends StatelessWidget {
  const _EmptyOpeningsCategoryCard({
    required this.category,
    required this.matchedOnly,
    required this.onClearMatched,
    required this.onAction,
  });

  final String category;
  final bool matchedOnly;
  final VoidCallback onClearMatched;
  final void Function(String route) onAction;

  @override
  Widget build(BuildContext context) {
    if (matchedOnly) {
      return EmptyStateView(
        icon: SkilientIcons.openings,
        title: 'No skill matches yet',
        body:
            'Nothing open matches your verified skills right now. Show all openings to browse everything.',
        actionLabel: 'Show all openings',
        onAction: onClearMatched,
      );
    }

    final (IconData icon, String title, String body, String cta, String route) =
        switch (category) {
      OpeningCategoryKey.ideas => (
          SkilientIcons.idea,
          'No project ideas open',
          'Post a problem worth solving and see who across Pakistan wants to build it.',
          'Post project idea',
          '/ideas/new',
        ),
      OpeningCategoryKey.inductions => (
          SkilientIcons.people,
          'No inductions open right now',
          'Follow student societies on campus to hear when recruitment rounds open.',
          'Browse societies',
          '/societies',
        ),
      OpeningCategoryKey.events => (
          SkilientIcons.calendar,
          'No events open right now',
          'Browse upcoming workshops, demo days, and society sessions.',
          'Browse events',
          '/events',
        ),
      _ => (
          SkilientIcons.ventures,
          'No open venture roles right now',
          'Start your own student venture or explore project ideas from other universities.',
          'Start a venture',
          '/ventures/new',
        ),
    };

    return EmptyStateView(
      icon: icon,
      title: title,
      body: body,
      actionLabel: cta,
      onAction: () => onAction(route),
    );
  }
}
