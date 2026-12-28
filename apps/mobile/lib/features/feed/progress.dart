import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/features/post/links.dart';
import 'package:skilient/features/post/post.dart';
import 'package:skilient/gen/skilient/people/v1/people.pb.dart';
import 'package:skilient/gen/skilient/ranking/v1/ranking.pb.dart' show MyScoreRequest;
import 'package:skilient/providers.dart';
import 'package:skilient/shared/time.dart';

/// The Home card (web's `getProgressCard`): where someone stands and the one thing to do next.
@immutable
class Progress {
  const Progress({required this.action, this.dismissed = false, this.scored = false, this.tier = '', this.points = 0, this.todo, this.checklist, this.checklistDismissed = false});

  final NextBestActionResponse action;

  /// Hidden until tomorrow, in Pakistan time.
  final bool dismissed;
  final bool scored;

  /// Empty when they aren't ranked yet.
  final String tier;
  final int points;
  final TodoCountsResponse? todo;
  final GettingStartedResponse? checklist;
  final bool checklistDismissed;

  bool get showsChecklist => !checklistDismissed && checklist != null && checklist!.done < checklist!.total;

  /// Where the next step leads: somewhere to act, rather than the page that explains the score (UX-084).
  String get actionPath {
    if (action.href != '/me/score' || action.key == 'waiting') return action.href;
    return checklist?.items.where((i) => !i.done).firstOrNull?.href ?? '/ventures';
  }
}

/// "2 join requests, 1 invite": what is waiting, in web's words.
String todoLine(TodoCountsResponse t) {
  String many(int n, String one, String more) => '$n ${n == 1 ? one : more}';
  return [
    if (t.applications > 0) many(t.applications, 'join request', 'join requests'),
    if (t.invites > 0) many(t.invites, 'invite', 'invites'),
    if (t.requests > 0) many(t.requests, 'friend request', 'friend requests'),
    if (t.confirm > 0) many(t.confirm, 'contribution to confirm', 'contributions to confirm'),
    if (t.endorse > 0) many(t.endorse, 'venture to endorse', 'ventures to endorse'),
  ].join(', ');
}

/// "1,240".
String grouped(num n) => '${n.round()}'.replaceAllMapped(RegExp(r'(?<=\d)(?=(\d{3})+$)'), (_) => ',');

String _day(DateTime now) => toPkt(now).toIso8601String().substring(0, 10);

final progressProvider = AsyncNotifierProvider<ProgressController, Progress>(ProgressController.new);

class ProgressController extends AsyncNotifier<Progress> {
  static const _hiddenOn = 'progress_card_dismissed_on', _checklist = 'checklist_dismissed';

  @override
  Future<Progress> build() async {
    ref.watch(viewerIdProvider);
    final api = ref.watch(apiClientProvider);
    // The next step is the point of the card; it does without the rest.
    Future<T?> maybe<T>(Future<T> ask) async {
      try {
        return await ask;
      } on Object {
        return null;
      }
    }

    final next = maybe(api.people.nextBestAction(NextBestActionRequest()));
    final todo = maybe(api.people.todoCounts(TodoCountsRequest()));
    final started = maybe(api.people.gettingStarted(GettingStartedRequest()));
    final learned = maybe(api.people.learnState(LearnStateRequest(tour: 'student')));
    final scored = maybe(api.ranking.myScore(MyScoreRequest()));
    final ui = {for (final v in (await learned)?.ui ?? const <LearnStateResponse_UiValue>[]) v.key: v.valueJson};
    final score = readObject((await scored)?.scoreJson ?? '');
    final action = await next;
    final isScored = score?['scored'] == true;
    return Progress(
      // Without a next step there is no card.
      dismissed: action == null || action.title.isEmpty || ui[_hiddenOn] == jsonEncode(_day(ref.read(nowProvider)())),
      action: action ?? NextBestActionResponse(),
      scored: isScored,
      tier: isScored && score?['tier'] is String ? score!['tier']! as String : '',
      points: isScored && score?['total'] is num ? (score!['total']! as num).round() : 0,
      todo: await todo,
      checklist: await started,
      checklistDismissed: ui[_checklist] == 'true',
    );
  }

  Future<void> _set(String key, String value) async {
    await ref
        .read(apiClientProvider)
        .people
        .setUiState(
          SetUiStateRequest(key: key, valueJson: value),
          headers: UserAction().headers,
        );
    if (!ref.mounted) return;
    ref.invalidateSelf();
    await future;
  }

  Future<void> hideForToday() => _set(_hiddenOn, jsonEncode(_day(ref.read(nowProvider)())));
  Future<void> showChecklist({required bool show}) => _set(_checklist, '${!show}');
}
