import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../core/theme/skilient_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../data/events_models_ext.dart';

/// Full-screen high-contrast bright QR ticket modal optimized for fast scans
/// at dim campus event gates even when the device is in Dark Mode or offline.
class FullscreenQrModal extends StatelessWidget {
  const FullscreenQrModal({
    super.key,
    required this.item,
    this.offline = false,
  });

  final TicketDisplayItem item;
  final bool offline;

  static Future<void> show(
    BuildContext context, {
    required TicketDisplayItem item,
    bool offline = false,
  }) {
    return showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.88),
      builder: (_) => FullscreenQrModal(item: item, offline: offline),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ticket = item.ticket;
    const inkDark = Color(0xFF0D1018);
    const mutedDark = Color(0xFF475066);

    return Dialog.fullscreen(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final qrSize = constraints.maxHeight < 660 ? 210.0 : 260.0;
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 32).clamp(0, double.infinity),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        if (item.isCheckedIn)
                          const VerifiedChip(label: 'Checked in')
                        else if (ticket.isConfirmed)
                          const VerifiedChip(label: 'Signed ticket'),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(SkilientIcons.close, color: inkDark),
                          tooltip: 'Close full-screen QR',
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            ticket.eventTitle,
                            textAlign: TextAlign.center,
                            style: SkilientTypography.ui(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: inkDark,
                            ),
                          ),
                          if (ticket.startsAt.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              formatEventDateTime(ticket.startsAt),
                              textAlign: TextAlign.center,
                              style: SkilientTypography.mono(
                                fontSize: 13,
                                color: mutedDark,
                              ),
                            ),
                          ],
                          const SizedBox(height: 20),
                          Center(
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: SkilientRadii.cardBorder,
                                border: Border.all(
                                  color: const Color(0xFFCFD7E6),
                                  width: 1.5,
                                ),
                              ),
                              child: ticket.isConfirmed
                                  ? QrImageView(
                                      data: ticket.qrPayload,
                                      version: QrVersions.auto,
                                      size: qrSize,
                                      backgroundColor: Colors.white,
                                      eyeStyle: const QrEyeStyle(
                                        eyeShape: QrEyeShape.square,
                                        color: inkDark,
                                      ),
                                      dataModuleStyle: const QrDataModuleStyle(
                                        dataModuleShape: QrDataModuleShape.square,
                                        color: inkDark,
                                      ),
                                    )
                                  : SizedBox(
                                      width: qrSize,
                                      height: qrSize,
                                      child: const Center(
                                        child: Text(
                                          'Ticket pending confirmation',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(color: mutedDark),
                                        ),
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            'TICKET CODE',
                            textAlign: TextAlign.center,
                            style: SkilientTypography.mono(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: mutedDark,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          SelectableText(
                            item.displayCode,
                            textAlign: TextAlign.center,
                            style: SkilientTypography.mono(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: inkDark,
                              letterSpacing: 2.2,
                            ),
                          ),
                          if (ticket.holderName.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Text(
                              ticket.holderName,
                              textAlign: TextAlign.center,
                              style: SkilientTypography.ui(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: inkDark,
                              ),
                            ),
                          ],
                          if (offline) ...[
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  SkilientIcons.offline,
                                  size: 14,
                                  color: mutedDark,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    'Offline copy ready for gate scan',
                                    textAlign: TextAlign.center,
                                    style: SkilientTypography.mono(
                                      fontSize: 11.5,
                                      color: mutedDark,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    SkilientButton(
                      label: 'Done',
                      onPressed: () => Navigator.of(context).pop(),
                      expand: true,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
