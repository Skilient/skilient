/// "@name" while it is typed in a comment (apps/web/lib/posts/mentions.ts).
library;

/// Someone to suggest: in the conversation already, or a friend.
typedef MentionCandidate = ({String username, String name, String? avatarUrl, bool inThread});

/// The part being typed: from its `@` to the cursor.
typedef ActiveMention = ({int start, int end, String query});

final _typing = RegExp(r'(?:^|\s)@([a-z0-9_]{0,30})$', caseSensitive: false);

ActiveMention? findActiveMention(String text, int caret) {
  final end = caret.clamp(0, text.length);
  final match = _typing.firstMatch(text.substring(0, end));
  if (match == null) return null;
  final query = match.group(1)!.toLowerCase();
  return (start: end - query.length - 1, end: end, query: query);
}

/// The first of each username, in order.
List<MentionCandidate> mergeMentions(Iterable<MentionCandidate> candidates) {
  final seen = <String>{};
  return [
    for (final c in candidates)
      if (c.username.isNotEmpty && seen.add(c.username.toLowerCase())) c,
  ];
}

/// Those whose username or name starts with [query], then those that have it anywhere.
List<MentionCandidate> filterMentions(List<MentionCandidate> candidates, String query, {int limit = 6}) {
  final q = query.trim().toLowerCase();
  bool starts(MentionCandidate c) => c.username.toLowerCase().startsWith(q) || c.name.toLowerCase().startsWith(q);
  bool has(MentionCandidate c) => c.username.toLowerCase().contains(q) || c.name.toLowerCase().contains(q);
  return [...candidates.where(starts), ...candidates.where((c) => !starts(c) && has(c))].take(limit).toList();
}

({String text, int caret}) applyMention(String text, ActiveMention active, String username) {
  final insertion = '@$username ';
  return (text: text.replaceRange(active.start, active.end, insertion), caret: active.start + insertion.length);
}
