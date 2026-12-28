import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/features/me/shared/json_doc.dart';
import 'package:skilient/features/me/shared/parts.dart' show grouped, plural, tierLabel, tiers;
import 'package:skilient/gen/skilient/content/v1/content.pb.dart' show PostCardsRequest;
import 'package:skilient/gen/skilient/credentials/v1/credentials.pb.dart' show MyRecordRequest;
import 'package:skilient/gen/skilient/ranking/v1/ranking.pb.dart' show MyScoreRequest;
import 'package:skilient/gen/skilient/work/v1/work.pb.dart' show MyCredentialsRequest, SkillCatalogueRequest, VentureTitlesRequest;
import 'package:skilient/providers.dart';
import 'package:skilient/shared/people_cards.dart';
import 'package:skilient/shared/time.dart';

/// The score page's document from ranking, put in web's words (apps/web/lib/data/ranking.ts, lib/ranking/labels.ts).

/// One reason behind some points. [path] is a page of the app, or of the website when [web].
typedef Line = ({String label, String detail, num points, String path, bool web});

typedef ScorePart = ({String label, String layer, String hint, num points, int max, num? delta, List<Line> lines, String empty});

class Score {
  const Score({
    required this.scored,
    this.ranked = false,
    this.tier,
    this.total = 0,
    this.summary = '',
    this.updatedLabel = '',
    this.heldTotal,
    this.heldNote = '',
    this.parts = const [],
    this.adjustments = const [],
    this.adjustmentsTotal = 0,
    this.notices = const [],
    this.nextTier,
    this.needs = const [],
  });

  final bool scored, ranked;
  final String? tier, nextTier;
  final num total, adjustmentsTotal;

  /// "This week: +12 since 21 Dec 2026. Updated 28 Dec 2026."
  final String summary;
  final String updatedLabel;

  /// Set while a reviewer looks at a fast gain; the published total is frozen meanwhile.
  final num? heldTotal;
  final String heldNote;
  final List<ScorePart> parts;
  final List<Line> adjustments;
  final List<String> notices;

  /// What the next tier still needs, one sentence each.
  final List<String> needs;
}

final scoreProvider = FutureProvider.autoDispose<Score>((ref) async {
  final api = ref.watch(apiClientProvider);
  final doc = jsonDoc((await api.ranking.myScore(MyScoreRequest())).scoreJson);
  return readScore(doc, doc.flag('scored') ? await _namesFor(doc, api, ref.watch(peopleCardsProvider)) : const ScoreNames());
});

/// The names behind the ids in the evidence.
class ScoreNames {
  const ScoreNames({this.ventures = const {}, this.skills = const {}, this.people = const {}, this.credentials = const {}, this.record = const {}, this.posts = const {}});

  final Map<String, String> ventures, skills, credentials, posts;
  final Map<String, PersonCard> people;
  final Map<String, Json> record;
}

/// Each owner is asked once, side by side. A name that can't be had leaves a general word, not an error.
Future<ScoreNames> _namesFor(Json score, ApiClient api, PeopleCards cards) async {
  final evidence = score.object('evidence');
  final ventures = evidence.texts('ventures'), credentials = evidence.texts('credentials'), record = evidence.texts('record');
  final posts = evidence.texts('posts').take(50).toList();
  final known = {for (final MapEntry(:key, :value) in score.object('names').object('skills').entries) key: '$value'};
  final parts = score.object('components');
  final missing = {
    for (final item in [...parts.object('skills').objects('items'), ...parts.object('endorsements').objects('items')])
      if (item.text('skill_id') case final id when id.isNotEmpty && !known.containsKey(id)) id,
  };

  Future<Map<String, T>> ask<T>(bool needed, Future<Map<String, T>> Function() read) async {
    if (!needed) return const {};
    try {
      return await read();
    } on Object {
      return const {};
    }
  }

  final (ventureNames, skillNames, people, credentialNames, entries, postTexts) = await (
    ask(ventures.isNotEmpty, () async => {for (final v in (await api.work.ventureTitles(VentureTitlesRequest(ventureIds: ventures))).ventures) v.ventureId: v.title}),
    ask(missing.isNotEmpty, () async => {for (final s in (await api.work.skillCatalogue(SkillCatalogueRequest(skillIds: missing))).skills) s.id: s.name}),
    ask(true, () => cards.cards(evidence.texts('people'))),
    ask(credentials.isNotEmpty, () async => {for (final c in (await api.work.myCredentials(MyCredentialsRequest())).credentials) c.id: c.title}),
    ask(record.isNotEmpty, () async => {for (final e in jsonDoc((await api.credentials.myRecord(MyRecordRequest())).json).objects('entries')) e.text('id'): e}),
    ask(posts.isNotEmpty, () async => {for (final p in (await api.content.postCards(PostCardsRequest(postIds: posts))).cards) p.id: p.body}),
  ).wait;
  return ScoreNames(ventures: ventureNames, skills: {...known, ...skillNames}, people: people, credentials: credentialNames, record: entries, posts: postTexts);
}

String _day(DateTime? at) => at == null ? '' : dayLabel(at);

/// "+12", "−3" or "no change".
String signed(num n) => switch (n.round()) {
  0 => 'no change',
  > 0 && final up => '+${grouped(up)}',
  final down => '−${grouped(-down)}',
};

String _need(Json need) {
  final have = need.number('have'), wanted = need.number('need');
  switch (need.text('key')) {
    case 'points':
      final shown = min(have.floor(), max(0, wanted.ceil() - 1));
      final more = max(1, wanted.ceil() - shown);
      return '${grouped(more)} more ${more == 1 ? 'point' : 'points'} (${grouped(shown)} of ${grouped(wanted)})';
    case 'peer_verified_entries':
      return 'A contribution a teammate has confirmed';
    case 'active_ventures':
      return 'A confirmed contribution in ${wanted.round()} in-progress or completed ventures (you have ${have.round()})';
    case 'counting_endorsements':
      return '${wanted.round()} endorsements that count (you have ${have.round()})';
    case 'completed_ventures':
      return 'A completed venture';
    case 'max_level':
      return 'A skill at L${wanted.round()} or above';
    case 'top_share':
      return "Be in the top $wanted% of ranked students (you're in the top $have%)";
    case final other:
      return other.replaceAll('_', ' ');
  }
}

Line _line(String label, {String detail = '', num points = 0, String path = '', bool web = false}) => (label: label, detail: detail, points: points, path: path, web: web);

Score readScore(Json s, ScoreNames names) {
  String? tier(Json from, String key) => tiers.contains(from.text(key)) ? from.text(key) : null;
  final next = s.object('next');
  final nextTier = tier(next, 'next');
  final needs = [for (final n in next.objects('needs')) _need(n)];
  if (!s.flag('scored')) return Score(scored: false, nextTier: nextTier, needs: needs);

  final parts = s.object('components');
  final lastWeek = s.maybe('last_week');
  final updated = _day(s.time('published_at')), computed = _day(s.time('computed_at'));
  final held = s.flag('held');

  final work = parts.object('work'), merged = work.object('prs');
  final workLines = [
    for (final v in work.objects('ventures'))
      _line(
        names.ventures[v.text('venture_id')] ?? 'A completed venture',
        detail: '${v.flag('creator') ? 'Creator (×1.3)' : 'Member'} · complexity ${v.number('complexity').toStringAsFixed(2)} · your share ${(v.number('share') * 100).round()}%',
        points: v.number('points'),
        path: '/ventures/${v.text('venture_id')}',
        web: true,
      ),
    if (merged.number('count') > 0)
      _line(
        "${merged.whole('count')} merged pull ${merged.whole('count') == 1 ? 'request' : 'requests'} to other people's repositories",
        detail: '10 each, up to 200',
        points: merged.number('points'),
      ),
  ];

  final skills = parts.object('skills');
  final skillLines = [
    for (final k in skills.objects('items')) _line(names.skills[k.text('skill_id')] ?? k.text('skill_id'), detail: 'L${k.whole('level')}', points: k.number('points')),
    if (skills.flag('bonus')) _line('Spans ${skills.whole('categories')} categories', detail: '+10% on the skills above'),
  ];

  final endorsementLines = [
    for (final e in parts.object('endorsements').objects('items'))
      () {
        final who = names.people[e.text('endorser_id')];
        return _line(
          '${who?.name ?? 'A teammate'} for ${names.skills[e.text('skill_id')] ?? e.text('skill_id')}',
          detail: ['weight ${e.number('weight').toStringAsFixed(1)}', if (e.flag('mutual')) 'you endorsed each other (×0.5)', if (e.flag('ring')) 'held for review'].join(' · '),
          points: e.number('points'),
          path: who == null || who.username.isEmpty ? '' : '/profile/${who.username}',
        );
      }(),
  ];

  final credentialLines = [
    for (final c in parts.object('credentials').objects('items'))
      _line(
        names.credentials[c.text('id')] ?? 'A credential',
        detail: c.flag('recognised') ? 'Recognised issuer (×1.5)' : '',
        points: c.number('points'),
        path: '/me/credentials',
        web: true,
      ),
  ];

  final record = parts.object('record');
  final recordLines = [
    for (final r in record.objects('items'))
      () {
        final entry = names.record[r.text('id')] ?? const {};
        final title = entry.text('title'), issuer = entry.text('issuer_name');
        return _line(
          '${title.isEmpty ? 'A Record entry' : title}${issuer.isEmpty ? '' : ' · $issuer'}',
          detail: entry.text('line'),
          points: r.number('points'),
          path: '/me/record',
        );
      }(),
    for (final society in record.objects('societies'))
      if (society.number('raw') > society.number('points')) _line("One society's entries are capped at 50 points", detail: '${society.number('raw')} before the cap'),
  ];

  final momentum = parts.object('momentum');
  final content = momentum.object('content'), consistency = momentum.object('consistency'), citizenship = momentum.object('citizenship'), decay = momentum.object('decay');
  final posts = content.objects('posts');
  String opening(String body) => body.length > 80 ? '${body.substring(0, 80)}…' : body;
  final momentumLines = [
    _line(
      'Content quality: ${plural(posts.length, 'scored post')}',
      detail: posts.isEmpty ? 'a post counts once 5 people answer its question, 3 of them not your friends' : 'average index ${content.number('average').round()}',
      points: content.number('points'),
    ),
    for (final p in posts) _line('“${opening(names.posts[p.text('post_id')] ?? 'Post')}”', detail: 'index ${p.number('index').round()}', path: '/post/${p.text('post_id')}'),
    _line('Consistency: active in ${consistency.whole('weeks')} of the last 12 weeks', points: consistency.number('points')),
    _line(
      'Citizenship: ${plural(citizenship.whole('joins'), 'join request')} answered within 72 hours, ${plural(citizenship.whole('confirmations'), 'teammate entry', 'teammate entries')} confirmed',
      points: citizenship.number('points'),
    ),
  ];

  ScorePart part(String key, String label, int max, String hint, List<Line> lines, String empty) {
    final points = parts.object(key).number('points');
    return (
      label: label,
      layer: key == 'momentum' ? 'Momentum' : 'Proof',
      hint: hint,
      points: points,
      max: max,
      delta: lastWeek == null ? null : points - lastWeek.object('components').number(key),
      lines: lines,
      empty: empty,
    );
  }

  final current = tier(s, 'tier'), met = tier(s, 'tier_met');
  final below = s.time('below_since');
  final exam = s.maybe('exam');
  final weeks = decay.whole('weeks'), lastActive = _day(decay.time('last_active'));
  return Score(
    scored: true,
    ranked: s.flag('ranked'),
    tier: current,
    total: s.number('total'),
    updatedLabel: updated,
    summary: held
        ? '${updated.isEmpty ? 'Published score frozen during review.' : 'Published $updated (frozen during review).'}${computed.isEmpty ? '' : ' Last calculated $computed.'}'
        : '${lastWeek == null ? 'Your weekly change shows after your first Sunday.' : 'This week: ${signed(s.number('total') - lastWeek.number('total'))} since ${_day(lastWeek.time('week'))}.'}${updated.isEmpty ? '' : ' Updated $updated.'}',
    heldTotal: held ? s.number('held_total') : null,
    heldNote: held
        ? 'Your score rose quickly to ${grouped(s.number('held_total'))}, so a Skilient reviewer is checking it${s.time('held_since') == null ? '' : ' (held since ${_day(s.time('held_since'))})'}. Reviews usually finish within 3 days. '
              'Your published total, tier and breakdown stay frozen meanwhile; new skills and work count in your pending total.'
        : '',
    parts: [
      part(
        'work',
        'Work',
        1125,
        "Completed ventures and merged pull requests to other people's repositories.",
        workLines,
        "Complete a venture with your team, or get a pull request merged into someone else's repository.",
      ),
      part(
        'skills',
        'Verified skills',
        500,
        'Skills at L2 and above, with a bonus for spanning 3 or more categories.',
        skillLines,
        'Connect GitHub and log contributions: skills at L2 and above count here.',
      ),
      part(
        'endorsements',
        'Endorsements',
        375,
        'Teammates vouching for your skills, weighted by their tier.',
        endorsementLines,
        'Teammates on an in-progress or completed venture can endorse your skills.',
      ),
      part(
        'credentials',
        'Credentials',
        125,
        'Certificates approved by Skilient, more for recognised issuers.',
        credentialLines,
        'Add a certificate in Credentials; it counts once Skilient approves it.',
      ),
      part(
        'record',
        'Record',
        100,
        'Office-bearer terms, competition results, volunteer hours and event certificates (5 points each) from verified hosts.',
        recordLines,
        'Attend verified-host events (5 points each), hold an office, place in a competition or volunteer.',
      ),
      part(
        'momentum',
        'Momentum',
        375,
        "Post quality, active weeks and helping your teams. It fades when you're inactive.",
        momentumLines,
        "Post, log contributions and confirm your teammates' entries.",
      ),
    ],
    adjustments: [
      for (final a in parts.object('adjustments').objects('items'))
        a.text('kind') == 'penalty'
            ? _line('Penalty (${a.text('severity')}) for a report that was upheld', detail: _day(a.time('created_at')), points: a.number('points'))
            : _line("A fast gain that didn't stand after review", detail: _day(a.time('created_at')), points: a.number('points')),
    ],
    adjustmentsTotal: parts.object('adjustments').number('points'),
    notices: [
      if (exam != null) "Exam period (${_day(exam.time('starts_on'))} to ${_day(exam.time('ends_on'))}): Momentum doesn't fade on these days.",
      if (weeks > 0)
        "Momentum is down ${((1 - decay.number('factor')) * 100).round()}% after ${decay.whole('inactive_days')} inactive days${lastActive.isEmpty ? '' : ' (since $lastActive)'}${decay.whole('exam_days') > 0 ? ', excluding ${decay.whole('exam_days')} exam days' : ''}. Post, log work or confirm a teammate's entry to restart the clock.",
      if (below != null && current != null && met != current)
        "You've been below ${tierLabel(current)} since ${_day(below)}. If you're still below on ${_day(below.add(const Duration(days: 14)))}, your tier drops to ${met == null ? 'the highest one you meet' : tierLabel(met)}.",
      if (!s.flag('ranked')) 'Not ranked yet: log a contribution on a venture and ask a teammate to confirm it.',
    ],
    nextTier: nextTier,
    needs: needs,
  );
}
