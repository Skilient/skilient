import 'package:flutter/material.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/events/event_models.dart';
import 'package:skilient/features/me/shared/parts.dart';

/// One event in a list (web's `EventCard`): the host, when, where, how many seats, and your own status.
class EventTile extends StatelessWidget {
  const EventTile(this.event, {super.key, required this.onTap});

  final EventCard event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final e = event;
    final t = context.sk;
    final text = context.skText;
    final seats = e.availability(DateTime.now());
    final mine = e.status == 'cancelled' ? null : registrationTag(e.myStatus);
    return Semantics(
      container: true,
      button: true,
      child: SkCard(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text([eventTypeLabel(e.type), ?e.host?.name, if (!e.ownUniversity && e.university.isNotEmpty) e.university].join(' · '), style: text.caption),
            const SizedBox(height: 6),
            Text(e.title, style: text.h4),
            const SizedBox(height: 8),
            IconLine(Ph.calendarBlank, e.startsLabel, mono: true),
            if (e.location.isNotEmpty) IconLine(Ph.mapPin, e.location),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (eventTag(e.status) case final tag?) ToneTag(tag.label, tone: tag.tone),
                if (seats.tag case final tag?) ToneTag(tag.label, tone: tag.tone),
                if (mine != null) ToneTag(mine.label, tone: mine.tone),
                if (seats.showSeats) Text('${e.seatsLeft > 0 ? '${plural(e.seatsLeft, 'seat')} left' : 'Full: waitlist open'} · ${e.paid ? 'Paid' : 'Free'}', style: text.mono),
                if (e.friendsGoing > 0) Text('${plural(e.friendsGoing, 'friend')} going', style: text.caption.copyWith(color: t.textPrimary)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class IconLine extends StatelessWidget {
  const IconLine(this.icon, this.label, {super.key, this.mono = false});

  final IconData icon;
  final String label;
  final bool mono;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 3),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 16, color: context.sk.textSecondary),
        ),
        const SizedBox(width: 6),
        Expanded(child: Text(label, style: mono ? context.skText.mono.copyWith(fontSize: 13) : context.skText.bodySm)),
      ],
    ),
  );
}
