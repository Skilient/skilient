import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/models/openings_models.dart';
import '../../../../core/theme/skilient_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../data/ventures_models.dart';
import '../../data/ventures_repository.dart';
import '../controllers/ventures_controllers.dart';

/// Create Venture screen (`/ventures/new`).
/// Supports starting from scratch or pre-populated from a Project Idea via
/// `ideaId` query param or `state.extra`.
class CreateVentureScreen extends ConsumerStatefulWidget {
  const CreateVentureScreen({
    super.key,
    this.initialType = 'project',
    this.ideaId,
    this.extra,
  });

  final String initialType;
  final String? ideaId;
  final Object? extra;

  @override
  ConsumerState<CreateVentureScreen> createState() =>
      _CreateVentureScreenState();
}

class _CreateVentureScreenState extends ConsumerState<CreateVentureScreen> {
  final _titleController = TextEditingController();
  final _summaryController = TextEditingController();
  final _repoUrlController = TextEditingController();
  final _pitchUrlController = TextEditingController();
  final _affiliationController = TextEditingController();
  final _roleTitleController = TextEditingController();
  final _questionController = TextEditingController();

  late String _type;
  String _visibility = 'public';
  String _stage = 'idea';
  int _teamSize = 4;
  String _selectedRepoId = '';
  String _ideaId = '';
  IdeaPrefillData? _ideaPrefill;

  final Set<String> _selectedSkillIds = {};
  final Set<String> _draftRoleSkillIds = {};
  int _draftRoleSlots = 1;
  final List<RoleDraft> _roles = [];
  final List<String> _questions = [];

  List<SkillOption> _skills = const [];
  List<OwnerRepoItem> _ownerRepos = const [];
  bool _loadingMeta = true;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _type = widget.initialType == 'startup' ? 'startup' : 'project';
    _applySyncExtraPrefill();
    Future.microtask(_loadInitialData);
  }

  void _applySyncExtraPrefill() {
    final extra = widget.extra;
    if (extra is ProjectIdea) {
      final prefill = IdeaPrefillData.fromProjectIdea(extra);
      _applyIdeaPrefill(prefill);
    } else if (extra is IdeaPrefillData) {
      _applyIdeaPrefill(extra);
    } else if (extra is Map) {
      final map = Map<String, dynamic>.from(extra);
      final id = map['ideaId']?.toString() ?? map['id']?.toString() ?? '';
      final title = map['title']?.toString() ?? '';
      final problem =
          map['problem']?.toString() ?? map['body']?.toString() ?? '';
      if (id.isNotEmpty || title.isNotEmpty) {
        _applyIdeaPrefill(
          IdeaPrefillData(
            ideaId: id,
            title: title,
            problem: problem,
            authorName: map['authorName']?.toString() ?? '',
          ),
        );
      }
    } else if (extra is String && extra.isNotEmpty) {
      _ideaId = extra;
    }

    if (widget.ideaId != null && widget.ideaId!.trim().isNotEmpty) {
      _ideaId = widget.ideaId!.trim();
    }
  }

  void _applyIdeaPrefill(IdeaPrefillData prefill) {
    if (!prefill.isOpen) return;
    _ideaPrefill = prefill;
    _ideaId = prefill.ideaId;
    if (_titleController.text.isEmpty && prefill.title.isNotEmpty) {
      _titleController.text = prefill.title;
    }
    if (_summaryController.text.isEmpty && prefill.problem.isNotEmpty) {
      _summaryController.text = prefill.problem;
    }
    if (prefill.skillIds.isNotEmpty) {
      _selectedSkillIds
        ..clear()
        ..addAll(prefill.skillIds.take(10));
    }
    _teamSize = prefill.teamSize.clamp(2, VentureLabels.maxMembers);
  }

  Future<void> _loadInitialData() async {
    final repo = ref.read(venturesRepositoryProvider);
    final results = await Future.wait([
      repo.fetchSkillCatalogue(),
      repo.fetchOwnerRepos(),
      _ideaId.isNotEmpty ? repo.fetchIdeaPrefill(_ideaId) : Future.value(null),
    ]);
    if (!mounted) return;
    final skills = results[0] as List<SkillOption>;
    final repos = results[1] as List<OwnerRepoItem>;
    final idea = results[2] as IdeaPrefillData?;

    setState(() {
      _skills = skills;
      _ownerRepos = repos;
      if (idea != null) {
        _applyIdeaPrefill(idea);
      }
      _loadingMeta = false;
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _summaryController.dispose();
    _repoUrlController.dispose();
    _pitchUrlController.dispose();
    _affiliationController.dispose();
    _roleTitleController.dispose();
    _questionController.dispose();
    super.dispose();
  }

  void _addRole() {
    final title = _roleTitleController.text.trim();
    if (title.length < 2) {
      setState(() => _error = 'Role title needs at least 2 characters.');
      return;
    }
    if (_roles.length >= VentureLabels.maxRoles) {
      setState(() => _error = 'You can add up to ${VentureLabels.maxRoles} roles.');
      return;
    }
    setState(() {
      _error = null;
      _roles.add(
        RoleDraft(
          title: title,
          skillIds: _draftRoleSkillIds.toList(),
          slots: _draftRoleSlots,
        ),
      );
      _roleTitleController.clear();
      _draftRoleSkillIds.clear();
      _draftRoleSlots = 1;
    });
  }

  void _addQuestion() {
    final q = _questionController.text.trim();
    if (q.length < 3) {
      setState(() => _error = 'Each question needs at least 3 characters.');
      return;
    }
    if (_questions.length >= VentureLabels.maxQuestions) return;
    setState(() {
      _error = null;
      _questions.add(q);
      _questionController.clear();
    });
  }

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    final summary = _summaryController.text.trim();
    final repoUrl = _repoUrlController.text.trim();
    final pitchUrl = _pitchUrlController.text.trim();

    if (title.length < 3 || title.length > 80) {
      setState(() => _error = 'Give your venture a title between 3 and 80 characters.');
      return;
    }
    if (summary.isEmpty) {
      setState(() => _error = 'Describe what you are building.');
      return;
    }
    if (repoUrl.isNotEmpty && !repoUrl.startsWith('https://')) {
      setState(() => _error = 'Repository URL must start with https://.');
      return;
    }
    if (_type == 'startup' &&
        pitchUrl.isNotEmpty &&
        !pitchUrl.startsWith('https://')) {
      setState(() => _error = 'Pitch deck URL must start with https://.');
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      final repo = ref.read(venturesRepositoryProvider);
      final ventureId = await repo.createVenture(
        type: _type,
        title: title,
        description: summary,
        visibility: _visibility,
        stage: _type == 'startup' ? _stage : (_stage.isNotEmpty ? _stage : ''),
        pitchUrl: _type == 'startup' ? pitchUrl : '',
        affiliation: _type == 'startup' ? _affiliationController.text.trim() : '',
        skillIds: _selectedSkillIds.toList(),
        teamSize: _teamSize,
        roles: _roles,
        questions: _questions,
        ideaId: _ideaId,
        linkRepoId: _selectedRepoId.isNotEmpty ? _selectedRepoId : null,
        externalRepoUrl: _selectedRepoId.isEmpty && repoUrl.isNotEmpty
            ? repoUrl
            : null,
      );
      if (!mounted) return;
      if (ventureId.isEmpty) {
        setState(() {
          _submitting = false;
          _error = 'Venture was created without an ID. Refresh Ventures.';
        });
        return;
      }
      context.go('/ventures/$ventureId');
    } catch (e) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _error = formatVentureError(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final skillNameById = {for (final s in _skills) s.id: s.name};

    return Scaffold(
      appBar: AppBar(title: const Text('Start a venture')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_ideaPrefill != null) ...[
              SkilientCard(
                variant: SkilientCardVariant.subtle,
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Icon(SkilientIcons.idea, size: 20, color: c.accentFill),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _ideaPrefill!.authorName.isNotEmpty
                            ? 'Starting from project idea by ${_ideaPrefill!.authorName}'
                            : 'Pre-filled from project idea',
                        style: context.sklText.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            Text('Venture type', style: context.sklText.labelLarge),
            const SizedBox(height: 8),
            Row(
              children: [
                SkilientPill(
                  label: 'Project',
                  selected: _type == 'project',
                  onTap: () => setState(() => _type = 'project'),
                ),
                const SizedBox(width: 8),
                SkilientPill(
                  label: 'Startup',
                  selected: _type == 'startup',
                  onTap: () => setState(() => _type = 'startup'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _titleController,
              maxLength: 80,
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'e.g. Campus Transit Tracker',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _summaryController,
              maxLines: 4,
              maxLength: 4000,
              decoration: const InputDecoration(
                labelText: 'Summary',
                hintText: 'What problem are you solving and what will you ship?',
              ),
            ),
            const SizedBox(height: 14),
            Text('Stage', style: context.sklText.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final st in VentureLabels.allStages)
                  SkilientPill(
                    label: VentureLabels.stageLabel(st),
                    selected: _stage == st,
                    onTap: () => setState(() => _stage = st),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Visibility', style: context.sklText.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final vis in VentureLabels.allVisibilities)
                  SkilientPill(
                    label: VentureLabels.visibilityLabel(vis),
                    selected: _visibility == vis,
                    onTap: () => setState(() => _visibility = vis),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              VentureLabels.visibilityDescriptions[_visibility] ?? '',
              style: context.sklText.bodySmall?.copyWith(color: c.muted),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text('Target team size', style: context.sklText.labelLarge),
                const Spacer(),
                IconButton(
                  onPressed:
                      _teamSize > 2 ? () => setState(() => _teamSize--) : null,
                  icon: const Icon(Icons.remove_circle_outline_rounded),
                ),
                Text('$_teamSize', style: context.sklText.titleMedium),
                IconButton(
                  onPressed: _teamSize < VentureLabels.maxMembers
                      ? () => setState(() => _teamSize++)
                      : null,
                  icon: const Icon(Icons.add_circle_outline_rounded),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_ownerRepos.isNotEmpty) ...[
              DropdownButtonFormField<String>(
                initialValue: _selectedRepoId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Link shared GitHub repository (optional)',
                ),
                items: [
                  const DropdownMenuItem(
                    value: '',
                    child: Text('None selected'),
                  ),
                  for (final repo in _ownerRepos)
                    DropdownMenuItem(
                      value: repo.repoId,
                      child: Text(repo.fullName),
                    ),
                ],
                onChanged: (val) =>
                    setState(() => _selectedRepoId = val ?? ''),
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: _repoUrlController,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'Repository URL (optional)',
                hintText: 'https://github.com/org/repo',
              ),
            ),
            if (_type == 'startup') ...[
              const SizedBox(height: 12),
              TextField(
                controller: _pitchUrlController,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'Pitch deck URL (optional)',
                  hintText: 'https://...',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _affiliationController,
                maxLength: 120,
                decoration: const InputDecoration(
                  labelText: 'Incubator or programme (optional)',
                  hintText: 'e.g. NIC Lahore, LUMS Center for Entrepreneurship',
                ),
              ),
            ],
            if (!_loadingMeta && _skills.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Venture skills (up to 10)',
                style: context.sklText.labelLarge,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final skill in _skills.take(24))
                    SkilientPill(
                      label: skill.name,
                      selected: _selectedSkillIds.contains(skill.id),
                      onTap: () {
                        setState(() {
                          if (_selectedSkillIds.contains(skill.id)) {
                            _selectedSkillIds.remove(skill.id);
                          } else if (_selectedSkillIds.length < 10) {
                            _selectedSkillIds.add(skill.id);
                          }
                        });
                      },
                    ),
                ],
              ),
            ],
            const SizedBox(height: 20),
            SkilientCard(
              variant: SkilientCardVariant.subtle,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Initial open roles', style: context.sklText.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    'Add roles classmates can apply to right away (up to 6).',
                    style: context.sklText.bodySmall?.copyWith(color: c.muted),
                  ),
                  if (_roles.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    for (var i = 0; i < _roles.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: c.surfaceHi,
                            borderRadius: SkilientRadii.wellBorder,
                            border: Border.all(color: c.glassBorder),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${_roles[i].title} (${_roles[i].slots} ${_roles[i].slots == 1 ? 'seat' : 'seats'})',
                                      style: context.sklText.labelLarge,
                                    ),
                                    if (_roles[i].skillIds.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        _roles[i]
                                            .skillIds
                                            .map((id) => skillNameById[id] ?? id)
                                            .join(', '),
                                        style: context.sklText.bodySmall
                                            ?.copyWith(color: c.muted),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Remove role',
                                icon: Icon(SkilientIcons.close,
                                    size: 18, color: c.muted),
                                onPressed: () =>
                                    setState(() => _roles.removeAt(i)),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                  if (_roles.length < VentureLabels.maxRoles) ...[
                    const SizedBox(height: 10),
                    TextField(
                      controller: _roleTitleController,
                      maxLength: 60,
                      decoration: const InputDecoration(
                        labelText: 'Role title',
                        hintText: 'e.g. Backend developer',
                      ),
                    ),
                    Row(
                      children: [
                        Text('Seats', style: context.sklText.labelMedium),
                        const Spacer(),
                        IconButton(
                          onPressed: _draftRoleSlots > 1
                              ? () => setState(() => _draftRoleSlots--)
                              : null,
                          icon: const Icon(Icons.remove_circle_outline_rounded),
                        ),
                        Text('$_draftRoleSlots',
                            style: context.sklText.labelLarge),
                        IconButton(
                          onPressed: _draftRoleSlots < 5
                              ? () => setState(() => _draftRoleSlots++)
                              : null,
                          icon: const Icon(Icons.add_circle_outline_rounded),
                        ),
                      ],
                    ),
                    if (_skills.isNotEmpty) ...[
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final skill in _skills.take(12))
                            SkilientPill(
                              label: skill.name,
                              selected: _draftRoleSkillIds.contains(skill.id),
                              onTap: () {
                                setState(() {
                                  if (_draftRoleSkillIds.contains(skill.id)) {
                                    _draftRoleSkillIds.remove(skill.id);
                                  } else if (_draftRoleSkillIds.length < 5) {
                                    _draftRoleSkillIds.add(skill.id);
                                  }
                                });
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                    ],
                    Align(
                      alignment: Alignment.centerLeft,
                      child: SkilientButton(
                        label: 'Add role',
                        icon: SkilientIcons.add,
                        variant: SkilientButtonVariant.secondary,
                        size: SkilientButtonSize.compact,
                        onPressed: _addRole,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            SkilientCard(
              variant: SkilientCardVariant.subtle,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Applicant questions (optional)',
                      style: context.sklText.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    'Ask up to 3 short questions when classmates apply.',
                    style: context.sklText.bodySmall?.copyWith(color: c.muted),
                  ),
                  for (var i = 0; i < _questions.length; i++)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      title: Text('${i + 1}. ${_questions[i]}'),
                      trailing: IconButton(
                        icon: Icon(SkilientIcons.close, size: 18, color: c.muted),
                        onPressed: () => setState(() => _questions.removeAt(i)),
                      ),
                    ),
                  if (_questions.length < VentureLabels.maxQuestions) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _questionController,
                            decoration: const InputDecoration(
                              hintText: 'e.g. Link a project you built recently',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SkilientButton(
                          label: 'Add',
                          variant: SkilientButtonVariant.secondary,
                          size: SkilientButtonSize.compact,
                          onPressed: _addQuestion,
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              RefusalBanner(message: _error!),
            ],
            const SizedBox(height: 20),
            SkilientButton(
              label: 'Create venture',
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
