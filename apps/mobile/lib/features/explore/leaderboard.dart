import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/auth/widgets/auth_fields.dart' show PickField;
import 'package:skilient/features/me/shared/paged.dart';
import 'package:skilient/features/me/shared/parts.dart';
import 'package:skilient/features/onboarding/onboarding_options.dart' show departments;
import 'package:skilient/gen/skilient/people/v1/people.pb.dart' show DepartmentOptionsRequest;
import 'package:skilient/gen/skilient/ranking/v1/ranking.pb.dart';
import 'package:skilient/providers.dart';
import 'package:skilient/shared/people_cards.dart';

/// Which board: a university's, with its filters, or everyone's.
typedef Board = ({bool global, String department, int batch});

typedef BoardLine = ({BoardRow row, PersonCard? person});

const boardPage = 50;

/// Ranks mean little among fewer than this (web's `MIN_RANKED_FOR_BOARD`).
const _fewest = 5;

final boardProvider = AsyncNotifierProvider.autoDispose.family<BoardNotifier, Paged<BoardLine>, Board>(BoardNotifier.new);

class BoardNotifier extends PagedNotifier<BoardLine> {
  BoardNotifier(this.board);

  final Board board;

  @override
  Future<PageOf<BoardLine>> page(List<BoardLine> before) async {
    final cards = ref.read(peopleCardsProvider);
    final request = LeaderboardRequest(scope: _scope(board), department: _department(board), batch: _batch(board), after: before.isEmpty ? 0 : before.last.row.place.toInt());
    final rows = (await ref.read(apiClientProvider).ranking.leaderboard(request)).rows;
    final people = await cards.cards(rows.map((r) => r.userId));
    return (items: [for (final r in rows) (row: r, person: people[r.userId])], more: rows.length == boardPage);
  }
}

String _scope(Board board) => board.global ? 'global' : 'university';
String? _department(Board board) => board.global || board.department.isEmpty ? null : board.department;
int? _batch(Board board) => board.global || board.batch == 0 ? null : board.batch;

final myPlaceProvider = FutureProvider.autoDispose.family<LeaderboardMeResponse, Board>(
  (ref, board) => ref.watch(apiClientProvider).ranking.leaderboardMe(LeaderboardMeRequest(scope: _scope(board), department: _department(board), batch: _batch(board))),
);

/// The departments and batches with anyone on the board. Ranking knows a department only by its hash; the names come
/// from people (web's `getLeaderboardFilters`).
final boardFiltersProvider = FutureProvider.autoDispose<({List<String> departments, List<int> batches})>((ref) async {
  final api = ref.watch(apiClientProvider);
  final filters = await api.ranking.leaderboardFilters(LeaderboardFiltersRequest());
  final names = {...departments};
  try {
    final options = await api.people.departmentOptions(DepartmentOptionsRequest());
    names.addAll([for (final d in options.departments) d.name.trim(), for (final d in options.usedDepartments) d.trim()]);
  } on Object {
    // The shared list still names most of them.
  }
  final byHash = {
    for (final name in names)
      if (name.isNotEmpty) '${sha256.convert(utf8.encode(name))}': name,
  };
  return (departments: [for (final hash in filters.departmentHashes) ?byHash[hash]]..sort(), batches: [...filters.batches]);
});

/// How far someone moved since last week: "New", "–", or a count beside an arrow. Read out in words.
class WeeklyChange extends StatelessWidget {
  const WeeklyChange(this.change, {super.key});

  /// Null for someone who wasn't on the board a week ago.
  final int? change;

  @override
  Widget build(BuildContext context) {
    final by = change;
    final style = context.skText.mono;
    if (by == null) return Text('New', semanticsLabel: 'new this week', style: style);
    if (by == 0) return Text('–', semanticsLabel: 'no change this week', style: style);
    return Semantics(
      label: '${by > 0 ? 'up' : 'down'} ${by.abs()} this week',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(by > 0 ? Ph.caretUpFill : Ph.caretDownFill, size: 14, color: by > 0 ? context.sk.successInk : context.sk.errorInk),
          const SizedBox(width: 3),
          Text('${by.abs()}', style: style),
        ],
      ),
    );
  }
}

/// /leaderboard: rank, tier and the week's change only. It comes from the nightly run, so it doesn't move under you.
class LeaderboardScreen extends ConsumerStatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  ConsumerState<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends ConsumerState<LeaderboardScreen> {
  Board _board = (global: false, department: '', batch: 0);

  @override
  Widget build(BuildContext context) {
    final rows = boardProvider(_board);
    final place = myPlaceProvider(_board);
    final value = ref.watch(rows);
    final me = ref.watch(place).value;
    final filters = ref.watch(boardFiltersProvider).value;
    final few = me != null && me.size < _fewest;
    return ListPage(
      title: 'Leaderboard',
      onRefresh: () {
        ref
          ..invalidate(rows)
          ..invalidate(place);
        return settled(ref.read(rows.future));
      },
      children: [
        Text('Ranked by verified work and recent activity, updated every night. Points stay private: only you see yours.', style: context.skText.bodySm),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            for (final (global, label) in const [(false, 'My university'), (true, 'Global')])
              SkChoice(label: label, selected: _board.global == global, onChanged: (_) => setState(() => _board = (global: global, department: '', batch: 0))),
          ],
        ),
        if (!_board.global && filters != null) ...[
          if (filters.departments.isNotEmpty) ...[
            const SizedBox(height: 10),
            PickField<String>(
              label: 'Department',
              options: ['', ...filters.departments],
              optionLabel: (d) => d.isEmpty ? 'All departments' : d,
              value: _board.department,
              onChanged: (d) => setState(() => _board = (global: false, department: d, batch: _board.batch)),
            ),
          ],
          if (filters.batches.isNotEmpty) ...[
            const SizedBox(height: 10),
            PickField<int>(
              label: 'Batch',
              options: [0, ...filters.batches],
              optionLabel: (b) => b == 0 ? 'All batches' : '$b',
              value: _board.batch,
              onChanged: (b) => setState(() => _board = (global: false, department: _board.department, batch: b)),
            ),
          ],
        ],
        const SizedBox(height: 16),
        if (me != null) _MyPlace(me, few: few, global: _board.global, filtered: _board.department.isNotEmpty || _board.batch > 0),
        const SizedBox(height: 8),
        if (!few)
          if (value.value case final list? when list.items.isNotEmpty) ...[
            for (final line in list.items) _BoardLine(line, showUniversity: _board.global, key: ValueKey(line.row.userId)),
            MoreButton(list, onPressed: () => ref.read(rows.notifier).loadMore()),
          ] else
            SkAsync(
              value: value,
              onRetry: () => ref.invalidate(rows),
              loading: (_) => const BlocksLoading([64, 64, 64, 64]),
              builder: (context, _) => const SkEmpty(
                icon: Ph.trophy,
                title: 'No one on this board yet',
                description: 'Students appear once a teammate confirms one of their contributions and the nightly run has scored them.',
              ),
            ),
      ],
    );
  }
}

class _MyPlace extends StatelessWidget {
  const _MyPlace(this.me, {required this.few, required this.global, required this.filtered});

  final LeaderboardMeResponse me;
  final bool few, global, filtered;

  @override
  Widget build(BuildContext context) {
    final text = context.skText;
    final where = global ? 'on Skilient' : 'at your university';
    return SkCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (few)
            Text(
              'Rankings open once at least $_fewest students $where ${filtered ? 'match these filters' : 'are ranked'}.${me.size > 0 ? ' ${me.size} of $_fewest ranked so far.' : ''}',
              style: text.body,
            )
          else if (me.optedOut)
            Text("You've left the leaderboards. Your tier still shows on your profile.", style: text.body)
          else if (!me.ranked)
            Text("Not ranked yet. Log a venture contribution and ask a teammate to confirm it. You're ranked after the next nightly run.", style: text.body)
          else
            Wrap(
              spacing: 12,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(me.hasRank() ? '#${me.rank}' : '–', semanticsLabel: me.hasRank() ? 'You are number ${me.rank}' : null, style: text.h2),
                Text('of ${me.size} on this board', style: text.bodySm),
                if (me.tier.isNotEmpty) TierBadge(me.tier),
                WeeklyChange(me.hasWeeklyChange() ? me.weeklyChange.toInt() : null),
              ],
            ),
          const SizedBox(height: 12),
          if (me.optedOut)
            SkButton(label: 'Show me again', variant: SkButtonVariant.secondary, onPressed: () => context.push('/settings/privacy'))
          else
            SkButton(label: me.ranked ? '${grouped(me.total)} points: see how' : 'See your score', variant: SkButtonVariant.secondary, onPressed: () => context.push('/me/score')),
        ],
      ),
    );
  }
}

class _BoardLine extends StatelessWidget {
  const _BoardLine(this.line, {super.key, required this.showUniversity});

  final BoardLine line;

  /// Only where it can differ.
  final bool showUniversity;

  @override
  Widget build(BuildContext context) {
    final text = context.skText;
    final row = line.row;
    final person = line.person;
    final open = person != null && person.username.isNotEmpty;
    return Semantics(
      container: true,
      button: open,
      child: InkWell(
        onTap: open ? () => context.push('/profile/${person.username}') : null,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: BoxDecoration(
            color: row.isMe ? context.sk.selectedBg : null,
            border: Border(bottom: BorderSide(color: context.sk.borderDefault)),
          ),
          child: Row(
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 40),
                child: Text(
                  '${row.rank}',
                  semanticsLabel: 'Number ${row.rank}',
                  style: text.mono.copyWith(fontSize: 16, color: context.sk.textPrimary),
                ),
              ),
              const SizedBox(width: 8),
              SkAvatar(name: person?.name ?? 'A student', imageUrl: person?.avatarUrl, decorative: true),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${person?.name ?? 'A student'}${row.isMe ? ' (you)' : ''}', style: text.h4.copyWith(fontSize: 16)),
                    if (showUniversity && person != null && person.university.isNotEmpty) Text(person.university, style: text.caption),
                    if (row.tier.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: TierBadge(row.tier)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              WeeklyChange(row.hasWeeklyChange() ? row.weeklyChange.toInt() : null),
            ],
          ),
        ),
      ),
    );
  }
}
