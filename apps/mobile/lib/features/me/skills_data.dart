import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/gen/skilient/work/v1/work.connect.client.dart' show WorkServiceClient;
import 'package:skilient/gen/skilient/work/v1/work.pb.dart';
import 'package:skilient/providers.dart';

/// Skills and their evidence levels, in web's words (apps/web/lib/skills/levels.ts).

const skillCategories = {'language': 'Languages', 'framework': 'Frameworks', 'library': 'Libraries', 'tool': 'Tools', 'platform': 'Platforms', 'practice': 'Practices'};

const _categoryNames = {'language': 'Language', 'framework': 'Framework', 'library': 'Library', 'tool': 'Tool', 'platform': 'Platform', 'practice': 'Practice'};

typedef LevelInfo = ({String name, String own, String rule});

const skillLevels = <int, LevelInfo>{
  1: (name: 'Present', own: 'Found in your repos', rule: 'Detected in a repository you own or have committed to.'),
  2: (
    name: 'Authored',
    own: "You've written this",
    rule: 'Your commits on 3+ separate days. Needs 150+ lines of code (languages) or 3+ imports (frameworks, libraries, tools).',
  ),
  3: (name: 'Corroborated', own: 'Teammate-confirmed or merged PR', rule: "A teammate confirmed your tagged contribution, or your pull request merged into someone else's repo."),
  4: (name: 'Demonstrated', own: 'Vouched for', rule: 'Two different teammates vouched for you, each tied to one of your contributions.'),
};

class MySkill {
  const MySkill({required this.name, required this.category, required this.level});

  final String name, category;
  final SkillLevel level;

  String get id => level.skillId;
  int get at => level.level;
  String get categoryName => _categoryNames[category] ?? 'Skill';

  static const _days = 3, _lines = 150, _hits = 3;

  /// How to reach the next level, from the counts so far; null at the top (web's `nextStep`).
  String? get nextStep {
    if (at >= 4) return null;
    if (at == 3) return 'To reach L4, get endorsements from two teammates tied to your contributions.';
    if (at == 2) return "To reach L3 (corroborated), get a PR merged into someone else's repo, or have a teammate confirm a tagged venture contribution.";
    String more(int n, String one) => '$n $one${n == 1 ? '' : 's'}';
    final days = _days - level.activeDays, lines = _lines - level.lines, hits = _hits - level.hits;
    final needs = [
      if (days > 0) 'commit it on ${more(days, 'more day')} (${level.activeDays} of $_days)',
      if (category == 'language') ...[
        if (lines > 0) 'write ${more(lines, 'more line')} of code (${level.lines} of $_lines)',
      ] else if (hits > 0)
        '${category == 'framework' || category == 'library' ? 'import or add it' : 'use it'} in ${more(hits, 'more commit')} (${level.hits} of $_hits)',
    ];
    return needs.isEmpty ? "You've met L2's rules; it updates at your next sync." : "To reach L2, ${needs.join(' and ')}. Held commits count once they're reviewed.";
  }
}

typedef MySkills = ({List<MySkill> skills, int held, bool connected, bool syncing});

final mySkillsProvider = FutureProvider.autoDispose<MySkills>((ref) async {
  final work = ref.watch(apiClientProvider).work;
  final (mine, github) = await (work.mySkills(MySkillsRequest()), work.githubOverview(GithubOverviewRequest())).wait;
  final names = await _names(work, mine.skills.map((s) => s.skillId));
  final skills = [
    for (final s in mine.skills)
      if (names[s.skillId] case final known? when s.level >= 1) MySkill(name: known.name, category: known.category, level: s),
  ];
  // The strongest first, then the latest used.
  skills.sort((a, b) {
    final byLevel = b.at - a.at;
    if (byLevel != 0) return byLevel;
    final byUse = b.level.lastUsedAt.compareTo(a.level.lastUsedAt);
    return byUse != 0 ? byUse : a.name.compareTo(b.name);
  });
  return (skills: skills, held: mine.heldCommits, connected: github.connected, syncing: const {'queued', 'running'}.contains(github.sync.status));
});

Future<Map<String, SkillCatalogueResponse_Skill>> _names(WorkServiceClient work, Iterable<String> ids) async {
  final wanted = ids.toSet();
  if (wanted.isEmpty) return const {};
  return {for (final s in (await work.skillCatalogue(SkillCatalogueRequest(skillIds: wanted))).skills) s.id: s};
}

/// What the student named themselves and hasn't proved: only they see these.
final claimedSkillsProvider = FutureProvider.autoDispose<List<SkillCatalogueResponse_Skill>>((ref) async {
  final work = ref.watch(apiClientProvider).work;
  final claimed = (await work.claimedSkills(ClaimedSkillsRequest())).skillIds;
  final names = await _names(work, claimed);
  return [for (final id in claimed) names[id] ?? SkillCatalogueResponse_Skill(id: id, name: id)]..sort((a, b) => a.name.compareTo(b.name));
});

final skillEvidenceProvider = FutureProvider.autoDispose.family<SkillEvidenceResponse, String>(
  (ref, skillId) => ref.watch(apiClientProvider).work.skillEvidence(SkillEvidenceRequest(skillId: skillId)),
);

const proofLabels = {
  'code_check': 'Code check passed',
  'pull_request': 'Pull request',
  'ai_pull_request': 'Your pull request, AI-assisted',
  'contribution': 'Confirmed contribution',
  'endorsement': 'Endorsement tied to your work',
};

const _detectors = {'file': 'file', 'path': 'config', 'manifest': 'added as a dependency', 'import': 'imported'};

/// "12 lines of code, imported".
String foundBy(SkillEvidenceResponse_Item item) =>
    [for (final d in item.detectors) d == 'lines' ? '${item.lines} ${item.lines == 1 ? 'line' : 'lines'} of code' : _detectors[d] ?? d].join(', ');

/// Why a commit doesn't count.
const exclusions = {
  'merge': 'Merge commit',
  'too_many_files': 'Touches more than 100 files',
  'rename_only': 'Only renames files',
  'formatting_only': 'Only reformats code',
  'bulk_import': 'First commit importing a whole project (counts as present only)',
  'rewritten': 'Removed from the history',
  'review': 'Not counted after review',
};

/// The AI agent's name for the identity on a commit.
String agentName(String identity) {
  final id = identity.toLowerCase();
  if (id.contains('anthropic') || id.startsWith('claude')) return 'Claude';
  if (id.contains('copilot')) return 'GitHub Copilot';
  if (id.contains('devin')) return 'Devin';
  if (id.contains('cursor')) return 'Cursor';
  if (id.contains('codex') || id.contains('openai')) return 'Codex';
  return 'an AI agent';
}
