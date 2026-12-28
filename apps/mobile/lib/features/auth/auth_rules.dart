/// Web's own checks on what people type (apps/web/lib/auth/password.ts, email-domain.ts, mask-email.ts and the
/// sign-up form's schema), for a message before the request. The server checks everything again.
library;

const passwordMin = 10;
const passwordMax = 128;

final _email = RegExp(r'^[^\s@]+@([a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?(\.[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?)+)$');

String normalizeEmail(String email) => email.trim().toLowerCase();

/// The domain of a well-formed address, else null.
String? emailDomain(String email) => _email.firstMatch(normalizeEmail(email))?.group(1);

String? emailError(String email) => emailDomain(email) == null || normalizeEmail(email).length > 254 ? 'Enter a valid email address.' : null;

String? nameError(String name) => switch (name.trim().length) {
  < 2 => 'Enter your name (2 to 60 characters).',
  > 60 => 'Keep your name under 60 characters.',
  _ => null,
};

String? newPasswordError(String password) => switch (password.length) {
  < passwordMin => 'Use at least $passwordMin characters.',
  > passwordMax => 'Use at most $passwordMax characters.',
  _ => null,
};

/// A light hint for the meter (length and variety), never a gate: 0 to 3, with its word.
({int score, String label}) passwordStrength(String password) {
  if (password.length < passwordMin) return (score: 0, label: 'Too short');
  if (password.split('').toSet().length < 5) return (score: 1, label: 'Weak');
  final classes = [RegExp('[a-z]'), RegExp('[A-Z]'), RegExp('[0-9]'), RegExp('[^A-Za-z0-9]')].where(password.contains).length;
  final points =
      (password.length >= 14
          ? 2
          : password.length >= 12
          ? 1
          : 0) +
      (classes >= 3
          ? 2
          : classes >= 2
          ? 1
          : 0);
  return switch (points) {
    >= 3 => (score: 3, label: 'Strong'),
    >= 1 => (score: 2, label: 'Fair'),
    _ => (score: 1, label: 'Weak'),
  };
}

/// "a***a@nutech.edu.pk".
String maskEmail(String email) {
  final at = email.indexOf('@');
  if (at <= 0 || at == email.length - 1) return email;
  final local = email.substring(0, at);
  final shown = local.length <= 2 ? local[0] : '${local[0]}${'*' * (local.length - 2).clamp(1, 6)}${local[local.length - 1]}';
  return '$shown${email.substring(at)}';
}
