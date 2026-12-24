import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/profile_models.dart';
import '../../../core/theme/skilient_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../controllers/profile_controllers.dart';
import '../data/profile_models.dart';
import '../data/profile_repository.dart';

/// Notifications feed screen at `/notifications` syncing `shellCountsProvider`.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.skl;
    final state = ref.watch(notificationsControllerProvider);
    final controller = ref.read(notificationsControllerProvider.notifier);
    final repo = ref.watch(profileRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (state.unreadCount > 0)
            TextButton(
              onPressed: state.markingAll ? null : controller.markAllRead,
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: controller.load,
        child: _buildBody(context, state, controller, repo, c),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    NotificationsState state,
    NotificationsController controller,
    ProfileRepository repo,
    SkilientColors c,
  ) {
    if (state.loading && state.items.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          SkeletonLoader(height: 68),
          SizedBox(height: 10),
          SkeletonLoader(height: 68),
          SizedBox(height: 10),
          SkeletonLoader(height: 68),
        ],
      );
    }

    if (state.error != null && state.items.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          RefusalBanner(message: state.error!, onRetry: controller.load),
        ],
      );
    }

    final visible = state.visibleItems;
    final now = DateTime.now();
    final today = <AppNotification>[];
    final earlier = <AppNotification>[];
    for (final n in visible) {
      final dt = DateTime.tryParse(n.createdAt)?.toLocal();
      final isToday = dt != null &&
          dt.year == now.year &&
          dt.month == now.month &&
          dt.day == now.day;
      if (isToday) {
        today.add(n);
      } else {
        earlier.add(n);
      }
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
      children: [
        // Unread summary
        Padding(
          padding: const EdgeInsets.only(bottom: 10, left: 4),
          child: Text(
            state.unreadCount == 0
                ? 'All caught up.'
                : '${state.unreadCount} unread',
            style: context.sklText.bodySmall,
          ),
        ),

        // Group filter pills
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final group in NotificationGroup.values) ...[
                SkilientPill(
                  label: group.label,
                  selected: state.selectedGroup == group,
                  onTap: () => controller.setGroup(group),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        if (state.error != null) ...[
          RefusalBanner(message: state.error!),
          const SizedBox(height: 12),
        ],

        if (visible.isEmpty)
          const EmptyStateView(
            icon: SkilientIcons.bell,
            title: 'You are all caught up',
            body:
                'Friend requests, comments, ventures, events, and Record updates appear here.',
          )
        else ...[
          if (today.isNotEmpty) ...[
            _GroupHeader(title: 'Today'),
            _NotificationGroupCard(
              items: today,
              repo: repo,
              onTapItem: (n, route) async {
                await controller.markRead(n);
                if (context.mounted && route.isNotEmpty) {
                  context.push(route);
                }
              },
            ),
            const SizedBox(height: 16),
          ],
          if (earlier.isNotEmpty) ...[
            _GroupHeader(title: 'Earlier'),
            _NotificationGroupCard(
              items: earlier,
              repo: repo,
              onTapItem: (n, route) async {
                await controller.markRead(n);
                if (context.mounted && route.isNotEmpty) {
                  context.push(route);
                }
              },
            ),
          ],
          if (state.hasMore) ...[
            const SizedBox(height: 14),
            Center(
              child: SkilientButton(
                label: 'Load older',
                variant: SkilientButtonVariant.ghost,
                loading: state.loadingMore,
                onPressed: controller.loadMore,
              ),
            ),
          ],
        ],
      ],
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        title,
        style: context.sklText.titleSmall?.copyWith(color: context.skl.muted),
      ),
    );
  }
}

class _NotificationGroupCard extends StatelessWidget {
  const _NotificationGroupCard({
    required this.items,
    required this.repo,
    required this.onTapItem,
  });

  final List<AppNotification> items;
  final ProfileRepository repo;
  final Future<void> Function(AppNotification notification, String route)
      onTapItem;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return SkilientCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            if (i > 0) Divider(height: 1, indent: 64, color: c.hairline),
            Builder(
              builder: (_) {
                final n = items[i];
                final display = describeAppNotification(n);
                return InkWell(
                  onTap: () => onTapItem(n, display.route),
                  child: Container(
                    color: n.isUnread
                        ? c.selectedBg.withValues(alpha: 0.45)
                        : Colors.transparent,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SkilientAvatar(
                          name: n.actorName.isNotEmpty ? n.actorName : 'S',
                          imageUrl: repo.resolveAvatarUrl(n.actorAvatarPath),
                          size: 38,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                display.text,
                                style: context.sklText.bodyMedium?.copyWith(
                                  fontWeight: n.isUnread
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                formatRelativeTime(n.createdAt),
                                style: SkilientTypography.mono(
                                  fontSize: 11,
                                  color: c.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (n.isUnread) ...[
                          const SizedBox(width: 8),
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(top: 6),
                            decoration: BoxDecoration(
                              color: c.accentFill,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
