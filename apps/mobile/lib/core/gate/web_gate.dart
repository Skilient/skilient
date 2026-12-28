import 'package:skilient/core/gate/gate.dart';
import 'package:skilient/core/session/session.dart';

/// Web's decision for someone on their way to the feed: `appStage` (apps/web/lib/app-gateway/gate.ts) over
/// `decideRoute` (apps/web/lib/auth/gate.ts), in the same order. test/fixtures/gate_vectors.json holds web's answers.
class WebGate implements Gate {
  const WebGate();

  @override
  AppStage stage(AccessClaims? claims) {
    if (claims == null) return AppStage.signedOut;
    final gate = claims.gate;
    bool has(String key) => gate?[key] == true;
    final role = gate?['role'];
    final secondFactorDue = has('has_factor') && claims.aal != 'aal2';

    if (!secondFactorDue) {
      if (!has('has_profile') || !has('email_allowed')) return const AppStage(StageKind.emailNotAllowed);
      final portals = gate?['portals'];
      if (role == 'faculty' || (role == 'university_admin' && portals is Map && portals['university'] != true)) return const AppStage(StageKind.portalClosed);
    }
    if (role != 'student') return const AppStage(StageKind.useWebsite);
    if (secondFactorDue) return const AppStage(StageKind.twoFactor);
    if (gate?['status'] == 'deleting') return const AppStage(StageKind.deleting);
    if (!has('agreement_accepted')) return const AppStage(StageKind.agreement);
    if (!has('onboarding_complete')) return AppStage(StageKind.onboarding, onboardingStep: _step(gate?['onboarding_step']));
    return AppStage.ready;
  }

  static String _step(Object? saved) => onboardingSteps[(saved is num && saved.isFinite ? saved.truncate() : 1).clamp(1, onboardingSteps.length) - 1];
}
