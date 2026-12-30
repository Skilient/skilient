import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/features/auth/auth_rules.dart';
import 'package:skilient/gen/skilient/identity/v1/identity.pb.dart' show PersonalEmailDomainsRequest;
import 'package:skilient/gen/skilient/people/v1/people.pb.dart' show DomainDirectoryRequest, ListUniversitiesRequest, University;
import 'package:skilient/providers.dart';

/// Which universities own which email domains, and the webmail domains nobody signs up with (web's
/// `DomainDirectory`, apps/web/lib/auth/email-domain.ts).
class UniversityDirectory {
  const UniversityDirectory({required this.domains, this.personal = const {}});

  final Map<String, List<University>> domains;
  final Set<String> personal;

  Detection detect(String email) {
    final domain = emailDomain(email);
    if (domain == null) return const Detection(DetectionKind.none);
    if (personal.contains(domain)) return Detection(DetectionKind.personal, domain: domain);
    final owners = domains[domain] ?? const [];
    if (owners.isEmpty) return Detection(DetectionKind.unknown, domain: domain);
    final live = [
      for (final u in owners)
        if (u.live) u,
    ];
    return live.isEmpty ? Detection(DetectionKind.notLive, domain: domain, universities: owners) : Detection(DetectionKind.match, domain: domain, universities: live);
  }

  /// The live university domain [domain] was probably meant to be: at most two letters off, or without its ".pk".
  String? closest(String domain) {
    if (domain.length < 4) return null;
    String? best;
    var bestDistance = 3;
    for (final MapEntry(key: candidate, value: owners) in domains.entries) {
      if (!owners.any((u) => u.live)) continue;
      if (candidate == domain) return null;
      final distance = candidate == '$domain.pk' ? 1 : _distance(domain, candidate);
      if (distance < bestDistance) {
        best = candidate;
        bestDistance = distance;
      }
    }
    return best;
  }

  /// Levenshtein.
  static int _distance(String a, String b) {
    var previous = [for (var i = 0; i <= a.length; i++) i];
    for (var j = 1; j <= b.length; j++) {
      final current = [j];
      for (var i = 1; i <= a.length; i++) {
        final swap = previous[i - 1] + (a[i - 1] == b[j - 1] ? 0 : 1);
        final step = (previous[i] < current[i - 1] ? previous[i] : current[i - 1]) + 1;
        current.add(swap < step ? swap : step);
      }
      previous = current;
    }
    return previous.last;
  }
}

enum DetectionKind {
  /// Nothing to say yet: empty, or not an address so far.
  none,
  personal,
  unknown,

  /// A known university that students can't join yet.
  notLive,
  match,
}

class Detection {
  const Detection(this.kind, {this.domain = '', this.universities = const []});

  final DetectionKind kind;
  final String domain;
  final List<University> universities;

  /// Web's line for each result; null when there is nothing wrong.
  String? get message => switch (kind) {
    DetectionKind.personal => 'Use your university email.',
    DetectionKind.unknown => "Your university isn't on Skilient yet.",
    DetectionKind.notLive => "${universities.length == 1 ? universities.first.name : 'Your university'} isn't on Skilient yet.",
    DetectionKind.none || DetectionKind.match => null,
  };
}

/// Loaded once for the sign-up form. Without it the form still works: the server decides.
final universityDirectoryProvider = FutureProvider<UniversityDirectory>((ref) async {
  final api = ref.watch(apiClientProvider);
  final (directory, personal) = await (api.people.domainDirectory(DomainDirectoryRequest()), api.identity.personalEmailDomains(PersonalEmailDomainsRequest())).wait;
  final domains = <String, List<University>>{};
  for (final entry in directory.entries) {
    if (entry.hasUniversity()) (domains[entry.domain] ??= []).add(entry.university);
  }
  return UniversityDirectory(domains: domains, personal: personal.domains.toSet());
});

/// The live universities that share an address's domain, for `choose_university`.
Future<List<University>> universitiesFor(ApiClient api, String email) async =>
    [...(await api.people.listUniversities(ListUniversitiesRequest(domain: emailDomain(email) ?? ''))).universities.where((u) => u.live)]..sort((a, b) => a.name.compareTo(b.name));
