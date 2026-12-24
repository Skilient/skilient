import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/theme/skilient_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../controllers/profile_controllers.dart';
import '../data/profile_models.dart';
import '../data/profile_repository.dart';

/// Signed Verified CV screen at `/cv` with offline cache fallback, settings,
/// template & paper picker, share link + QR code preview, and PDF export.
class VerifiedCvScreen extends ConsumerWidget {
  const VerifiedCvScreen({super.key});

  static const _templates = <(String, String)>[
    ('standard', 'Standard'),
    ('classic', 'Classic'),
    ('compact', 'Compact'),
    ('modern', 'Modern'),
    ('academic', 'Academic'),
  ];

  static const _papers = <(String, String)>[
    ('a4', 'A4'),
    ('letter', 'Letter'),
  ];

  static const _sectionLabels = <String, String>{
    'summary': 'Summary',
    'skills': 'Skills',
    'projects': 'Projects',
    'open_source': 'Open Source',
    'endorsements': 'Endorsements',
    'credentials': 'Credentials',
    'activities': 'The Record',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.skl;
    final state = ref.watch(verifiedCvControllerProvider);
    final controller = ref.read(verifiedCvControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Verified CV'),
        actions: [
          IconButton(
            tooltip: 'Verify a code',
            icon: const Icon(SkilientIcons.shield),
            onPressed: () => context.push('/verify'),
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
    VerifiedCvState state,
    VerifiedCvController controller,
    SkilientColors c,
  ) {
    if (state.loading && state.data == null) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          SkeletonLoader(height: 170, radius: SkilientRadii.card),
          SizedBox(height: 14),
          SkeletonLoader(height: 160, radius: SkilientRadii.card),
          SizedBox(height: 14),
          SkeletonLoader(height: 140, radius: SkilientRadii.card),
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
    final latest = data.latest;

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
                    'Offline mode: showing your cached Verified CV seal.',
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

        // Signed Verified CV Seal Card
        SkilientCard(
          variant: SkilientCardVariant.elevated,
          borderColor: latest != null && latest.isValid
              ? c.verifiedInk.withValues(alpha: 0.45)
              : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (latest != null && latest.isValid)
                    const VerifiedChip(label: 'Ed25519 Signed CV')
                  else
                    const SkilientPill(label: 'Not issued yet'),
                  const Spacer(),
                  if (data.viewsTotal > 0)
                    Text(
                      '${data.viewsLast30} views (30d)',
                      style: SkilientTypography.mono(
                        fontSize: 11.5,
                        color: c.muted,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Signed Verified CV',
                style: SkilientTypography.belief(
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  color: c.ink,
                ),
              ),
              const SizedBox(height: 6),
              if (latest != null && latest.isValid) ...[
                Text(
                  'Verification code',
                  style: context.sklText.labelSmall,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    SelectableText(
                      latest.code,
                      style: SkilientTypography.mono(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: c.verifiedInk,
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: 'Copy code',
                      visualDensity: VisualDensity.compact,
                      icon: Icon(Icons.copy_rounded, size: 18, color: c.muted),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: latest.code));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Verification code copied.'),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Issued ${formatCompactDate(latest.issuedAt)}'
                  '${latest.expiresAt.isNotEmpty ? ' · Valid until ${formatCompactDate(latest.expiresAt)}' : ''}',
                  style: context.sklText.bodySmall,
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    SkilientButton(
                      label: 'Check seal',
                      icon: SkilientIcons.shield,
                      size: SkilientButtonSize.compact,
                      variant: SkilientButtonVariant.secondary,
                      onPressed: () => context.push('/verify/${latest.code}'),
                    ),
                    SkilientButton(
                      label: 'QR Code',
                      icon: SkilientIcons.qrCode,
                      size: SkilientButtonSize.compact,
                      variant: SkilientButtonVariant.secondary,
                      onPressed: () => _showQrSheet(
                        context,
                        title: 'Verified CV Seal QR',
                        url: 'https://skilient.com/verify/${latest.code}',
                        subtitle: 'Code: ${latest.code}',
                      ),
                    ),
                    if (!data.fromOfflineCache)
                      SkilientButton(
                        label: data.rights.refreshOnDemand
                            ? 'Refresh CV'
                            : 'Reissue CV',
                        size: SkilientButtonSize.compact,
                        variant: SkilientButtonVariant.ghost,
                        loading: state.busy,
                        onPressed: () => controller.issueCv(
                          data.rights.refreshOnDemand ? 'refresh' : 'ensure',
                        ),
                      ),
                    if (!data.fromOfflineCache)
                      SkilientButton(
                        label: 'Revoke',
                        size: SkilientButtonSize.compact,
                        variant: SkilientButtonVariant.ghost,
                        onPressed: state.busy
                            ? null
                            : () => _confirmRevokeCv(
                                  context,
                                  controller,
                                  latest.recordId,
                                ),
                      ),
                  ],
                ),
              ] else ...[
                Text(
                  'Generate your signed Verified CV snapshot backed by verified skills, ventures, and The Record.',
                  style: context.sklText.bodyMedium?.copyWith(color: c.muted),
                ),
                const SizedBox(height: 14),
                SkilientButton(
                  label: 'Issue Verified CV',
                  loading: state.busy,
                  onPressed: data.fromOfflineCache
                      ? null
                      : () => controller.issueCv('ensure'),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Template & Paper PDF Export Card
        if (latest != null && latest.isValid) ...[
          SkilientCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Export Signed PDF', style: context.sklText.titleMedium),
                const SizedBox(height: 4),
                Text(
                  'Choose a layout template and paper size to export a cryptographically verifiable PDF.',
                  style: context.sklText.bodySmall,
                ),
                const SizedBox(height: 12),
                Text('Template', style: context.sklText.labelMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (key, label) in _templates)
                      SkilientPill(
                        label: label,
                        selected: state.selectedTemplate == key,
                        onTap: () => controller.setTemplate(key),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Text('Paper size', style: context.sklText.labelMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final (key, label) in _papers)
                      SkilientPill(
                        label: label,
                        selected: state.selectedPaper == key,
                        onTap: () => controller.setPaper(key),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                SkilientButton(
                  label: 'Export Signed PDF',
                  icon: SkilientIcons.download,
                  loading: state.exporting,
                  expand: true,
                  onPressed: data.fromOfflineCache
                      ? null
                      : () async {
                          final pdf = await controller.exportPdf();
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
          ),
          const SizedBox(height: 16),
        ],

        // Active Share Links Card
        if (!data.fromOfflineCache) ...[
          SkilientCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Active Share Links (${data.links.length})',
                        style: context.sklText.titleMedium,
                      ),
                    ),
                    SkilientButton(
                      label: 'New link',
                      icon: SkilientIcons.add,
                      size: SkilientButtonSize.compact,
                      variant: SkilientButtonVariant.secondary,
                      onPressed: () =>
                          _openCreateShareLinkSheet(context, ref, controller),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (data.links.isEmpty)
                  Text(
                    'Create a shareable link with QR preview to send your live Verified CV to recruiters or faculty.',
                    style: context.sklText.bodySmall,
                  )
                else
                  for (final link in data.links) ...[
                    Divider(height: 20, color: c.hairline),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                link.label.isNotEmpty
                                    ? link.label
                                    : 'CV share link',
                                style: context.sklText.titleSmall,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${link.viewCount} views · '
                                '${link.expiresAt.isNotEmpty ? 'Expires ${formatCompactDate(link.expiresAt)}' : 'No expiry'}',
                                style: context.sklText.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: state.busy
                              ? null
                              : () => controller.revokeShareLink(link.id),
                          child: const Text('Revoke'),
                        ),
                      ],
                    ),
                  ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // CV Settings Card
          _CvSettingsCard(
            settings: data.settings,
            sectionLabels: _sectionLabels,
            busy: state.busy,
            onSave: (updated) async {
              final ok = await controller.saveSettings(updated);
              if (ok && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('CV settings saved.')),
                );
              }
            },
          ),
        ],
      ],
    );
  }

  Future<void> _confirmRevokeCv(
    BuildContext context,
    VerifiedCvController controller,
    String recordId,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Revoke Verified CV'),
        content: const Text(
          'Revoking invalidates this CV code permanently. Anyone checking this code will see it as revoked.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          SkilientButton(
            label: 'Revoke',
            variant: SkilientButtonVariant.signal,
            size: SkilientButtonSize.compact,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.revokeCv(recordId);
    }
  }

  Future<void> _openCreateShareLinkSheet(
    BuildContext context,
    WidgetRef ref,
    VerifiedCvController controller,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _CreateCvShareLinkSheet(controller: controller),
    );
  }

  Future<void> _showQrSheet(
    BuildContext context, {
    required String title,
    required String url,
    required String subtitle,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: ctx.sklText.headlineSmall),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: SkilientTypography.mono(
                fontSize: 13,
                color: ctx.skl.verifiedInk,
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: SkilientRadii.wellBorder,
              ),
              child: QrImageView(
                data: url,
                size: 200,
                backgroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            SelectableText(
              url,
              style: SkilientTypography.mono(fontSize: 12, color: ctx.skl.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _CvSettingsCard extends StatefulWidget {
  const _CvSettingsCard({
    required this.settings,
    required this.sectionLabels,
    required this.busy,
    required this.onSave,
  });

  final CvSettings settings;
  final Map<String, String> sectionLabels;
  final bool busy;
  final ValueChanged<CvSettings> onSave;

  @override
  State<_CvSettingsCard> createState() => _CvSettingsCardState();
}

class _CvSettingsCardState extends State<_CvSettingsCard> {
  late String _visibility = widget.settings.visibility;
  late bool _showPercentile = widget.settings.showPercentile;
  late bool _showEmail = widget.settings.showEmail;
  late Set<String> _sections = widget.settings.sections.toSet();

  @override
  void didUpdateWidget(covariant _CvSettingsCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.settings != widget.settings) {
      _visibility = widget.settings.visibility;
      _showPercentile = widget.settings.showPercentile;
      _showEmail = widget.settings.showEmail;
      _sections = widget.settings.sections.toSet();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SkilientCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('CV Visibility & Sections', style: context.sklText.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (key, label) in const [
                ('private', 'Private'),
                ('link', 'Share link only'),
                ('recruiters', 'Recruiters'),
              ])
                SkilientPill(
                  label: label,
                  selected: _visibility == key,
                  onTap: () => setState(() => _visibility = key),
                ),
            ],
          ),
          const SizedBox(height: 10),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Show ranking percentile'),
            subtitle: const Text('Include your university standing when ranked.'),
            value: _showPercentile,
            onChanged: (v) => setState(() => _showPercentile = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Include university email'),
            subtitle: const Text('Display your verified email on the CV.'),
            value: _showEmail,
            onChanged: (v) => setState(() => _showEmail = v),
          ),
          const SizedBox(height: 8),
          Text('Included sections', style: context.sklText.labelMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final entry in widget.sectionLabels.entries)
                SkilientPill(
                  label: entry.value,
                  selected: _sections.contains(entry.key),
                  onTap: () {
                    setState(() {
                      if (_sections.contains(entry.key)) {
                        if (_sections.length > 1) _sections.remove(entry.key);
                      } else {
                        _sections.add(entry.key);
                      }
                    });
                  },
                ),
            ],
          ),
          const SizedBox(height: 16),
          SkilientButton(
            label: 'Save CV settings',
            variant: SkilientButtonVariant.secondary,
            loading: widget.busy,
            expand: true,
            onPressed: () => widget.onSave(
              CvSettings(
                sections: _sections.toList(),
                showPercentile: _showPercentile,
                showEmail: _showEmail,
                visibility: _visibility,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CreateCvShareLinkSheet extends ConsumerStatefulWidget {
  const _CreateCvShareLinkSheet({required this.controller});
  final VerifiedCvController controller;

  @override
  ConsumerState<_CreateCvShareLinkSheet> createState() =>
      _CreateCvShareLinkSheetState();
}

class _CreateCvShareLinkSheetState
    extends ConsumerState<_CreateCvShareLinkSheet> {
  final _labelCtrl = TextEditingController();
  int _days = 30;
  String? _freshUrl;
  bool _creating = false;

  @override
  void dispose() {
    _labelCtrl.dispose();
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
          Text('Create CV share link', style: context.sklText.headlineSmall),
          const SizedBox(height: 6),
          Text(
            'The secret link is shown once with a scannable QR code.',
            style: context.sklText.bodySmall,
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _labelCtrl,
            decoration: const InputDecoration(
              labelText: 'Label (optional)',
              hintText: 'Summer internship',
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (d, lbl) in const [
                (7, '7 days'),
                (30, '30 days'),
                (90, '90 days'),
                (0, 'No expiry'),
              ])
                SkilientPill(
                  label: lbl,
                  selected: _days == d,
                  onTap: () => setState(() => _days = d),
                ),
            ],
          ),
          const SizedBox(height: 14),
          SkilientButton(
            label: 'Generate link & QR',
            loading: _creating,
            expand: true,
            onPressed: () async {
              setState(() => _creating = true);
              final res = await widget.controller.createShareLink(
                label: _labelCtrl.text,
                days: _days,
              );
              if (!mounted) return;
              setState(() {
                _creating = false;
                if (res != null && res.token.isNotEmpty) {
                  _freshUrl = 'https://skilient.com/cv/${res.token}';
                }
              });
            },
          ),
          if (_freshUrl != null) ...[
            const SizedBox(height: 16),
            Center(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: SkilientRadii.wellBorder,
                ),
                child: QrImageView(
                  data: _freshUrl!,
                  size: 180,
                  backgroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 10),
            SelectableText(
              _freshUrl!,
              style: SkilientTypography.mono(fontSize: 12),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: SkilientButton(
                    label: 'Copy link',
                    variant: SkilientButtonVariant.secondary,
                    size: SkilientButtonSize.compact,
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: _freshUrl!));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('CV share link copied.')),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SkilientButton(
                    label: 'Share',
                    size: SkilientButtonSize.compact,
                    onPressed: () => ref.read(profileShareTextProvider)(
                      text: _freshUrl!,
                      subject: 'My Skilient Verified CV',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
