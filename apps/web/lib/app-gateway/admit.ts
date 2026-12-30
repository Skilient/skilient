import type { AccessClaims } from "@/lib/services/session";
import { TWO_FACTOR_STEP, type Tag } from "./allowlist";
import { appStage, type AppStage } from "./gate";

/** Why the gateway itself refuses a call (docs/mobile/gateway.md): `gate` carries the stage the account is at. */
export type GateRefusal = { reason: "token_invalid" } | { reason: "use_website" } | { reason: "gate"; stage: AppStage };

/** Web's gate for one call: null when it may go ahead. `procedure` is `<package.Service>/<Method>`. */
export function admit(tag: Tag, procedure: string, claims: AccessClaims | null): GateRefusal | null {
  if (tag === "public") return null;
  if (!claims) return { reason: "token_invalid" };
  const role = claims.gate?.role ?? null;
  if (role !== null && role !== "student") return { reason: "use_website" };
  const stage = appStage(claims);
  if (stage === "ready") return null;
  // No role means no profile: nothing here is for that account, and the app ends the session.
  if (tag === "preGate" && role === "student" && (stage !== "two_factor" || TWO_FACTOR_STEP.includes(procedure))) return null;
  return { reason: "gate", stage };
}
