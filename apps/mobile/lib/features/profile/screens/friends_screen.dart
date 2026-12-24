import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/skilient_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../controllers/profile_controllers.dart';
import '../data/profile_models.dart';
import '../data/profile_repository.dart';

/// Friends screen at `/friends`: Friends, Incoming Requests, Sent Requests + Search.
class FriendsScreen extends ConsumerStatefulWidget {
  const FriendsScreen({super.key});

  @override
  ConsumerState<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends ConsumerState<FriendsScreen> {
  final _searchCtrl = TextEditingController();
  int _tabIndex = 0;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final state = ref.watch(friendsControllerProvider);
    final controller = ref.read(friendsControllerProvider.notifier);
    final repo = ref.watch(profileRepositoryProvider);
    final data = state.data;

    return Scaffold(
      appBar: AppBar(title: const Text('Friends')),
      body: RefreshIndicator(
        onRefresh: controller.load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            // Search people bar
            TextField(
              controller: _searchCtrl,
              textInputAction: TextInputAction.search,
              onSubmitted: controller.search,
              onChanged: (v) {
                if (v.trim().isEmpty) controller.search('');
              },
              decoration: InputDecoration(
                prefixIcon: const Icon(SkilientIcons.search),
                hintText: 'Search students by name or username',
                suffixIcon: state.query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(SkilientIcons.close),
                        onPressed: () {
                          _searchCtrl.clear();
                          controller.search('');
                        },
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 14),

            if (state.error != null) ...[
              RefusalBanner(message: state.error!, onRetry: controller.load),
              const SizedBox(height: 12),
            ],

            if (state.query.isNotEmpty) ...[
              _buildSearchSection(context, state, controller, repo),
            ] else ...[
              // Segmented tabs
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  SkilientPill(
                    label: 'Friends (${data?.friends.length ?? 0})',
                    selected: _tabIndex == 0,
                    onTap: () => setState(() => _tabIndex = 0),
                  ),
                  SkilientPill(
                    label: 'Incoming (${data?.incoming.length ?? 0})',
                    selected: _tabIndex == 1,
                    onTap: () => setState(() => _tabIndex = 1),
                  ),
                  SkilientPill(
                    label: 'Sent (${data?.sent.length ?? 0})',
                    selected: _tabIndex == 2,
                    onTap: () => setState(() => _tabIndex = 2),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (state.loading && data == null) ...[
                const SkeletonLoader(height: 72),
                const SizedBox(height: 10),
                const SkeletonLoader(height: 72),
              ] else if (data != null) ...[
                if (_tabIndex == 0)
                  _buildFriendsList(context, data.friends, controller, repo, state.busy, c)
                else if (_tabIndex == 1)
                  _buildIncomingList(context, data.incoming, controller, repo, state.busy)
                else
                  _buildSentList(context, data.sent, controller, repo, state.busy),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSearchSection(
    BuildContext context,
    FriendsState state,
    FriendsController controller,
    ProfileRepository repo,
  ) {
    if (state.searching) {
      return const Column(
        children: [
          SkeletonLoader(height: 72),
          SizedBox(height: 10),
          SkeletonLoader(height: 72),
        ],
      );
    }
    if (state.searchResults.isEmpty) {
      return EmptyStateView(
        icon: SkilientIcons.search,
        title: 'No matching students',
        body: 'No one matched "${state.query}". Try a different name or department.',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Search results (${state.searchResults.length})',
          style: context.sklText.titleSmall,
        ),
        const SizedBox(height: 10),
        for (final hit in state.searchResults) ...[
          SkilientCard(
            padding: const EdgeInsets.all(12),
            onTap: () => context.push('/u/${hit.person.username}'),
            child: Row(
              children: [
                SkilientAvatar(
                  name: hit.person.fullName,
                  imageUrl: repo.resolveAvatarUrl(hit.person.avatarPath),
                  tier: SkilientTier.tryParse(hit.tier),
                  size: 46,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(hit.person.fullName,
                          style: context.sklText.titleMedium),
                      Text(
                        '@${hit.person.username}'
                        '${hit.person.department.isNotEmpty ? ' · ${hit.person.department}' : ''}',
                        style: context.sklText.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (hit.friendship == 'friends')
                  const SkilientPill(label: 'Friends')
                else if (hit.friendship == 'request_sent')
                  const SkilientPill(label: 'Sent')
                else
                  SkilientButton(
                    label: 'Add',
                    size: SkilientButtonSize.compact,
                    onPressed: state.busy
                        ? null
                        : () => controller.sendRequest(hit.person.username),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _buildFriendsList(
    BuildContext context,
    List<FriendItem> friends,
    FriendsController controller,
    ProfileRepository repo,
    bool busy,
    SkilientColors c,
  ) {
    if (friends.isEmpty) {
      return const EmptyStateView(
        icon: SkilientIcons.people,
        title: 'No friends yet',
        body: 'Search for classmates above to connect and collaborate on ventures.',
      );
    }
    return Column(
      children: [
        for (final item in friends) ...[
          SkilientCard(
            padding: const EdgeInsets.all(12),
            onTap: () => context.push('/u/${item.person.username}'),
            child: Row(
              children: [
                SkilientAvatar(
                  name: item.person.fullName,
                  imageUrl: repo.resolveAvatarUrl(item.person.avatarPath),
                  tier: SkilientTier.tryParse(item.tier),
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
                              item.person.fullName,
                              style: context.sklText.titleMedium,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (SkilientTier.tryParse(item.tier) != null) ...[
                            const SizedBox(width: 6),
                            TierBadge(
                              tier: SkilientTier.tryParse(item.tier)!,
                              compact: true,
                            ),
                          ],
                        ],
                      ),
                      Text(
                        '@${item.person.username}'
                        '${item.person.department.isNotEmpty ? ' · ${item.person.department}' : ''}',
                        style: context.sklText.bodySmall,
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: busy
                      ? null
                      : () => controller.unfriend(item.person.username),
                  child: Text('Remove', style: TextStyle(color: c.muted)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _buildIncomingList(
    BuildContext context,
    List<FriendRequestItem> incoming,
    FriendsController controller,
    ProfileRepository repo,
    bool busy,
  ) {
    if (incoming.isEmpty) {
      return const EmptyStateView(
        icon: SkilientIcons.profile,
        title: 'No incoming requests',
        body: 'Friend requests from classmates will appear here.',
      );
    }
    return Column(
      children: [
        for (final req in incoming) ...[
          SkilientCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: () => context.push('/u/${req.person.username}'),
                  child: Row(
                    children: [
                      SkilientAvatar(
                        name: req.person.fullName,
                        imageUrl: repo.resolveAvatarUrl(req.person.avatarPath),
                        tier: SkilientTier.tryParse(req.tier),
                        size: 44,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(req.person.fullName,
                                style: context.sklText.titleMedium),
                            Text(
                              '@${req.person.username}'
                              '${req.person.department.isNotEmpty ? ' · ${req.person.department}' : ''}',
                              style: context.sklText.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: SkilientButton(
                        label: 'Accept',
                        size: SkilientButtonSize.compact,
                        loading: busy,
                        onPressed: () =>
                            controller.respond(req.id, accept: true),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SkilientButton(
                        label: 'Decline',
                        size: SkilientButtonSize.compact,
                        variant: SkilientButtonVariant.secondary,
                        onPressed: busy
                            ? null
                            : () => controller.respond(req.id, accept: false),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _buildSentList(
    BuildContext context,
    List<FriendRequestItem> sent,
    FriendsController controller,
    ProfileRepository repo,
    bool busy,
  ) {
    if (sent.isEmpty) {
      return const EmptyStateView(
        icon: SkilientIcons.share,
        title: 'No sent requests',
        body: 'Pending friend requests you sent will appear here.',
      );
    }
    return Column(
      children: [
        for (final req in sent) ...[
          SkilientCard(
            padding: const EdgeInsets.all(12),
            onTap: () => context.push('/u/${req.person.username}'),
            child: Row(
              children: [
                SkilientAvatar(
                  name: req.person.fullName,
                  imageUrl: repo.resolveAvatarUrl(req.person.avatarPath),
                  tier: SkilientTier.tryParse(req.tier),
                  size: 44,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(req.person.fullName,
                          style: context.sklText.titleMedium),
                      Text('@${req.person.username}',
                          style: context.sklText.bodySmall),
                    ],
                  ),
                ),
                SkilientButton(
                  label: 'Cancel',
                  size: SkilientButtonSize.compact,
                  variant: SkilientButtonVariant.secondary,
                  onPressed: busy ? null : () => controller.cancelSent(req.id),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}
