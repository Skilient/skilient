import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/skilient_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../controllers/events_controller.dart';
import '../widgets/event_card.dart';

/// Events discovery screen (`/events`) with Upcoming, My Events, University,
/// Free/Paid filter chips, search, pull-to-refresh, and Host Event action.
class EventsDiscoveryScreen extends ConsumerStatefulWidget {
  const EventsDiscoveryScreen({super.key});

  @override
  ConsumerState<EventsDiscoveryScreen> createState() =>
      _EventsDiscoveryScreenState();
}

class _EventsDiscoveryScreenState extends ConsumerState<EventsDiscoveryScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final state = ref.watch(eventsDiscoveryProvider);
    final controller = ref.read(eventsDiscoveryProvider.notifier);
    final events = state.filteredEvents;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Events'),
        actions: [
          IconButton(
            key: const ValueKey('events_open_societies'),
            icon: const Icon(SkilientIcons.people),
            tooltip: 'Societies',
            onPressed: () => context.push('/societies'),
          ),
          IconButton(
            key: const ValueKey('events_open_tickets'),
            icon: const Icon(SkilientIcons.ticket),
            tooltip: 'My Tickets',
            onPressed: () => context.push('/tickets'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('events_host_fab'),
        onPressed: () => context.push('/events/new'),
        backgroundColor: c.accentFill,
        foregroundColor: Colors.white,
        icon: const Icon(SkilientIcons.add),
        label: const Text('Host event'),
      ),
      body: RefreshIndicator(
        onRefresh: () => controller.load(force: true),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
          children: [
            TextField(
              key: const ValueKey('events_search_input'),
              controller: _searchController,
              onChanged: controller.setSearchQuery,
              decoration: InputDecoration(
                hintText: 'Search events, societies, venues',
                prefixIcon: Icon(SkilientIcons.search, color: c.muted),
                suffixIcon: state.searchQuery.isNotEmpty
                    ? IconButton(
                        icon: Icon(SkilientIcons.close, color: c.muted),
                        onPressed: () {
                          _searchController.clear();
                          controller.setSearchQuery('');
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
                  SkilientPill(
                    key: const ValueKey('events_filter_upcoming'),
                    label: 'Upcoming',
                    selected: state.when == EventsWhenFilter.upcoming,
                    onTap: () => controller.setWhen(EventsWhenFilter.upcoming),
                  ),
                  const SizedBox(width: 8),
                  SkilientPill(
                    key: const ValueKey('events_filter_mine'),
                    label: 'My Events',
                    selected: state.when == EventsWhenFilter.mine,
                    onTap: () => controller.setWhen(EventsWhenFilter.mine),
                  ),
                  const SizedBox(width: 8),
                  SkilientPill(
                    key: const ValueKey('events_filter_university'),
                    label: 'University',
                    selected: state.universityOnly,
                    onTap: controller.toggleUniversityOnly,
                  ),
                  const SizedBox(width: 8),
                  SkilientPill(
                    key: const ValueKey('events_filter_free'),
                    label: 'Free',
                    selected: state.priceFilter == EventsPriceFilter.free,
                    onTap: () =>
                        controller.setPriceFilter(EventsPriceFilter.free),
                  ),
                  const SizedBox(width: 8),
                  SkilientPill(
                    key: const ValueKey('events_filter_paid'),
                    label: 'Paid',
                    selected: state.priceFilter == EventsPriceFilter.paid,
                    onTap: () =>
                        controller.setPriceFilter(EventsPriceFilter.paid),
                  ),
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
              for (var i = 0; i < 3; i++) ...[
                const SkeletonLoader(height: 180, radius: SkilientRadii.card),
                const SizedBox(height: 12),
              ],
            ] else if (events.isEmpty) ...[
              EmptyStateView(
                icon: SkilientIcons.calendar,
                title: 'No events to show',
                body: state.when == EventsWhenFilter.mine
                    ? 'Events you register for will appear here with offline tickets.'
                    : 'No events match your current filters.',
                actionLabel: 'Host an event',
                onAction: () => context.push('/events/new'),
              ),
            ] else ...[
              for (final event in events) ...[
                EventCard(
                  event: event,
                  onTap: () => context.push('/events/${event.id}'),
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
