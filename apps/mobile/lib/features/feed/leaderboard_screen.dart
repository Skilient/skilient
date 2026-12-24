import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/network/skilient_exception.dart';
import '../../core/providers.dart';
import '../../core/theme/skilient_theme.dart';
import '../../core/widgets/widgets.dart';
import 'feed_models_ext.dart';
import 'feed_repository.dart';

/// Leaderboard screen (`/leaderboard`) with University / Global scope toggle,
/// optional batch filter, viewer standing card, hydrated profile rows, TierBadge,
/// weekly change, and profile navigation (`/u/:username`).
class LeaderboardScreen extends ConsumerStatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  ConsumerState<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends ConsumerState<LeaderboardScreen> {
  FeedScope _scope = FeedScope.university;
  int? _selectedBatch;
  List<int> _batches = const [];
  List<HydratedLeaderboardRow> _rows = const [];
  LeaderboardMeSummary? _me;
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadInitial();
    _loadBatches();
  }

  Future<void> _loadBatches() async {
    final batches =
        await ref.read(feedRepositoryProvider).fetchLeaderboardBatches();
    if (!mounted) return;
    setState(() => _batches = batches);
  }

  Future<void> _loadInitial() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await ref.read(feedRepositoryProvider).fetchLeaderboard(
            scope: _scope,
            batch: _scope == FeedScope.university ? _selectedBatch : null,
            after: 0,
            includeMe: true,
          );
      if (!mounted) return;
      setState(() {
        _rows = result.rows;
        _me = result.me;
        _hasMore = result.hasMore;
        _loading = false;
      });
    } on SkilientRefusalException catch (err) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = err.message;
      });
    } on SkilientNetworkException catch (err) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = err.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Could not load the leaderboard. Try again.';
      });
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || !_hasMore || _rows.isEmpty) return;
    setState(() => _loadingMore = true);
    try {
      final lastPlace = _rows.last.row.place;
      final result = await ref.read(feedRepositoryProvider).fetchLeaderboard(
            scope: _scope,
            batch: _scope == FeedScope.university ? _selectedBatch : null,
            after: lastPlace,
            includeMe: false,
          );
      if (!mounted) return;
      setState(() {
        _rows = [..._rows, ...result.rows];
        _hasMore = result.hasMore;
        _loadingMore = false;
      });
    } on SkilientRefusalException catch (err) {
      if (!mounted) return;
      setState(() {
        _loadingMore = false;
        _error = err.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingMore = false;
        _error = 'Could not load more rows.';
      });
    }
  }

  void _setScope(FeedScope scope) {
    if (_scope == scope) return;
    setState(() {
      _scope = scope;
      _selectedBatch = null;
    });
    _loadInitial();
  }

  void _setBatch(int? batch) {
    if (_selectedBatch == batch) return;
    setState(() => _selectedBatch = batch);
    _loadInitial();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final apiConfig = ref.watch(apiConfigProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Leaderboard'),
      ),
      body: RefreshIndicator(
        color: c.accentFill,
        onRefresh: _loadInitial,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            Text(
              'Ranked by verified work and recent activity, updated every night. Points stay private so others see only rank, tier, and weekly change.',
              style: context.sklText.bodyMedium?.copyWith(color: c.muted),
            ),
            const SizedBox(height: 14),

            // Scope toggle
            Row(
              children: [
                for (final scope in FeedScope.values) ...[
                  SkilientPill(
                    key: Key('leaderboard-scope-${scope.apiValue}'),
                    label: scope.label,
                    selected: _scope == scope,
                    icon: scope == FeedScope.global
                        ? SkilientIcons.globe
                        : SkilientIcons.home,
                    onTap: () => _setScope(scope),
                  ),
                  if (scope == FeedScope.university) const SizedBox(width: 8),
                ],
              ],
            ),

            // Optional batch filters on University scope
            if (_scope == FeedScope.university && _batches.isNotEmpty) ...[
              const SizedBox(height: 10),
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _batches.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, index) {
                    if (index == 0) {
                      return SkilientPill(
                        label: 'All batches',
                        selected: _selectedBatch == null,
                        onTap: () => _setBatch(null),
                      );
                    }
                    final batch = _batches[index - 1];
                    return SkilientPill(
                      label: 'Batch $batch',
                      selected: _selectedBatch == batch,
                      onTap: () => _setBatch(batch),
                    );
                  },
                ),
              ),
            ],

            const SizedBox(height: 14),

            if (_error != null) ...[
              RefusalBanner(
                message: _error!,
                onRetry: _loadInitial,
                onDismiss: () => setState(() => _error = null),
              ),
              const SizedBox(height: 14),
            ],

            // Viewer's own standing summary card
            if (_me != null) ...[
              _MyStandingCard(me: _me!, scope: _scope),
              const SizedBox(height: 14),
            ],

            // Rows list
            if (_loading)
              const Column(
                children: [
                  SkeletonLoader(height: 68),
                  SizedBox(height: 10),
                  SkeletonLoader(height: 68),
                  SizedBox(height: 10),
                  SkeletonLoader(height: 68),
                  SizedBox(height: 10),
                  SkeletonLoader(height: 68),
                ],
              )
            else if (_rows.isEmpty)
              const EmptyStateView(
                icon: SkilientIcons.certificate,
                title: 'No one on this board yet',
                body:
                    'Students appear once a teammate confirms one of their contributions and the nightly run scores them.',
              )
            else ...[
              for (final item in _rows) ...[
                _LeaderboardRowCard(
                  item: item,
                  showUniversity: _scope == FeedScope.global,
                  avatarUrl: apiConfig.resolveMediaUrl(
                    item.avatarPath,
                    bucket: 'avatars',
                  ),
                  onTap: item.username.isNotEmpty
                      ? () => context.push('/u/${item.username}')
                      : null,
                ),
                const SizedBox(height: 10),
              ],
              if (_hasMore)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: SkilientButton(
                    label: 'Load more',
                    variant: SkilientButtonVariant.secondary,
                    loading: _loadingMore,
                    expand: true,
                    onPressed: _loadMore,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MyStandingCard extends StatelessWidget {
  const _MyStandingCard({
    required this.me,
    required this.scope,
  });

  final LeaderboardMeSummary me;
  final FeedScope scope;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final tier = SkilientTier.tryParse(me.tier);

    String statusLine;
    if (me.optedOut) {
      statusLine = 'You opted out of public leaderboards in Privacy settings.';
    } else if (me.held) {
      statusLine = 'Your recent score gain is currently under review.';
    } else if (!me.ranked || me.rank == null) {
      statusLine =
          'Complete a verified contribution to enter the ${scope.label} board.';
    } else {
      statusLine = me.size > 0
          ? 'Rank #${me.rank} of ${me.size} ranked students'
          : 'Rank #${me.rank}';
    }

    return SkilientCard(
      variant: SkilientCardVariant.elevated,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Your standing', style: context.sklText.titleSmall),
                const SizedBox(height: 4),
                Text(
                  statusLine,
                  style: context.sklText.bodyMedium?.copyWith(color: c.muted),
                ),
                if (me.total != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Score ${me.total!.toStringAsFixed(0)} (private to you)',
                    style: SkilientTypography.mono(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: c.ink,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (tier != null) TierBadge(tier: tier),
              if (me.weeklyChange != null) ...[
                const SizedBox(height: 6),
                _WeeklyChangeTag(delta: me.weeklyChange!),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _LeaderboardRowCard extends StatelessWidget {
  const _LeaderboardRowCard({
    required this.item,
    required this.showUniversity,
    this.avatarUrl,
    this.onTap,
  });

  final HydratedLeaderboardRow item;
  final bool showUniversity;
  final String? avatarUrl;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final tier = SkilientTier.tryParse(item.row.tier);
    final subtitleParts = <String>[
      if (item.username.isNotEmpty) '@${item.username}',
      if (showUniversity && item.universityName.isNotEmpty) item.universityName,
      if (!showUniversity && item.department.isNotEmpty) item.department,
    ];

    return SkilientCard(
      key: Key('leaderboard-row-${item.row.userId}'),
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      variant: item.row.isMe
          ? SkilientCardVariant.elevated
          : SkilientCardVariant.glass,
      child: Row(
        children: [
          SizedBox(
            width: 38,
            child: Text(
              '#${item.row.rank}',
              style: SkilientTypography.mono(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: item.row.rank <= 3 ? c.accentFill : c.muted,
              ),
            ),
          ),
          SkilientAvatar(
            name: item.displayName,
            imageUrl: avatarUrl,
            tier: tier,
            size: 38,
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
                        item.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.sklText.titleMedium,
                      ),
                    ),
                    if (item.row.isMe) ...[
                      const SizedBox(width: 6),
                      SkilientPill(
                        label: 'You',
                        backgroundColor: c.selectedBg,
                        foregroundColor: c.accentFill,
                        borderColor: c.selectedBorder,
                      ),
                    ],
                  ],
                ),
                if (subtitleParts.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitleParts.join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.sklText.bodySmall,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (tier != null) TierBadge(tier: tier, compact: true),
              if (item.row.weeklyChange != null) ...[
                const SizedBox(height: 4),
                _WeeklyChangeTag(delta: item.row.weeklyChange!),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _WeeklyChangeTag extends StatelessWidget {
  const _WeeklyChangeTag({required this.delta});

  final int delta;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final color = delta > 0
        ? c.successInk
        : (delta < 0 ? c.errorInk : c.faint);
    final label = delta > 0 ? '+$delta' : '$delta';
    return Text(
      label,
      style: SkilientTypography.mono(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: color,
      ),
    );
  }
}
