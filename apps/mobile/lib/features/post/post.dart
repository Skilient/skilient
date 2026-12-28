import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:skilient/gen/skilient/content/v1/content.pb.dart';
import 'package:skilient/shared/time.dart';

/// Web's limits (apps/web/lib/actions/posts.ts and community.ts). The services check every one again.
const postMax = 2000;
const commentMax = 1000;
const postImagesMax = 4;
const pollOptionMax = 80;
const pollOptionsMax = 4;
const pollDaysMax = 7;
const shareChatsMax = 5;
const shareNoteMax = 1000;

/// The kinds of post the micro-survey runs on (apps/web/lib/posts/constants.ts).
const surveyedTypes = {'general', 'invite', 'event', 'shipped'};

const postTypeLabels = {'invite': 'Venture invite', 'announcement': 'Announcement', 'event': 'Event', 'poll': 'Poll', 'shipped': 'Shipped'};

/// What became of a card after "Not for me" or "Mute": it folds into a line with Undo.
enum Folded { hidden, muted }

/// The reader's micro-survey question on a post.
@immutable
class PostSurvey {
  const PostSurvey({required this.question, this.answer, this.canChange = false});

  final String question;

  /// Null until it is answered.
  final bool? answer;
  final bool canChange;
}

/// The venture on an invite or a shipped post, as content sends it (web's `PostVenture`).
@immutable
class PostVenture {
  const PostVenture({
    required this.id,
    required this.title,
    required this.startup,
    required this.status,
    required this.members,
    required this.teamSize,
    required this.isMember,
    required this.application,
    required this.roles,
    required this.team,
  });

  final String id, title, status;
  final bool startup, isMember;
  final int members, teamSize;

  /// The reader's own application: pending, accepted, ... or empty.
  final String application;
  final List<({String title, int open})> roles;

  /// Empty except on a shipped post. A username is empty where the reader can't open the profile.
  final List<({String name, String username})> team;

  bool get takesApplications => status == 'recruiting' || status == 'in_progress';
  int get openPlaces => roles.fold(0, (sum, role) => sum + role.open);

  static PostVenture? read(String json) {
    final v = readObject(json);
    if (v == null) return null;
    return PostVenture(
      id: '${v['id']}',
      title: '${v['title']}',
      startup: v['type'] == 'startup',
      status: '${v['status']}',
      members: _int(v['members']),
      teamSize: _int(v['team_size']),
      isMember: v['is_member'] == true,
      application: v['my_application'] is String ? v['my_application']! as String : '',
      roles: [for (final r in _objects(v['roles'])) (title: '${r['title']}', open: _int(r['open']))],
      team: [for (final m in _objects(v['team'])) (name: '${m['name']}', username: m['username'] is String ? m['username']! as String : '')],
    );
  }
}

/// The society a post was made as.
@immutable
class PostSociety {
  const PostSociety({required this.slug, required this.name, required this.logoPath});

  final String slug, name, logoPath;

  static PostSociety? read(String json) {
    final s = readObject(json);
    return s == null ? null : PostSociety(slug: '${s['slug']}', name: '${s['name']}', logoPath: s['logo_path'] is String ? s['logo_path']! as String : '');
  }
}

/// A JSON object some services send as text; null for an empty or unreadable one.
Map<String, Object?>? readObject(String json) {
  if (json.isEmpty) return null;
  try {
    final value = jsonDecode(json);
    return value is Map<String, Object?> ? value : null;
  } on FormatException {
    return null;
  }
}

/// The objects in a JSON list, as text or already read.
List<Map<String, Object?>> readObjects(String json) {
  try {
    return _objects(jsonDecode(json.isEmpty ? '[]' : json));
  } on FormatException {
    return const [];
  }
}

List<Map<String, Object?>> _objects(Object? value) => value is List ? value.whereType<Map<String, Object?>>().toList() : const [];
int _int(Object? value) => value is num ? value.toInt() : 0;

/// A post as its card shows it: content's card with the author's tier and the reader's survey.
@immutable
class Post {
  Post(this.card, {this.tier, this.survey, this.publicLine = const [], this.folded}) : venture = PostVenture.read(card.ventureJson), society = PostSociety.read(card.societyJson);

  const Post._(this.card, this.tier, this.survey, this.publicLine, this.folded, this.venture, this.society);

  /// Never changed in place: [withCard] works on a copy.
  final PostCard card;
  final String? tier;
  final PostSurvey? survey;

  /// "12 people find this informative": only the parts with three or more ticks.
  final List<SurveyForPostsResponse_PublicPart> publicLine;
  final Folded? folded;

  /// Null when the venture is gone, or the reader may no longer see it.
  final PostVenture? venture;
  final PostSociety? society;

  String get id => card.id;
  bool get isGlobal => card.audience == 'global';
  bool get surveyed => surveyedTypes.contains(card.type);

  /// Whose post it is on its face: the society's when it was posted as one.
  String get byline => society?.name ?? card.authorName;

  bool pinnedAt(DateTime now) => parseTime(card.pinnedUntil)?.isAfter(now) ?? false;

  Post withCard(void Function(PostCard card) change) {
    final copy = card.deepCopy();
    change(copy);
    return Post._(copy, tier, survey, publicLine, folded, venture, society);
  }

  Post withSurvey(PostSurvey? survey) => Post._(card, tier, survey, publicLine, folded, venture, society);
  Post withFolded(Folded? folded) => Post._(card, tier, survey, publicLine, folded, venture, society);
}

/// "12 people find this informative · 8 find this interesting" (web's `formatPublicLine`).
String publicLineText(List<SurveyForPostsResponse_PublicPart> parts) =>
    [for (final (i, p) in parts.indexed) '${p.count} ${i > 0 ? '' : (p.count == 1 ? 'person ' : 'people ')}${p.phrase}'].join(' · ');

/// RSVPs close six hours after an event starts.
bool eventIsPast(PostCard_Event event, DateTime now) => parseTime(event.startsAt)?.isBefore(now.subtract(const Duration(hours: 6))) ?? false;
