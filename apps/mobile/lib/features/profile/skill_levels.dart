/// Evidence levels as students see them (apps/web/lib/skills/levels.ts).
library;

import 'package:flutter/widgets.dart';
import 'package:skilient/core/ui/ui.dart';

typedef SkillLevelInfo = ({String name, String own, String other, String rule, String ownRule});

/// `rule` is about someone else and `ownRule` speaks to the owner.
const skillLevels = <int, SkillLevelInfo>{
  1: (
    name: 'Present',
    own: 'Found in your repos',
    other: 'Found in their repos',
    rule: 'Detected in a repository they own or have committed to.',
    ownRule: 'Detected in a repository you own or have committed to.',
  ),
  2: (
    name: 'Authored',
    own: "You've written this",
    other: 'Written by them',
    rule: 'Commits on 3+ separate days. Needs 150+ lines of code (languages) or 3+ imports (frameworks, libraries, tools).',
    ownRule: 'Your commits on 3+ separate days. Needs 150+ lines of code (languages) or 3+ imports (frameworks, libraries, tools).',
  ),
  3: (
    name: 'Corroborated',
    own: 'Teammate-confirmed or merged PR',
    other: 'Teammate-confirmed or merged PR',
    rule: "A teammate confirmed a tagged contribution, or a pull request using it merged into someone else's repo.",
    ownRule: "A teammate confirmed your tagged contribution, or your pull request merged into someone else's repo.",
  ),
  4: (
    name: 'Demonstrated',
    own: 'Vouched for',
    other: 'Vouched for',
    rule: 'Two different teammates vouched for it, each tied to a contribution that shows it.',
    ownRule: 'Two different teammates vouched for you, each tied to one of your contributions.',
  ),
};

/// In the order they are shown: one skill's category, and the heading over several.
const skillCategories = {
  'language': (one: 'Language', many: 'Languages'),
  'framework': (one: 'Framework', many: 'Frameworks'),
  'library': (one: 'Library', many: 'Libraries'),
  'tool': (one: 'Tool', many: 'Tools'),
  'platform': (one: 'Platform', many: 'Platforms'),
  'practice': (one: 'Practice', many: 'Practices'),
};

/// One icon for each level, so that it never rests on colour alone.
IconData skillLevelIcon(int level) => switch (level) {
  1 => Ph.folderSimple,
  2 => Ph.code,
  3 => Ph.usersThreeFill,
  4 => Ph.sealCheckFill,
  _ => Ph.lockSimple,
};

const _l2Days = 3;
const _l2Lines = 150;
const _l2Hits = 3;

String _more(int n, String one) => '$n more $one${n == 1 ? '' : 's'}';

/// How the owner reaches the next level, from their own counts; null at the top.
String? nextSkillStep(int level, String category, {required int activeDays, required int lines, required int hits}) {
  if (level == 2) return "To reach L3 (corroborated), get a PR merged into someone else's repo, or have a teammate confirm a tagged venture contribution.";
  if (level == 3) return 'To reach L4, get endorsements from two teammates tied to your contributions.';
  if (level > 3) return null;
  final what = category == 'framework' || category == 'library' ? 'import or add it' : 'use it';
  final needs = [
    if (activeDays < _l2Days) 'commit it on ${_more(_l2Days - activeDays, 'day')} ($activeDays of $_l2Days)',
    if (category == 'language') ...[
      if (lines < _l2Lines) 'write ${_more(_l2Lines - lines, 'line')} of code ($lines of $_l2Lines)',
    ] else if (hits < _l2Hits)
      '$what in ${_more(_l2Hits - hits, 'commit')} ($hits of $_l2Hits)',
  ];
  return needs.isEmpty ? "You've met L2's rules; it updates at your next sync." : "To reach L2, ${needs.join(' and ')}. Held commits count once they're reviewed.";
}

/// Why a commit doesn't count, in the student's words.
const exclusionLabels = {
  'merge': 'Merge commit',
  'too_many_files': 'Touches more than 100 files',
  'rename_only': 'Only renames files',
  'formatting_only': 'Only reformats code',
  'bulk_import': 'First commit importing a whole project (counts as present only)',
  'rewritten': 'Removed from the history',
  'review': 'Not counted after review',
};

const detectorLabels = {'file': 'file', 'path': 'config', 'manifest': 'added as a dependency', 'import': 'imported'};

const proofLabels = {
  'code_check': 'Code check passed',
  'pull_request': 'Pull request',
  'ai_pull_request': 'Your pull request, AI-assisted',
  'contribution': 'Confirmed contribution',
  'endorsement': 'Endorsement tied to your work',
};

/// The name of the agent that wrote a commit.
String agentName(String identity) {
  final id = identity.toLowerCase();
  if (id.contains('anthropic') || id.startsWith('claude')) return 'Claude';
  if (id.contains('copilot')) return 'GitHub Copilot';
  if (id.contains('devin')) return 'Devin';
  if (id.contains('cursor')) return 'Cursor';
  if (id.contains('codex') || id.contains('openai')) return 'Codex';
  return 'an AI agent';
}
