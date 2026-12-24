import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/skilient_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../controllers/pymk_controller.dart';
import '../data/openings_dto.dart';

/// People You May Know screen (`/pymk`).
/// Shows recommended classmates with mutual context, university/department,
/// skills, Connect action (`people/SendFriendRequest`), and Dismiss action.
class PymkScreen extends ConsumerWidget {
  const PymkScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(pymkControllerProvider);
    final controller = ref.read(pymkControllerProvider.notifier);
    final c = context.skl;

    return Scaffold(
      appBar: AppBar(
        title: const Text('People you may know'),
        actions: [
          IconButton(
            tooltip: 'Explore students',
            icon: const Icon(SkilientIcons.search),
            onPressed: () => context.push('/explore'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => controller.load(),
        child: _buildBody(context, state, controller, c),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    PymkState state,
    PymkController controller,
    SkilientColors c,
  ) {
    if (state.loading && state.suggestions.isEmpty) {
      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        itemCount: 5,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, _) => const SkilientCard(
          child: Row(
            children: [
              SkeletonLoader(width: 48, height: 48, radius: 24),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonLoader(width: 140, height: 15),
                    SizedBox(height: 6),
                    SkeletonLoader(width: 200, height: 12),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (state.error != null && state.suggestions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: RefusalBanner(
            message: state.error!,
            onRetry: controller.load,
          ),
        ),
      );
    }

    if (state.suggestions.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 48),
          EmptyStateView(
            icon: SkilientIcons.people,
            title: 'No suggestions right now',
            body:
                'Search across your department or university in Explore to find classmates and collaborators.',
            actionLabel: 'Open Explore',
            onAction: () => context.push('/explore'),
          ),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
      itemCount: state.suggestions.length + (state.actionError != null ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        if (state.actionError != null && index == 0) {
          return RefusalBanner(
            message: state.actionError!,
            onDismiss: controller.dismissActionError,
          );
        }
        final itemIndex = state.actionError != null ? index - 1 : index;
        final suggestion = state.suggestions[itemIndex];
        return _PymkCard(
          suggestion: suggestion,
          onTap: () => context.push('/u/${suggestion.username}'),
          onConnect: () => controller.connect(suggestion.username),
          onDismiss: () => controller.dismiss(suggestion.username),
        );
      },
    );
  }
}

class _PymkCard extends StatelessWidget {
  const _PymkCard({
    required this.suggestion,
    required this.onTap,
    required this.onConnect,
    required this.onDismiss,
  });

  final PymkSuggestion suggestion;
  final VoidCallback onTap;
  final VoidCallback onConnect;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final academicMeta = [
      if (suggestion.department.isNotEmpty) suggestion.department,
      if (suggestion.graduationYear > 0) 'Batch of ${suggestion.graduationYear}',
      if (suggestion.university.isNotEmpty) suggestion.university,
    ].join(' · ');

    final isSending = suggestion.requestStatus == 'sending';
    final isPending = suggestion.requestStatus == 'pending';
    final isAccepted = suggestion.requestStatus == 'accepted';

    return SkilientCard(
      onTap: onTap,
      radius: SkilientRadii.tile,
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkilientAvatar(
            name: suggestion.fullName,
            imageUrl: suggestion.avatarUrl,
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
                        suggestion.fullName,
                        style: context.sklText.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Dismiss suggestion',
                      icon: Icon(SkilientIcons.close, size: 18, color: c.muted),
                      visualDensity: VisualDensity.compact,
                      onPressed: onDismiss,
                    ),
                  ],
                ),
                Text(
                  '@${suggestion.username}',
                  style: SkilientTypography.mono(
                    fontSize: 11.5,
                    color: c.muted,
                  ),
                ),
                if (academicMeta.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    academicMeta,
                    style: context.sklText.bodySmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (suggestion.reason.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(SkilientIcons.people, size: 13, color: c.accentFill),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          suggestion.reason,
                          style: SkilientTypography.ui(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: c.accentFill,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
                if (suggestion.skills.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final skill in suggestion.skills.take(4))
                        SkillChip(label: skill),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (isAccepted)
                      const SkilientPill(
                        label: 'Friends',
                        icon: SkilientIcons.check,
                        selected: true,
                      )
                    else if (isPending)
                      const SkilientPill(
                        label: 'Request sent',
                        icon: SkilientIcons.check,
                      )
                    else
                      SkilientButton(
                        label: 'Connect',
                        size: SkilientButtonSize.compact,
                        loading: isSending,
                        onPressed: onConnect,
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
