import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/features/me/shared/paged.dart';
import 'package:skilient/features/me/shared/phone_data.dart';
import 'package:skilient/gen/skilient/people/v1/people.pb.dart' show ListUniversitiesRequest, SearchPeopleRequest, SearchPeopleResponse_Result, University;
import 'package:skilient/gen/skilient/work/v1/work.pb.dart' show SearchVenturesRequest, SkillCatalogueRequest, SkillCatalogueResponse_Skill, VentureSummary;
import 'package:skilient/providers.dart';
import 'package:skilient/shared/people_cards.dart';

/// Searching for people, projects and startups (web's lib/data/explore.ts). What can be seen, the shortest search and
/// how often are the services' rules.

const explorePage = 20;

/// Web stops here too: a longer list is a search that needs more words.
const _lastOffset = 200;

@immutable
class ExploreFilters {
  const ExploreFilters({this.department = '', this.batch = 0, this.skill = '', this.university = ''});

  final String department;

  /// A graduation year; 0 for any.
  final int batch;

  /// A skill's id.
  final String skill;

  /// A university's slug.
  final String university;

  bool get none => this == const ExploreFilters();

  ExploreFilters copyWith({String? department, int? batch, String? skill, String? university}) =>
      ExploreFilters(department: department ?? this.department, batch: batch ?? this.batch, skill: skill ?? this.skill, university: university ?? this.university);

  @override
  bool operator ==(Object other) => other is ExploreFilters && other.department == department && other.batch == batch && other.skill == skill && other.university == university;

  @override
  int get hashCode => Object.hash(department, batch, skill, university);
}

typedef PersonResult = ({SearchPeopleResponse_Result result, String? tier});
typedef PeopleSearch = ({String q, ExploreFilters filters});
typedef VentureSearch = ({String q, String type, String skill, String university});

/// Web's words for a search refused for its speed, whichever service refused it.
String searchProblem(Object error) {
  final failure = ApiFailure.from(error);
  return const {'search_rate_limited', 'searching_too_fast'}.contains(failure.reason) ? "You're searching very fast. Wait a moment and try again." : failure.message;
}

final peopleSearchProvider = AsyncNotifierProvider.autoDispose.family<PeopleSearchNotifier, Paged<PersonResult>, PeopleSearch>(PeopleSearchNotifier.new);

class PeopleSearchNotifier extends PagedNotifier<PersonResult> {
  PeopleSearchNotifier(this.search);

  final PeopleSearch search;

  @override
  Future<PageOf<PersonResult>> page(List<PersonResult> before) async {
    final f = search.filters;
    final cards = ref.read(peopleCardsProvider);
    final reply = await ref
        .read(apiClientProvider)
        .people
        .searchPeople(SearchPeopleRequest(q: search.q, department: f.department, skill: f.skill, university: f.university, batch: f.batch, offset: before.length));
    // A list without its tiers is still the list.
    final tiers = await cards.tiers(reply.results.map((r) => r.person.userId)).catchError((Object _) => const <String, String>{});
    return (items: [for (final r in reply.results) (result: r, tier: tiers[r.person.userId])], more: _more(before.length, reply.results.length));
  }
}

final ventureSearchProvider = AsyncNotifierProvider.autoDispose.family<VentureSearchNotifier, Paged<VentureSummary>, VentureSearch>(VentureSearchNotifier.new);

class VentureSearchNotifier extends PagedNotifier<VentureSummary> {
  VentureSearchNotifier(this.search);

  final VentureSearch search;

  @override
  Future<PageOf<VentureSummary>> page(List<VentureSummary> before) async {
    final work = ref.read(apiClientProvider).work;
    // The filter is a slug, as people wants it; work wants the id.
    final university = search.university.isEmpty ? null : (await ref.read(universitiesProvider.future)).where((u) => u.slug == search.university).firstOrNull;
    final reply = await work.searchVentures(
      SearchVenturesRequest(q: search.q, type: search.type, skillId: search.skill, universityId: university?.id ?? '', offset: before.length),
    );
    return (items: reply.ventures, more: _more(before.length, reply.ventures.length));
  }
}

bool _more(int before, int got) => got == explorePage && before + explorePage <= _lastOffset;

final universitiesProvider = FutureProvider<List<University>>((ref) async => (await ref.watch(apiClientProvider).people.listUniversities(ListUniversitiesRequest())).universities);

/// Every skill there is, by name.
final skillCatalogueProvider = FutureProvider<List<SkillCatalogueResponse_Skill>>((ref) async {
  final skills = (await ref.watch(apiClientProvider).work.skillCatalogue(SkillCatalogueRequest())).skills;
  return [...skills]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
});

/// The last searches, newest first. Only on this phone, and gone at sign-out.
final recentSearchesProvider = AsyncNotifierProvider<RecentSearches, List<String>>(RecentSearches.new);

class RecentSearches extends AsyncNotifier<List<String>> {
  static const most = 8;

  @override
  Future<List<String>> build() async {
    // Someone else's are never shown.
    ref.watch(viewerIdProvider);
    return _parse(await ref.watch(personalDataProvider).read(PersonalData.searches));
  }

  static List<String> _parse(Object? value) => [
    if (value is List)
      for (final item in value)
        if (item is String) item,
  ];

  Future<void> add(String search) async {
    final q = search.trim();
    if (q.length < 2) return;
    await _change((now) => [q, ...now.where((s) => s.toLowerCase() != q.toLowerCase())].take(most).toList());
  }

  Future<void> remove(String search) => _change(
    (now) => [
      for (final s in now)
        if (s != search) s,
    ],
  );
  Future<void> clear() => _change((_) => const []);

  Future<void> _change(List<String> Function(List<String> now) change) async {
    state = AsyncData(change(state.value ?? const []));
    await ref.read(personalDataProvider).update(PersonalData.searches, (now) => change(_parse(now)));
  }
}
