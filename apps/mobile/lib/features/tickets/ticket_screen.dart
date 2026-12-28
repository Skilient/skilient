import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/push/push_client.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/events/event_card.dart';
import 'package:skilient/features/events/events_data.dart';
import 'package:skilient/features/me/shared/parts.dart';
import 'package:skilient/features/tickets/tickets_data.dart';
import 'package:skilient/gen/skilient/community/v1/community.pb.dart' show CancelRegistrationRequest;
import 'package:skilient/providers.dart';
import 'package:skilient/shared/time.dart';

/// /events/{id}/ticket: the code for the door, which also opens without a connection.
class TicketScreen extends ConsumerWidget {
  const TicketScreen(this.eventId, {super.key});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = ticketProvider(eventId);
    final value = ref.watch(provider);
    return ListPage(
      title: 'Your ticket',
      onRefresh: ref.read(provider.notifier).refresh,
      children: [
        // Even over a copy that was on screen: it is gone.
        if (value.hasError && ApiFailure.from(value.error!).reason == 'ticket_not_found')
          SkEmpty(
            icon: Ph.ticket,
            title: "You don't have a ticket",
            description: 'Register for the event and its ticket shows here.',
            actionLabel: 'See the event',
            onAction: () => context.pushReplacement('/events/$eventId'),
          )
        else
          SkAsync(value: value, onRetry: () => ref.invalidate(provider), loading: (_) => const BlocksLoading([480]), builder: (context, view) => _Body(view)),
      ],
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body(this.view);

  final TicketView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ticket = view.ticket;
    final text = context.skText;
    final id = ticket.card.id;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (view.failure case final failure?) ...[
          Notice(
            '${updatedLabel(view.updatedAt)}. ${failure.kind == FailureKind.offline ? "You're offline" : "We couldn't check for changes"}, so a new time or place may be missing.',
            title: 'Saved copy',
            icon: Ph.wifiSlash,
            live: true,
          ),
          const SizedBox(height: 14),
        ],
        if (ticket.eventCancelled) ...[
          Notice(
            ticket.cancelReason.isEmpty ? 'The host cancelled it.' : 'Reason: ${ticket.cancelReason}',
            title: 'This event was cancelled by ${ticket.hostName}.',
            icon: Ph.warningCircle,
          ),
          const SizedBox(height: 14),
        ],
        if (ticket.stamp == null) _Waiting(ticket) else TicketCard(ticket),
        if (ticket.status == 'waitlisted' && ticket.waitlistPosition > 0 && !ticket.eventCancelled) ...[
          const SizedBox(height: 14),
          Text("Number ${ticket.waitlistPosition} on the waitlist. If a seat frees up, you're moved in automatically and told.", style: text.bodySm),
        ],
        if (ticket.sessions.length > 1 || ticket.checkedIn.isNotEmpty) ...[
          const Heading('Sessions'),
          for (final s in ticket.sessions)
            IconLine(
              ticket.checkedIn.containsKey(s.id) ? Ph.checkCircle : Ph.calendarBlank,
              [
                if (s.title.isNotEmpty) s.title,
                s.label,
                if (ticket.checkedIn.containsKey(s.id)) ticket.checkedIn[s.id] == null ? 'checked in' : 'checked in at ${clockTime(ticket.checkedIn[s.id]!)}',
              ].join(' · '),
            ),
        ],
        const SizedBox(height: 14),
        if (view.failure == null)
          Text(
            view.saved ? '${updatedLabel(view.updatedAt)}. Checking for changes.' : 'Opened once, this ticket also shows without a connection on this phone.',
            style: text.caption,
          ),
        if (ticket.remindersHelp(DateTime.now())) const ReminderOffer(),
        const SizedBox(height: 14),
        SkButton(label: 'See the event', variant: SkButtonVariant.secondary, expand: true, onPressed: () => context.push('/events/$id')),
        if (ticket.canCancel) ...[
          const SizedBox(height: 20),
          Text(ticket.cancelNote, style: text.bodySm),
          const SizedBox(height: 8),
          ActButton(
            label: 'Cancel registration',
            variant: SkButtonVariant.danger,
            expand: true,
            confirm: (title: 'Cancel your registration?', message: ticket.cancelWarning, confirmLabel: 'Cancel registration', destructive: true),
            done: 'Registration cancelled.',
            run: (action) async {
              await ref.read(apiClientProvider).community.cancelRegistration(CancelRegistrationRequest(eventId: id), headers: action.headers);
              eventsChanged(ref);
              ref.invalidate(myTicketsProvider);
              await ref.read(ticketProvider(id).notifier).refresh();
            },
          ),
        ],
      ],
    );
  }
}

/// Registered, and no ticket to show yet.
class _Waiting extends StatelessWidget {
  const _Waiting(this.ticket);

  final Ticket ticket;

  @override
  Widget build(BuildContext context) {
    final held = ticket.status == 'held';
    final until = ticket.holdExpiresAt;
    return SkCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(ticket.card.title, style: context.skText.h3),
          const SizedBox(height: 6),
          IconLine(Ph.calendarBlank, ticket.card.startsLabel, mono: true),
          const SizedBox(height: 6),
          ToneTag(held ? 'Seat held: pay to confirm' : 'Waiting for approval', tone: held ? Tone.warning : Tone.info),
          const SizedBox(height: 10),
          Text(
            held
                ? 'Your seat is held${until == null ? '' : ' until ${dayAndTime(until)}'}. Pay ${ticket.hostName} and upload the receipt to confirm it.'
                : "${ticket.hostName} approves registrations. We'll tell you when they decide.",
            style: context.skText.bodySm,
          ),
          if (held) ...[const SizedBox(height: 14), WebButton('Pay', path: '/events/${ticket.card.id}/ticket', variant: SkButtonVariant.primary)],
        ],
      ),
    );
  }
}

/// The ticket itself (web's `Ticket`): what it is for, a perforation, and the code to scan.
class TicketCard extends StatelessWidget {
  const TicketCard(this.ticket, {super.key});

  final Ticket ticket;

  @override
  Widget build(BuildContext context) {
    final t = context.sk;
    final text = context.skText;
    final card = ticket.card;
    final stamp = ticket.stamp!;
    final where = card.location.isNotEmpty ? card.location : (card.link.isEmpty ? '' : 'Online');
    return SkCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ticket.hostName, style: text.caption),
                const SizedBox(height: 4),
                Semantics(header: true, child: Text(card.title, style: text.h2)),
                const SizedBox(height: 12),
                IconLine(Ph.calendarBlank, card.startsLabel, mono: true),
                if (where.isNotEmpty) IconLine(Ph.mapPin, where),
                if (ticket.type.isNotEmpty) IconLine(Ph.ticket, ticket.type),
                if (ticket.name.isNotEmpty) IconLine(Ph.user, ticket.name),
              ],
            ),
          ),
          SizedBox(height: 2, child: CustomPaint(painter: _Perforation(t.borderStrong))),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                if (ticket.payload.isNotEmpty && !ticket.eventCancelled) ...[
                  Semantics(
                    container: true,
                    label: 'Ticket code ${ticket.code}',
                    excludeSemantics: true,
                    image: true,
                    // Dark on white in both themes, with its quiet zone: door scanners need the contrast.
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 320),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(SkRadii.md)),
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: QrImageView(
                          data: ticket.payload,
                          padding: const EdgeInsets.all(20),
                          backgroundColor: Colors.transparent,
                          errorCorrectionLevel: QrErrorCorrectLevel.M,
                          eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: Colors.black),
                          dataModuleStyle: const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: Colors.black),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                if (ticket.status == 'confirmed') ...[
                  ExcludeSemantics(
                    child: Text(ticket.code, style: text.mono.copyWith(fontSize: 20, letterSpacing: 2, color: t.textPrimary)),
                  ),
                  const SizedBox(height: 8),
                ],
                ToneTag(stamp.label, tone: stamp.tone),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Perforation extends CustomPainter {
  const _Perforation(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2;
    for (var x = 16.0; x < size.width - 16; x += 12) {
      canvas.drawLine(Offset(x, 1), Offset(x + 6, 1), paint);
    }
  }

  @override
  bool shouldRepaint(_Perforation old) => old.color != color;
}

final _pushPermissionProvider = FutureProvider.autoDispose<PushPermission>((ref) => ref.watch(pushClientProvider).permission());

/// Offers this phone's notifications where they matter most, until they are on or were refused.
class ReminderOffer extends ConsumerWidget {
  const ReminderOffer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(_pushPermissionProvider).value != PushPermission.notAsked) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Notice(
        "We'll remind you a day and an hour before, and tell you if the time or place changes.",
        title: 'Get reminded on this phone?',
        icon: Ph.bell,
        action: ActButton(
          label: 'Turn on notifications',
          run: (_) async {
            await ref.read(pushClientProvider).enable();
            ref.invalidate(_pushPermissionProvider);
          },
        ),
      ),
    );
  }
}
