import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/core/gate/gate.dart';
import 'package:skilient/router.dart';

void main() {
  String? go(AppStage stage, String path) => redirectFor(stage, Uri.parse(path));

  test('a signed-out person sees the welcome, and keeps where they were going', () {
    expect(go(AppStage.signedOut, '/feed'), '/welcome');
    expect(go(AppStage.signedOut, '/post/1?x=2'), '/welcome?next=%2Fpost%2F1%3Fx%3D2');
    expect(go(AppStage.signedOut, '/signin/code'), isNull);
    expect(go(AppStage.signedOut, '/signin/mfa'), startsWith('/welcome'));
  });

  test('each stage holds its own page', () {
    for (final (kind, page) in const [
      (StageKind.twoFactor, '/signin/mfa'),
      (StageKind.agreement, '/agreement'),
      (StageKind.deleting, '/account-deleting'),
      (StageKind.useWebsite, '/use-website'),
    ]) {
      expect(go(AppStage(kind), '/feed'), page);
      expect(go(AppStage(kind), page), isNull);
    }
  });

  test('where someone was going survives two-factor and the agreement', () {
    const mfa = AppStage(StageKind.twoFactor), agreement = AppStage(StageKind.agreement);
    expect(go(mfa, '/signin?next=%2Fchat%2F1'), '/signin/mfa?next=%2Fchat%2F1');
    expect(go(mfa, '/signin/mfa?next=%2Fchat%2F1'), isNull);
    expect(go(agreement, '/signin/mfa?next=%2Fchat%2F1'), '/agreement?next=%2Fchat%2F1');
    expect(go(AppStage.ready, '/agreement?next=%2Fchat%2F1'), '/chat/1');
    expect(go(mfa, '/post/1'), '/signin/mfa?next=%2Fpost%2F1');
    expect(go(mfa, '/signin?next=%2F%2Fevil.test'), '/signin/mfa');
  });

  test('onboarding goes back but not ahead', () {
    const stage = AppStage(StageKind.onboarding, onboardingStep: 'github');
    expect(go(stage, '/feed'), '/onboarding/github');
    expect(go(stage, '/onboarding/profile'), isNull);
    expect(go(stage, '/onboarding/skills'), '/onboarding/github');
    expect(go(stage, '/onboarding/done'), '/onboarding/github');
  });

  test('a finished student leaves the sign-in pages for where they were going', () {
    expect(go(AppStage.ready, '/feed'), isNull);
    expect(go(AppStage.ready, '/onboarding/done'), isNull);
    expect(go(AppStage.ready, '/welcome'), '/feed');
    expect(go(AppStage.ready, '/signin?next=%2Fchat%2F1'), '/chat/1');
    expect(go(AppStage.ready, '/signin?next=%2F%2Fevil.test'), '/feed');
  });
}
