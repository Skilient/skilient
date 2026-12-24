import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers.dart';
import '../../../core/theme/skilient_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../controllers/ideas_controller.dart';
import '../widgets/idea_widgets.dart';

/// Global Project Ideas list (`/ideas`) with sort tabs, search/skill filters,
/// optimistic up/down vote controls, and New Idea CTA.
class IdeasListScreen extends ConsumerStatefulWidget {
  const IdeasListScreen({super.key});

  @override
  ConsumerState<IdeasListScreen> createState() => _IdeasListScreenState();
}

class _IdeasListScreenState extends ConsumerState<IdeasListScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(ideasListProvider);
    final controller = ref.read(ideasListProvider.notifier);
    final myUserId = ref.watch(sessionProvider).shell?.me.userId ?? '';
    final c = context.skl;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Project ideas'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: SkilientButton(
              label: 'New idea',
              icon: SkilientIcons.add,
              size: SkilientButtonSize.compact,
              onPressed: () async {
                await context.push('/ideas/new');
                if (mounted) {
                  await controller.load();
                }
              },
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: controller.load,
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
                      'Global ideas from students across every university on Skilient. Vote on what is worth building, or start a venture from any open idea.',
                      style:
                          context.sklText.bodyMedium?.copyWith(color: c.muted),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _searchController,
                      textInputAction: TextInputAction.search,
                      onSubmitted: controller.setQuery,
                      decoration: InputDecoration(
                        hintText: 'Search project ideas',
                        prefixIcon: const Icon(SkilientIcons.search, size: 20),
                        suffixIcon: _searchController.text.isNotEmpty ||
                                state.query.isNotEmpty
                            ? IconButton(
                                tooltip: 'Clear search',
                                icon: const Icon(SkilientIcons.close, size: 18),
                                onPressed: () {
                                  _searchController.clear();
                                  controller.setQuery('');
                                },
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final (value, label) in IdeaSortMode.options) ...[
                            SkilientPill(
                              label: label,
                              selected: state.sort == value,
                              onTap: () => controller.setSort(value),
                            ),
                            const SizedBox(width: 8),
                          ],
                        ],
                      ),
                    ),
                    if (state.skillId.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          SkilientPill(
                            label:
                                'Skill: ${state.skillLabel.isNotEmpty ? state.skillLabel : state.skillId}',
                            selected: true,
                            icon: SkilientIcons.close,
                            onTap: () => controller.setSkillFilter(''),
                          ),
                        ],
                      ),
                    ] else if (state.availableSkills.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final skill in state.availableSkills.take(10))
                              Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: SkillChip(
                                  label: skill.name,
                                  onTap: () => controller.setSkillFilter(
                                    skill.id,
                                    label: skill.name,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                    if (state.voteError != null) ...[
                      const SizedBox(height: 12),
                      RefusalBanner(
                        message: state.voteError!,
                        onDismiss: controller.dismissVoteError,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (state.error != null)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverToBoxAdapter(
                  child: RefusalBanner(
                    message: state.error!,
                    onRetry: controller.load,
                  ),
                ),
              )
            else if (state.loading && state.ideas.isEmpty)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList.separated(
                  itemCount: 4,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, _) => const SkilientCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SkeletonLoader(width: 200, height: 17),
                        SizedBox(height: 8),
                        SkeletonLoader(height: 13),
                        SizedBox(height: 6),
                        SkeletonLoader(width: 140, height: 12),
                      ],
                    ),
                  ),
                ),
              )
            else if (state.ideas.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyStateView(
                  icon: SkilientIcons.idea,
                  title: state.query.isNotEmpty || state.skillId.isNotEmpty
                      ? 'No matching project ideas'
                      : 'No project ideas yet',
                  body: state.query.isNotEmpty || state.skillId.isNotEmpty
                      ? 'Try another search term or clear the skill filter.'
                      : 'Post a problem worth solving and see who across Pakistan wants to build it with you.',
                  actionLabel: state.query.isNotEmpty || state.skillId.isNotEmpty
                      ? 'Clear filters'
                      : 'Post an idea',
                  onAction: () {
                    if (state.query.isNotEmpty || state.skillId.isNotEmpty) {
                      _searchController.clear();
                      controller.setQuery('');
                      controller.setSkillFilter('');
                    } else {
                      context.push('/ideas/new');
                    }
                  },
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                sliver: SliverList.separated(
                  itemCount: state.ideas.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final idea = state.ideas[index];
                    return IdeaListCard(
                      idea: idea,
                      isOwn: myUserId.isNotEmpty && idea.authorId == myUserId,
                      voting: state.votingIds.contains(idea.id),
                      onTap: () => context.push('/ideas/${idea.id}'),
                      onVote: (dir) => controller.vote(idea.id, dir),
                      onSkillTap: (skill) => controller.setSkillFilter(
                        skill.id,
                        label: skill.name,
                      ),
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
