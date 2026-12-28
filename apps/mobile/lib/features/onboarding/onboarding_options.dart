/// Web's choices and limits for a profile (apps/web/lib/profile/options.ts and schema.ts).
library;

/// The platform's list, for a university that has none of its own.
const departments = [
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

/// The years someone may graduate in: this year and the next four, then two further, then the last fifteen.
List<int> graduationYears(DateTime now) => [for (var y = now.year; y <= now.year + 6; y++) y, for (var y = now.year - 1; y >= now.year - 15; y--) y];

const lookingForOptions = {'teammates': 'Teammates', 'project': 'A project to join', 'internship': 'An internship', 'job': 'A job', 'mentorship': 'Mentorship'};

const programmeMax = 80;
const campusMax = 60;
const bioMax = 280;
const usernameMax = 30;
const claimedSkillsMax = 10;

const usernameHint = '3 to 30 characters: lowercase letters, numbers or _.';
final _username = RegExp(r'^[a-z0-9_]{3,30}$');

const _reservedUsernames = {
  'admin', 'administrator', 'api', 'auth', 'edit', 'feed', 'help', 'me', 'new', 'null', 'onboarding', 'ops', 'profile', //
  'root', 'security', 'settings', 'signin', 'signup', 'skilient', 'staff', 'support', 'system', 'undefined', 'uni', 'verify',
};

String? usernameError(String username) {
  if (!_username.hasMatch(username)) return usernameHint;
  return _reservedUsernames.contains(username) ? 'That username is reserved. Try another.' : null;
}

/// Names to try when [base] is taken, in order.
List<String> usernameVariants(String base, DateTime now) {
  final out = <String>{};
  for (final suffix in ['_1', '_2', '${now.year}'.substring(2), '_pk', '_dev', '_01']) {
    final room = usernameMax - suffix.length;
    final stem = (base.length > room ? base.substring(0, room) : base).replaceAll(RegExp(r'_+$'), '');
    final candidate = '${stem.isEmpty ? base.substring(0, 3) : stem}$suffix';
    if (candidate != base && usernameError(candidate) == null) out.add(candidate);
  }
  return [...out];
}
