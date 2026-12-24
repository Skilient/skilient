import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/skilient_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../data/events_models_ext.dart';
import '../controllers/check_in_controller.dart';
import '../widgets/qr_scanner_view.dart';

/// Live QR Event Check-in Console (`/events/:id/check-in`):
/// - CameraX QR scanner (`mobile_scanner`) behind testable `qrScannerBuilderProvider`.
/// - Manual ticket code entry fallback (`community/CheckInScan`).
/// - Duplicate-scan (amber) & invalid-ticket (red) refusal feedback + verified
///   green check-in banner (`context.skl.verifiedInk`).
/// - Live scan history log + Realtime `event:<eventId>` headcount banner.
class CheckInScreen extends ConsumerStatefulWidget {
  const CheckInScreen({
    super.key,
    required this.eventId,
  });

  final String eventId;

  @override
  ConsumerState<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends ConsumerState<CheckInScreen> {
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    _searchController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submitManualCode() async {
    final code = _codeController.text.trim();
    if (code.isEmpty) return;
    _codeController.clear();
    await ref
        .read(checkInProvider(widget.eventId).notifier)
        .submitTicketCode(code);
  }

  Future<void> _submitWalkInEmail() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) return;
    _emailController.clear();
    await ref
        .read(checkInProvider(widget.eventId).notifier)
        .checkInByEmail(email);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final state = ref.watch(checkInProvider(widget.eventId));
    final controller = ref.read(checkInProvider(widget.eventId).notifier);
    final scannerBuilder = ref.watch(qrScannerBuilderProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(state.eventTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh headcount',
            onPressed: controller.load,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
        children: [
          // Live Headcount Banner
          SkilientCard(
            key: const ValueKey('checkin_headcount_banner'),
            variant: SkilientCardVariant.elevated,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'LIVE ATTENDANCE',
                        style: SkilientTypography.mono(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: c.muted,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '${state.headcount.checkedIn}',
                            key: const ValueKey('checkin_headcount_value'),
                            style: SkilientTypography.mono(
                              fontSize: 30,
                              fontWeight: FontWeight.w700,
                              color: c.verifiedInk,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'checked in of ${state.headcount.expected}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: SkilientTypography.ui(
                                fontSize: 14,
                                color: c.muted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (state.realtimeConnected)
                  const VerifiedChip(label: 'Live', compact: true)
                else
                  const SkilientPill(label: 'Syncing'),
              ],
            ),
          ),
          if (state.headcount.sessions.length > 1) ...[
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0; i < state.headcount.sessions.length; i++) ...[
                    SkilientPill(
                      label: state.headcount.sessions[i].title.isNotEmpty
                          ? state.headcount.sessions[i].title
                          : 'Session ${i + 1}',
                      selected: state.headcount.sessionId ==
                          state.headcount.sessions[i].id,
                      onTap: () => controller
                          .selectSession(state.headcount.sessions[i].id),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          if (state.error != null) ...[
            RefusalBanner(message: state.error!, onRetry: controller.load),
            const SizedBox(height: 12),
          ],
          // Latest scan status banner
          if (state.latestScan != null) ...[
            _ScanResultBanner(entry: state.latestScan!),
            const SizedBox(height: 12),
          ],
          // QR Camera Scanner Card
          SkilientCard(
            variant: SkilientCardVariant.glass,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(SkilientIcons.qrScanner, size: 18, color: c.ink),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'QR Ticket Scanner',
                        style: context.sklText.titleMedium,
                      ),
                    ),
                    SkilientButton(
                      key: const ValueKey('checkin_toggle_camera'),
                      label: state.cameraActive ? 'Pause' : 'Resume',
                      size: SkilientButtonSize.compact,
                      variant: SkilientButtonVariant.secondary,
                      onPressed: controller.toggleCamera,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                scannerBuilder(
                  context,
                  active: state.cameraActive,
                  onDetect: controller.onCameraBarcodeDetected,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Manual ticket code entry fallback
          SkilientCard(
            variant: SkilientCardVariant.glass,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Manual ticket code',
                  style: context.sklText.titleSmall,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const ValueKey('checkin_manual_code_input'),
                        controller: _codeController,
                        textCapitalization: TextCapitalization.characters,
                        style: SkilientTypography.mono(
                          fontSize: 14,
                          color: c.ink,
                        ),
                        onSubmitted: (_) => _submitManualCode(),
                        decoration: const InputDecoration(
                          hintText: '8-character code or QR payload',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SkilientButton(
                      key: const ValueKey('checkin_manual_submit_btn'),
                      label: 'Check in',
                      loading: state.scanning,
                      onPressed: _submitManualCode,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Search attendee or walk-in by email
          SkilientCard(
            variant: SkilientCardVariant.glass,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Search attendee or walk-in email',
                  style: context.sklText.titleSmall,
                ),
                const SizedBox(height: 8),
                TextField(
                  key: const ValueKey('checkin_search_input'),
                  controller: _searchController,
                  onChanged: controller.searchAttendees,
                  decoration: InputDecoration(
                    hintText: 'Search registered attendee by name',
                    prefixIcon: Icon(SkilientIcons.search, color: c.muted),
                  ),
                ),
                if (state.searchResults.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  for (final person in state.searchResults) ...[
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                person.name,
                                style: context.sklText.titleSmall,
                              ),
                              Text(
                                person.isGuest
                                    ? 'Guest · ${person.email}'
                                    : '@${person.username}',
                                style: SkilientTypography.mono(
                                  fontSize: 11.5,
                                  color: c.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (person.checkedIn)
                          const VerifiedChip(label: 'Checked in', compact: true)
                        else if (person.userId.isNotEmpty)
                          SkilientButton(
                            label: 'Check in',
                            size: SkilientButtonSize.compact,
                            onPressed: () =>
                                controller.checkInPerson(person.userId),
                          )
                        else if (person.email.isNotEmpty)
                          SkilientButton(
                            label: 'Check in',
                            size: SkilientButtonSize.compact,
                            onPressed: () =>
                                controller.checkInByEmail(person.email),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const ValueKey('checkin_email_input'),
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        onSubmitted: (_) => _submitWalkInEmail(),
                        decoration: const InputDecoration(
                          hintText: 'Walk-in university email',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SkilientButton(
                      label: 'Add',
                      variant: SkilientButtonVariant.secondary,
                      size: SkilientButtonSize.compact,
                      onPressed: _submitWalkInEmail,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text('Recent scans', style: context.sklText.titleMedium),
          const SizedBox(height: 8),
          if (state.history.isEmpty)
            SkilientCard(
              variant: SkilientCardVariant.sunk,
              child: Text(
                'Scanned and manual check-ins appear here in real time.',
                style: context.sklText.bodySmall?.copyWith(color: c.muted),
              ),
            )
          else
            for (final entry in state.history) ...[
              _HistoryTile(entry: entry),
              const SizedBox(height: 8),
            ],
        ],
      ),
    );
  }
}

class _ScanResultBanner extends StatelessWidget {
  const _ScanResultBanner({required this.entry});

  final CheckInScanEntry entry;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;

    final (Color accent, IconData icon, String heading) = entry.isGreen
        ? (c.verifiedInk, SkilientIcons.verified, 'Verified check-in')
        : entry.isAmber
            ? (c.warningInk, SkilientIcons.warning, 'Already checked in')
            : (c.errorInk, SkilientIcons.close, 'Ticket refused');

    final details = <String>[
      if (entry.attendeeName.isNotEmpty) entry.attendeeName,
      if (entry.isAmber && entry.firstCheckedInAt.isNotEmpty)
        'First scanned at ${formatShortTime(entry.firstCheckedInAt)}',
      if (entry.message.isNotEmpty) entry.message,
      if (entry.isClaimWalkIn) 'Eligible to claim on Skilient Record',
    ].join(' · ');

    return Container(
      key: ValueKey('checkin_result_${entry.outcome}'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: c.isDark ? 0.16 : 0.10),
        borderRadius: SkilientRadii.tileBorder,
        border: Border.all(color: accent.withValues(alpha: 0.55), width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 24, color: accent),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  heading,
                  style: SkilientTypography.ui(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
                if (details.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    details,
                    style: SkilientTypography.ui(fontSize: 13.5, color: c.ink),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.entry});

  final CheckInScanEntry entry;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final (Color dotColor, String statusLabel) = entry.isGreen
        ? (c.verifiedInk, 'Verified')
        : entry.isAmber
            ? (c.warningInk, 'Duplicate')
            : (c.errorInk, 'Refused');

    final timeStr = formatShortTime(entry.scannedAt.toIso8601String());

    return SkilientCard(
      variant: SkilientCardVariant.glass,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.attendeeName.isNotEmpty
                      ? entry.attendeeName
                      : (entry.message.isNotEmpty
                          ? entry.message
                          : 'Unknown ticket'),
                  style: context.sklText.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    statusLabel,
                    if (entry.codeOrMethod.isNotEmpty) entry.codeOrMethod,
                  ].join(' · '),
                  style: SkilientTypography.mono(
                    fontSize: 11,
                    color: c.muted,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            timeStr,
            style: SkilientTypography.mono(fontSize: 11, color: c.faint),
          ),
        ],
      ),
    );
  }
}
