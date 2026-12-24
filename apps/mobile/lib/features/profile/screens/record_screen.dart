import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/skilient_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../controllers/profile_controllers.dart';
import '../data/profile_models.dart';
import '../data/profile_repository.dart';

/// The Record screen at `/record` with offline cache fallback, Spectral header,
/// Claim-with-another-email flow, Share Record links, and PDF transcript/certificate export.
class RecordScreen extends ConsumerWidget {
  const RecordScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.skl;
    final state = ref.watch(recordControllerProvider);
    final controller = ref.read(recordControllerProvider.notifier);
    final data = state.data;

    return Scaffold(
      appBar: AppBar(
        title: const Text('The Record'),
        actions: [
          if (data != null && !data.fromOfflineCache)
            IconButton(
              tooltip: 'Share Record links',
              icon: const Icon(SkilientIcons.link),
              onPressed: () => _openShareLinksSheet(context, ref, data),
            ),
          if (data != null && data.sealedCount > 0 && !data.fromOfflineCache)
            IconButton(
              tooltip: 'Export transcript PDF',
              icon: state.exporting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(SkilientIcons.download),
              onPressed: state.exporting
                  ? null
                  : () async {
                      final pdf = await controller.exportPdf(
                        kind: 'transcript',
                      );
                      if (pdf != null && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Exported ${pdf.filename}.'),
                          ),
                        );
                      }
                    },
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: controller.load,
        child: _buildBody(context, ref, state, controller, c),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    RecordState state,
    RecordController controller,
    SkilientColors c,
  ) {
    if (state.loading && state.data == null) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          SkeletonLoader(height: 120, radius: SkilientRadii.card),
          SizedBox(height: 14),
          SkeletonLoader(height: 130, radius: SkilientRadii.card),
          SizedBox(height: 14),
          SkeletonLoader(height: 130, radius: SkilientRadii.card),
        ],
      );
    }

    if (state.error != null && state.data == null) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          RefusalBanner(message: state.error!, onRetry: controller.load),
        ],
      );
    }

    final data = state.data;
    if (data == null) return const SizedBox.shrink();

    // Group entries by academic year descending.
    final grouped = <int, List<ProofRecordEntry>>{};
    for (final entry in data.entries) {
      grouped.putIfAbsent(entry.academicYear, () => []).add(entry);
    }
    final years = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
      children: [
        if (data.fromOfflineCache) ...[
          SkilientCard(
            variant: SkilientCardVariant.sunk,
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Icon(SkilientIcons.offline, size: 18, color: c.warningInk),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Offline mode: showing your cached sealed Record entries.',
                    style: context.sklText.bodySmall?.copyWith(color: c.ink),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (state.error != null) ...[
          RefusalBanner(message: state.error!),
          const SizedBox(height: 12),
        ],

        // Spectral belief header card
        SkilientCard(
          variant: SkilientCardVariant.elevated,
          borderColor: c.verifiedInk.withValues(alpha: 0.35),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const VerifiedChip(label: 'Ed25519 Sealed'),
                  const Spacer(),
                  Text(
                    '${data.sealedCount} sealed',
                    style: SkilientTypography.mono(
                      fontSize: 12,
                      color: c.verifiedInk,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'The Record',
                style: SkilientTypography.belief(
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  color: c.ink,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Your verified co-curricular transcript. Every sealed entry carries a cryptographic verification code.',
                style: context.sklText.bodyMedium?.copyWith(color: c.muted),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  SkilientButton(
                    label: 'Export Transcript PDF',
                    icon: SkilientIcons.download,
                    size: SkilientButtonSize.compact,
                    loading: state.exporting,
                    onPressed: data.sealedCount == 0 || data.fromOfflineCache
                        ? null
                        : () async {
                            final pdf = await controller.exportPdf(
                              kind: 'transcript',
                            );
                            if (pdf != null && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Exported ${pdf.filename}.'),
                                ),
                              );
                            }
                          },
                  ),
                  SkilientButton(
                    label: 'Share Record',
                    icon: SkilientIcons.link,
                    size: SkilientButtonSize.compact,
                    variant: SkilientButtonVariant.secondary,
                    onPressed: data.fromOfflineCache
                        ? null
                        : () => _openShareLinksSheet(context, ref, data),
                  ),
                  SkilientButton(
                    label: 'Claim with email',
                    size: SkilientButtonSize.compact,
                    variant: SkilientButtonVariant.secondary,
                    onPressed: data.fromOfflineCache
                        ? null
                        : () => _openClaimEmailSheet(context, controller),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Waiting claims banner
        if (data.waitingCount > 0 && !data.fromOfflineCache) ...[
          SkilientCard(
            borderColor: c.verifiedInk.withValues(alpha: 0.45),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${data.waitingCount} held ${data.waitingCount == 1 ? 'entry' : 'entries'} waiting',
                        style: context.sklText.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Claim entries issued to your verified email address.',
                        style: context.sklText.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                SkilientButton(
                  label: 'Claim now',
                  size: SkilientButtonSize.compact,
                  loading: state.busy,
                  onPressed: () async {
                    final n = await controller.claimWaitingEntries();
                    if (n != null && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Claimed $n Record entries.')),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],

        // Entries grouped by academic year
        if (data.entries.isEmpty)
          EmptyStateView(
            icon: SkilientIcons.certificate,
            title: 'No Record entries yet',
            body:
                'Attend verified society events, volunteer, or complete ventures to build your sealed Record.',
            actionLabel: 'Claim with another email',
            onAction: data.fromOfflineCache
                ? null
                : () => _openClaimEmailSheet(context, controller),
          )
        else
          for (final year in years) ...[
            Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 8, left: 4),
              child: Text(
                formatAcademicYearLabel(year),
                style: SkilientTypography.mono(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: c.muted,
                ),
              ),
            ),
            for (final entry in grouped[year]!) ...[
              _RecordEntryCard(
                entry: entry,
                offline: data.fromOfflineCache,
                busy: state.busy || state.exporting,
                onVerify: entry.code.isNotEmpty
                    ? () => context.push('/verify/${entry.code}')
                    : null,
                onExportCertificate: entry.isSealed && !data.fromOfflineCache
                    ? () async {
                        final pdf = await controller.exportPdf(
                          kind: 'certificate',
                          entryId: entry.id,
                        );
                        if (pdf != null && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Exported ${pdf.filename}.'),
                            ),
                          );
                        }
                      }
                    : null,
                onTogglePin: entry.isSealed && !entry.hidden && !data.fromOfflineCache
                    ? () => controller.toggleDisplay(
                          entryId: entry.id,
                          pinned: !entry.pinned,
                          hidden: entry.hidden,
                        )
                    : null,
                onToggleHide: !data.fromOfflineCache
                    ? () => controller.toggleDisplay(
                          entryId: entry.id,
                          pinned: entry.hidden ? entry.pinned : false,
                          hidden: !entry.hidden,
                        )
                    : null,
                onReportMistake: entry.canReportMistake && !data.fromOfflineCache
                    ? () => _openReportMistakeSheet(
                          context,
                          controller,
                          entry,
                        )
                    : null,
              ),
              const SizedBox(height: 12),
            ],
          ],
      ],
    );
  }

  Future<void> _openClaimEmailSheet(
    BuildContext context,
    RecordController controller,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ClaimEmailSheet(controller: controller),
    );
  }

  Future<void> _openShareLinksSheet(
    BuildContext context,
    WidgetRef ref,
    RecordPageData data,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _RecordShareLinksSheet(
        links: data.links,
      ),
    );
  }

  Future<void> _openReportMistakeSheet(
    BuildContext context,
    RecordController controller,
    ProofRecordEntry entry,
  ) async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ReportMistakeSheet(
        controller: controller,
        entry: entry,
      ),
    );
    if (ok == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Correction request sent to officers.')),
      );
    }
  }
}

class _ReportMistakeSheet extends StatefulWidget {
  const _ReportMistakeSheet({
    required this.controller,
    required this.entry,
  });

  final RecordController controller;
  final ProofRecordEntry entry;

  @override
  State<_ReportMistakeSheet> createState() => _ReportMistakeSheetState();
}

class _ReportMistakeSheetState extends State<_ReportMistakeSheet> {
  final _noteCtrl = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 24 + inset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Report a mistake', style: context.sklText.headlineSmall),
          const SizedBox(height: 6),
          Text(
            'Describe what needs correcting on "${widget.entry.title}". Society officers will review it.',
            style: context.sklText.bodySmall,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _noteCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'At least 10 characters explaining the mistake',
            ),
          ),
          const SizedBox(height: 14),
          SkilientButton(
            label: 'Submit correction request',
            loading: _submitting,
            expand: true,
            onPressed: () async {
              setState(() => _submitting = true);
              final ok = await widget.controller.reportMistake(
                entryId: widget.entry.id,
                note: _noteCtrl.text,
              );
              if (!mounted) return;
              setState(() => _submitting = false);
              if (ok && context.mounted) Navigator.of(context).pop(true);
            },
          ),
        ],
      ),
    );
  }
}

class _RecordEntryCard extends StatelessWidget {
  const _RecordEntryCard({
    required this.entry,
    required this.offline,
    required this.busy,
    this.onVerify,
    this.onExportCertificate,
    this.onTogglePin,
    this.onToggleHide,
    this.onReportMistake,
  });

  final ProofRecordEntry entry;
  final bool offline;
  final bool busy;
  final VoidCallback? onVerify;
  final VoidCallback? onExportCertificate;
  final VoidCallback? onTogglePin;
  final VoidCallback? onToggleHide;
  final VoidCallback? onReportMistake;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final isRevoked = entry.status == 'revoked';

    return SkilientCard(
      borderColor: entry.isSealed
          ? c.verifiedInk.withValues(alpha: 0.35)
          : isRevoked
              ? c.errorInk.withValues(alpha: 0.4)
              : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (entry.isSealed)
                VerifiedChip(label: 'Sealed · ${entry.code}', compact: true)
              else if (isRevoked)
                SkilientPill(
                  label: 'Revoked',
                  backgroundColor: c.signalWash,
                  foregroundColor: c.errorInk,
                )
              else
                SkilientPill(
                  label: entry.status.toUpperCase(),
                ),
              const Spacer(),
              if (entry.pinned)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Icon(SkilientIcons.pin, size: 15, color: c.accentFill),
                ),
              if (entry.hidden)
                Text(
                  'Hidden',
                  style: SkilientTypography.mono(fontSize: 11, color: c.muted),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(entry.title, style: context.sklText.titleMedium),
          const SizedBox(height: 3),
          Text(
            '${entry.issuerName} · ${formatCompactDate(entry.occurredOn)}',
            style: context.sklText.bodySmall,
          ),
          if (entry.line.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(entry.line, style: context.sklText.bodyMedium),
          ],
          if (entry.mistakeOpen) ...[
            const SizedBox(height: 8),
            Text(
              'Correction request under officer review.',
              style: context.sklText.bodySmall?.copyWith(color: c.warningInk),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (onVerify != null)
                SkilientButton(
                  label: 'Verify seal',
                  icon: SkilientIcons.shield,
                  size: SkilientButtonSize.compact,
                  variant: SkilientButtonVariant.secondary,
                  onPressed: onVerify,
                ),
              if (onExportCertificate != null)
                SkilientButton(
                  label: 'Certificate PDF',
                  icon: SkilientIcons.download,
                  size: SkilientButtonSize.compact,
                  variant: SkilientButtonVariant.secondary,
                  onPressed: busy ? null : onExportCertificate,
                ),
              if (onTogglePin != null)
                SkilientButton(
                  label: entry.pinned ? 'Unpin' : 'Pin',
                  size: SkilientButtonSize.compact,
                  variant: SkilientButtonVariant.ghost,
                  onPressed: busy ? null : onTogglePin,
                ),
              if (onToggleHide != null)
                SkilientButton(
                  label: entry.hidden ? 'Show' : 'Hide',
                  size: SkilientButtonSize.compact,
                  variant: SkilientButtonVariant.ghost,
                  onPressed: busy ? null : onToggleHide,
                ),
              if (onReportMistake != null)
                SkilientButton(
                  label: 'Report mistake',
                  size: SkilientButtonSize.compact,
                  variant: SkilientButtonVariant.ghost,
                  onPressed: busy ? null : onReportMistake,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ClaimEmailSheet extends StatefulWidget {
  const _ClaimEmailSheet({required this.controller});
  final RecordController controller;

  @override
  State<_ClaimEmailSheet> createState() => _ClaimEmailSheetState();
}

class _ClaimEmailSheetState extends State<_ClaimEmailSheet> {
  final _emailCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  String? _challengeId;
  bool _busy = false;
  String? _statusMessage;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    if (_emailCtrl.text.trim().isEmpty) return;
    setState(() {
      _busy = true;
      _statusMessage = null;
    });
    final id = await widget.controller.startClaimEmail(_emailCtrl.text.trim());
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (id != null && id.isNotEmpty) {
        _challengeId = id;
        _statusMessage = 'We sent a 6-digit code to ${_emailCtrl.text.trim()}.';
      }
    });
  }

  Future<void> _confirmCode() async {
    if (_challengeId == null || _codeCtrl.text.trim().isEmpty) return;
    setState(() => _busy = true);
    final claimed = await widget.controller.confirmClaimEmail(
      challengeId: _challengeId!,
      email: _emailCtrl.text.trim(),
      code: _codeCtrl.text.trim(),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (claimed != null) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Claimed $claimed Record entries.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 24 + inset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Claim entries with another email',
              style: context.sklText.headlineSmall),
          const SizedBox(height: 6),
          Text(
            'Attended an event as a guest using a personal email? Verify that address to move held certificates onto your Record.',
            style: context.sklText.bodySmall,
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _emailCtrl,
            enabled: _challengeId == null,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Other email address',
              hintText: 'name@example.com',
            ),
          ),
          if (_challengeId != null) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _codeCtrl,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: '6-digit verification code',
              ),
            ),
          ],
          if (_statusMessage != null) ...[
            const SizedBox(height: 8),
            Text(_statusMessage!, style: context.sklText.bodySmall),
          ],
          const SizedBox(height: 16),
          if (_challengeId == null)
            SkilientButton(
              label: 'Send 6-digit code',
              loading: _busy,
              expand: true,
              onPressed: _sendCode,
            )
          else
            SkilientButton(
              label: 'Verify and claim entries',
              loading: _busy,
              expand: true,
              onPressed: _confirmCode,
            ),
        ],
      ),
    );
  }
}

class _RecordShareLinksSheet extends ConsumerStatefulWidget {
  const _RecordShareLinksSheet({required this.links});
  final List<ProofShareLink> links;

  @override
  ConsumerState<_RecordShareLinksSheet> createState() =>
      _RecordShareLinksSheetState();
}

class _RecordShareLinksSheetState
    extends ConsumerState<_RecordShareLinksSheet> {
  final _labelCtrl = TextEditingController();
  int _days = 30;
  String? _freshLink;
  bool _creating = false;

  @override
  void dispose() {
    _labelCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    final state = ref.watch(recordControllerProvider);
    final controller = ref.read(recordControllerProvider.notifier);
    final links = state.data?.links ?? widget.links;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 24 + inset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Share Record links', style: context.sklText.headlineSmall),
          const SizedBox(height: 6),
          Text(
            'Create an expiring link showing your sealed, visible Record entries.',
            style: context.sklText.bodySmall,
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _labelCtrl,
            decoration: const InputDecoration(
              labelText: 'Link label (optional)',
              hintText: 'Scholarship application',
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              for (final d in const [7, 30, 90])
                SkilientPill(
                  label: '$d days',
                  selected: _days == d,
                  onTap: () => setState(() => _days = d),
                ),
            ],
          ),
          const SizedBox(height: 12),
          SkilientButton(
            label: 'Create share link',
            loading: _creating,
            expand: true,
            onPressed: () async {
              setState(() => _creating = true);
              final created = await controller.createShareLink(
                label: _labelCtrl.text,
                days: _days,
              );
              if (!mounted) return;
              setState(() {
                _creating = false;
                if (created != null && created.token.isNotEmpty) {
                  _freshLink =
                      'https://skilient.com/record/share/${created.token}';
                  _labelCtrl.clear();
                }
              });
            },
          ),
          if (_freshLink != null) ...[
            const SizedBox(height: 14),
            SkilientCard(
              variant: SkilientCardVariant.sunk,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Copy now (shown once)',
                    style: context.sklText.titleSmall,
                  ),
                  const SizedBox(height: 6),
                  SelectableText(
                    _freshLink!,
                    style: SkilientTypography.mono(fontSize: 12),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      SkilientButton(
                        label: 'Copy',
                        size: SkilientButtonSize.compact,
                        variant: SkilientButtonVariant.secondary,
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: _freshLink!));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Share link copied.')),
                          );
                        },
                      ),
                      const SizedBox(width: 8),
                      SkilientButton(
                        label: 'Share',
                        size: SkilientButtonSize.compact,
                        onPressed: () => ref.read(profileShareTextProvider)(
                          text: _freshLink!,
                          subject: 'My Skilient Co-Curricular Record',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          if (links.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text('Active links (${links.length})',
                style: context.sklText.titleSmall),
            const SizedBox(height: 8),
            for (final link in links) ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  link.label.isNotEmpty ? link.label : 'Record share link',
                ),
                subtitle: Text(
                  '${link.viewCount} views · Expires ${formatCompactDate(link.expiresAt)}',
                ),
                trailing: TextButton(
                  onPressed: () => controller.revokeShareLink(link.id),
                  child: const Text('Revoke'),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
