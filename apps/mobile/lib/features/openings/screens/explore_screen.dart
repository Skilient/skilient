import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers.dart';
import '../../../core/theme/skilient_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../controllers/explore_controller.dart';
import '../data/openings_dto.dart';
import '../widgets/idea_widgets.dart';

/// Unified Explore screen (`/explore`) with search bar and 4 scoped tabs:
/// People, Ventures, Ideas, and Skills.
class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(exploreControllerProvider);
    final controller = ref.read(exploreControllerProvider.notifier);
    final myUserId = ref.watch(sessionProvider).shell?.me.userId ?? '';
    final c = context.skl;

    return Scaffold(
      appBar: AppBar(title: const Text('Explore')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: controller.setQuery,
                  onChanged: (value) {
                    if (state.tab == ExploreTab.skills) {
                      controller.setQuery(value);
                    }
                    setState(() {});
                  },
                  decoration: InputDecoration(
                    hintText: _hintForTab(state.tab),
                    prefixIcon: const Icon(SkilientIcons.search, size: 20),
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_searchController.text.isNotEmpty)
                          IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(SkilientIcons.close, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              controller.setQuery('');
                              setState(() {});
                            },
                          ),
                        IconButton(
                          tooltip: 'Search',
                          icon: Icon(
                            SkilientIcons.search,
                            size: 20,
                            color: c.accentFill,
                          ),
                          onPressed: () =>
                              controller.setQuery(_searchController.text),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // 4 scoped tabs: People, Ventures, Ideas, Skills
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final tab in ExploreTab.values) ...[
                        SkilientPill(
                          label: tab.label,
                          selected: state.tab == tab,
                          onTap: () => controller.selectTab(tab),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
                if (state.skillId.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  SkilientPill(
                    label:
                        'Skill: ${state.skillLabel.isNotEmpty ? state.skillLabel : state.skillId}',
                    selected: true,
                    icon: SkilientIcons.close,
                    onTap: controller.clearSkillFilter,
                  ),
                ],
                if (state.tab == ExploreTab.ventures) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: [
                      SkilientPill(
                        label: 'All ventures',
                        selected: state.ventureType.isEmpty,
                        onTap: () => controller.setVentureType(''),
                      ),
                      SkilientPill(
                        label: 'Projects',
                        selected: state.ventureType == 'project',
                        onTap: () => controller.setVentureType('project'),
                      ),
                      SkilientPill(
                        label: 'Startups',
                        selected: state.ventureType == 'startup',
                        onTap: () => controller.setVentureType('startup'),
                      ),
                    ],
                  ),
                ],
                if (state.actionError != null) ...[
                  const SizedBox(height: 10),
                  RefusalBanner(
                    message: state.actionError!,
                    onDismiss: controller.dismissActionError,
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: _buildTabContent(context, state, controller, myUserId),
          ),
        ],
      ),
    );
  }

  String _hintForTab(ExploreTab tab) {
    switch (tab) {
      case ExploreTab.people:
        return 'Search students by name, username, or department';
      case ExploreTab.ventures:
        return 'Search student projects and startups';
      case ExploreTab.ideas:
        return 'Search global project ideas';
      case ExploreTab.skills:
        return 'Filter skills by name or category';
    }
  }

  Widget _buildTabContent(
    BuildContext context,
    ExploreState state,
    ExploreController controller,
    String myUserId,
  ) {
    if (state.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: RefusalBanner(
            message: state.error!,
            onRetry: controller.search,
          ),
        ),
      );
    }

    if (state.loading) {
      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: 4,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, _) => const SkilientCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonLoader(width: 170, height: 16),
              SizedBox(height: 8),
              SkeletonLoader(height: 13),
              SizedBox(height: 6),
              SkeletonLoader(width: 110, height: 12),
            ],
          ),
        ),
      );
    }

    switch (state.tab) {
      case ExploreTab.people:
        return _buildPeopleTab(context, state, controller);
      case ExploreTab.ventures:
        return _buildVenturesTab(context, state);
      case ExploreTab.ideas:
        return _buildIdeasTab(context, state, controller, myUserId);
      case ExploreTab.skills:
        return _buildSkillsTab(context, state, controller);
    }
  }

  Widget _buildPeopleTab(
    BuildContext context,
    ExploreState state,
    ExploreController controller,
  ) {
    if (!state.hasSearched) {
      return EmptyStateView(
        icon: SkilientIcons.search,
        title: 'Search for students',
        body:
            'Type at least 2 letters of a name or username, or pick a skill from the Skills tab.',
        actionLabel: 'People you may know',
        onAction: () => context.push('/pymk'),
      );
    }
    if (state.people.isEmpty) {
      return const EmptyStateView(
        icon: SkilientIcons.people,
        title: 'No matching students',
        body: 'Try another spelling, username, or skill filter.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      itemCount: state.people.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final person = state.people[index];
        return _ExplorePersonCard(
          person: person,
          connecting: state.connectingUsernames.contains(person.username),
          onTap: () => context.push('/u/${person.username}'),
          onConnect: () => controller.sendFriendRequest(person.username),
        );
      },
    );
  }

  Widget _buildVenturesTab(BuildContext context, ExploreState state) {
    if (state.ventures.isEmpty) {
      return EmptyStateView(
        icon: SkilientIcons.ventures,
        title: 'No matching ventures',
        body: 'Try a different keyword, type, or skill filter.',
        actionLabel: 'Browse all ventures',
        onAction: () => context.go('/ventures'),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      itemCount: state.ventures.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final venture = state.ventures[index];
        return _ExploreVentureCard(
          venture: venture,
          onTap: () => context.push('/ventures/${venture.id}'),
        );
      },
    );
  }

  Widget _buildIdeasTab(
    BuildContext context,
    ExploreState state,
    ExploreController controller,
    String myUserId,
  ) {
    if (state.ideas.isEmpty) {
      return EmptyStateView(
        icon: SkilientIcons.idea,
        title: 'No matching project ideas',
        body:
            'Explore global project ideas from students across every university, or post your own.',
        actionLabel: 'Post an idea',
        onAction: () => context.push('/ideas/new'),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      itemCount: state.ideas.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final idea = state.ideas[index];
        return IdeaListCard(
          idea: idea,
          isOwn: myUserId.isNotEmpty && idea.authorId == myUserId,
          voting: state.votingIdeaIds.contains(idea.id),
          onTap: () => context.push('/ideas/${idea.id}'),
          onVote: (dir) => controller.voteIdea(idea.id, dir),
        );
      },
    );
  }

  Widget _buildSkillsTab(
    BuildContext context,
    ExploreState state,
    ExploreController controller,
  ) {
    const categories = <(String, String)>[
      ('', 'All'),
      ('language', 'Languages'),
      ('framework', 'Frameworks'),
      ('library', 'Libraries'),
      ('tool', 'Tools'),
      ('platform', 'Platforms'),
      ('practice', 'Practices'),
    ];
    final filtered = state.filteredSkills;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final (key, label) in categories) ...[
                SkilientPill(
                  label: label,
                  selected: state.skillCategory == key,
                  onTap: () => controller.setSkillCategory(key),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          const EmptyStateView(
            icon: SkilientIcons.badge,
            title: 'No skills match your filter',
            body: 'Try another skill name or switch back to All categories.',
          )
        else
          for (final skill in filtered)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SkilientCard(
                radius: SkilientRadii.tile,
                padding: const EdgeInsets.all(14),
                onTap: () => controller.applySkillFilter(
                  skill,
                  targetTab: ExploreTab.people,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            skill.name,
                            style: context.sklText.titleMedium,
                          ),
                        ),
                        if (skill.category.isNotEmpty)
                          Text(
                            skill.category,
                            style: SkilientTypography.mono(
                              fontSize: 11,
                              color: context.skl.muted,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        SkilientPill(
                          label: 'Find people',
                          icon: SkilientIcons.people,
                          onTap: () => controller.applySkillFilter(
                            skill,
                            targetTab: ExploreTab.people,
                          ),
                        ),
                        SkilientPill(
                          label: 'Find ventures',
                          icon: SkilientIcons.ventures,
                          onTap: () => controller.applySkillFilter(
                            skill,
                            targetTab: ExploreTab.ventures,
                          ),
                        ),
                        SkilientPill(
                          label: 'Find ideas',
                          icon: SkilientIcons.idea,
                          onTap: () => controller.applySkillFilter(
                            skill,
                            targetTab: ExploreTab.ideas,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}

class _ExplorePersonCard extends StatelessWidget {
  const _ExplorePersonCard({
    required this.person,
    required this.connecting,
    required this.onTap,
    required this.onConnect,
  });

  final ExplorePersonResult person;
  final bool connecting;
  final VoidCallback onTap;
  final VoidCallback onConnect;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final tier = SkilientTier.tryParse(person.tier);
    final meta = [
      '@${person.username}',
      if (person.department.isNotEmpty) person.department,
      if (person.graduationYear > 0) 'Batch of ${person.graduationYear}',
      if (person.university.isNotEmpty) person.university,
    ].join(' · ');

    return SkilientCard(
      onTap: onTap,
      radius: SkilientRadii.tile,
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkilientAvatar(
            name: person.fullName,
            imageUrl: person.avatarUrl,
            tier: tier,
            size: 46,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        person.fullName,
                        style: context.sklText.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (tier != null) ...[
                      const SizedBox(width: 6),
                      TierBadge(tier: tier, compact: true),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  meta,
                  style: context.sklText.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (person.skills.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final s in person.skills.take(4))
                        SkillChip(label: s),
                    ],
                  ),
                ],
                const SizedBox(height: 10),
                if (person.friendship == 'none')
                  SkilientButton(
                    label: 'Connect',
                    size: SkilientButtonSize.compact,
                    loading: connecting,
                    onPressed: onConnect,
                  )
                else
                  Text(
                    _friendshipLabel(person.friendship),
                    style: SkilientTypography.mono(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: c.muted,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _friendshipLabel(String state) {
    switch (state) {
      case 'friends':
        return 'Friends';
      case 'request_sent':
        return 'Request sent';
      case 'request_received':
        return 'Wants to connect';
      default:
        return state;
    }
  }
}

class _ExploreVentureCard extends StatelessWidget {
  const _ExploreVentureCard({
    required this.venture,
    required this.onTap,
  });

  final ExploreVentureResult venture;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return SkilientCard(
      onTap: onTap,
      radius: SkilientRadii.tile,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SkilientPill(
                label: venture.type == 'startup' ? 'Startup' : 'Project',
              ),
              const SizedBox(width: 8),
              Text(
                venture.status.replaceAll('_', ' '),
                style: SkilientTypography.mono(
                  fontSize: 11,
                  color: c.muted,
                ),
              ),
              const Spacer(),
              if (venture.openSlots > 0)
                Text(
                  '${venture.openSlots} open ${venture.openSlots == 1 ? 'role' : 'roles'}',
                  style: SkilientTypography.mono(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: c.accentFill,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(venture.title, style: context.sklText.titleMedium),
          if (venture.summary.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              venture.summary,
              style: context.sklText.bodyMedium?.copyWith(color: c.muted),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          if (venture.skillLabels.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final label in venture.skillLabels.take(4))
                  SkillChip(label: label),
              ],
            ),
          ],
          const SizedBox(height: 10),
          Text(
            [
              '${venture.members}/${venture.teamSize} members',
              if (venture.universityName.isNotEmpty) venture.universityName,
            ].join(' · '),
            style: context.sklText.bodySmall,
          ),
        ],
      ),
    );
  }
}
