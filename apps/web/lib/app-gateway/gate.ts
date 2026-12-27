import { decideRoute, ONBOARDING_STEPS, type OnboardingStep } from "@/lib/auth/gate";
import type { AccessClaims } from "@/lib/services/session";

/**
 * Where an account stands in the Android app (docs/mobile/plan.md §4, §6). It is web's own route decision
 * (lib/auth/gate.ts) for the feed, named by what the person must do next, so the app gateway, the app and web can't
 * disagree. The app has no portal, so an account that isn't a student is told to use the website.
 *
 * The app holds a Dart copy of this function (apps/mobile/lib/core/gate/), tested against the vectors
 * scripts/gate-vectors.mts writes from here.
 */
export type AppStage =
  | "ready"
  | "two_factor"
  | "agreement"
  | `onboarding:${OnboardingStep}`
  | "deleting"
  | "use_website"
  /** The email domain no longer fits the account, or there is no profile: the session ends. */
  | "email_not_allowed"
  /** An account of a closed portal: the session ends. */
  | "portal_closed";

export function appStage(claims: Pick<AccessClaims, "aal" | "gate">): AppStage {
  const state = claims.gate ? { ...claims.gate, username: null } : null;
  const decision = decideRoute({
    pathname: "/feed",
    path: "/feed",
    signedIn: true,
    aal: claims.aal,
    hasVerifiedFactor: Boolean(claims.gate?.has_factor),
    state,
  });
  if (decision.type === "sign-out") return decision.to.includes("portal_closed") ? "portal_closed" : "email_not_allowed";
  if (state && state.role !== "student") return "use_website";
  if (decision.type === "next") return "ready";
  if (decision.type === "redirect") {
    if (decision.to.startsWith("/signin/mfa")) return "two_factor";
    if (decision.to.startsWith("/agreement")) return "agreement";
    if (decision.to.startsWith("/settings/account/delete")) return "deleting";
    const step = ONBOARDING_STEPS.find((s) => decision.to === `/onboarding/${s}`);
    if (step) return `onboarding:${step}`;
  }
  return "use_website";
}
