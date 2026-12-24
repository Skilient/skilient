import 'package:flutter/foundation.dart';

import '../models/auth_models.dart';

/// Exact 6-step student onboarding sequence matching `apps/web/lib/auth/gate.ts`.
const List<String> kOnboardingSteps = [
  'university',
  'profile',
  'github',
  'skills',
  'looking-for',
  'people',
];

String onboardingStepSlug(int step) {
  final clamped = step.clamp(1, kOnboardingSteps.length);
  return kOnboardingSteps[clamped - 1];
}

String onboardingPathForStep(int step) =>
    '/onboarding/${onboardingStepSlug(step)}';

int? onboardingStepNumberForSlug(String slug) {
  final idx = kOnboardingSteps.indexOf(slug);
  return idx == -1 ? null : idx + 1;
}

enum GateDestinationKind {
  unauthenticated,
  signOutInvalidAccount,
  mfaRequired,
  deletingAccount,
  agreementRequired,
  onboardingRequired,
  ready,
}

@immutable
class GateDecision {
  const GateDecision._({
    required this.kind,
    required this.routePath,
    this.onboardingStep,
    this.signOutReason,
  });

  const GateDecision.unauthenticated()
      : this._(
          kind: GateDestinationKind.unauthenticated,
          routePath: '/signin',
        );

  const GateDecision.signOutInvalidAccount(String reason)
      : this._(
          kind: GateDestinationKind.signOutInvalidAccount,
          routePath: '/signin',
          signOutReason: reason,
        );

  const GateDecision.mfaRequired()
      : this._(
          kind: GateDestinationKind.mfaRequired,
          routePath: '/signin/mfa',
        );

  const GateDecision.deletingAccount()
      : this._(
          kind: GateDestinationKind.deletingAccount,
          routePath: '/settings/account/delete',
        );

  const GateDecision.agreementRequired()
      : this._(
          kind: GateDestinationKind.agreementRequired,
          routePath: '/agreement',
        );

  GateDecision.onboardingRequired(int step)
      : this._(
          kind: GateDestinationKind.onboardingRequired,
          routePath: onboardingPathForStep(step),
          onboardingStep: step.clamp(1, kOnboardingSteps.length),
        );

  const GateDecision.ready({String homePath = '/feed'})
      : this._(
          kind: GateDestinationKind.ready,
          routePath: homePath,
        );

  final GateDestinationKind kind;
  final String routePath;
  final int? onboardingStep;
  final String? signOutReason;

  bool get isReady => kind == GateDestinationKind.ready;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GateDecision &&
          kind == other.kind &&
          routePath == other.routePath &&
          onboardingStep == other.onboardingStep &&
          signOutReason == other.signOutReason;

  @override
  int get hashCode =>
      Object.hash(kind, routePath, onboardingStep, signOutReason);

  @override
  String toString() =>
      'GateDecision(kind: $kind, routePath: $routePath, step: $onboardingStep, reason: $signOutReason)';
}

/// Evaluates the exact Skilient authentication & onboarding gate rules
/// matching `apps/web/lib/auth/gate.ts`.
GateDecision evaluateGate({
  required bool signedIn,
  required String? aal,
  required bool hasVerifiedFactor,
  required GateState? state,
}) {
  if (!signedIn) {
    return const GateDecision.unauthenticated();
  }

  // Two-factor enrolled but current session is still aal1.
  if (hasVerifiedFactor && aal != 'aal2') {
    return const GateDecision.mfaRequired();
  }

  if (state == null || !state.hasProfile || !state.emailAllowed) {
    return const GateDecision.signOutInvalidAccount('domain');
  }

  // Faculty portal was retired; university_admin requires open university portal.
  if (state.role == AccountRole.faculty) {
    return const GateDecision.signOutInvalidAccount('portal_closed');
  }
  if (state.role == AccountRole.universityAdmin && !state.portals.university) {
    return const GateDecision.signOutInvalidAccount('portal_closed');
  }

  // Cooling-off lock: deleting accounts can only cancel deletion.
  if (state.status == 'deleting') {
    return const GateDecision.deletingAccount();
  }

  if (!state.agreementAccepted) {
    return const GateDecision.agreementRequired();
  }

  if (!state.onboardingComplete) {
    return GateDecision.onboardingRequired(state.onboardingStep);
  }

  return const GateDecision.ready(homePath: '/feed');
}
