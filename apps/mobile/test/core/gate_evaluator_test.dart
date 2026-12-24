import 'package:flutter_test/flutter_test.dart';
import 'package:skilient_mobile/core/auth/gate_evaluator.dart';
import 'package:skilient_mobile/core/models/auth_models.dart';

void main() {
  GateState makeState({
    bool hasProfile = true,
    AccountRole role = AccountRole.student,
    bool onboardingComplete = true,
    int onboardingStep = 6,
    bool agreementAccepted = true,
    bool emailAllowed = true,
    String status = 'active',
    Portals portals = const Portals(),
  }) {
    return GateState(
      hasProfile: hasProfile,
      role: role,
      universityId: 'uni-1',
      onboardingComplete: onboardingComplete,
      onboardingStep: onboardingStep,
      agreementVersion: 2,
      agreementAccepted: agreementAccepted,
      emailAllowed: emailAllowed,
      status: status,
      portals: portals,
    );
  }

  group('evaluateGate', () {
    test('returns unauthenticated when signed out', () {
      final d = evaluateGate(
        signedIn: false,
        aal: null,
        hasVerifiedFactor: false,
        state: null,
      );
      expect(d, const GateDecision.unauthenticated());
    });

    test('requires MFA when verified factor exists and session is aal1', () {
      final d = evaluateGate(
        signedIn: true,
        aal: 'aal1',
        hasVerifiedFactor: true,
        state: makeState(),
      );
      expect(d, const GateDecision.mfaRequired());
    });

    test('allows ready when verified factor exists and session is aal2', () {
      final d = evaluateGate(
        signedIn: true,
        aal: 'aal2',
        hasVerifiedFactor: true,
        state: makeState(),
      );
      expect(d, const GateDecision.ready());
    });

    test('signs out when profile missing or email domain disallowed', () {
      expect(
        evaluateGate(
          signedIn: true,
          aal: 'aal1',
          hasVerifiedFactor: false,
          state: makeState(emailAllowed: false),
        ),
        const GateDecision.signOutInvalidAccount('domain'),
      );
      expect(
        evaluateGate(
          signedIn: true,
          aal: 'aal1',
          hasVerifiedFactor: false,
          state: makeState(hasProfile: false),
        ),
        const GateDecision.signOutInvalidAccount('domain'),
      );
    });

    test('signs out retired faculty and closed university admin portals', () {
      expect(
        evaluateGate(
          signedIn: true,
          aal: 'aal1',
          hasVerifiedFactor: false,
          state: makeState(role: AccountRole.faculty),
        ),
        const GateDecision.signOutInvalidAccount('portal_closed'),
      );
      expect(
        evaluateGate(
          signedIn: true,
          aal: 'aal1',
          hasVerifiedFactor: false,
          state: makeState(
            role: AccountRole.universityAdmin,
            portals: const Portals(university: false),
          ),
        ),
        const GateDecision.signOutInvalidAccount('portal_closed'),
      );
    });

    test('locks deleting accounts to deletion cancel screen before agreement', () {
      final d = evaluateGate(
        signedIn: true,
        aal: 'aal1',
        hasVerifiedFactor: false,
        state: makeState(
          status: 'deleting',
          agreementAccepted: false,
          onboardingComplete: false,
        ),
      );
      expect(d, const GateDecision.deletingAccount());
    });

    test('requires agreement before onboarding', () {
      final d = evaluateGate(
        signedIn: true,
        aal: 'aal1',
        hasVerifiedFactor: false,
        state: makeState(agreementAccepted: false, onboardingComplete: false),
      );
      expect(d, const GateDecision.agreementRequired());
    });

    test('routes each incomplete onboarding step to exact slug', () {
      for (var step = 1; step <= kOnboardingSteps.length; step++) {
        final d = evaluateGate(
          signedIn: true,
          aal: 'aal1',
          hasVerifiedFactor: false,
          state: makeState(onboardingComplete: false, onboardingStep: step),
        );
        expect(d.kind, GateDestinationKind.onboardingRequired);
        expect(d.onboardingStep, step);
        expect(d.routePath, '/onboarding/${kOnboardingSteps[step - 1]}');
      }
    });
  });
}
