import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/skilient_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../controllers/profile_controllers.dart';
import '../data/profile_models.dart';
import '../data/profile_repository.dart';

/// Credentials & Signed Event Certificates screen at `/credentials`.
class CredentialsScreen extends ConsumerWidget {
  const CredentialsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.skl;
    final state = ref.watch(credentialsControllerProvider);
    final controller = ref.read(credentialsControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Credentials'),
        actions: [
          TextButton.icon(
            onPressed: () => _openUploadSheet(context, ref, controller),
            icon: const Icon(SkilientIcons.upload, size: 18),
            label: const Text('Upload'),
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
    CredentialsState state,
    CredentialsController controller,
    SkilientColors c,
  ) {
    if (state.loading && state.data == null) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          SkeletonLoader(height: 120, radius: SkilientRadii.card),
          SizedBox(height: 12),
          SkeletonLoader(height: 120, radius: SkilientRadii.card),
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

    final isEmpty = data.certificates.isEmpty && data.uploaded.isEmpty;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
      children: [
        if (state.error != null) ...[
          RefusalBanner(message: state.error!),
          const SizedBox(height: 12),
        ],
        if (isEmpty)
          EmptyStateView(
            icon: SkilientIcons.badge,
            title: 'No credentials yet',
            body:
                'Upload certificates as PDF or WebP for verification, or attend verified campus events to receive sealed certificates automatically.',
            actionLabel: 'Upload credential',
            onAction: () => _openUploadSheet(context, ref, controller),
          )
        else ...[
          if (data.certificates.isNotEmpty) ...[
            Text(
              'Signed Event Certificates (${data.certificates.length})',
              style: context.sklText.titleMedium,
            ),
            const SizedBox(height: 10),
            for (final cert in data.certificates) ...[
              SkilientCard(
                borderColor: c.verifiedInk.withValues(alpha: 0.35),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        VerifiedChip(
                          label: 'Sealed · ${cert.code}',
                          compact: true,
                        ),
                        const Spacer(),
                        Text(
                          formatCompactDate(cert.occurredOn),
                          style: context.sklText.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      cert.title,
                      style: SkilientTypography.belief(
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                        color: c.ink,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(cert.issuerName, style: context.sklText.bodySmall),
                    if (cert.line.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(cert.line, style: context.sklText.bodyMedium),
                    ],
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        SkilientButton(
                          label: 'Verify code',
                          icon: SkilientIcons.shield,
                          size: SkilientButtonSize.compact,
                          variant: SkilientButtonVariant.secondary,
                          onPressed: cert.code.isNotEmpty
                              ? () => context.push('/verify/${cert.code}')
                              : null,
                        ),
                        SkilientButton(
                          label: 'Share',
                          icon: SkilientIcons.share,
                          size: SkilientButtonSize.compact,
                          variant: SkilientButtonVariant.ghost,
                          onPressed: cert.code.isNotEmpty
                              ? () => ref.read(profileShareTextProvider)(
                                    text:
                                        'Verify my certificate "${cert.title}" on Skilient: https://skilient.com/verify/${cert.code}',
                                    subject: cert.title,
                                  )
                              : null,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 8),
          ],
          Text(
            'Uploaded Credentials (${data.uploaded.length})',
            style: context.sklText.titleMedium,
          ),
          const SizedBox(height: 10),
          if (data.uploaded.isEmpty)
            SkilientCard(
              variant: SkilientCardVariant.subtle,
              child: Text(
                'Upload external certificates (PDF or WebP) to earn verification points after review.',
                style: context.sklText.bodySmall,
              ),
            )
          else
            for (final cred in data.uploaded) ...[
              _UploadedCredentialCard(
                credential: cred,
                busy: state.busy,
                onDelete: () => controller.deleteCredential(cred.id),
                onShare: cred.verifyUrl.isNotEmpty
                    ? () => ref.read(profileShareTextProvider)(
                          text:
                              '${cred.title} by ${cred.issuer}: ${cred.verifyUrl}',
                          subject: cred.title,
                        )
                    : null,
                onOpenVerifyUrl: cred.verifyUrl.isNotEmpty
                    ? () async {
                        final uri = Uri.tryParse(cred.verifyUrl);
                        if (uri != null) {
                          await launchUrl(
                            uri,
                            mode: LaunchMode.externalApplication,
                          );
                        }
                      }
                    : null,
              ),
              const SizedBox(height: 12),
            ],
        ],
      ],
    );
  }

  Future<void> _openUploadSheet(
    BuildContext context,
    WidgetRef ref,
    CredentialsController controller,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _UploadCredentialSheet(controller: controller),
    );
  }
}

class _UploadedCredentialCard extends StatelessWidget {
  const _UploadedCredentialCard({
    required this.credential,
    required this.busy,
    required this.onDelete,
    this.onShare,
    this.onOpenVerifyUrl,
  });

  final WorkCredential credential;
  final bool busy;
  final VoidCallback onDelete;
  final VoidCallback? onShare;
  final VoidCallback? onOpenVerifyUrl;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return SkilientCard(
      borderColor: credential.isApproved
          ? c.verifiedInk.withValues(alpha: 0.35)
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (credential.isApproved)
                const VerifiedChip(label: 'Verified', compact: true)
              else if (credential.status == 'rejected')
                SkilientPill(
                  label: 'Rejected',
                  backgroundColor: c.signalWash,
                  foregroundColor: c.errorInk,
                )
              else
                SkilientPill(label: credential.status.toUpperCase()),
              if (credential.recognised) ...[
                const SizedBox(width: 8),
                Text(
                  'Recognised issuer',
                  style: SkilientTypography.mono(
                    fontSize: 11,
                    color: c.verifiedInk,
                  ),
                ),
              ],
              const Spacer(),
              if (credential.issuedOn.isNotEmpty)
                Text(
                  formatCompactDate(credential.issuedOn),
                  style: context.sklText.bodySmall,
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(credential.title, style: context.sklText.titleMedium),
          const SizedBox(height: 2),
          Text(credential.issuer, style: context.sklText.bodySmall),
          if (credential.reviewReason.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Note: ${credential.reviewReason}',
              style: context.sklText.bodySmall?.copyWith(color: c.errorInk),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (onOpenVerifyUrl != null)
                SkilientButton(
                  label: 'Open link',
                  icon: SkilientIcons.link,
                  size: SkilientButtonSize.compact,
                  variant: SkilientButtonVariant.secondary,
                  onPressed: onOpenVerifyUrl,
                ),
              if (onShare != null)
                SkilientButton(
                  label: 'Share',
                  icon: SkilientIcons.share,
                  size: SkilientButtonSize.compact,
                  variant: SkilientButtonVariant.ghost,
                  onPressed: onShare,
                ),
              SkilientButton(
                label: 'Delete',
                size: SkilientButtonSize.compact,
                variant: SkilientButtonVariant.ghost,
                onPressed: busy ? null : onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _UploadCredentialSheet extends ConsumerStatefulWidget {
  const _UploadCredentialSheet({required this.controller});
  final CredentialsController controller;

  @override
  ConsumerState<_UploadCredentialSheet> createState() =>
      _UploadCredentialSheetState();
}

class _UploadCredentialSheetState
    extends ConsumerState<_UploadCredentialSheet> {
  final _titleCtrl = TextEditingController();
  final _issuerCtrl = TextEditingController();
  final _issuedOnCtrl = TextEditingController();
  final _verifyUrlCtrl = TextEditingController();
  PickedUploadFile? _picked;
  bool _submitting = false;
  String? _localError;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _issuerCtrl.dispose();
    _issuedOnCtrl.dispose();
    _verifyUrlCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final file = await ref.read(profilePickCredentialFileProvider)();
    if (file != null && mounted) {
      setState(() {
        _picked = file;
        _localError = null;
      });
    }
  }

  Future<void> _submit() async {
    if (_picked == null) {
      setState(() => _localError = 'Choose a PDF or image file first.');
      return;
    }
    if (_titleCtrl.text.trim().isEmpty || _issuerCtrl.text.trim().isEmpty) {
      setState(() => _localError = 'Enter both a title and issuing body.');
      return;
    }
    setState(() {
      _submitting = true;
      _localError = null;
    });
    final ok = await widget.controller.submitCredential(
      file: _picked!,
      title: _titleCtrl.text,
      issuer: _issuerCtrl.text,
      issuedOn: _issuedOnCtrl.text.trim().isNotEmpty
          ? _issuedOnCtrl.text.trim()
          : DateTime.now().toIso8601String().split('T').first,
      verifyUrl: _verifyUrlCtrl.text,
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (ok) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Credential uploaded for review.')),
      );
    }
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
          Text('Upload credential', style: context.sklText.headlineSmall),
          const SizedBox(height: 6),
          Text(
            'Attach a PDF or WebP certificate (max 5 MB). Reviewers verify authenticity.',
            style: context.sklText.bodySmall,
          ),
          const SizedBox(height: 14),
          SkilientButton(
            label: _picked != null
                ? 'Selected: ${_picked!.name}'
                : 'Choose PDF or WebP file',
            variant: SkilientButtonVariant.secondary,
            icon: SkilientIcons.upload,
            onPressed: _submitting ? null : _pickFile,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _titleCtrl,
            decoration: const InputDecoration(
              labelText: 'Certificate title',
              hintText: 'AWS Certified Cloud Practitioner',
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _issuerCtrl,
            decoration: const InputDecoration(
              labelText: 'Issuer',
              hintText: 'Amazon Web Services',
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _issuedOnCtrl,
            decoration: const InputDecoration(
              labelText: 'Issued date (YYYY-MM-DD)',
              hintText: '2026-11-15',
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _verifyUrlCtrl,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
              labelText: 'Verification URL (optional)',
              hintText: 'https://...',
            ),
          ),
          if (_localError != null) ...[
            const SizedBox(height: 10),
            RefusalBanner(message: _localError!),
          ],
          const SizedBox(height: 16),
          SkilientButton(
            label: 'Upload & submit',
            loading: _submitting,
            expand: true,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
