/// Who can see a full profile (apps/web/lib/profile/options.ts).
const visibilityOptions = {
  'university': (label: 'My university', description: 'Signed-in students and staff at your university, and your friends anywhere, see your full profile.'),
  'global': (label: 'Everyone on Skilient', description: 'Every signed-in Skilient user sees your full profile. Never public on the web.'),
  'friends': (label: 'Friends only', description: 'Only your friends see your full profile.'),
};

const fullNameMin = 2;
const fullNameMax = 60;

/// Why only a card shows (apps/web/lib/profile/visibility-copy.ts).
String restrictedNote(String fullName, String visibility) => switch (visibility) {
  'friends' => '$fullName shares their full profile with friends only.',
  'university' => '$fullName shares their full profile with students at their university only.',
  _ => '$fullName shares their full profile with their university or friends only.',
};
