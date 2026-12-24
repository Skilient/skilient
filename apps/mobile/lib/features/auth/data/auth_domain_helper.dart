import 'package:flutter/foundation.dart';

/// Canonical student onboarding options and university email domain detection.
/// Mirrors `apps/web/lib/auth/email-domain.ts` and `apps/web/lib/profile/options.ts`.

const List<String> kDefaultDepartments = [
  'Accounting and Finance',
  'Architecture',
  'Artificial Intelligence',
  'Biotechnology',
  'Business Administration',
  'Chemical Engineering',
  'Chemistry',
  'Civil Engineering',
  'Computer Engineering',
  'Computer Science',
  'Cyber Security',
  'Data Science',
  'Economics',
  'Education',
  'Electrical Engineering',
  'Electronics Engineering',
  'English',
  'Environmental Sciences',
  'Fine Arts and Design',
  'Information Technology',
  'International Relations',
  'Law',
  'Management Sciences',
  'Mass Communication and Media',
  'Mathematics',
  'Mechanical Engineering',
  'Mechatronics Engineering',
  'Medicine and Health Sciences',
  'Pharmacy',
  'Physics',
  'Psychology',
  'Software Engineering',
  'Statistics',
  'Telecommunication Engineering',
  'Textile Engineering',
  'Other',
];

@immutable
class LookingForOption {
  const LookingForOption({
    required this.value,
    required this.label,
    required this.description,
  });

  final String value;
  final String label;
  final String description;
}

/// Exact `LOOKING_FOR` values accepted by `people/SaveLookingForStep`.
const List<LookingForOption> kLookingForOptions = [
  LookingForOption(
    value: 'teammates',
    label: 'Teammates',
    description: 'Find students to build ventures and coursework projects with.',
  ),
  LookingForOption(
    value: 'project',
    label: 'A project to join',
    description: 'Join an active campus venture or open engineering team.',
  ),
  LookingForOption(
    value: 'internship',
    label: 'An internship',
    description: 'Prepare a verified proof portfolio for summer or co-op roles.',
  ),
  LookingForOption(
    value: 'job',
    label: 'A job',
    description: 'Signal readiness for full-time graduate engineering roles.',
  ),
  LookingForOption(
    value: 'mentorship',
    label: 'Mentorship',
    description: 'Connect with experienced seniors and builders in your field.',
  ),
];

final RegExp kUsernameRegExp = RegExp(r'^[a-z0-9_]{3,30}$');
const String kUsernameHint =
    '3 to 30 characters: lowercase letters, numbers or underscores.';

final RegExp kEmailRegExp = RegExp(
  r'^[^\s@]+@([a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?(\.[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?)+)$',
);

final RegExp kSixDigitCodeRegExp = RegExp(r'^\d{6}$');
final RegExp kBackupCodeRegExp = RegExp(r'^[0-9a-z]{10}$');

/// Expected or actual graduation years, upcoming (+0..+4) first, then +5..+6,
/// then recent graduates (-1..-15).
List<int> graduationYears({DateTime? now}) {
  final year = (now ?? DateTime.now()).year;
  return [
    for (int y = year; y <= year + 4; y++) y,
    for (int y = year + 5; y <= year + 6; y++) y,
    for (int y = year - 1; y >= year - 15; y--) y,
  ];
}

String normalizeEmail(String email) => email.trim().toLowerCase();

String? extractEmailDomain(String email) {
  final match = kEmailRegExp.firstMatch(normalizeEmail(email));
  return match?.group(1);
}

String normalizeBackupCode(String raw) =>
    raw.replaceAll(RegExp(r'[\s-]'), '').toLowerCase();

@immutable
class DirectoryUniversity {
  const DirectoryUniversity({
    required this.id,
    required this.name,
    required this.slug,
    required this.live,
  });

  final String id;
  final String name;
  final String slug;
  final bool live;
}

@immutable
class DomainDirectoryData {
  const DomainDirectoryData({
    required this.domains,
    required this.personalDomains,
  });

  /// Lowercase domain -> universities that own it.
  final Map<String, List<DirectoryUniversity>> domains;

  /// Lowercase public webmail domains refused as university emails.
  final Set<String> personalDomains;

  static const DomainDirectoryData empty = DomainDirectoryData(
    domains: {},
    personalDomains: {},
  );

  bool get isEmpty => domains.isEmpty && personalDomains.isEmpty;
}

enum UniversityDetectionKind {
  empty,
  invalid,
  personal,
  unknown,
  notLive,
  match,
}

@immutable
class UniversityDetectionResult {
  const UniversityDetectionResult({
    required this.kind,
    this.domain,
    this.universities = const [],
  });

  final UniversityDetectionKind kind;
  final String? domain;
  final List<DirectoryUniversity> universities;

  String? get errorMessage {
    switch (kind) {
      case UniversityDetectionKind.personal:
        return 'Use your university email.';
      case UniversityDetectionKind.unknown:
        return 'Your university is not on Skilient yet.';
      case UniversityDetectionKind.notLive:
        final label = universities.length == 1
            ? universities.first.name
            : 'Your university';
        return '$label is not on Skilient yet.';
      case UniversityDetectionKind.invalid:
        return 'Enter a valid email address.';
      case UniversityDetectionKind.empty:
      case UniversityDetectionKind.match:
        return null;
    }
  }
}

UniversityDetectionResult detectUniversity(
  String email,
  DomainDirectoryData directory, {
  bool requireLive = true,
}) {
  if (email.trim().isEmpty) {
    return const UniversityDetectionResult(kind: UniversityDetectionKind.empty);
  }
  final domain = extractEmailDomain(email);
  if (domain == null) {
    return const UniversityDetectionResult(
      kind: UniversityDetectionKind.invalid,
    );
  }
  if (directory.personalDomains.contains(domain)) {
    return UniversityDetectionResult(
      kind: UniversityDetectionKind.personal,
      domain: domain,
    );
  }
  final universities = directory.domains[domain];
  if (universities == null || universities.isEmpty) {
    return UniversityDetectionResult(
      kind: UniversityDetectionKind.unknown,
      domain: domain,
    );
  }
  if (!requireLive) {
    return UniversityDetectionResult(
      kind: UniversityDetectionKind.match,
      domain: domain,
      universities: universities,
    );
  }
  final live = universities.where((u) => u.live).toList();
  if (live.isEmpty) {
    return UniversityDetectionResult(
      kind: UniversityDetectionKind.notLive,
      domain: domain,
      universities: universities,
    );
  }
  return UniversityDetectionResult(
    kind: UniversityDetectionKind.match,
    domain: domain,
    universities: live,
  );
}

int levenshteinDistance(String a, String b) {
  if (a == b) return 0;
  if (a.isEmpty) return b.length;
  if (b.isEmpty) return a.length;
  var prev = List<int>.generate(b.length + 1, (i) => i);
  var curr = List<int>.filled(b.length + 1, 0);
  for (var i = 1; i <= a.length; i++) {
    curr[0] = i;
    for (var j = 1; j <= b.length; j++) {
      final cost = a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1;
      final del = prev[j] + 1;
      final ins = curr[j - 1] + 1;
      final sub = prev[j - 1] + cost;
      var best = del < ins ? del : ins;
      if (sub < best) best = sub;
      curr[j] = best;
    }
    final tmp = prev;
    prev = curr;
    curr = tmp;
  }
  return prev[b.length];
}

/// Suggests the closest university domain for a typo (edit distance <= 2 or missing `.pk`).
String? closestUniversityDomain(
  String domain,
  DomainDirectoryData directory, {
  bool requireLive = true,
  int maxDistance = 2,
}) {
  final normalized = domain.trim().toLowerCase();
  if (normalized.length < 4) return null;

  final candidates = directory.domains.entries
      .where(
        (e) => requireLive ? e.value.any((u) => u.live) : e.value.isNotEmpty,
      )
      .map((e) => e.key)
      .toList();

  if (candidates.contains(normalized)) return null;

  String? bestDomain;
  var bestDistance = maxDistance + 1;

  for (final candidate in candidates) {
    final distance = candidate == '$normalized.pk'
        ? 1
        : levenshteinDistance(normalized, candidate);
    if (distance == 0 || distance > maxDistance) continue;

    final isBetter = bestDomain == null ||
        distance < bestDistance ||
        (distance == bestDistance &&
            (candidate.length - normalized.length).abs() <
                (bestDomain.length - normalized.length).abs()) ||
        (distance == bestDistance &&
            (candidate.length - normalized.length).abs() ==
                (bestDomain.length - normalized.length).abs() &&
            candidate.compareTo(bestDomain) < 0);

    if (isBetter) {
      bestDomain = candidate;
      bestDistance = distance;
    }
  }
  return bestDomain;
}

/// Password strength score 0..4 for sign-up & reset guidance.
int evaluatePasswordStrength(String password) {
  if (password.isEmpty) return 0;
  var score = 0;
  if (password.length >= 10) score++;
  if (password.length >= 14) score++;
  final hasUpper = RegExp(r'[A-Z]').hasMatch(password);
  final hasLower = RegExp(r'[a-z]').hasMatch(password);
  final hasDigit = RegExp(r'[0-9]').hasMatch(password);
  final hasSymbol = RegExp(r'[^A-Za-z0-9]').hasMatch(password);
  final classes =
      (hasUpper ? 1 : 0) + (hasLower ? 1 : 0) + (hasDigit ? 1 : 0) + (hasSymbol ? 1 : 0);
  if (classes >= 2) score++;
  if (classes >= 3 && password.length >= 10) score++;
  return score.clamp(0, 4);
}

String? validateNewPassword(String password) {
  if (password.length < 10) {
    return 'Use at least 10 characters.';
  }
  if (password.length > 128) {
    return 'Keep your password under 128 characters.';
  }
  return null;
}
