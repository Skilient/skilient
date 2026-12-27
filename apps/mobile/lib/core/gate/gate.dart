import 'package:flutter/foundation.dart';
import 'package:skilient/core/session/session.dart';

enum StageKind {
  signedOut,
  twoFactor,
  agreement,
  onboarding,
  deleting,

  /// Not a student: the website has their portal.
  useWebsite,

  /// The session ends: the email domain no longer fits.
  emailNotAllowed,

  /// The session ends: the account's portal is closed.
  portalClosed,
  ready,
}

/// The onboarding steps, with web's slugs.
const onboardingSteps = ['university', 'profile', 'github', 'skills', 'looking-for', 'people'];

/// What someone must do next (web's `appStage`, apps/web/lib/app-gateway/gate.ts).
@immutable
class AppStage {
  const AppStage(this.kind, {this.onboardingStep});

  /// Reads web's name for a stage, as in test/fixtures/gate_vectors.json.
  factory AppStage.parse(String name) {
    if (name.startsWith('onboarding:')) return AppStage(StageKind.onboarding, onboardingStep: name.substring(11));
    return AppStage(switch (name) {
      'ready' => StageKind.ready,
      'two_factor' => StageKind.twoFactor,
      'agreement' => StageKind.agreement,
      'deleting' => StageKind.deleting,
      'use_website' => StageKind.useWebsite,
      'email_not_allowed' => StageKind.emailNotAllowed,
      'portal_closed' => StageKind.portalClosed,
      _ => throw ArgumentError.value(name, 'name'),
    });
  }

  static const signedOut = AppStage(StageKind.signedOut);
  static const ready = AppStage(StageKind.ready);

  final StageKind kind;

  /// The slug of the step to be on, during onboarding. Earlier steps stay open; later ones don't.
  final String? onboardingStep;

  @override
  bool operator ==(Object other) => other is AppStage && other.kind == kind && other.onboardingStep == onboardingStep;

  @override
  int get hashCode => Object.hash(kind, onboardingStep);

  @override
  String toString() => 'AppStage(${kind.name}${onboardingStep == null ? '' : ':$onboardingStep'})';
}

abstract interface class Gate {
  /// Signed out without claims; otherwise web's decision for them.
  AppStage stage(AccessClaims? claims);
}
