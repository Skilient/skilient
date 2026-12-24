import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/skilient_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../controllers/ideas_controller.dart';
import '../data/openings_dto.dart';

/// Create Project Idea screen (`/ideas/new`).
class CreateIdeaScreen extends ConsumerStatefulWidget {
  const CreateIdeaScreen({super.key});

  @override
  ConsumerState<CreateIdeaScreen> createState() => _CreateIdeaScreenState();
}

class _CreateIdeaScreenState extends ConsumerState<CreateIdeaScreen> {
  final _titleController = TextEditingController();
  final _problemController = TextEditingController();
  final _linkController = TextEditingController();
  final _skillSearchController = TextEditingController();

  int _teamSize = 4;
  final Set<String> _selectedSkillIds = <String>{};
  String _skillFilter = '';

  @override
  void dispose() {
    _titleController.dispose();
    _problemController.dispose();
    _linkController.dispose();
    _skillSearchController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final id = await ref.read(createIdeaProvider.notifier).submit(
          title: _titleController.text,
          problem: _problemController.text,
          skillIds: _selectedSkillIds.toList(),
          teamSize: _teamSize,
          link: _linkController.text,
        );
    if (!mounted || id == null || id.isEmpty) return;
    context.pushReplacement('/ideas/$id');
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(createIdeaProvider);
    final c = context.skl;

    final filteredSkills = _filterSkills(state.skills, _skillFilter);
    final skillById = {for (final s in state.skills) s.id: s};

    return Scaffold(
      appBar: AppBar(title: const Text('Post a project idea')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          Text(
            'Visible to students at every university on Skilient. Anyone can vote on it, ask questions, or start a venture from it. Up to 3 ideas a week.',
            style: context.sklText.bodyMedium?.copyWith(color: c.muted),
          ),
          const SizedBox(height: 16),
          SkilientCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Title', style: context.sklText.titleSmall),
                const SizedBox(height: 6),
                TextField(
                  controller: _titleController,
                  maxLength: 120,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    hintText:
                        'Offline Urdu flashcard trainer for medical students',
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Problem and pitch',
                  style: context.sklText.titleSmall,
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _problemController,
                  maxLines: 5,
                  maxLength: 2000,
                  decoration: const InputDecoration(
                    hintText:
                        'What problem does this solve, and what would the first version look like?',
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Suggested team size (2 to 6)',
                  style: context.sklText.titleSmall,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var size = 2; size <= 6; size++)
                      SkilientPill(
                        label: '$size members',
                        selected: _teamSize == size,
                        onTap: () => setState(() => _teamSize = size),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Reference link (optional)',
                  style: context.sklText.titleSmall,
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _linkController,
                  keyboardType: TextInputType.url,
                  maxLength: 500,
                  decoration: const InputDecoration(
                    hintText: 'https://...',
                    prefixIcon: Icon(SkilientIcons.link, size: 18),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SkilientCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Needed skills and tags',
                      style: context.sklText.titleSmall,
                    ),
                    const Spacer(),
                    Text(
                      '${_selectedSkillIds.length}/10',
                      style: SkilientTypography.mono(
                        fontSize: 11.5,
                        color: c.muted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (_selectedSkillIds.isNotEmpty) ...[
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final id in _selectedSkillIds)
                        SkilientPill(
                          label: skillById[id]?.name ?? id,
                          selected: true,
                          icon: SkilientIcons.close,
                          onTap: () =>
                              setState(() => _selectedSkillIds.remove(id)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
                TextField(
                  controller: _skillSearchController,
                  onChanged: (v) => setState(() => _skillFilter = v),
                  decoration: const InputDecoration(
                    hintText: 'Filter skills (e.g. Flutter, Python, Design)',
                    prefixIcon: Icon(SkilientIcons.search, size: 18),
                  ),
                ),
                const SizedBox(height: 10),
                if (state.loadingSkills && state.skills.isEmpty)
                  const SkeletonLoader(height: 36)
                else if (filteredSkills.isEmpty)
                  Text(
                    'No matching skills found.',
                    style: context.sklText.bodySmall,
                  )
                else
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final skill in filteredSkills.take(24))
                        SkilientPill(
                          label: skill.name,
                          selected: _selectedSkillIds.contains(skill.id),
                          onTap: () => setState(() {
                            if (_selectedSkillIds.contains(skill.id)) {
                              _selectedSkillIds.remove(skill.id);
                            } else if (_selectedSkillIds.length < 10) {
                              _selectedSkillIds.add(skill.id);
                            }
                          }),
                        ),
                    ],
                  ),
              ],
            ),
          ),
          if (state.error != null) ...[
            const SizedBox(height: 14),
            RefusalBanner(
              message: state.error!,
              onDismiss: ref.read(createIdeaProvider.notifier).clearError,
            ),
          ],
          const SizedBox(height: 18),
          SkilientButton(
            label: 'Publish idea',
            icon: SkilientIcons.idea,
            loading: state.submitting,
            expand: true,
            size: SkilientButtonSize.large,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }

  List<SkillCatalogueItem> _filterSkills(
    List<SkillCatalogueItem> skills,
    String query,
  ) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return skills;
    return skills
        .where(
          (s) =>
              s.name.toLowerCase().contains(q) ||
              s.id.toLowerCase().contains(q) ||
              s.category.toLowerCase().contains(q),
        )
        .toList();
  }
}
