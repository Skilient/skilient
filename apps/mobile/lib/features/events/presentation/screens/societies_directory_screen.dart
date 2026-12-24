import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/skilient_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../data/events_models_ext.dart';
import '../controllers/societies_controller.dart';
import '../widgets/society_card.dart';

/// Societies directory (`/societies`) with University/All filter, search,
/// category chips, and verified society cards.
class SocietiesDirectoryScreen extends ConsumerStatefulWidget {
  const SocietiesDirectoryScreen({super.key});

  @override
  ConsumerState<SocietiesDirectoryScreen> createState() =>
      _SocietiesDirectoryScreenState();
}

class _SocietiesDirectoryScreenState
    extends ConsumerState<SocietiesDirectoryScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final state = ref.watch(societiesDirectoryProvider);
    final controller = ref.read(societiesDirectoryProvider.notifier);
    final items = state.filteredItems;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Societies'),
        actions: [
          IconButton(
            icon: const Icon(SkilientIcons.calendar),
            tooltip: 'Events',
            onPressed: () => context.push('/events'),
          ),
          IconButton(
            icon: const Icon(SkilientIcons.ticket),
            tooltip: 'My Tickets',
            onPressed: () => context.push('/tickets'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => controller.load(force: true),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            TextField(
              key: const ValueKey('societies_search_input'),
              controller: _searchController,
              onChanged: controller.setSearchQuery,
              onSubmitted: controller.submitSearch,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search societies',
                prefixIcon: Icon(SkilientIcons.search, color: c.muted),
                suffixIcon: state.searchQuery.isNotEmpty
                    ? IconButton(
                        icon: Icon(SkilientIcons.close, color: c.muted),
                        onPressed: () {
                          _searchController.clear();
                          controller.submitSearch('');
                        },
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                SkilientPill(
                  key: const ValueKey('societies_scope_university'),
                  label: state.viewerUniversity.isNotEmpty
                      ? state.viewerUniversity
                      : 'My University',
                  selected: state.scope == SocietiesScopeFilter.university,
                  onTap: () =>
                      controller.setScope(SocietiesScopeFilter.university),
                ),
                const SizedBox(width: 8),
                SkilientPill(
                  key: const ValueKey('societies_scope_all'),
                  label: 'All',
                  selected: state.scope == SocietiesScopeFilter.all,
                  onTap: () => controller.setScope(SocietiesScopeFilter.all),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  SkilientPill(
                    label: 'All categories',
                    selected: state.category.isEmpty,
                    onTap: () {
                      if (state.category.isNotEmpty) {
                        controller.setCategory(state.category);
                      }
                    },
                  ),
                  const SizedBox(width: 8),
                  for (final cat in kSocietyCategories) ...[
                    SkilientPill(
                      key: ValueKey('society_category_$cat'),
                      label: formatCategoryLabel(cat),
                      selected: state.category == cat,
                      onTap: () => controller.setCategory(cat),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (state.error != null) ...[
              RefusalBanner(
                message: state.error!,
                onRetry: () => controller.load(force: true),
              ),
              const SizedBox(height: 16),
            ],
            if (state.loading && !state.hasLoaded) ...[
              for (var i = 0; i < 4; i++) ...[
                const SkeletonLoader(height: 124, radius: SkilientRadii.card),
                const SizedBox(height: 12),
              ],
            ] else if (items.isEmpty) ...[
              EmptyStateView(
                icon: SkilientIcons.people,
                title: 'No societies found',
                body: state.scope == SocietiesScopeFilter.university
                    ? 'Try switching to All universities or clearing your filters.'
                    : 'No verified societies match your current filter.',
                actionLabel: state.scope == SocietiesScopeFilter.university
                    ? 'Show all universities'
                    : null,
                onAction: state.scope == SocietiesScopeFilter.university
                    ? () => controller.setScope(SocietiesScopeFilter.all)
                    : null,
              ),
            ] else ...[
              for (final society in items) ...[
                SocietyCard(
                  society: society,
                  onTap: () => context.push('/societies/${society.slug}'),
                ),
                const SizedBox(height: 12),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
