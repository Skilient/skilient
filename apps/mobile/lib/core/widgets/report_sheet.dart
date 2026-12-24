import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/skilient_exception.dart';
import '../providers.dart';
import '../theme/skilient_theme.dart';
import 'feedback_widgets.dart';
import 'skilient_button.dart';
import 'skilient_pill.dart';

/// Shared bottom sheet for submitting safety reports via `trust/SubmitReport`.
class ReportSheet extends ConsumerStatefulWidget {
  const ReportSheet({
    super.key,
    required this.targetType,
    required this.targetId,
    this.contextMessageIds = const [],
  });

  /// `post` | `comment` | `message` | `profile` | `venture` | `society` | `event` | `record_entry`
  final String targetType;
  final String targetId;
  final List<String> contextMessageIds;

  static Future<bool?> show(
    BuildContext context, {
    required String targetType,
    required String targetId,
    List<String> contextMessageIds = const [],
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ReportSheet(
        targetType: targetType,
        targetId: targetId,
        contextMessageIds: contextMessageIds,
      ),
    );
  }

  @override
  ConsumerState<ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends ConsumerState<ReportSheet> {
  static const _reasons = <(String, String)>[
    ('spam', 'Spam'),
    ('harassment', 'Harassment'),
    ('inappropriate', 'Inappropriate'),
    ('misinformation', 'Misinformation'),
    ('impersonation', 'Impersonation'),
    ('other', 'Other'),
  ];

  String _selectedReason = 'spam';
  final _detailController = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _detailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await ref.read(rpcClientProvider).mutate('trust', 'SubmitReport', {
        'targetType': widget.targetType,
        'targetId': widget.targetId,
        'reason': _selectedReason,
        'detail': _detailController.text.trim(),
        if (widget.contextMessageIds.isNotEmpty)
          'messageIds': widget.contextMessageIds,
      });
      if (mounted) Navigator.of(context).pop(true);
    } on SkilientRefusalException catch (err) {
      if (mounted) setState(() => _error = err.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not submit report. Try again.');
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Report content', style: context.sklText.headlineSmall),
          const SizedBox(height: 6),
          Text(
            'Choose what is wrong. Moderators review every report.',
            style: context.sklText.bodyMedium?.copyWith(color: context.skl.muted),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (key, label) in _reasons)
                SkilientPill(
                  label: label,
                  selected: _selectedReason == key,
                  onTap: () => setState(() => _selectedReason = key),
                ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _detailController,
            maxLines: 3,
            maxLength: 500,
            decoration: const InputDecoration(
              hintText: 'Add context for moderators (optional)',
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            RefusalBanner(message: _error!),
          ],
          const SizedBox(height: 14),
          SkilientButton(
            label: 'Submit report',
            variant: SkilientButtonVariant.signal,
            loading: _submitting,
            expand: true,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
