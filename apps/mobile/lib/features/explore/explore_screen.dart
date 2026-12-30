import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/auth/widgets/auth_fields.dart' show PickField;
import 'package:skilient/features/explore/explore_data.dart';
import 'package:skilient/features/friends/person_tile.dart';
import 'package:skilient/features/friends/suggestions.dart';
import 'package:skilient/features/me/shared/paged.dart';
import 'package:skilient/features/me/shared/parts.dart';
import 'package:skilient/features/onboarding/onboarding_options.dart' show graduationYears;
import 'package:skilient/gen/skilient/people/v1/people.pb.dart' show University;
import 'package:skilient/gen/skilient/work/v1/work.pb.dart' show SkillCatalogueResponse_Skill, VentureSummary;

enum _Kind {
  people('People'),
  projects('Projects'),
  startups('Startups');

  const _Kind(this.label);

  final String label;
}

/// /explore: one search over people, projects and startups. Ventures open on the website.
class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key, this.initialQuery = ''});

  final String initialQuery;

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  static const _pause = Duration(milliseconds: 350);

  late final _text = TextEditingController(text: widget.initialQuery);
  late String _q = widget.initialQuery.trim();
  var _kind = _Kind.people;
  var _filters = const ExploreFilters();
  Timer? _typing;

  @override
  void dispose() {
    _typing?.cancel();
    _text.dispose();
    super.dispose();
  }

  void _typed(String text) {
    _typing?.cancel();
    _typing = Timer(_pause, () => setState(() => _q = text.trim()));
    // The clear button comes and goes with the text.
    setState(() {});
  }

  void _search(String q) {
    _typing?.cancel();
    if (_text.text != q) _text.text = q;
    setState(() => _q = q.trim());
    unawaited(ref.read(recentSearchesProvider.notifier).add(q));
  }

  /// A search that led somewhere is worth remembering.
  void _opened() => unawaited(ref.read(recentSearchesProvider.notifier).add(_q));

  Future<void> _pickFilters() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final chosen = await showSkSheet<ExploreFilters>(
      context,
      title: 'Filters',
      builder: (context) => _FilterForm(_filters, people: _kind == _Kind.people),
    );
    if (chosen != null) setState(() => _filters = chosen);
  }

  /// A venture has no department and no batch.
  ExploreFilters get _active => _kind == _Kind.people ? _filters : _filters.copyWith(department: '', batch: 0);

  @override
  Widget build(BuildContext context) {
    final t = context.sk;
    final active = _active;
    final count = [active.department.isNotEmpty, active.batch > 0, active.skill.isNotEmpty, active.university.isNotEmpty].where((on) => on).length;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: Navigator.canPop(context) ? 0 : 16,
        title: Semantics(
          label: 'Search people, projects and startups',
          child: TextField(
            controller: _text,
            textInputAction: TextInputAction.search,
            onChanged: _typed,
            onSubmitted: _search,
            inputFormatters: [LengthLimitingTextInputFormatter(100)],
            style: context.skText.body,
            textAlignVertical: TextAlignVertical.center,
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              hintText: 'Name, department or title',
              hintStyle: context.skText.body.copyWith(color: t.textSecondary),
              border: InputBorder.none,
              suffixIcon: _text.text.isEmpty
                  ? null
                  : SkIconButton(
                      icon: Ph.x,
                      label: 'Clear the search',
                      onPressed: () {
                        _typing?.cancel();
                        _text.clear();
                        setState(() => _q = '');
                      },
                    ),
            ),
          ),
        ),
        actions: [
          SkIconButton(icon: Ph.slidersHorizontal, label: count == 0 ? 'Filters' : 'Filters, $count on', selected: count > 0, onPressed: _pickFilters),
          const SizedBox(width: 4),
        ],
      ),
      body: PullList(
        children: [
          Wrap(
            spacing: 8,
            children: [for (final kind in _Kind.values) SkChoice(label: kind.label, selected: kind == _kind, onChanged: (_) => setState(() => _kind = kind))],
          ),
          if (!active.none) _ActiveFilters(active, onChanged: (filters) => setState(() => _filters = filters)),
          const SizedBox(height: 4),
          if (_kind != _Kind.people)
            ..._ventures((q: _q, type: _kind == _Kind.startups ? 'startup' : 'project', skill: active.skill, university: active.university), filtered: !active.none)
          else if (_q.length < 2 && active.none)
            ..._start(short: _q.isNotEmpty)
          else
            ..._people((q: _q, filters: active)),
        ],
      ),
    );
  }

  /// Before any search: the last ones, who they may know, and the other ways to look around.
  List<Widget> _start({required bool short}) {
    final recent = ref.watch(recentSearchesProvider).value ?? const [];
    return [
      if (short)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text('Type at least 2 letters.', style: context.skText.bodySm),
        ),
      if (recent.isNotEmpty) ...[
        Row(
          children: [
            const Expanded(child: Heading('Recent searches', top: 16)),
            TextButton(onPressed: ref.read(recentSearchesProvider.notifier).clear, child: const Text('Clear all')),
          ],
        ),
        for (final search in recent)
          Row(
            children: [
              Expanded(
                child: Semantics(
                  container: true,
                  button: true,
                  child: InkWell(
                    onTap: () => _search(search),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Row(
                        children: [
                          Icon(Ph.clockCounterClockwise, size: 20, color: context.sk.textSecondary),
                          const SizedBox(width: 12),
                          Expanded(child: Text(search, style: context.skText.body)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SkIconButton(icon: Ph.x, label: 'Forget $search', onPressed: () => ref.read(recentSearchesProvider.notifier).remove(search)),
            ],
          ),
      ] else if (!short)
        const SkEmpty(
          icon: Ph.magnifyingGlass,
          title: 'Search for someone',
          description: 'Type at least 2 letters of a name, or pick a department, batch, skill or university filter.',
        ),
      const Suggestions(quiet: true),
      const Heading('More to explore'),
      RowsCard(
        children: [
          OpenRow(icon: Ph.trophy, title: 'Leaderboard', subtitle: 'Ranked by verified work, every night', onTap: () => context.push('/leaderboard')),
          const OpenRow(icon: Ph.lightbulb, title: 'Project ideas', web: '/ideas'),
          const OpenRow(icon: Ph.usersThree, title: 'Societies', web: '/societies'),
        ],
      ),
    ];
  }

  List<Widget> _people(PeopleSearch search) {
    final provider = peopleSearchProvider(search);
    return _results(
      ref.watch(provider),
      filtered: !search.filters.none,
      onRetry: () => ref.invalidate(provider),
      onMore: () => ref.read(provider.notifier).loadMore(),
      row: (person) {
        final p = person.result.person;
        return PersonTile(
          key: ValueKey(p.userId),
          name: p.fullName,
          username: p.username,
          avatarPath: p.avatarPath,
          tier: person.tier,
          meta: studyLine(p.department, p.graduationYear, person.result.university),
          below: person.result.skills.isEmpty ? null : Text(person.result.skills.join(' · '), maxLines: 1, overflow: TextOverflow.ellipsis, style: context.skText.caption),
          onOpen: _opened,
          trailing: switch (person.result.friendship) {
            'none' => AddFriendButton(username: p.username, name: p.fullName),
            'friends' => const SkTag('Friends', icon: Ph.check),
            'request_sent' => const SkTag('Request sent'),
            'request_received' => TextButton(onPressed: () => context.push('/friends?tab=received'), child: const Text('Answer')),
            _ => null,
          },
        );
      },
    );
  }

  List<Widget> _ventures(VentureSearch search, {required bool filtered}) {
    final provider = ventureSearchProvider(search);
    return _results(
      ref.watch(provider),
      filtered: filtered,
      onRetry: () => ref.invalidate(provider),
      onMore: () => ref.read(provider.notifier).loadMore(),
      row: (venture) => Padding(
        key: ValueKey(venture.id),
        padding: const EdgeInsets.only(top: 12),
        child: _VentureTile(
          venture,
          onTap: () {
            _opened();
            unawaited(openWeb(context, ref, '/ventures/${venture.id}'));
          },
        ),
      ),
    );
  }

  List<Widget> _results<T>(
    AsyncValue<Paged<T>> value, {
    required bool filtered,
    required VoidCallback onRetry,
    required VoidCallback onMore,
    required Widget Function(T item) row,
  }) {
    if (value.hasError && !value.hasValue) {
      return [SkEmpty(icon: Ph.warningCircle, title: "That search didn't work", description: searchProblem(value.error!), actionLabel: 'Try again', onAction: onRetry)];
    }
    final list = value.value;
    if (list == null) {
      return [
        const SizedBox(height: 12),
        SkAsync(value: value, loading: (_) => const BlocksLoading([64, 64, 64, 64]), builder: (_, _) => const SizedBox.shrink()),
      ];
    }
    if (list.items.isEmpty) {
      return [
        SkEmpty(
          icon: Ph.magnifyingGlass,
          title: 'No results',
          description: filtered ? 'Try clearing the filters.' : 'Try other words, or part of a name.',
          actionLabel: filtered ? 'Clear filters' : null,
          onAction: () => setState(() => _filters = const ExploreFilters()),
        ),
      ];
    }
    return [for (final item in list.items) row(item), MoreButton(list, onPressed: onMore)];
  }
}

class _ActiveFilters extends ConsumerWidget {
  const _ActiveFilters(this.filters, {required this.onChanged});

  final ExploreFilters filters;
  final ValueChanged<ExploreFilters> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final f = filters;
    String skill() => ref.watch(skillCatalogueProvider).value?.where((s) => s.id == f.skill).firstOrNull?.name ?? f.skill;
    String university() => ref.watch(universitiesProvider).value?.where((u) => u.slug == f.university).firstOrNull?.name ?? f.university;
    return Wrap(
      spacing: 8,
      children: [
        for (final (label, without) in [
          if (f.department.isNotEmpty) (f.department, f.copyWith(department: '')),
          if (f.batch > 0) ('Batch of ${f.batch}', f.copyWith(batch: 0)),
          if (f.skill.isNotEmpty) (skill(), f.copyWith(skill: '')),
          if (f.university.isNotEmpty) (university(), f.copyWith(university: '')),
        ])
          Semantics(
            container: true,
            button: true,
            label: 'Remove the filter $label',
            excludeSemantics: true,
            onTap: () => onChanged(without),
            child: SkChoice(label: label, icon: Ph.x, selected: false, onChanged: (_) => onChanged(without)),
          ),
      ],
    );
  }
}

class _FilterForm extends ConsumerStatefulWidget {
  const _FilterForm(this.initial, {required this.people});

  final ExploreFilters initial;

  /// Ventures have neither a department nor a batch.
  final bool people;

  @override
  ConsumerState<_FilterForm> createState() => _FilterFormState();
}

class _FilterFormState extends ConsumerState<_FilterForm> {
  late final _department = TextEditingController(text: widget.initial.department);
  late var _filters = widget.initial;

  @override
  void dispose() {
    _department.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final skills = [('', 'Any skill'), for (final s in ref.watch(skillCatalogueProvider).value ?? const <SkillCatalogueResponse_Skill>[]) (s.id, s.name)];
    final universities = [('', 'Any university'), for (final u in ref.watch(universitiesProvider).value ?? const <University>[]) (u.slug, u.name)];
    final batches = [0, ...graduationYears(DateTime.now())..sort((a, b) => b - a)];
    (String, String) chosen(List<(String, String)> options, String id) => options.firstWhere((o) => o.$1 == id, orElse: () => (id, id));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.people) ...[
          SkField(
            label: 'Department',
            controller: _department,
            hint: 'Any department',
            textCapitalization: TextCapitalization.words,
            inputFormatters: [LengthLimitingTextInputFormatter(80)],
          ),
          const SizedBox(height: 14),
          PickField<int>(
            label: 'Batch',
            options: batches,
            optionLabel: (year) => year == 0 ? 'Any batch' : 'Batch of $year',
            value: _filters.batch,
            onChanged: (year) => setState(() => _filters = _filters.copyWith(batch: year)),
          ),
          const SizedBox(height: 14),
        ],
        PickField<(String, String)>(
          label: 'Skill',
          options: skills,
          optionLabel: (o) => o.$2,
          value: chosen(skills, _filters.skill),
          searchHint: 'React, Python',
          onChanged: (o) => setState(() => _filters = _filters.copyWith(skill: o.$1)),
        ),
        const SizedBox(height: 14),
        PickField<(String, String)>(
          label: 'University',
          options: universities,
          optionLabel: (o) => o.$2,
          value: chosen(universities, _filters.university),
          searchHint: 'Name of a university',
          onChanged: (o) => setState(() => _filters = _filters.copyWith(university: o.$1)),
        ),
        const SizedBox(height: 20),
        SkButton(
          label: 'Show results',
          onPressed: () => Navigator.pop(context, _filters.copyWith(department: _department.text.trim())),
        ),
        const SizedBox(height: 4),
        SkButton(label: 'Clear filters', variant: SkButtonVariant.ghost, onPressed: () => Navigator.pop(context, const ExploreFilters())),
      ],
    );
  }
}

class _VentureTile extends ConsumerWidget {
  const _VentureTile(this.venture, {required this.onTap});

  final VentureSummary venture;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final v = venture;
    final text = context.skText;
    final names = {for (final s in ref.watch(skillCatalogueProvider).value ?? const <SkillCatalogueResponse_Skill>[]) s.id: s.name};
    final skills = [for (final id in v.skillIds) ?names[id]].take(4);
    return Semantics(
      container: true,
      button: true,
      hint: 'Opens the website',
      child: SkCard(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Text(v.title, style: text.h4)),
                const SizedBox(width: 8),
                Icon(Ph.arrowSquareOut, size: 18, color: context.sk.textSecondary),
              ],
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                SkTag(v.type == 'startup' ? 'Startup' : 'Project'),
                if (v.openSlots > 0) SkTag(plural(v.openSlots, 'open place'), color: context.sk.textPrimary),
              ],
            ),
            if (v.summary.isNotEmpty) ...[const SizedBox(height: 8), Text(v.summary, maxLines: 2, overflow: TextOverflow.ellipsis, style: text.bodySm)],
            if (skills.isNotEmpty) ...[const SizedBox(height: 6), Text(skills.join(' · '), style: text.caption)],
          ],
        ),
      ),
    );
  }
}
