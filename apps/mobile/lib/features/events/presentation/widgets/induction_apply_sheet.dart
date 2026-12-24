import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/skilient_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../data/events_models_ext.dart';
import '../controllers/societies_controller.dart';

/// Bottom sheet to inspect an open induction round, select a role, answer
/// questions, and submit an induction application.
class InductionApplySheet extends ConsumerStatefulWidget {
  const InductionApplySheet({
    super.key,
    required this.societySlug,
    required this.roundId,
    required this.roundTitle,
  });

  final String societySlug;
  final String roundId;
  final String roundTitle;

  @override
  ConsumerState<InductionApplySheet> createState() =>
      _InductionApplySheetState();
}

class _InductionApplySheetState extends ConsumerState<InductionApplySheet> {
  InductionRoundDetail? _round;
  bool _loading = true;
  bool _submitting = false;
  String? _error;
  String? _selectedRoleId;
  final List<TextEditingController> _answerControllers = [];

  @override
  void initState() {
    super.initState();
    _loadRound();
  }

  @override
  void dispose() {
    for (final c in _answerControllers) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _loadRound() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final detail = await ref
          .read(societyDetailProvider(widget.societySlug).notifier)
          .loadInductionRound(widget.roundId);
      for (final c in _answerControllers) {
        c.dispose();
      }
      _answerControllers
        ..clear()
        ..addAll(
          List.generate(detail.questions.length, (_) => TextEditingController()),
        );
      if (mounted) {
        setState(() {
          _round = detail;
          _selectedRoleId = detail.roles.isNotEmpty ? detail.roles.first.id : null;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = formatEventsError(e);
          _loading = false;
        });
      }
    }
  }

  Future<void> _submit() async {
    final round = _round;
    if (round == null || _submitting) return;
    if (_selectedRoleId == null || _selectedRoleId!.isEmpty) {
      setState(() => _error = 'Choose a role to apply for.');
      return;
    }
    final answers = _answerControllers.map((c) => c.text.trim()).toList();
    if (answers.any((a) => a.isEmpty)) {
      setState(() => _error = 'Please answer every application question.');
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    final err = await ref
        .read(societyDetailProvider(widget.societySlug).notifier)
        .applyToInduction(
          roundId: round.id,
          roleId: _selectedRoleId!,
          answers: answers,
        );

    if (!mounted) return;
    if (err != null) {
      setState(() {
        _submitting = false;
        _error = err;
      });
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomInset),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.roundTitle,
                      style: context.sklText.headlineSmall,
                    ),
                  ),
                  IconButton(
                    icon: Icon(SkilientIcons.close, color: c.muted),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (_loading) ...[
                const SkeletonLoader(height: 20),
                const SizedBox(height: 12),
                const SkeletonLoader(height: 64),
                const SizedBox(height: 12),
                const SkeletonLoader(height: 48),
              ] else if (_round == null) ...[
                RefusalBanner(
                  message: _error ?? 'Could not load induction round.',
                  onRetry: _loadRound,
                ),
              ] else ...[
                if (_round!.description.isNotEmpty) ...[
                  Text(
                    _round!.description,
                    style: context.sklText.bodyMedium?.copyWith(color: c.muted),
                  ),
                  const SizedBox(height: 12),
                ],
                Text(
                  'Deadline: ${formatEventDateTime(_round!.deadline)}',
                  style: SkilientTypography.mono(fontSize: 12, color: c.muted),
                ),
                const SizedBox(height: 16),
                if (_round!.hasApplied) ...[
                  SkilientCard(
                    variant: SkilientCardVariant.sunk,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const VerifiedChip(
                              label: 'Application submitted',
                              compact: true,
                            ),
                            const SizedBox(width: 8),
                            SkilientPill(
                              label: formatCategoryLabel(
                                _round!.myApplicationStatus,
                              ),
                            ),
                          ],
                        ),
                        if (_round!.myApplicationNote.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            _round!.myApplicationNote,
                            style: context.sklText.bodySmall?.copyWith(
                              color: c.muted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ] else if (_round!.closed) ...[
                  const EmptyStateView(
                    icon: SkilientIcons.clock,
                    title: 'Induction closed',
                    body: 'This round is no longer accepting applications.',
                  ),
                ] else ...[
                  if (_error != null) ...[
                    RefusalBanner(message: _error!),
                    const SizedBox(height: 12),
                  ],
                  Text(
                    'Select role',
                    style: context.sklText.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _round!.roles.map((role) {
                      final selected = _selectedRoleId == role.id;
                      return SkilientPill(
                        label: '${role.title} (${role.remainingSeats} open)',
                        selected: selected,
                        onTap: () => setState(() => _selectedRoleId = role.id),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  for (var i = 0; i < _round!.questions.length; i++) ...[
                    Text(
                      _round!.questions[i],
                      style: context.sklText.titleSmall,
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      key: ValueKey('induction_answer_$i'),
                      controller: _answerControllers[i],
                      maxLines: 3,
                      minLines: 2,
                      decoration: const InputDecoration(
                        hintText: 'Write your response',
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  SkilientButton(
                    label: 'Submit application',
                    icon: SkilientIcons.check,
                    loading: _submitting,
                    expand: true,
                    onPressed: _submit,
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
