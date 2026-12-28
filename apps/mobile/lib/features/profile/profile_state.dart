import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/features/post/post.dart' show readObjects;
import 'package:skilient/features/post/post_list.dart';
import 'package:skilient/features/post/posts.dart';
import 'package:skilient/gen/skilient/content/v1/content.pb.dart';
import 'package:skilient/gen/skilient/credentials/v1/credentials.pb.dart';
import 'package:skilient/gen/skilient/people/v1/people.pb.dart';
import 'package:skilient/gen/skilient/work/v1/work.pb.dart' hide Media;
import 'package:skilient/providers.dart';
import 'package:skilient/shared/people_cards.dart';
import 'package:skilient/shared/time.dart';

/// What this reader may see of someone: people decides (web's `ProfileLookup`).
sealed class ProfileLookup {
  const ProfileLookup();
}

class FullProfile extends ProfileLookup {
  const FullProfile(this.profile, {this.githubLogin = '', this.tier = ''});

  final GetProfileResponse_Full profile;

  /// Both empty when there is none.
  final String githubLogin, tier;
}

/// Name, department and batch only: their visibility leaves this reader out.
class RestrictedProfile extends ProfileLookup {
  const RestrictedProfile(this.card, {this.tier = ''});

  final GetProfileResponse_Card card;
  final String tier;
}

/// Nobody by that name, or a block between the two.
class MissingProfile extends ProfileLookup {
  const MissingProfile();
}

/// More than 300 profiles opened today.
class TooManyProfiles extends ProfileLookup {
  const TooManyProfiles();
}

final _username = RegExp(r'^[a-z0-9_]{3,30}$');

final profileProvider = FutureProvider.autoDispose.family<ProfileLookup, String>((ref, rawUsername) async {
  final username = rawUsername.toLowerCase();
  if (!_username.hasMatch(username)) return const MissingProfile();
  final api = ref.watch(apiClientProvider);
  final people = ref.watch(peopleCardsProvider);
  Future<String> tier(String userId) async {
    try {
      return (await people.tiers([userId]))[userId] ?? '';
    } on Object {
      return '';
    }
  }

  Future<String> github(String userId) async {
    try {
      return (await api.work.githubLoginOf(GithubLoginOfRequest(userId: userId))).login;
    } on Object {
      return '';
    }
  }

  final GetProfileResponse reply;
  try {
    reply = await api.people.getProfile(GetProfileRequest(username: username));
  } catch (error) {
    if (ApiFailure.from(error).reason == 'profile_views_limited') return const TooManyProfiles();
    rethrow;
  }
  if (reply.hasFull()) {
    final [login, rank] = await Future.wait([github(reply.full.userId), tier(reply.full.userId)]);
    return FullProfile(reply.full, githubLogin: login, tier: rank);
  }
  if (reply.hasCard()) return RestrictedProfile(reply.card, tier: await tier(reply.card.userId));
  return const MissingProfile();
});

/// Where two people stand: `self`, `friends`, `sent`, `received`, `blocked`, `none`, or empty when it can't be known.
typedef Relation = ({String state, String requestId});

final relationProvider = FutureProvider.autoDispose.family<Relation, String>((ref, username) async {
  final reply = await ref.watch(apiClientProvider).people.friendshipState(FriendshipStateRequest(username: username));
  return (state: reply.state, requestId: reply.requestId);
});

/// Whose sections: the owner also sees what is behind them.
typedef ProfileOf = ({String userId, bool isOwner});

@immutable
class ProfileSkill {
  const ProfileSkill({required this.id, required this.name, required this.category, required this.level, required this.peerVerified, this.lastUsed, this.counts});

  final String id, name, category;
  final int level;
  final bool peerVerified;
  final DateTime? lastUsed;

  /// The owner's own numbers; others see the level only.
  final SkillLevel? counts;
}

/// A profile's skills from L1 up, strongest first, with how many of the owner's commits wait for a review.
typedef ProfileSkills = ({List<ProfileSkill> skills, int held});

final profileSkillsProvider = FutureProvider.autoDispose.family<ProfileSkills, ProfileOf>((ref, of) async {
  final work = ref.watch(apiClientProvider).work;
  final List<ProfileSkill> skills;
  var held = 0;
  Future<Map<String, SkillCatalogueResponse_Skill>> names(Iterable<String> ids) async {
    if (ids.isEmpty) return const {};
    return {for (final s in (await work.skillCatalogue(SkillCatalogueRequest(skillIds: ids.toSet()))).skills) s.id: s};
  }

  if (of.isOwner) {
    final mine = await work.mySkills(MySkillsRequest());
    held = mine.heldCommits;
    final known = await names(mine.skills.map((s) => s.skillId));
    skills = [
      for (final s in mine.skills)
        if (known[s.skillId] case final skill?)
          ProfileSkill(id: s.skillId, name: skill.name, category: skill.category, level: s.level, peerVerified: s.peerVerified, lastUsed: parseTime(s.lastUsedAt), counts: s),
    ];
  } else {
    final rows = (await work.skillsOf(SkillsOfRequest(userIds: [of.userId]))).skills.where((s) => s.level >= 1).toList();
    final known = await names(rows.map((s) => s.skillId));
    skills = [
      for (final s in rows)
        if (known[s.skillId] case final skill?) ProfileSkill(id: s.skillId, name: skill.name, category: skill.category, level: s.level, peerVerified: s.peerVerified),
    ];
  }
  skills.sort((a, b) {
    if (a.level != b.level) return b.level - a.level;
    final used = (b.lastUsed ?? DateTime(0)).compareTo(a.lastUsed ?? DateTime(0));
    return used != 0 ? used : a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });
  return (skills: skills, held: held);
});

/// The commits and proofs behind one of your own skills.
final skillEvidenceProvider = FutureProvider.autoDispose.family<SkillEvidenceResponse, String>(
  (ref, skillId) => ref.watch(apiClientProvider).work.skillEvidence(SkillEvidenceRequest(skillId: skillId)),
);

@immutable
class Endorsement {
  const Endorsement({required this.row, required this.name, this.username = '', this.avatarUrl});

  final EndorsementsForResponse_Entry row;
  final String name;

  /// Both empty when the endorser's profile can't be opened.
  final String username;
  final String? avatarUrl;
}

/// The endorsements of one skill. Two different teammates make it peer-verified; a hidden one doesn't count.
@immutable
class SkillEndorsements {
  const SkillEndorsements({required this.skill, required this.items});

  final String skill;
  final List<Endorsement> items;

  int get endorsers => {
    for (final e in items)
      if (!e.row.hidden) e.row.endorserId,
  }.length;
  bool get peerVerified => endorsers >= 2;
}

final endorsementsProvider = FutureProvider.autoDispose.family<List<SkillEndorsements>, String>((ref, userId) async {
  final people = ref.watch(peopleCardsProvider);
  final rows = (await ref.watch(apiClientProvider).work.endorsementsFor(EndorsementsForRequest(userId: userId))).endorsements;
  final cards = await people.cards(rows.map((e) => e.endorserId));
  final bySkill = <String, List<Endorsement>>{};
  for (final e in rows) {
    final card = cards[e.endorserId];
    bySkill
        .putIfAbsent(e.skillName, () => [])
        .add(Endorsement(row: e, name: card?.name ?? 'A teammate', username: e.endorserVisible ? card?.username ?? '' : '', avatarUrl: e.endorserVisible ? card?.avatarUrl : null));
  }
  return [for (final MapEntry(key: skill, value: items) in bySkill.entries) SkillEndorsements(skill: skill, items: items)]
    ..sort((a, b) => a.endorsers != b.endorsers ? b.endorsers - a.endorsers : a.skill.compareTo(b.skill));
});

const _recordKinds = {
  'attended': 'Attended',
  'completed': 'Completed',
  'result': 'Result',
  'office_bearer': 'Office bearer',
  'volunteer': 'Volunteer',
  'venture_completed': 'Venture completed',
};

/// "Result: Ideathon 2026", unless the title says so already (web's `recordEntryTitle`).
String recordTitle(String kind, String title) {
  final label = _recordKinds[kind];
  final name = title.trim();
  if (label == null || RegExp('^${RegExp.escape(label)}([ :]|\$)', caseSensitive: false).hasMatch(name)) return name;
  return '$label: $name';
}

/// "ABCDE-FGHIJ".
String recordCode(String code) => code.length <= 5 ? code : '${code.substring(0, 5)}-${code.substring(5)}';

/// A certificate on a profile: uploaded and approved, or signed by the event's host.
@immutable
class ProfileCredential {
  const ProfileCredential({
    required this.title,
    required this.issuer,
    required this.issued,
    this.expires,
    this.recognised = false,
    this.verifyUrl = '',
    this.code = '',
    this.entryId = '',
    this.line = '',
  });

  final String title, issuer;
  final DateTime? issued, expires;

  /// An issuer Skilient knows.
  final bool recognised;
  final String verifyUrl;

  /// The rest are for a signed one: its public code, its Record entry, and what it says.
  final String code, entryId, line;

  bool get signed => code.isNotEmpty;
}

String _text(Object? value) => value is String ? value : '';

/// Uploaded credentials and signed event certificates, newest first (web's `getProfileCredentials`).
final profileCredentialsProvider = FutureProvider.autoDispose.family<List<ProfileCredential>, String>((ref, userId) async {
  final api = ref.watch(apiClientProvider);
  Future<List<Map<String, Object?>>> certificates() async {
    try {
      return readObjects((await api.credentials.profileCertificates(ProfileCertificatesRequest(userId: userId))).json);
    } on Object {
      return const [];
    }
  }

  final signed = certificates();
  final uploaded = (await api.work.credentialsFor(CredentialsForRequest(userId: userId))).credentials;
  return [
    for (final c in uploaded)
      ProfileCredential(title: c.title, issuer: c.issuer, issued: parseTime(c.issuedOn), expires: parseTime(c.expiresOn), recognised: c.recognised, verifyUrl: c.verifyUrl),
    for (final e in await signed)
      ProfileCredential(
        title: recordTitle(_text(e['kind']), _text(e['title'])),
        issuer: _text(e['issuer_name']),
        issued: parseTime(_text(e['occurred_on'])),
        code: _text(e['code']),
        entryId: _text(e['id']),
        line: _text(e['line']),
      ),
  ]..sort((a, b) => (b.issued ?? DateTime(0)).compareTo(a.issued ?? DateTime(0)));
});

typedef RecordHighlight = ({String title, String issuer, String line, DateTime? date, String code});

/// The Record entries someone pinned to their profile.
final recordHighlightsProvider = FutureProvider.autoDispose.family<List<RecordHighlight>, String>((ref, userId) async {
  try {
    final reply = await ref.watch(apiClientProvider).credentials.recordHighlights(RecordHighlightsRequest(userId: userId));
    return [
      for (final e in readObjects(reply.json))
        (
          title: recordTitle(_text(e['kind']), _text(e['title'])),
          issuer: _text(e['issuer_name']),
          line: _text(e['line']),
          date: parseTime(_text(e['occurred_on'])),
          code: _text(e['code']),
        ),
    ];
  } on Object {
    // The rest of the profile stands without them, as on web.
    return const [];
  }
});

/// A venture on the Ventures tab; its page is the website's.
typedef ProfileVenture = ({String id, String title, String status, String detail});

String _contributions(int n) => '$n ${n == 1 ? 'contribution' : 'contributions'}';

/// The ventures someone is on, then those they left where teammates had confirmed their work.
final profileVenturesProvider = FutureProvider.autoDispose.family<List<ProfileVenture>, String>((ref, userId) async {
  final work = ref.watch(apiClientProvider).work;
  final asked = work.contributionSummary(ContributionSummaryRequest(userId: userId));
  final results = await Future.wait([work.profileVentures(ProfileVenturesRequest(userId: userId)), asked]);
  final ventures = (results[0] as ProfileVenturesResponse).ventures;
  final summary = {for (final s in (results[1] as ContributionSummaryResponse).ventures) s.ventureId: s};
  const roles = {'lead': 'Lead', 'developer': 'Developer', 'designer': 'Designer', 'researcher': 'Researcher'};
  final current = {for (final v in ventures) v.id};
  final left = [
    for (final s in summary.values)
      if (s.verified > 0 && !current.contains(s.ventureId)) s.ventureId,
  ];
  // Only the titles of those this reader may see come back.
  final former = left.isEmpty ? const <VentureTitlesResponse_Entry>[] : (await work.ventureTitles(VentureTitlesRequest(ventureIds: left))).ventures.toList();
  return [
    for (final v in ventures)
      (
        id: v.id,
        title: v.title,
        status: v.status,
        detail: [
          v.type == 'startup' ? 'Startup' : 'Project',
          v.isOwner ? 'Owner' : roles[v.teamRole] ?? 'Member',
          if (summary[v.id] case final s?) '${_contributions(s.entries)}, ${s.verified} peer-verified',
        ].join(' · '),
      ),
    for (final v in former..sort((a, b) => a.title.compareTo(b.title)))
      (
        id: v.ventureId,
        title: v.title,
        status: '',
        detail: 'Former member · ${summary[v.ventureId]!.verified} peer-verified ${summary[v.ventureId]!.verified == 1 ? 'contribution' : 'contributions'}',
      ),
  ];
});

/// Someone's posts that this reader can see, newest first.
final activityProvider = NotifierProvider.autoDispose.family<ActivityController, PostListState, String>(ActivityController.new);

class ActivityController extends PostListController {
  ActivityController(this.userId);

  final String userId;

  /// The cursor is the last post's time and id, as web writes it.
  @override
  Future<PostPage> fetch(String cursor) async {
    final at = cursor.split('|');
    final reply = await ref
        .read(apiClientProvider)
        .content
        .listPosts(ListPostsRequest(scope: 'author', filter: 'all', authorId: userId, before: at.first, beforeId: at.length > 1 ? at[1] : '', limit: postPageSize));
    if (!ref.mounted) return (ids: const <String>[], next: '', pinned: const <String>[]);
    final ids = await ref.read(postsProvider.notifier).load([for (final p in reply.posts) p.id]);
    final last = reply.posts.lastOrNull;
    return (ids: ids, next: last == null || reply.posts.length < postPageSize ? '' : '${last.createdAt}|${last.id}', pinned: const <String>[]);
  }
}
