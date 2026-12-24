import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/skilient_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../data/events_models_ext.dart';
import '../controllers/tickets_controller.dart';
import '../widgets/fullscreen_qr_modal.dart';

/// Offline-first QR Tickets screen (`/tickets`):
/// - Renders cached tickets from `offlineCacheProvider.getTickets()` immediately.
/// - Refreshes from `community/MyTickets` in background and updates the cache.
/// - Shows a subtle "Offline copy" badge when network is unavailable.
/// - Renders high-contrast scannable QR codes via `QrTicketCard`, JetBrains Mono
///   ticket code, check-in status badge, and full-screen bright QR modal.
class TicketsScreen extends ConsumerWidget {
  const TicketsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.skl;
    final state = ref.watch(myTicketsProvider);
    final controller = ref.read(myTicketsProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tickets'),
        actions: [
          if (state.isOfflineCopy)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(
                child: SkilientPill(
                  key: const ValueKey('tickets_offline_badge'),
                  label: 'Offline copy',
                  icon: SkilientIcons.offline,
                  backgroundColor: c.surfaceSunk,
                  foregroundColor: c.muted,
                  borderColor: c.hairline,
                ),
              ),
            )
          else if (state.refreshing)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Center(
                child: SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: controller.refresh,
        child: _buildBody(context, state, controller, c),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    MyTicketsState state,
    MyTicketsController controller,
    SkilientColors c,
  ) {
    if (state.loadingCache && state.tickets.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          SkeletonLoader(height: 320, radius: SkilientRadii.card),
          SizedBox(height: 14),
          SkeletonLoader(height: 180, radius: SkilientRadii.card),
        ],
      );
    }

    if (state.error != null && state.tickets.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          RefusalBanner(
            message: state.error!,
            onRetry: controller.refresh,
          ),
        ],
      );
    }

    if (state.tickets.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          EmptyStateView(
            icon: SkilientIcons.ticket,
            title: 'No event tickets yet',
            body:
                'Register for an event and your signed QR pass will stay cached here for offline gate check-in.',
            actionLabel: 'Browse events',
            onAction: () => context.push('/events'),
          ),
        ],
      );
    }

    final upcoming = state.upcomingTickets;
    final past = state.pastTickets;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        if (state.isOfflineCopy) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: c.surfaceSunk,
              borderRadius: SkilientRadii.wellBorder,
              border: Border.all(color: c.hairline),
            ),
            child: Row(
              children: [
                Icon(SkilientIcons.offline, size: 16, color: c.muted),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Showing saved offline copies. Signed QR codes work without mobile signal.',
                    style: context.sklText.bodySmall?.copyWith(color: c.muted),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
        if (upcoming.isNotEmpty) ...[
          Text('Active tickets', style: context.sklText.titleMedium),
          const SizedBox(height: 10),
          for (final item in upcoming) ...[
            _TicketSectionCard(
              item: item,
              offline: state.isOfflineCopy,
            ),
            const SizedBox(height: 16),
          ],
        ],
        if (past.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text('Past tickets', style: context.sklText.titleMedium),
          const SizedBox(height: 10),
          for (final item in past) ...[
            _TicketSectionCard(
              item: item,
              offline: state.isOfflineCopy,
            ),
            const SizedBox(height: 14),
          ],
        ],
      ],
    );
  }
}

class _TicketSectionCard extends StatelessWidget {
  const _TicketSectionCard({
    required this.item,
    required this.offline,
  });

  final TicketDisplayItem item;
  final bool offline;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final ticket = item.ticket;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Offline status is surfaced via the AppBar pill and wrapped banner.
        QrTicketCard(ticket: ticket, offline: false),
        const SizedBox(height: 8),
        SkilientCard(
          variant: SkilientCardVariant.subtle,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'TICKET CODE',
                          style: SkilientTypography.mono(
                            fontSize: 10.5,
                            color: c.faint,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(height: 2),
                        SelectableText(
                          item.displayCode,
                          key: ValueKey('ticket_code_${ticket.registrationId}'),
                          style: SkilientTypography.mono(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: c.ink,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (item.isCheckedIn)
                    const VerifiedChip(label: 'Checked in', compact: true)
                  else if (ticket.isConfirmed)
                    const VerifiedChip(label: 'Signed seal', compact: true)
                  else
                    SkilientPill(label: formatCategoryLabel(ticket.status)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  if (ticket.isConfirmed)
                    Expanded(
                      child: SkilientButton(
                        key: ValueKey(
                          'ticket_fullscreen_qr_${ticket.registrationId}',
                        ),
                        label: 'Full-screen QR',
                        icon: SkilientIcons.qrCode,
                        size: SkilientButtonSize.compact,
                        onPressed: () => FullscreenQrModal.show(
                          context,
                          item: item,
                          offline: offline,
                        ),
                      ),
                    ),
                  if (ticket.isConfirmed && ticket.eventId.isNotEmpty)
                    const SizedBox(width: 8),
                  if (ticket.eventId.isNotEmpty)
                    Expanded(
                      child: SkilientButton(
                        label: 'Event details',
                        variant: SkilientButtonVariant.secondary,
                        size: SkilientButtonSize.compact,
                        onPressed: () => context.push('/events/${ticket.eventId}'),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
