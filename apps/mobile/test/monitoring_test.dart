import 'package:flutter_test/flutter_test.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:skilient/monitoring.dart';

void main() {
  test("a crash report keeps the error's type and nobody's words", () {
    final event = scrubEvent(
      SentryEvent(
        message: SentryMessage('Failed for ayesha@nutech.edu.pk at https://pr-1.skilient.com/reset-password?token=abc'),
        user: SentryUser(id: 'u1', email: 'ayesha@nutech.edu.pk', name: 'Ayesha', ipAddress: '10.0.0.1'),
        request: SentryRequest(url: 'https://x.test/?q=1'),
        contexts: Contexts()..['flutter_error_details'] = {'information': 'Text("see you at 5")'},
        exceptions: [
          SentryException(type: 'FormatException', value: 'Unexpected character\n{"body":"see you at 5"}'),
          SentryException(type: 'StateError', value: 'Bad state: No element'),
          SentryException(type: 'StateError', value: 'Bad state: ${'a' * 60}'),
        ],
        breadcrumbs: [
          Breadcrumb(category: 'console', message: 'see you at 5'),
          Breadcrumb(category: 'navigation', data: {'to': '/profile/ayesha'}),
          Breadcrumb(category: 'app.lifecycle', data: {'state': 'resumed', 'other': 'x'}),
        ],
      ),
    );
    expect(event.message!.formatted, 'Failed for [email] at https://pr-1.skilient.com/reset-password');
    expect((event.user!.id, event.user!.email, event.user!.name, event.user!.ipAddress), ('u1', null, null, null));
    expect(event.request, isNull);
    expect(event.contexts.containsKey('flutter_error_details'), isFalse);
    expect([for (final e in event.exceptions!) e.value], [null, 'Bad state: No element', 'Bad state: [long]']);
    expect([for (final b in event.breadcrumbs!) b.data], [{'state': 'resumed'}]);
    final sent = '${event.toJson()}';
    for (final word in ['ayesha', 'see you', 'token=abc']) {
      expect(sent, isNot(contains(word)), reason: word);
    }
  });
}
