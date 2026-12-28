import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/events/event_card.dart';
import 'package:skilient/features/events/event_models.dart';
import 'package:skilient/features/events/events_data.dart';
import 'package:skilient/features/events/feedback_form.dart';
import 'package:skilient/features/events/register_sheet.dart';
import 'package:skilient/features/me/shared/parts.dart';
import 'package:skilient/features/tickets/saved_tickets.dart';
import 'package:skilient/providers.dart';
import 'package:skilient/shared/linked_text.dart';
import 'package:skilient/shared/report_sheet.dart';

/// One event (web's /events/{id}): host, sessions, place, tickets, who can come, and Register.
class EventScreen extends ConsumerWidget {
  const EventScreen(this.id, {super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = eventProvider(id);
    final value = ref.watch(provider);
    final event = value.value;
    return ListPage(
      title: 'Event',
      actions: [
        if (event != null && !event.officer)
          SkIconButton(
            icon: Ph.flag,
            label: 'Report this event',
            onPressed: () => showReportSheet(context, target: ReportTarget.event, id: id),
          ),
        const SizedBox(width: 4),
      ],
      onRefresh: () {
        ref.invalidate(provider);
        return settled(ref.read(provider.future));
      },
      bottomBar: event == null ? null : _Bar(event),
      children: [
        if (value.hasError && !value.hasValue && ApiFailure.from(value.error!).reason == 'event_not_found')
          _NotFound(id)
        else
          SkAsync(value: value, onRetry: () => ref.invalidate(provider), loading: (_) => const BlocksLoading([180, 90, 140, 120]), builder: (context, event) => _Details(event)),
      ],
    );
  }
}

class _NotFound extends ConsumerWidget {
  const _NotFound(this.id);

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // A university's own events are on the website only, and their links look the same.
    final maybeUniversity = ref.watch(appConfigProvider)?.universityPortal ?? false;
    return SkEmpty(
      icon: Ph.calendarX,
      title: "We couldn't find this event",
      description: "It may have been removed, or it isn't open to you.",
      actionLabel: maybeUniversity ? 'Look on the website' : 'See other events',
      onAction: () => maybeUniversity ? openWeb(context, ref, '/events/$id') : context.go('/events'),
    );
  }
}

class _Details extends ConsumerWidget {
  const _Details(this.event);

  final EventPage event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final e = event;
    final text = context.skText;
    final secondary = text.bodySm;
    final cover = ref.watch(appConfigProvider)?.imageUrl('society-media', e.card.coverPath);
    final mine = registrationTag(e.registered);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (cover != null) ...[SkPhoto(url: cover, label: 'Event cover', aspectRatio: 16 / 9, radius: SkRadii.card), const SizedBox(height: 16)],
        if (e.card.host case final host?) _HostLine(host, cohosts: e.cohosts),
        const SizedBox(height: 8),
        Text([eventTypeLabel(e.card.type), if (e.card.university.isNotEmpty) e.card.university].join(' · '), style: text.caption),
        const SizedBox(height: 4),
        Semantics(header: true, child: Text(e.card.title, style: text.h1)),
        if (eventTag(e.card.status) != null || mine != null) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              if (eventTag(e.card.status) case final tag?) ToneTag(tag.label, tone: tag.tone),
              if (mine != null) ToneTag(mine.label, tone: mine.tone),
            ],
          ),
        ],
        if (e.card.status == 'cancelled') ...[
          const SizedBox(height: 12),
          Notice(
            '${e.cancelReason.isEmpty ? 'This event was cancelled.' : 'Cancelled: ${e.cancelReason}'}${e.card.paid ? ' ${e.hostName} will refund paid tickets.' : ''}',
            icon: Ph.warningCircle,
          ),
        ],
        if (e.askedToCohost) ...[
          const SizedBox(height: 12),
          Notice(
            'You were asked to co-host this event. Co-hosts manage registrations and check-in; only the host edits the event.',
            icon: Ph.usersThree,
            action: WebButton('Answer', path: '/events/${e.id}'),
          ),
        ],
        const Heading('When'),
        for (final s in e.sessions) IconLine(Ph.calendarBlank, s.title.isEmpty ? s.label : '${s.title}: ${s.label}', mono: true),
        const Heading('Where'),
        IconLine(Ph.mapPin, e.card.location.isEmpty ? 'Online' : e.card.location),
        if (e.card.link.isNotEmpty) LinkedText(e.card.link),
        if (e.description.isNotEmpty) ...[const Heading('About'), LinkedText(e.description)],
        const Heading('Tickets'),
        for (final t in e.ticketTypes) IconLine(Ph.ticket, '${t.name} · ${t.priceLabel} · ${t.left > 0 ? '${t.left} left' : 'full, waitlist open'}'),
        if (e.card.friendsGoing > 0) IconLine(Ph.usersThree, '${plural(e.card.friendsGoing, 'friend')} going'),
        const SizedBox(height: 8),
        Text(e.rules, style: secondary),
        if (e.card.paid) ...[
          const SizedBox(height: 8),
          Text("${e.refundLine} Paid tickets are paid to the society directly; Skilient doesn't handle the money.", style: secondary),
        ],
        const SizedBox(height: 8),
        Text(e.recordLine, style: secondary),
        if (e.team case final team?) ...[
          const SizedBox(height: 16),
          Notice('Share the code ${team.code} so others can join. ${plural(team.members, 'member')} so far.', title: 'Team ${team.name}', icon: Ph.usersThree),
        ],
        if (e.registered != null) _Chat(e.id),
        if (e.officer || e.staff) ...[
          const SizedBox(height: 16),
          if (e.officer) WebButton('Manage', path: '/events/${e.id}/manage'),
          if (e.staff)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: WebButton('Check people in', path: '/events/${e.id}/check-in'),
            ),
        ],
        if (e.feedbackOpen) ...[const SizedBox(height: 24), FeedbackForm(e.id)],
      ],
    );
  }
}

class _HostLine extends ConsumerWidget {
  const _HostLine(this.host, {required this.cohosts});

  final EventHost host;
  final List<String> cohosts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.skText;
    final web = host.slug.isNotEmpty;
    final line = Row(
      children: [
        SkAvatar(name: host.name, imageUrl: ref.watch(appConfigProvider)?.imageUrl(host.bucket, host.imagePath), size: 32, decorative: true),
        const SizedBox(width: 10),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: host.name,
                  style: text.body.copyWith(fontWeight: FontWeight.w600),
                ),
                if (cohosts.isNotEmpty) TextSpan(text: ' with ${cohosts.join(', ')}', style: text.bodySm),
              ],
            ),
          ),
        ),
        if (web) Icon(Ph.arrowSquareOut, size: 18, color: context.sk.textSecondary),
      ],
    );
    if (!web && host.username.isEmpty) return line;
    return Semantics(
      container: true,
      button: true,
      hint: web ? 'Opens the society on the website' : 'Opens their profile',
      child: InkWell(
        borderRadius: BorderRadius.circular(SkRadii.md),
        onTap: () => web ? openWeb(context, ref, '/societies/${host.slug}') : context.push('/profile/${host.username}'),
        child: ConstrainedBox(constraints: const BoxConstraints(minHeight: 48), child: line),
      ),
    );
  }
}

class _Chat extends ConsumerWidget {
  const _Chat(this.eventId);

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chat = ref.watch(eventChatProvider(eventId)).value;
    if (chat == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: SkButton(label: 'Event chat', icon: Ph.chatCircleText, variant: SkButtonVariant.secondary, expand: true, onPressed: () => context.push('/chat/$chat')),
    );
  }
}

/// What to do next, always in reach: register, open the ticket, or read why neither is possible.
class _Bar extends ConsumerWidget {
  const _Bar(this.event);

  final EventPage event;

  Future<void> _register(BuildContext context, WidgetRef ref) async {
    final registered = await showRegisterSheet(context, event);
    if (!registered || !context.mounted) return;
    // A copy from an earlier registration, since cancelled, would show first.
    await ref.read(savedTicketsProvider).drop(event.id);
    if (!context.mounted) return;
    eventsChanged(ref);
    await context.push('/events/${event.id}/ticket');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final e = event;
    final registered = e.registered;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.sk.bgElevated,
        border: Border(top: BorderSide(color: context.sk.borderDefault)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (registered == 'waitlisted' && e.waitlistPosition > 0)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text('Number ${e.waitlistPosition} on the waitlist', textAlign: TextAlign.center, style: context.skText.mono),
                ),
              if (registered != null)
                SkButton(label: 'Your ticket', icon: Ph.qrCode, expand: true, onPressed: () => context.push('/events/${e.id}/ticket'))
              else if (e.blockReason.isNotEmpty)
                Text(
                  e.blockReason,
                  textAlign: TextAlign.center,
                  style: context.skText.body.copyWith(color: context.sk.textSecondary),
                )
              else
                SkButton(label: 'Register', expand: true, onPressed: () => _register(context, ref)),
            ],
          ),
        ),
      ),
    );
  }
}
