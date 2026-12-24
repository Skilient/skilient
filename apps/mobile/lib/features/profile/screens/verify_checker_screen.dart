import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/skilient_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../controllers/profile_controllers.dart';
import '../data/profile_models.dart';

/// Public Verification Checker at `/verify` and `/verify/:code`.
/// Works both signed-in and signed-out using public RPC calls (`VerifyCv` / `VerifyRecordEntry`).
class VerifyCheckerScreen extends ConsumerStatefulWidget {
  const VerifyCheckerScreen({super.key, this.initialCode});

  final String? initialCode;

  @override
  ConsumerState<VerifyCheckerScreen> createState() =>
      _VerifyCheckerScreenState();
}

class _VerifyCheckerScreenState extends ConsumerState<VerifyCheckerScreen> {
  late final TextEditingController _codeCtrl =
      TextEditingController(text: widget.initialCode ?? '');

  @override
  void initState() {
    super.initState();
    final initial = widget.initialCode?.trim() ?? '';
    if (initial.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ref.read(verifyCheckerControllerProvider.notifier).verify(initial);
        }
      });
    }
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final state = ref.watch(verifyCheckerControllerProvider);
    final controller = ref.read(verifyCheckerControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Verify Credential')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
        children: [
          SkilientCard(
            variant: SkilientCardVariant.elevated,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Cryptographic Verification',
                  style: SkilientTypography.belief(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: c.ink,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Enter any Skilient Verified CV or Record certificate code to inspect its Ed25519 signature status.',
                  style: context.sklText.bodyMedium?.copyWith(color: c.muted),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _codeCtrl,
                  textCapitalization: TextCapitalization.characters,
                  style: SkilientTypography.mono(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: c.ink,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Verification code',
                    hintText: 'SKL-AB12-CD34',
                    prefixIcon: Icon(SkilientIcons.shield),
                  ),
                  onSubmitted: (v) => controller.verify(v),
                ),
                const SizedBox(height: 14),
                SkilientButton(
                  label: 'Verify signature',
                  icon: SkilientIcons.verified,
                  loading: state.loading,
                  expand: true,
                  onPressed: () => controller.verify(_codeCtrl.text),
                ),
              ],
            ),
          ),
          if (state.error != null) ...[
            const SizedBox(height: 14),
            RefusalBanner(message: state.error!),
          ],
          if (state.result != null) ...[
            const SizedBox(height: 16),
            _VerificationResultCard(result: state.result!),
          ],
        ],
      ),
    );
  }
}

class _VerificationResultCard extends StatelessWidget {
  const _VerificationResultCard({required this.result});
  final VerificationResult result;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;

    if (result.state == VerificationState.notFound) {
      return SkilientCard(
        borderColor: c.errorInk.withValues(alpha: 0.4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkilientPill(
              label: 'Not found',
              backgroundColor: c.signalWash,
              foregroundColor: c.errorInk,
            ),
            const SizedBox(height: 10),
            Text(
              'No authentic record matches "${result.code}".',
              style: context.sklText.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Check the code for typos or ask the holder for an updated certificate.',
              style: context.sklText.bodySmall,
            ),
          ],
        ),
      );
    }

    final isValid = result.isValid;
    final isRevoked = result.state == VerificationState.revoked;
    final kindLabel = result.kind == VerificationKind.cv
        ? 'Verified CV'
        : 'Sealed Record Certificate';

    return SkilientCard(
      variant: SkilientCardVariant.elevated,
      borderColor: isValid
          ? c.verifiedInk.withValues(alpha: 0.55)
          : isRevoked
              ? c.errorInk.withValues(alpha: 0.5)
              : c.warningInk.withValues(alpha: 0.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (isValid)
                const VerifiedChip(label: 'Authentic Ed25519 Signature')
              else if (isRevoked)
                SkilientPill(
                  label: 'Revoked',
                  backgroundColor: c.signalWash,
                  foregroundColor: c.errorInk,
                )
              else
                SkilientPill(
                  label: 'Superseded',
                  foregroundColor: c.warningInk,
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            result.title.isNotEmpty ? result.title : kindLabel,
            style: SkilientTypography.belief(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: isValid ? c.verifiedInk : c.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Code: ${result.code}',
            style: SkilientTypography.mono(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: isValid ? c.verifiedInk : c.muted,
            ),
          ),
          const SizedBox(height: 14),
          if (result.holderName.isNotEmpty)
            _MetaLine(label: 'Holder', value: result.holderName),
          if (result.university.isNotEmpty)
            _MetaLine(label: 'University', value: result.university),
          if (result.issuerName.isNotEmpty)
            _MetaLine(label: 'Issued by', value: result.issuerName),
          if (result.detailLine.isNotEmpty)
            _MetaLine(label: 'Details', value: result.detailLine),
          if (result.issuedAt.isNotEmpty)
            _MetaLine(
              label: 'Signed on',
              value: formatCompactDate(result.issuedAt),
            ),
          if (result.expiresAt.isNotEmpty)
            _MetaLine(
              label: 'Valid until',
              value: formatCompactDate(result.expiresAt),
            ),
          if (isRevoked && result.revokedAt.isNotEmpty)
            _MetaLine(
              label: 'Revoked on',
              value: formatCompactDate(result.revokedAt),
            ),
          if (result.revokedCategory.isNotEmpty)
            _MetaLine(
              label: 'Category',
              value: result.revokedCategory.replaceAll('_', ' '),
            ),
          if (result.supersededByCode.isNotEmpty)
            _MetaLine(
              label: 'Superseded by',
              value: result.supersededByCode,
            ),
          if (result.hasEd25519Proof) ...[
            Divider(height: 24, color: c.hairline),
            Text(
              'Cryptographic Proof',
              style: context.sklText.labelMedium?.copyWith(color: c.verifiedInk),
            ),
            const SizedBox(height: 8),
            _MonoProofField(label: 'Key ID', value: result.keyId),
            const SizedBox(height: 6),
            _MonoProofField(label: 'SHA-256 Digest', value: result.digestHash),
            const SizedBox(height: 6),
            _MonoProofField(label: 'Ed25519 Signature', value: result.signature),
          ],
        ],
      ),
    );
  }
}

class _MetaLine extends StatelessWidget {
  const _MetaLine({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 108,
            child: Text(label, style: context.sklText.bodySmall),
          ),
          Expanded(
            child: Text(value, style: context.sklText.bodyMedium),
          ),
        ],
      ),
    );
  }
}

class _MonoProofField extends StatelessWidget {
  const _MonoProofField({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: c.surfaceSunk,
        borderRadius: SkilientRadii.wellBorder,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: context.sklText.labelSmall),
          const SizedBox(height: 2),
          SelectableText(
            value,
            style: SkilientTypography.mono(fontSize: 11, color: c.ink),
          ),
        ],
      ),
    );
  }
}
