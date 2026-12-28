import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/events/event_card.dart';
import 'package:skilient/features/events/event_models.dart';
import 'package:skilient/features/events/events_data.dart';
import 'package:skilient/features/me/shared/parts.dart';
import 'package:skilient/features/me/shared/phone_data.dart';
import 'package:skilient/providers.dart';
import 'package:skilient/shared/top_bar.dart';

const _lists = [(when: 'upcoming', label: 'Upcoming'), (when: 'mine', label: 'Registered'), (when: 'past', label: 'Past')];

/// The Events tab (web's /events): your university's events first, then the ones open to you.
class EventsScreen extends ConsumerStatefulWidget {
  const EventsScreen({super.key});

  @override
  ConsumerState<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends ConsumerState<EventsScreen> {
  String _type = '';

  @override
  void initState() {
    super.initState();
    // So that saved tickets go when the session ends, whichever way it does.
    ref.read(personalDataProvider);
  }

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: _lists.length,
    child: Scaffold(
      appBar: TabBarTop(
        title: 'Events',
        actions: [SkIconButton(icon: Ph.ticket, label: 'Your tickets', onPressed: () => context.push('/me/tickets'))],
        bottom: TabBar(tabs: [for (final list in _lists) Tab(text: list.label)]),
      ),
      body: TabBarView(
        children: [for (final list in _lists) _EventList(list: (when: list.when, type: _type), onType: (type) => setState(() => _type = type))],
      ),
    ),
  );
}

class _EventList extends ConsumerWidget {
  const _EventList({required this.list, required this.onType});

  final EventList list;
  final ValueChanged<String> onType;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = eventsProvider(list);
    final universityEvents = ref.watch(appConfigProvider)?.universityPortal ?? false;
    return PullList(
      onRefresh: () {
        ref.invalidate(events);
        return settled(ref.read(events.future));
      },
      children: [
        SizedBox(
          height: 48 * MediaQuery.textScalerOf(context).scale(10) / 10,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final MapEntry(key: value, value: label) in {'': 'All types', ...eventTypes}.entries)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: SkChoice(label: label, selected: list.type == value, onChanged: (_) => onType(value)),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SkAsync(
          value: ref.watch(events),
          onRetry: () => ref.invalidate(events),
          loading: (_) => const BlocksLoading([170, 170, 170]),
          builder: (context, events) => events.isEmpty
              ? SkEmpty(
                  icon: Ph.ticket,
                  title: switch (list.when) {
                    'mine' => "You haven't registered for anything",
                    'past' => 'No past events',
                    _ => 'No upcoming events',
                  },
                  description: list.type.isEmpty ? 'Follow societies to hear when they post one, or host one yourself.' : 'Try another type.',
                  actionLabel: list.type.isEmpty ? null : 'Show every type',
                  onAction: () => onType(''),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final event in events)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: EventTile(event, onTap: () => context.push('/events/${event.id}')),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: 12),
        if (universityEvents) ...[const WebButton('University events', path: '/events'), const SizedBox(height: 8)],
        const WebButton('Browse societies', path: '/societies'),
        const SizedBox(height: 8),
        const WebButton('Host an event', path: '/events/new'),
      ],
    );
  }
}
