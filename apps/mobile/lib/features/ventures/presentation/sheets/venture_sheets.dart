import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/models/feed_models.dart';
import '../../../../core/network/skilient_exception.dart';
import '../../../../core/providers.dart';
import '../../../../core/theme/skilient_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../data/ventures_models.dart';

// ---------------------------------------------------------------------------
// 1. Apply for Role Sheet
// ---------------------------------------------------------------------------

class ApplyRoleSheet extends StatefulWidget {
  const ApplyRoleSheet({
    super.key,
    required this.ventureTitle,
    required this.openRoles,
    required this.questions,
    this.initialRoleId,
    required this.onSubmit,
  });

  final String ventureTitle;
  final List<VentureRoleItem> openRoles;
  final List<VentureQuestionItem> questions;
  final String? initialRoleId;
  final Future<String?> Function({
    required String roleId,
    required String message,
    required List<String> answers,
  }) onSubmit;

  static Future<bool?> show(
    BuildContext context, {
    required String ventureTitle,
    required List<VentureRoleItem> openRoles,
    required List<VentureQuestionItem> questions,
    String? initialRoleId,
    required Future<String?> Function({
      required String roleId,
      required String message,
      required List<String> answers,
    }) onSubmit,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ApplyRoleSheet(
        ventureTitle: ventureTitle,
        openRoles: openRoles,
        questions: questions,
        initialRoleId: initialRoleId,
        onSubmit: onSubmit,
      ),
    );
  }

  @override
  State<ApplyRoleSheet> createState() => _ApplyRoleSheetState();
}

class _ApplyRoleSheetState extends State<ApplyRoleSheet> {
  late String _selectedRoleId;
  final _messageController = TextEditingController();
  late final List<TextEditingController> _answerControllers;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _selectedRoleId = widget.initialRoleId ??
        (widget.openRoles.isNotEmpty ? widget.openRoles.first.id : '');
    _answerControllers = List.generate(
      widget.questions.length,
      (_) => TextEditingController(),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    for (final c in _answerControllers) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    final msg = _messageController.text.trim();
    if (msg.isEmpty) {
      setState(() => _error = 'Write a short pitch note explaining how you can help.');
      return;
    }
    final answers = _answerControllers.map((c) => c.text.trim()).toList();
    if (answers.any((a) => a.isEmpty)) {
      setState(() => _error = 'Answer every applicant question before submitting.');
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });
    final err = await widget.onSubmit(
      roleId: _selectedRoleId,
      message: msg,
      answers: answers,
    );
    if (!mounted) return;
    if (err != null) {
      setState(() {
        _submitting = false;
        _error = err;
      });
    } else {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Apply to join', style: context.sklText.headlineSmall),
            const SizedBox(height: 4),
            Text(
              widget.ventureTitle,
              style: context.sklText.bodyMedium?.copyWith(color: c.muted),
            ),
            if (widget.openRoles.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text('Role', style: context.sklText.labelLarge),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final role in widget.openRoles)
                    SkilientPill(
                      label: '${role.title} (${role.openSlots} open)',
                      selected: _selectedRoleId == role.id,
                      onTap: () => setState(() => _selectedRoleId = role.id),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            TextField(
              controller: _messageController,
              maxLines: 4,
              maxLength: 1000,
              decoration: const InputDecoration(
                labelText: 'Pitch note',
                hintText: 'Share relevant work, skills, and what you want to build.',
              ),
            ),
            for (var i = 0; i < widget.questions.length; i++) ...[
              const SizedBox(height: 12),
              Text(
                '${i + 1}. ${widget.questions[i].body}',
                style: context.sklText.labelLarge,
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _answerControllers[i],
                maxLines: 2,
                maxLength: 500,
                decoration: const InputDecoration(
                  hintText: 'Your answer',
                ),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              RefusalBanner(message: _error!),
            ],
            const SizedBox(height: 16),
            SkilientButton(
              label: 'Submit application',
              loading: _submitting,
              expand: true,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 2. Endorse Teammate Sheet
// ---------------------------------------------------------------------------

class EndorseTeammateSheet extends StatefulWidget {
  const EndorseTeammateSheet({
    super.key,
    required this.options,
    this.initialTeammateId,
    required this.onSubmit,
  });

  final EndorseOptionsData options;
  final String? initialTeammateId;
  final Future<String?> Function({
    required String endorseeId,
    required List<({String skillId, String evidenceId})> items,
    required String note,
  }) onSubmit;

  static Future<bool?> show(
    BuildContext context, {
    required EndorseOptionsData options,
    String? initialTeammateId,
    required Future<String?> Function({
      required String endorseeId,
      required List<({String skillId, String evidenceId})> items,
      required String note,
    }) onSubmit,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => EndorseTeammateSheet(
        options: options,
        initialTeammateId: initialTeammateId,
        onSubmit: onSubmit,
      ),
    );
  }

  @override
  State<EndorseTeammateSheet> createState() => _EndorseTeammateSheetState();
}

class _EndorseTeammateSheetState extends State<EndorseTeammateSheet> {
  late int _selectedIndex;
  final Set<String> _pickedSkills = {};
  final Map<String, String> _evidenceBySkill = {};
  final _noteController = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final idx = widget.initialTeammateId != null
        ? widget.options.teammates
            .indexWhere((t) => t.userId == widget.initialTeammateId)
        : 0;
    _selectedIndex = idx >= 0 ? idx : 0;
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  EndorseTeammateOption? get _current =>
      widget.options.teammates.isNotEmpty
          ? widget.options.teammates[_selectedIndex]
          : null;

  int get _remainingRoom {
    final mate = _current;
    if (mate == null) return 0;
    final perMate =
        VentureLabels.maxEndorsementsPerTeammate - mate.given.length;
    final cap = perMate < widget.options.monthLeft
        ? perMate
        : widget.options.monthLeft;
    return cap < 0 ? 0 : cap;
  }

  void _selectTeammate(int index) {
    setState(() {
      _selectedIndex = index;
      _pickedSkills.clear();
      _evidenceBySkill.clear();
      _error = null;
    });
  }

  void _toggleSkill(String skillId) {
    setState(() {
      _error = null;
      if (_pickedSkills.contains(skillId)) {
        _pickedSkills.remove(skillId);
        _evidenceBySkill.remove(skillId);
      } else if (_pickedSkills.length < _remainingRoom) {
        _pickedSkills.add(skillId);
      }
    });
  }

  Future<void> _submit() async {
    final mate = _current;
    if (mate == null) return;
    if (_pickedSkills.isEmpty) {
      setState(() => _error = 'Select at least one skill to endorse.');
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    final items = _pickedSkills
        .map(
          (sid) => (
            skillId: sid,
            evidenceId: _evidenceBySkill[sid] ?? '',
          ),
        )
        .toList();

    final err = await widget.onSubmit(
      endorseeId: mate.userId,
      items: items,
      note: _noteController.text.trim(),
    );
    if (!mounted) return;
    if (err != null) {
      setState(() {
        _submitting = false;
        _error = err;
      });
    } else {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final mate = _current;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Endorse teammate', style: context.sklText.headlineSmall),
            const SizedBox(height: 4),
            Text(
              'Vouch for skills you saw them apply on this venture. Endorsements are permanent.',
              style: context.sklText.bodyMedium?.copyWith(color: c.muted),
            ),
            if (mate == null) ...[
              const SizedBox(height: 16),
              Text(
                'No teammates are eligible for endorsement right now.',
                style: context.sklText.bodyMedium?.copyWith(color: c.muted),
              ),
            ] else ...[
              if (widget.options.teammates.length > 1) ...[
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var i = 0; i < widget.options.teammates.length; i++)
                      SkilientPill(
                        label: widget.options.teammates[i].name,
                        selected: i == _selectedIndex,
                        onTap: () => _selectTeammate(i),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 14),
              Row(
                children: [
                  SkilientAvatar(
                    name: mate.name,
                    imageUrl: mate.avatarUrl,
                    size: 40,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(mate.name, style: context.sklText.titleMedium),
                        Text(
                          _remainingRoom > 0
                              ? 'Choose up to $_remainingRoom skills · ${widget.options.monthLeft} left this month'
                              : 'Endorsement limit reached for this teammate or month.',
                          style:
                              context.sklText.bodySmall?.copyWith(color: c.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (mate.skills.isEmpty)
                Text(
                  'No endorsable skills found for this teammate on this venture.',
                  style: context.sklText.bodyMedium?.copyWith(color: c.muted),
                )
              else
                Column(
                  children: [
                    for (final skill in mate.skills)
                      _buildSkillRow(context, mate, skill),
                  ],
                ),
              if (_pickedSkills.isNotEmpty) ...[
                const SizedBox(height: 14),
                for (final sid in _pickedSkills)
                  _buildEvidenceSelector(context, mate, sid),
                const SizedBox(height: 12),
                TextField(
                  controller: _noteController,
                  maxLines: 3,
                  maxLength: VentureLabels.maxEndorsementNoteLength,
                  decoration: const InputDecoration(
                    labelText: 'Proof note (optional)',
                    hintText: 'Briefly describe what they built or solved.',
                  ),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 10),
                RefusalBanner(message: _error!),
              ],
              const SizedBox(height: 14),
              SkilientButton(
                label: 'Send endorsement',
                loading: _submitting,
                expand: true,
                onPressed: _pickedSkills.isNotEmpty ? _submit : null,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSkillRow(
    BuildContext context,
    EndorseTeammateOption mate,
    EndorseSkillOption skill,
  ) {
    final already = mate.given.contains(skill.id);
    final selected = already || _pickedSkills.contains(skill.id);
    final disabled = already || (!selected && _pickedSkills.length >= _remainingRoom);

    return CheckboxListTile(
      value: selected,
      onChanged: disabled ? null : (_) => _toggleSkill(skill.id),
      contentPadding: EdgeInsets.zero,
      dense: true,
      title: Row(
        children: [
          Expanded(
            child: Text(skill.name, style: context.sklText.bodyMedium),
          ),
          if (already)
            const VerifiedChip(label: 'Endorsed', compact: true),
        ],
      ),
      subtitle: !already && !skill.fromVenture
          ? Text(
              'From their work',
              style: context.sklText.bodySmall?.copyWith(
                color: context.skl.muted,
              ),
            )
          : null,
    );
  }

  Widget _buildEvidenceSelector(
    BuildContext context,
    EndorseTeammateOption mate,
    String skillId,
  ) {
    final matching =
        mate.evidence.where((e) => e.skills.contains(skillId)).toList();
    if (matching.isEmpty) return const SizedBox.shrink();
    final skillName = mate.skills
        .firstWhere(
          (s) => s.id == skillId,
          orElse: () => EndorseSkillOption(id: skillId, name: skillId),
        )
        .name;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: DropdownButtonFormField<String>(
        initialValue: _evidenceBySkill[skillId] ?? '',
        isExpanded: true,
        decoration: InputDecoration(
          labelText: 'Link work for $skillName (optional)',
        ),
        items: [
          const DropdownMenuItem(value: '', child: Text('No specific entry')),
          for (final ev in matching)
            DropdownMenuItem(
              value: ev.id,
              child: Text(
                ev.description,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
        onChanged: (val) =>
            setState(() => _evidenceBySkill[skillId] = val ?? ''),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 3. Log or Correct Contribution Sheet
// ---------------------------------------------------------------------------

class LogContributionSheet extends StatefulWidget {
  const LogContributionSheet({
    super.key,
    required this.ventureSkills,
    this.correcting,
    required this.onSubmit,
  });

  final List<SkillOption> ventureSkills;
  final ContributionEntry? correcting;
  final Future<String?> Function({
    required String kind,
    required String description,
    required String evidenceUrl,
    required double hours,
    required List<String> skillIds,
  }) onSubmit;

  static Future<bool?> show(
    BuildContext context, {
    required List<SkillOption> ventureSkills,
    ContributionEntry? correcting,
    required Future<String?> Function({
      required String kind,
      required String description,
      required String evidenceUrl,
      required double hours,
      required List<String> skillIds,
    }) onSubmit,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => LogContributionSheet(
        ventureSkills: ventureSkills,
        correcting: correcting,
        onSubmit: onSubmit,
      ),
    );
  }

  @override
  State<LogContributionSheet> createState() => _LogContributionSheetState();
}

class _LogContributionSheetState extends State<LogContributionSheet> {
  late String _kind;
  late final TextEditingController _descriptionController;
  late final TextEditingController _evidenceUrlController;
  late final TextEditingController _hoursController;
  late final Set<String> _selectedSkills;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final existing = widget.correcting;
    _kind = existing?.kind ?? 'code';
    _descriptionController =
        TextEditingController(text: existing?.description ?? '');
    _evidenceUrlController =
        TextEditingController(text: existing?.evidenceUrl ?? '');
    _hoursController = TextEditingController(
      text: (existing != null && existing.hours > 0)
          ? existing.hours.toString()
          : '',
    );
    _selectedSkills = {...(existing?.skillIds ?? const <String>[])};
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _evidenceUrlController.dispose();
    _hoursController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final description = _descriptionController.text.trim();
    final evidenceUrl = _evidenceUrlController.text.trim();
    final rawHours = _hoursController.text.trim();

    if (description.isEmpty) {
      setState(() => _error = 'Describe what you built or completed.');
      return;
    }
    if (evidenceUrl.isNotEmpty &&
        !evidenceUrl.startsWith('https://') &&
        !evidenceUrl.startsWith('http://')) {
      setState(() => _error = 'Use a full link starting with https://.');
      return;
    }

    double hours = 0;
    if (rawHours.isNotEmpty) {
      final parsed = double.tryParse(rawHours);
      if (parsed == null || parsed <= 0 || parsed > 100) {
        setState(() => _error = 'Enter hours between 0.25 and 100.');
        return;
      }
      hours = parsed;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    final err = await widget.onSubmit(
      kind: _kind,
      description: description,
      evidenceUrl: evidenceUrl,
      hours: hours,
      skillIds: _selectedSkills.toList(),
    );
    if (!mounted) return;
    if (err != null) {
      setState(() {
        _submitting = false;
        _error = err;
      });
    } else {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final isEdit = widget.correcting != null;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isEdit ? 'Correct contribution' : 'Log contribution',
              style: context.sklText.headlineSmall,
            ),
            const SizedBox(height: 4),
            Text(
              'Teammates confirm your entry to mark it peer-verified.',
              style: context.sklText.bodyMedium?.copyWith(color: c.muted),
            ),
            const SizedBox(height: 16),
            Text('Work type', style: context.sklText.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final k in VentureLabels.allContributionKinds)
                  SkilientPill(
                    label: VentureLabels.contributionKindLabel(k),
                    selected: _kind == k,
                    onTap: () => setState(() => _kind = k),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _descriptionController,
              maxLines: 3,
              maxLength: 500,
              decoration: const InputDecoration(
                labelText: 'Contribution summary',
                hintText: 'What did you ship, design, or research?',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _evidenceUrlController,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'GitHub commit, PR, or proof URL (optional)',
                hintText: 'https://github.com/org/repo/pull/42',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _hoursController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Hours spent (optional)',
                hintText: 'e.g. 4.5',
              ),
            ),
            if (widget.ventureSkills.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                'Skills applied (up to ${VentureLabels.maxContributionSkills})',
                style: context.sklText.labelLarge,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final skill in widget.ventureSkills)
                    SkilientPill(
                      label: skill.name,
                      selected: _selectedSkills.contains(skill.id),
                      onTap: () {
                        setState(() {
                          if (_selectedSkills.contains(skill.id)) {
                            _selectedSkills.remove(skill.id);
                          } else if (_selectedSkills.length <
                              VentureLabels.maxContributionSkills) {
                            _selectedSkills.add(skill.id);
                          }
                        });
                      },
                    ),
                ],
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              RefusalBanner(message: _error!),
            ],
            const SizedBox(height: 16),
            SkilientButton(
              label: isEdit ? 'Save correction' : 'Log contribution',
              loading: _submitting,
              expand: true,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 4. Dispute Contribution Sheet
// ---------------------------------------------------------------------------

class DisputeContributionSheet extends StatefulWidget {
  const DisputeContributionSheet({
    super.key,
    required this.authorName,
    required this.onSubmit,
  });

  final String authorName;
  final Future<String?> Function(String reason) onSubmit;

  static Future<bool?> show(
    BuildContext context, {
    required String authorName,
    required Future<String?> Function(String reason) onSubmit,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => DisputeContributionSheet(
        authorName: authorName,
        onSubmit: onSubmit,
      ),
    );
  }

  @override
  State<DisputeContributionSheet> createState() =>
      _DisputeContributionSheetState();
}

class _DisputeContributionSheetState extends State<DisputeContributionSheet> {
  final _reasonController = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final reason = _reasonController.text.trim();
    if (reason.length < 5) {
      setState(() => _error = 'Explain briefly why this entry is inaccurate.');
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    final err = await widget.onSubmit(reason);
    if (!mounted) return;
    if (err != null) {
      setState(() {
        _submitting = false;
        _error = err;
      });
    } else {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Dispute contribution', style: context.sklText.headlineSmall),
            const SizedBox(height: 6),
            Text(
              'Flag ${widget.authorName}\'s contribution for Trust review if it does not reflect real work.',
              style: context.sklText.bodyMedium
                  ?.copyWith(color: context.skl.muted),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _reasonController,
              maxLines: 3,
              maxLength: 400,
              decoration: const InputDecoration(
                labelText: 'Reason for dispute',
                hintText: 'Provide clear context for moderators.',
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              RefusalBanner(message: _error!),
            ],
            const SizedBox(height: 14),
            SkilientButton(
              label: 'Submit dispute',
              variant: SkilientButtonVariant.signal,
              loading: _submitting,
              expand: true,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 5. Add Deliverable Sheet
// ---------------------------------------------------------------------------

class AddDeliverableSheet extends StatefulWidget {
  const AddDeliverableSheet({super.key, required this.onSubmit});

  final Future<String?> Function({required String label, required String url})
      onSubmit;

  static Future<bool?> show(
    BuildContext context, {
    required Future<String?> Function({
      required String label,
      required String url,
    }) onSubmit,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => AddDeliverableSheet(onSubmit: onSubmit),
    );
  }

  @override
  State<AddDeliverableSheet> createState() => _AddDeliverableSheetState();
}

class _AddDeliverableSheetState extends State<AddDeliverableSheet> {
  final _labelController = TextEditingController();
  final _urlController = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _labelController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final label = _labelController.text.trim();
    final url = _urlController.text.trim();
    if (label.length < 2) {
      setState(() => _error = 'Name the deliverable (at least 2 characters).');
      return;
    }
    if (!url.startsWith('https://')) {
      setState(() => _error = 'Use a full https:// proof link.');
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    final err = await widget.onSubmit(label: label, url: url);
    if (!mounted) return;
    if (err != null) {
      setState(() {
        _submitting = false;
        _error = err;
      });
    } else {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Add deliverable', style: context.sklText.headlineSmall),
            const SizedBox(height: 6),
            Text(
              'Link a live demo, repository release, Figma prototype, or paper.',
              style: context.sklText.bodyMedium
                  ?.copyWith(color: context.skl.muted),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _labelController,
              maxLength: 80,
              decoration: const InputDecoration(
                labelText: 'Deliverable title',
                hintText: 'e.g. Android v1 release',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _urlController,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'Proof URL',
                hintText: 'https://github.com/team/app/releases/tag/v1.0',
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              RefusalBanner(message: _error!),
            ],
            const SizedBox(height: 14),
            SkilientButton(
              label: 'Save deliverable',
              loading: _submitting,
              expand: true,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 6. Post Update Sheet (with optional WebP photo upload)
// ---------------------------------------------------------------------------

class PostUpdateSheet extends ConsumerStatefulWidget {
  const PostUpdateSheet({super.key, required this.onSubmit});

  final Future<String?> Function({
    required String body,
    required List<MediaItem> media,
  }) onSubmit;

  static Future<bool?> show(
    BuildContext context, {
    required Future<String?> Function({
      required String body,
      required List<MediaItem> media,
    }) onSubmit,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => PostUpdateSheet(onSubmit: onSubmit),
    );
  }

  @override
  ConsumerState<PostUpdateSheet> createState() => _PostUpdateSheetState();
}

class _PostUpdateSheetState extends ConsumerState<PostUpdateSheet> {
  final _bodyController = TextEditingController();
  final List<MediaItem> _uploadedMedia = [];
  bool _uploadingImage = false;
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _pickAndUploadPhoto() async {
    if (_uploadedMedia.length >= 4) return;
    setState(() {
      _uploadingImage = true;
      _error = null;
    });
    try {
      final picker = ImagePicker();
      final file = await picker.pickImage(source: ImageSource.gallery);
      if (file == null) {
        if (mounted) setState(() => _uploadingImage = false);
        return;
      }
      final bytes = await file.readAsBytes();
      final userId = ref.read(sessionProvider).shell?.me.userId ?? '';
      final uploader = ref.read(mediaUploaderProvider);
      final uploaded = await uploader.uploadImage(
        bucket: 'post-media',
        bytes: bytes,
        folder: userId.isNotEmpty ? userId : 'updates',
      );
      if (mounted) {
        setState(() {
          _uploadedMedia.add(
            MediaItem(
              path: uploaded.path,
              width: uploaded.width,
              height: uploaded.height,
            ),
          );
          _uploadingImage = false;
        });
      }
    } on SkilientRefusalException catch (err) {
      if (mounted) {
        setState(() {
          _uploadingImage = false;
          _error = err.message;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _uploadingImage = false;
          _error = 'Could not upload photo. Try again.';
        });
      }
    }
  }

  Future<void> _submit() async {
    final body = _bodyController.text.trim();
    if (body.isEmpty) {
      setState(() => _error = 'Write a progress update before posting.');
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    final err = await widget.onSubmit(
      body: body,
      media: List<MediaItem>.from(_uploadedMedia),
    );
    if (!mounted) return;
    if (err != null) {
      setState(() {
        _submitting = false;
        _error = err;
      });
    } else {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Post progress update', style: context.sklText.headlineSmall),
            const SizedBox(height: 6),
            Text(
              'Share milestones and shipping notes with teammates and followers.',
              style: context.sklText.bodyMedium
                  ?.copyWith(color: context.skl.muted),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _bodyController,
              maxLines: 4,
              maxLength: 2000,
              decoration: const InputDecoration(
                labelText: 'Update',
                hintText: 'What changed since your last update?',
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                SkilientButton(
                  label: _uploadedMedia.isEmpty
                      ? 'Add photo'
                      : 'Photos (${_uploadedMedia.length}/4)',
                  icon: SkilientIcons.upload,
                  variant: SkilientButtonVariant.secondary,
                  size: SkilientButtonSize.compact,
                  loading: _uploadingImage,
                  onPressed:
                      _uploadedMedia.length < 4 ? _pickAndUploadPhoto : null,
                ),
                if (_uploadedMedia.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () => setState(() => _uploadedMedia.clear()),
                    child: const Text('Clear photos'),
                  ),
                ],
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              RefusalBanner(message: _error!),
            ],
            const SizedBox(height: 14),
            SkilientButton(
              label: 'Post update',
              loading: _submitting,
              expand: true,
              onPressed: _uploadingImage ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 7. Save Open Role Sheet (Add or Edit)
// ---------------------------------------------------------------------------

class SaveRoleSheet extends StatefulWidget {
  const SaveRoleSheet({
    super.key,
    required this.availableSkills,
    this.existing,
    required this.onSubmit,
  });

  final List<SkillOption> availableSkills;
  final VentureRoleItem? existing;
  final Future<String?> Function({
    required String roleId,
    required String title,
    required List<String> skillIds,
    required int slots,
  }) onSubmit;

  static Future<bool?> show(
    BuildContext context, {
    required List<SkillOption> availableSkills,
    VentureRoleItem? existing,
    required Future<String?> Function({
      required String roleId,
      required String title,
      required List<String> skillIds,
      required int slots,
    }) onSubmit,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => SaveRoleSheet(
        availableSkills: availableSkills,
        existing: existing,
        onSubmit: onSubmit,
      ),
    );
  }

  @override
  State<SaveRoleSheet> createState() => _SaveRoleSheetState();
}

class _SaveRoleSheetState extends State<SaveRoleSheet> {
  late final TextEditingController _titleController;
  late int _slots;
  late final Set<String> _skillIds;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _titleController =
        TextEditingController(text: widget.existing?.title ?? '');
    _slots = (widget.existing?.slots ?? 1).clamp(1, 5);
    _skillIds = {...(widget.existing?.skillIds ?? const <String>[])};
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    if (title.length < 2) {
      setState(() => _error = 'Name the role (2 to 60 characters).');
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    final err = await widget.onSubmit(
      roleId: widget.existing?.id ?? '',
      title: title,
      skillIds: _skillIds.toList(),
      slots: _slots,
    );
    if (!mounted) return;
    if (err != null) {
      setState(() {
        _submitting = false;
        _error = err;
      });
    } else {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.existing == null ? 'Add open role' : 'Edit open role',
              style: context.sklText.headlineSmall,
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _titleController,
              maxLength: 60,
              decoration: const InputDecoration(
                labelText: 'Role title',
                hintText: 'e.g. Flutter engineer, UI designer',
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text('Open seats', style: context.sklText.labelLarge),
                const Spacer(),
                IconButton(
                  onPressed: _slots > 1 ? () => setState(() => _slots--) : null,
                  icon: const Icon(Icons.remove_circle_outline_rounded),
                ),
                Text('$_slots', style: context.sklText.titleMedium),
                IconButton(
                  onPressed: _slots < 5 ? () => setState(() => _slots++) : null,
                  icon: const Icon(Icons.add_circle_outline_rounded),
                ),
              ],
            ),
            if (widget.availableSkills.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text('Required skills (up to 5)', style: context.sklText.labelLarge),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final skill in widget.availableSkills.take(24))
                    SkilientPill(
                      label: skill.name,
                      selected: _skillIds.contains(skill.id),
                      onTap: () {
                        setState(() {
                          if (_skillIds.contains(skill.id)) {
                            _skillIds.remove(skill.id);
                          } else if (_skillIds.length < 5) {
                            _skillIds.add(skill.id);
                          }
                        });
                      },
                    ),
                ],
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 10),
              RefusalBanner(message: _error!),
            ],
            const SizedBox(height: 16),
            SkilientButton(
              label: widget.existing == null ? 'Add role' : 'Save role',
              loading: _submitting,
              expand: true,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 8. Invite Classmate Sheet
// ---------------------------------------------------------------------------

class InviteClassmateSheet extends StatefulWidget {
  const InviteClassmateSheet({super.key, required this.onSubmit});

  final Future<String?> Function(String username) onSubmit;

  static Future<bool?> show(
    BuildContext context, {
    required Future<String?> Function(String username) onSubmit,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => InviteClassmateSheet(onSubmit: onSubmit),
    );
  }

  @override
  State<InviteClassmateSheet> createState() => _InviteClassmateSheetState();
}

class _InviteClassmateSheetState extends State<InviteClassmateSheet> {
  final _usernameController = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final raw = _usernameController.text.trim();
    final clean = raw.replaceFirst(RegExp(r'^@'), '').toLowerCase();
    if (!RegExp(r'^[a-z0-9_]{3,30}$').hasMatch(clean)) {
      setState(() => _error = 'Enter a valid Skilient username.');
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    final err = await widget.onSubmit(clean);
    if (!mounted) return;
    if (err != null) {
      setState(() {
        _submitting = false;
        _error = err;
      });
    } else {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Invite classmate', style: context.sklText.headlineSmall),
            const SizedBox(height: 6),
            Text(
              'They will receive an invitation in Requests and join as soon as they accept.',
              style: context.sklText.bodyMedium
                  ?.copyWith(color: context.skl.muted),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _usernameController,
              decoration: const InputDecoration(
                labelText: 'Username',
                hintText: 'e.g. ayesha_khan',
                prefixText: '@',
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              RefusalBanner(message: _error!),
            ],
            const SizedBox(height: 14),
            SkilientButton(
              label: 'Send invite',
              loading: _submitting,
              expand: true,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
