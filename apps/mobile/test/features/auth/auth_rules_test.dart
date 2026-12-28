import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/features/auth/auth_rules.dart';
import 'package:skilient/features/auth/universities.dart';
import 'package:skilient/gen/skilient/people/v1/people.pb.dart' show University;

void main() {
  test('an address needs a domain, whatever the case and spaces around it', () {
    expect(emailDomain('  Ayesha@NUTECH.edu.pk '), 'nutech.edu.pk');
    for (final bad in ['', 'ayesha', 'ayesha@', 'a b@nutech.edu.pk', 'ayesha@nutech']) {
      expect(emailError(bad), isNotNull, reason: bad);
    }
  });

  test('masks an address as web does', () {
    expect(maskEmail('ayesha@nutech.edu.pk'), 'a****a@nutech.edu.pk');
    expect(maskEmail('ab@nutech.edu.pk'), 'a@nutech.edu.pk');
    expect(maskEmail('averyverylongname@x.pk'), 'a******e@x.pk');
  });

  test('scores a password by length and variety', () {
    expect(passwordStrength('short').label, 'Too short');
    expect(passwordStrength('aaaaaaaaaaaa').label, 'Weak');
    expect(passwordStrength('abcdefghij').label, 'Weak');
    expect(passwordStrength('abcdefghij1').label, 'Fair');
    expect(passwordStrength('Abcdefghij1234').label, 'Strong');
    expect(newPasswordError('123456789'), 'Use at least 10 characters.');
    expect(newPasswordError('x' * 129), 'Use at most 128 characters.');
    expect(newPasswordError('1234567890'), isNull);
  });

  group('the university directory', () {
    final live = University(id: '1', name: 'NUTECH', live: true);
    final waiting = University(id: '2', name: 'LUMS');
    final directory = UniversityDirectory(
      domains: {
        'nutech.edu.pk': [live],
        'lums.edu.pk': [waiting],
        'shared.edu.pk': [live, waiting],
      },
      personal: const {'gmail.com'},
    );

    test('says what an address is', () {
      expect(directory.detect('a').message, isNull);
      expect(directory.detect('a@gmail.com').message, 'Use your university email.');
      expect(directory.detect('a@nowhere.edu.pk').message, "Your university isn't on Skilient yet.");
      expect(directory.detect('a@lums.edu.pk').message, "LUMS isn't on Skilient yet.");
      expect(directory.detect('a@nutech.edu.pk').universities, [live]);
      expect(directory.detect('a@shared.edu.pk').universities, [live], reason: 'only live ones can be joined');
    });

    test('finds the domain that was meant, among live universities', () {
      expect(directory.closest('nutech.edu'), 'nutech.edu.pk');
      expect(directory.closest('nutceh.edu.pk'), 'nutech.edu.pk');
      expect(directory.closest('nutech.edu.pk'), isNull);
      expect(directory.closest('lms.edu.pk'), isNull, reason: 'LUMS is not live');
      expect(directory.closest('example.com'), isNull);
    });
  });
}
