import 'package:flutter_test/flutter_test.dart';
import 'package:skilient_mobile/features/auth/data/auth_domain_helper.dart';

void main() {
  const nust = DirectoryUniversity(
    id: 'uni-nust',
    name: 'NUST',
    slug: 'nust',
    live: true,
  );
  const fast = DirectoryUniversity(
    id: 'uni-fast',
    name: 'FAST-NUCES',
    slug: 'fast',
    live: true,
  );
  const lums = DirectoryUniversity(
    id: 'uni-lums',
    name: 'LUMS',
    slug: 'lums',
    live: false,
  );
  const sharedA = DirectoryUniversity(
    id: 'uni-a',
    name: 'Campus A',
    slug: 'campus-a',
    live: true,
  );
  const sharedB = DirectoryUniversity(
    id: 'uni-b',
    name: 'Campus B',
    slug: 'campus-b',
    live: true,
  );

  final directory = DomainDirectoryData(
    domains: const {
      'seecs.edu.pk': [nust],
      'nu.edu.pk': [fast],
      'lums.edu.pk': [lums],
      'shared.edu.pk': [sharedA, sharedB],
    },
    personalDomains: const {'gmail.com', 'outlook.com', 'yahoo.com'},
  );

  group('detectUniversity', () {
    test('detects empty, invalid, and personal webmail domains', () {
      expect(
        detectUniversity('', directory).kind,
        UniversityDetectionKind.empty,
      );
      expect(
        detectUniversity('not-an-email', directory).kind,
        UniversityDetectionKind.invalid,
      );

      final personal = detectUniversity('student@gmail.com', directory);
      expect(personal.kind, UniversityDetectionKind.personal);
      expect(personal.errorMessage, 'Use your university email.');
    });

    test('matches live single and shared university domains', () {
      final single = detectUniversity('ali@SEECS.EDU.PK', directory);
      expect(single.kind, UniversityDetectionKind.match);
      expect(single.universities.length, 1);
      expect(single.universities.first.name, 'NUST');

      final shared = detectUniversity('zara@shared.edu.pk', directory);
      expect(shared.kind, UniversityDetectionKind.match);
      expect(shared.universities.length, 2);
    });

    test('flags not-live and unknown university domains', () {
      final notLive = detectUniversity('omar@lums.edu.pk', directory);
      expect(notLive.kind, UniversityDetectionKind.notLive);
      expect(notLive.errorMessage, 'LUMS is not on Skilient yet.');

      final unknown = detectUniversity('sara@unknown.edu.pk', directory);
      expect(unknown.kind, UniversityDetectionKind.unknown);
      expect(unknown.errorMessage, 'Your university is not on Skilient yet.');
    });
  });

  group('closestUniversityDomain', () {
    test('suggests closest live domain for typos and dropped .pk suffix', () {
      expect(closestUniversityDomain('seecs.edu', directory), 'seecs.edu.pk');
      expect(
        closestUniversityDomain('seec.edu.pk', directory),
        'seecs.edu.pk',
      );
      // Not-live domains are not suggested when requireLive is true
      expect(closestUniversityDomain('lums.edu', directory), isNull);
    });
  });

  group('validation helpers', () {
    test('normalizes backup codes and validates password strength', () {
      expect(normalizeBackupCode('AB12C-DE34F'), 'ab12cde34f');
      expect(kBackupCodeRegExp.hasMatch(normalizeBackupCode('AB12C-DE34F')),
          isTrue);
      expect(validateNewPassword('short'), isNotNull);
      expect(validateNewPassword('CampusBuilder2026!'), isNull);
      expect(evaluatePasswordStrength('CampusBuilder2026!'), 4);
    });

    test('orders graduation years with upcoming cohorts first', () {
      final years = graduationYears(now: DateTime.utc(2026, 6, 1));
      expect(years.first, 2026);
      expect(years[4], 2030);
      expect(years[6], 2032);
      expect(years[7], 2025);
      expect(years.last, 2011);
    });
  });
}
