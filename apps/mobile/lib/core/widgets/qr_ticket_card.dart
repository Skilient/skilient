import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../models/events_models.dart';
import '../theme/skilient_theme.dart';
import 'skilient_card.dart';
import 'skilient_pill.dart';

/// Offline-ready high-contrast QR ticket card rendered via `qr_flutter`.
/// Always places the QR code on pure white backing for reliable camera scans
/// in dim venues regardless of Dark Mode.
class QrTicketCard extends StatelessWidget {
  const QrTicketCard({
    super.key,
    required this.ticket,
    this.offline = false,
  });

  final EventTicket ticket;
  final bool offline;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return SkilientCard(
      variant: SkilientCardVariant.elevated,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  ticket.eventTitle,
                  style: context.sklText.headlineSmall,
                ),
              ),
              const SizedBox(width: 8),
              if (ticket.isConfirmed)
                const VerifiedChip(label: 'Confirmed', compact: true)
              else
                SkilientPill(label: ticket.status),
            ],
          ),
          if (ticket.hostName.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              ticket.hostName,
              style: context.sklText.bodyMedium?.copyWith(color: c.muted),
            ),
          ],
          const SizedBox(height: 16),
          if (ticket.isConfirmed)
            Center(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: SkilientRadii.tileBorder,
                  border: Border.all(color: c.hairline),
                ),
                child: QrImageView(
                  data: ticket.qrPayload,
                  version: QrVersions.auto,
                  size: 210,
                  backgroundColor: Colors.white,
                  eyeStyle: const QrEyeStyle(
                    eyeShape: QrEyeShape.square,
                    color: Color(0xFF0D1018),
                  ),
                  dataModuleStyle: const QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color: Color(0xFF0D1018),
                  ),
                ),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: c.surfaceSunk,
                borderRadius: SkilientRadii.wellBorder,
              ),
              child: Row(
                children: [
                  Icon(SkilientIcons.clock, size: 18, color: c.muted),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'QR code appears once your seat is confirmed.',
                      style: context.sklText.bodyMedium?.copyWith(color: c.muted),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          Divider(color: c.hairline),
          const SizedBox(height: 12),
          if (ticket.holderName.isNotEmpty)
            _MetaRow(label: 'Attendee', value: ticket.holderName),
          if (ticket.ticketType.isNotEmpty)
            _MetaRow(label: 'Ticket', value: ticket.ticketType),
          if (ticket.startsAt.isNotEmpty)
            _MetaRow(label: 'Starts', value: ticket.startsAt),
          if (ticket.place.isNotEmpty)
            _MetaRow(label: 'Venue', value: ticket.place),
          if (offline) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  SkilientIcons.offline,
                  size: 14,
                  color: c.faint,
                ),
                const SizedBox(width: 6),
                Text(
                  'Saved on device for offline check-in',
                  style: SkilientTypography.mono(fontSize: 11, color: c.faint),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 82,
            child: Text(
              label,
              style: SkilientTypography.ui(fontSize: 12.5, color: c.faint),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: SkilientTypography.ui(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: c.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
