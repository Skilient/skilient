import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/events/event_card.dart';
import 'package:skilient/features/me/shared/parts.dart';
import 'package:skilient/features/tickets/saved_tickets.dart';
import 'package:skilient/features/tickets/tickets_data.dart';

/// /me/tickets: upcoming ones first, then past and cancelled. Without a connection, the ones kept on this phone.
class TicketsScreen extends ConsumerWidget {
  const TicketsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tickets = ref.watch(myTicketsProvider);
    void again() => ref.invalidate(myTicketsProvider);
    return ListPage(
      title: 'Tickets',
      onRefresh: () {
        again();
        return settled(ref.read(myTicketsProvider.future));
      },
      children: [
        if (tickets.hasError && !tickets.hasValue)
          _OnPhone(error: tickets.error!, onRetry: again)
        else
          SkAsync(value: tickets, onRetry: again, loading: (_) => const BlocksLoading([170, 170]), builder: (context, tickets) => _List(tickets)),
      ],
    );
  }
}

class _List extends StatelessWidget {
  const _List(this.tickets);

  final MyTickets tickets;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Open a ticket to show its code at the door. The last ${SavedTickets.most} you opened also work without a connection.', style: context.skText.bodySm),
      const Heading('Upcoming', top: 16),
      if (tickets.upcoming.isEmpty)
        SkEmpty(
          icon: Ph.ticket,
          title: 'No upcoming tickets',
          description: 'Register for an event and its ticket lands here.',
          actionLabel: 'Find events',
          onAction: () => context.go('/events'),
        ),
      for (final event in tickets.upcoming)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: EventTile(event, onTap: () => context.push('/events/${event.id}/ticket')),
        ),
      if (tickets.past.isNotEmpty) const Heading('Past and cancelled'),
      for (final event in tickets.past)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: EventTile(event, onTap: () => context.push('/events/${event.id}')),
        ),
    ],
  );
}

class _OnPhone extends ConsumerWidget {
  const _OnPhone({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(ticketsOnPhoneProvider).value;
    if (saved == null) return const BlocksLoading([170]);
    if (saved.isEmpty) return SkError(error: error, onRetry: onRetry);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Notice(
          'These are the tickets you opened last. They work at the door without a connection.',
          title: "Your tickets couldn't be loaded",
          icon: Ph.wifiSlash,
          live: true,
          action: SkButton(label: 'Try again', variant: SkButtonVariant.secondary, onPressed: onRetry),
        ),
        const Heading('Saved on this phone'),
        RowsCard(
          children: [
            for (final (ticket, at, id) in [for (final t in saved) (Ticket(t.doc), t.savedAt, t.eventId)])
              OpenRow(icon: Ph.ticket, title: ticket.card.title, subtitle: '${ticket.card.startsLabel}\n${updatedLabel(at)}', onTap: () => context.push('/events/$id/ticket')),
          ],
        ),
      ],
    );
  }
}
