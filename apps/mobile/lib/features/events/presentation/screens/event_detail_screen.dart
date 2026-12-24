import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers.dart';
import '../../../../core/theme/skilient_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../data/events_models_ext.dart';
import '../controllers/events_controller.dart';

/// Event detail screen (`/events/:id`): cover, schedule, venue, capacity &
/// live attendee count, host/society info, Event Chat link, Register / Cancel
/// CTA (saving returned ticket offline), View My Ticket CTA, and Host Check-in
/// Console CTA when viewer is organiser/checker.
class EventDetailScreen extends ConsumerStatefulWidget {
  const EventDetailScreen({
    super.key,
    required this.eventId,
  });

  final String eventId;

  @override
  ConsumerState<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends ConsumerState<EventDetailScreen> {
  String? _selectedTicketTypeId;
  final Map<int, TextEditingController> _questionControllers = {};
  final TextEditingController _teamCreateController = TextEditingController();
  final TextEditingController _teamCodeController = TextEditingController();

  @override
  void dispose() {
    for (final c in _questionControllers.values) {
      c.dispose();
    }
    _teamCreateController.dispose();
    _teamCodeController.dispose();
    super.dispose();
  }

  TextEditingController _controllerForQuestion(int position) {
    return _questionControllers.putIfAbsent(
      position,
      TextEditingController.new,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final state = ref.watch(eventDetailProvider(widget.eventId));
    final controller = ref.read(eventDetailProvider(widget.eventId).notifier);
    final detail = state.detail;

    if (detail != null &&
        _selectedTicketTypeId == null &&
        detail.ticketTypes.isNotEmpty) {
      _selectedTicketTypeId = detail.ticketTypes.first.id;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(detail?.title ?? 'Event'),
        actions: [
          if (detail?.canCheckIn == true)
            IconButton(
              key: const ValueKey('event_checkin_appbar_btn'),
              icon: const Icon(SkilientIcons.qrScanner),
              tooltip: 'Check-in console',
              onPressed: () => context.push('/events/${widget.eventId}/check-in'),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: controller.load,
        child: _buildBody(context, state, controller, c),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    EventDetailState state,
    EventDetailController controller,
    SkilientColors c,
  ) {
    if (state.loading && state.detail == null) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          SkeletonLoader(height: 180, radius: SkilientRadii.card),
          SizedBox(height: 14),
          SkeletonLoader(height: 100, radius: SkilientRadii.card),
          SizedBox(height: 14),
          SkeletonLoader(height: 140, radius: SkilientRadii.card),
        ],
      );
    }

    if (state.error != null && state.detail == null) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          RefusalBanner(message: state.error!, onRetry: controller.load),
        ],
      );
    }

    final detail = state.detail;
    if (detail == null) {
      return const EmptyStateView(
        icon: SkilientIcons.calendar,
        title: 'Event unavailable',
        body: 'This event could not be found.',
      );
    }

    final coverUrl = ref.watch(apiConfigProvider).resolveMediaUrl(
          detail.card.coverPath,
          bucket: 'society-media',
        );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
      children: [
        if (state.actionError != null) ...[
          RefusalBanner(message: state.actionError!),
          const SizedBox(height: 12),
        ],
        if (state.actionNotice != null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.selectedBg,
              borderRadius: SkilientRadii.wellBorder,
              border: Border.all(color: c.selectedBorder),
            ),
            child: Text(
              state.actionNotice!,
              style: SkilientTypography.ui(fontSize: 13.5, color: c.ink),
            ),
          ),
          const SizedBox(height: 12),
        ],
        SkilientCard(
          variant: SkilientCardVariant.elevated,
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (coverUrl != null)
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: CachedNetworkImage(
                    imageUrl: coverUrl,
                    fit: BoxFit.cover,
                    placeholder: (_, _) => Container(color: c.surfaceSunk),
                    errorWidget: (_, _, _) => Container(color: c.surfaceSunk),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        SkilientPill(label: formatCategoryLabel(detail.card.type)),
                        SkilientPill(
                          label: detail.card.isPaid ? 'Paid' : 'Free',
                        ),
                        if (detail.card.status == 'cancelled')
                          SkilientPill(
                            label: 'Cancelled',
                            backgroundColor: c.signalWash,
                            foregroundColor: c.errorInk,
                            borderColor: c.errorInk.withValues(alpha: 0.4),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(detail.title, style: context.sklText.headlineMedium),
                    const SizedBox(height: 14),
                    _DetailInfoRow(
                      icon: SkilientIcons.calendar,
                      label: 'When',
                      value: formatEventDateTime(detail.card.startsAt),
                      mono: true,
                    ),
                    const SizedBox(height: 8),
                    _DetailInfoRow(
                      icon: Icons.location_on_outlined,
                      label: 'Venue',
                      value: detail.card.displayPlace,
                    ),
                    if (detail.card.link.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      _DetailInfoRow(
                        icon: SkilientIcons.link,
                        label: 'Online link',
                        value: detail.card.link,
                        mono: true,
                      ),
                    ],
                    const SizedBox(height: 8),
                    _DetailInfoRow(
                      icon: SkilientIcons.people,
                      label: 'Capacity',
                      value: detail.totalCapacity > 0
                          ? '${detail.totalTaken} registered of ${detail.totalCapacity} (${detail.totalLeft} left)'
                          : '${detail.totalLeft} seats left',
                      mono: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Host / Society card
        SkilientCard(
          variant: SkilientCardVariant.glass,
          onTap: detail.card.societySlug.isNotEmpty
              ? () => context.push('/societies/${detail.card.societySlug}')
              : null,
          child: Row(
            children: [
              SkilientAvatar(name: detail.card.displayHostName, size: 42),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hosted by',
                      style: SkilientTypography.ui(
                        fontSize: 11.5,
                        color: c.muted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            detail.card.displayHostName,
                            style: context.sklText.titleMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (detail.card.isVerifiedHost) ...[
                          const SizedBox(width: 6),
                          const VerifiedChip(label: 'Verified', compact: true),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              if (detail.card.societySlug.isNotEmpty)
                Icon(Icons.chevron_right_rounded, color: c.muted),
            ],
          ),
        ),
        if (detail.description.isNotEmpty) ...[
          const SizedBox(height: 14),
          SkilientCard(
            variant: SkilientCardVariant.glass,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('About this event', style: context.sklText.titleMedium),
                const SizedBox(height: 8),
                Text(detail.description, style: context.sklText.bodyMedium),
              ],
            ),
          ),
        ],
        const SizedBox(height: 14),
        // Action buttons: Event Chat + Check-in Console for hosts
        if (state.chatThreadId != null || detail.canCheckIn) ...[
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              if (state.chatThreadId != null)
                SkilientButton(
                  key: const ValueKey('event_chat_button'),
                  label: 'Event chat',
                  icon: SkilientIcons.chat,
                  variant: SkilientButtonVariant.secondary,
                  onPressed: () => context.push('/chat/${state.chatThreadId}'),
                ),
              if (detail.canCheckIn)
                SkilientButton(
                  key: const ValueKey('event_host_checkin_button'),
                  label: 'Check-in console',
                  icon: SkilientIcons.qrScanner,
                  variant: SkilientButtonVariant.primary,
                  onPressed: () =>
                      context.push('/events/${widget.eventId}/check-in'),
                ),
            ],
          ),
          const SizedBox(height: 14),
        ],
        // Registration / Ticket card
        SkilientCard(
          variant: SkilientCardVariant.elevated,
          child: detail.hasActiveRegistration
              ? _buildRegisteredCard(context, detail, state, controller, c)
              : _buildRegistrationForm(context, detail, state, controller, c),
        ),
      ],
    );
  }

  Widget _buildRegisteredCard(
    BuildContext context,
    EventDetail detail,
    EventDetailState state,
    EventDetailController controller,
    SkilientColors c,
  ) {
    final reg = detail.registration!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            if (reg.status == 'confirmed')
              const VerifiedChip(label: 'Seat confirmed')
            else
              SkilientPill(
                label: formatCategoryLabel(reg.status),
                backgroundColor: c.selectedBg,
                foregroundColor: c.accentFill,
                borderColor: c.selectedBorder,
              ),
            const Spacer(),
            if (reg.waitlistPosition > 0)
              Text(
                'Waitlist #${reg.waitlistPosition}',
                style: SkilientTypography.mono(fontSize: 12, color: c.muted),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          reg.status == 'confirmed'
              ? 'Your signed QR ticket is ready offline for campus gate check-in.'
              : 'Track your seat status anytime in My Tickets.',
          style: context.sklText.bodyMedium?.copyWith(color: c.muted),
        ),
        const SizedBox(height: 14),
        SkilientButton(
          key: const ValueKey('event_view_ticket_button'),
          label: 'View my ticket',
          icon: SkilientIcons.qrCode,
          expand: true,
          onPressed: () => context.push('/tickets'),
        ),
        const SizedBox(height: 10),
        SkilientButton(
          key: const ValueKey('event_cancel_registration_button'),
          label: 'Cancel registration',
          variant: SkilientButtonVariant.secondary,
          loading: state.cancelling,
          expand: true,
          onPressed: controller.cancelRegistration,
        ),
      ],
    );
  }

  Widget _buildRegistrationForm(
    BuildContext context,
    EventDetail detail,
    EventDetailState state,
    EventDetailController controller,
    SkilientColors c,
  ) {
    if (detail.card.blockReason.isNotEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Registration unavailable', style: context.sklText.titleMedium),
          const SizedBox(height: 6),
          Text(
            detail.card.blockReason,
            style: context.sklText.bodyMedium?.copyWith(color: c.muted),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Reserve your seat', style: context.sklText.titleMedium),
        const SizedBox(height: 10),
        if (detail.ticketTypes.isNotEmpty) ...[
          for (final t in detail.ticketTypes) ...[
            _TicketTypeOption(
              ticketType: t,
              selected: _selectedTicketTypeId == t.id,
              onTap: () => setState(() => _selectedTicketTypeId = t.id),
            ),
            const SizedBox(height: 8),
          ],
        ],
        if (detail.questions.isNotEmpty) ...[
          const SizedBox(height: 8),
          for (final q in detail.questions) ...[
            Text(
              q.required ? '${q.label} *' : q.label,
              style: context.sklText.titleSmall,
            ),
            const SizedBox(height: 6),
            TextField(
              key: ValueKey('event_question_${q.position}'),
              controller: _controllerForQuestion(q.position),
              decoration: const InputDecoration(hintText: 'Your answer'),
            ),
            const SizedBox(height: 12),
          ],
        ],
        if (detail.hasTeamRequirement) ...[
          const SizedBox(height: 6),
          Text(
            'Team (${detail.teamMin ?? 1} to ${detail.teamMax} members)',
            style: context.sklText.titleSmall,
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _teamCreateController,
            decoration: const InputDecoration(
              labelText: 'Create a team name',
              hintText: 'Leave empty if joining with a code',
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _teamCodeController,
            decoration: const InputDecoration(
              labelText: 'Or join with team code',
              hintText: '6-character code',
            ),
          ),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 6),
        SkilientButton(
          key: const ValueKey('event_register_button'),
          label: 'Register now',
          icon: SkilientIcons.ticket,
          loading: state.registering,
          expand: true,
          onPressed: () {
            final ticketTypeId = _selectedTicketTypeId ??
                (detail.ticketTypes.isNotEmpty
                    ? detail.ticketTypes.first.id
                    : '');
            final answers = detail.questions
                .map((q) => _controllerForQuestion(q.position).text.trim())
                .toList();
            controller.register(
              ticketTypeId: ticketTypeId,
              answers: answers,
              teamCreate: _teamCreateController.text.trim(),
              teamCode: _teamCodeController.text.trim(),
            );
          },
        ),
      ],
    );
  }
}

class _DetailInfoRow extends StatelessWidget {
  const _DetailInfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.mono = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: c.muted),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: SkilientTypography.ui(fontSize: 11.5, color: c.faint),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: mono
                    ? SkilientTypography.mono(fontSize: 12.5, color: c.ink)
                    : SkilientTypography.ui(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: c.ink,
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TicketTypeOption extends StatelessWidget {
  const _TicketTypeOption({
    required this.ticketType,
    required this.selected,
    required this.onTap,
  });

  final EventTicketTypeItem ticketType;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return InkWell(
      onTap: onTap,
      borderRadius: SkilientRadii.wellBorder,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? c.selectedBg : c.surfaceSunk,
          borderRadius: SkilientRadii.wellBorder,
          border: Border.all(
            color: selected ? c.selectedBorder : c.glassBorder,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              size: 18,
              color: selected ? c.accentFill : c.muted,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(ticketType.name, style: context.sklText.titleSmall),
                  Text(
                    ticketType.seatsLeft > 0
                        ? '${ticketType.seatsLeft} of ${ticketType.capacity} seats left'
                        : 'Waitlist open',
                    style: SkilientTypography.mono(
                      fontSize: 11.5,
                      color: c.muted,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              ticketType.isFree ? 'Free' : 'PKR ${ticketType.pricePkr}',
              style: SkilientTypography.mono(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: c.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
