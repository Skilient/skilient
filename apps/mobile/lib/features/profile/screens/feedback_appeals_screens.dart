import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/skilient_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../controllers/profile_controllers.dart';
import '../data/profile_models.dart';

// ---------------------------------------------------------------------------
// Feedback Screen (/feedback)
// ---------------------------------------------------------------------------

class FeedbackScreen extends ConsumerStatefulWidget {
  const FeedbackScreen({super.key});

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  static const _types = <(String, String)>[
    ('bug', 'Bug'),
    ('idea', 'Idea'),
    ('confusing', 'Confusing'),
    ('praise', 'Praise'),
  ];

  String _selectedType = 'bug';
  final _bodyCtrl = TextEditingController();
  Uint8List? _screenshotBytes;
  String? _screenshotName;

  @override
  void dispose() {
    _bodyCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickScreenshot() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (mounted) {
      setState(() {
        _screenshotBytes = bytes;
        _screenshotName = file.name;
      });
    }
  }

  Future<void> _submit() async {
    final text = _bodyCtrl.text.trim();
    if (text.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter at least 3 characters.')),
      );
      return;
    }
    final ok = await ref.read(feedbackControllerProvider.notifier).submit(
          type: _selectedType,
          body: text,
          screenshotBytes: _screenshotBytes,
        );
    if (ok && mounted) {
      _bodyCtrl.clear();
      setState(() {
        _screenshotBytes = null;
        _screenshotName = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Feedback received. Thank you.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final state = ref.watch(feedbackControllerProvider);
    final controller = ref.read(feedbackControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Feedback')),
      body: RefreshIndicator(
        onRefresh: controller.load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
          children: [
            if (state.error != null) ...[
              RefusalBanner(message: state.error!),
              const SizedBox(height: 12),
            ],
            SkilientCard(
              variant: SkilientCardVariant.elevated,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Send feedback', style: context.sklText.titleMedium),
                  const SizedBox(height: 6),
                  Text(
                    'Tell us what broke, what felt confusing, or what would help your campus.',
                    style: context.sklText.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (key, label) in _types)
                        SkilientPill(
                          label: label,
                          selected: _selectedType == key,
                          onTap: () => setState(() => _selectedType = key),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _bodyCtrl,
                    maxLines: 4,
                    maxLength: 2000,
                    decoration: const InputDecoration(
                      hintText: 'Describe your feedback clearly',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      SkilientButton(
                        label: _screenshotName != null
                            ? 'Attached: $_screenshotName'
                            : 'Attach screenshot',
                        variant: SkilientButtonVariant.secondary,
                        size: SkilientButtonSize.compact,
                        icon: Icons.photo_outlined,
                        onPressed: state.submitting ? null : _pickScreenshot,
                      ),
                      if (_screenshotBytes != null) ...[
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(SkilientIcons.close, size: 18),
                          onPressed: () => setState(() {
                            _screenshotBytes = null;
                            _screenshotName = null;
                          }),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),
                  SkilientButton(
                    label: 'Submit feedback',
                    loading: state.submitting,
                    expand: true,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Text(
              'Your Past Feedback (${state.items.length})',
              style: context.sklText.titleMedium,
            ),
            const SizedBox(height: 10),
            if (state.loading && state.items.isEmpty) ...[
              const SkeletonLoader(height: 84),
              const SizedBox(height: 10),
              const SkeletonLoader(height: 84),
            ] else if (state.items.isEmpty)
              SkilientCard(
                variant: SkilientCardVariant.subtle,
                child: Text(
                  'Submissions you send appear here along with status updates and replies.',
                  style: context.sklText.bodySmall,
                ),
              )
            else
              for (final item in state.items) ...[
                SkilientCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          SkilientPill(label: item.type.toUpperCase()),
                          const SizedBox(width: 8),
                          SkilientPill(
                            label: item.status.replaceAll('_', ' '),
                            selected: item.status == 'shipped',
                          ),
                          const Spacer(),
                          Text(
                            formatCompactDate(item.createdAt),
                            style: context.sklText.bodySmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(item.body, style: context.sklText.bodyMedium),
                      if (item.staffReply.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: c.surfaceSunk,
                            borderRadius: SkilientRadii.wellBorder,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Skilient reply',
                                style: context.sklText.labelSmall,
                              ),
                              const SizedBox(height: 3),
                              Text(item.staffReply,
                                  style: context.sklText.bodySmall),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Trust Appeals Screen (/appeals)
// ---------------------------------------------------------------------------

class AppealsScreen extends ConsumerWidget {
  const AppealsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.skl;
    final state = ref.watch(appealsControllerProvider);
    final controller = ref.read(appealsControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Appeals')),
      body: RefreshIndicator(
        onRefresh: controller.load,
        child: _buildBody(context, state, controller, c),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AppealsState state,
    AppealsController controller,
    SkilientColors c,
  ) {
    if (state.loading && state.data == null) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          SkeletonLoader(height: 100, radius: SkilientRadii.card),
          SizedBox(height: 12),
          SkeletonLoader(height: 100, radius: SkilientRadii.card),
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

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
      children: [
        if (state.error != null) ...[
          RefusalBanner(message: state.error!),
          const SizedBox(height: 12),
        ],

        if (data.restriction != null) ...[
          SkilientCard(
            borderColor: c.errorInk.withValues(alpha: 0.45),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Active account restriction: ${data.restriction!.kind}',
                  style:
                      context.sklText.titleMedium?.copyWith(color: c.errorInk),
                ),
                if (data.restriction!.reason.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(data.restriction!.reason,
                      style: context.sklText.bodyMedium),
                ],
                if (data.restriction!.until.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Until ${formatCompactDate(data.restriction!.until)}',
                    style: context.sklText.bodySmall,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],

        Text(
          'Decisions You Can Appeal (${data.appealable.length})',
          style: context.sklText.titleMedium,
        ),
        const SizedBox(height: 10),
        if (data.appealable.isEmpty)
          SkilientCard(
            variant: SkilientCardVariant.subtle,
            child: Text(
              'You have no open decisions eligible for appeal right now.',
              style: context.sklText.bodySmall,
            ),
          )
        else
          for (final item in data.appealable) ...[
            SkilientCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SkilientPill(label: item.type.replaceAll('_', ' ')),
                      const Spacer(),
                      Text(
                        'Deadline ${formatCompactDate(item.deadline)}',
                        style: context.sklText.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(item.summaryLine, style: context.sklText.bodyMedium),
                  const SizedBox(height: 12),
                  SkilientButton(
                    label: 'Submit appeal',
                    size: SkilientButtonSize.compact,
                    onPressed: state.submitting
                        ? null
                        : () => _openSubmitAppealSheet(
                              context,
                              controller,
                              item,
                            ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],

        const SizedBox(height: 18),
        Text(
          'Submitted Appeals (${data.appeals.length})',
          style: context.sklText.titleMedium,
        ),
        const SizedBox(height: 10),
        if (data.appeals.isEmpty)
          SkilientCard(
            variant: SkilientCardVariant.subtle,
            child: Text(
              'No appeals submitted.',
              style: context.sklText.bodySmall,
            ),
          )
        else
          for (final appeal in data.appeals) ...[
            SkilientCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SkilientPill(label: appeal.type.replaceAll('_', ' ')),
                      const SizedBox(width: 8),
                      SkilientPill(
                        label: appeal.status,
                        selected: appeal.status == 'overturned',
                      ),
                      const Spacer(),
                      Text(
                        formatCompactDate(appeal.createdAt),
                        style: context.sklText.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(appeal.body, style: context.sklText.bodyMedium),
                  if (appeal.decisionReason.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Decision note: ${appeal.decisionReason}',
                      style: context.sklText.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
      ],
    );
  }

  Future<void> _openSubmitAppealSheet(
    BuildContext context,
    AppealsController controller,
    AppealableDecision decision,
  ) async {
    final submitted = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _SubmitAppealSheet(
        controller: controller,
        decision: decision,
      ),
    );
    if (submitted == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Appeal submitted.')),
      );
    }
  }
}

class _SubmitAppealSheet extends StatefulWidget {
  const _SubmitAppealSheet({
    required this.controller,
    required this.decision,
  });

  final AppealsController controller;
  final AppealableDecision decision;

  @override
  State<_SubmitAppealSheet> createState() => _SubmitAppealSheetState();
}

class _SubmitAppealSheetState extends State<_SubmitAppealSheet> {
  final _bodyCtrl = TextEditingController();
  bool _submitting = false;
  String? _localError;

  @override
  void dispose() {
    _bodyCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_bodyCtrl.text.trim().length < 10) {
      setState(() => _localError = 'Enter at least 10 characters.');
      return;
    }
    setState(() {
      _submitting = true;
      _localError = null;
    });
    final ok = await widget.controller.submitAppeal(
      decisionType: widget.decision.type,
      decisionId: widget.decision.id,
      body: _bodyCtrl.text,
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (ok) {
      Navigator.of(context).pop(true);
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
          Text('Submit appeal', style: context.sklText.headlineSmall),
          const SizedBox(height: 6),
          Text(
            'A different reviewer will examine your appeal. Include clear context (at least 10 characters).',
            style: context.sklText.bodySmall,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _bodyCtrl,
            maxLines: 4,
            maxLength: 2000,
            decoration: const InputDecoration(
              hintText: 'Explain why this decision should be reconsidered',
            ),
          ),
          if (_localError != null) ...[
            const SizedBox(height: 8),
            RefusalBanner(message: _localError!),
          ],
          const SizedBox(height: 14),
          SkilientButton(
            label: 'Send appeal',
            loading: _submitting,
            expand: true,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
