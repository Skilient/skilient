import "server-only";

import { unstable_rethrow } from "next/navigation";
import { cache } from "react";
import type { CurrentUser } from "@/lib/auth/current-user-types";
import { identity } from "@/lib/services/identity";
import { people } from "@/lib/services/people";
import { viewerClaims } from "@/lib/services/server";
import { publicImageUrl } from "@/lib/storage";

const orNull = (e: unknown) => {
  unstable_rethrow(e);
  return null;
};

/**
 * The signed-in user for this request: the verified access token (web checks it itself), people's shell for
 * the fields the chrome needs and identity's own-address read, in parallel. Cached per request.
 */
export const getCurrentUser = cache(async (): Promise<CurrentUser | null> => {
  const claims = await viewerClaims();
  if (!claims) return null;
  const [p, i] = await Promise.all([people(), identity()]);
  const [shell, account] = await Promise.all([p.getShell({}).catch(orNull), i.myAccount({}).catch(orNull)]);
  const me = shell?.me;
  const email = account?.email ?? "";
  return {
    id: claims.sub,
    email,
    fullName: me?.fullName || email,
    username: me?.username || null,
    avatarUrl: publicImageUrl("avatars", me?.avatarPath || null),
    universityId: me?.universityId || null,
    universityName: me?.universityName || null,
    onboardingComplete: me?.onboardingComplete ?? claims.gate?.onboarding_complete ?? false,
    role: ((me?.role || claims.gate?.role || "student") as CurrentUser["role"]),
    status: ((me?.status || claims.gate?.status || "active") as CurrentUser["status"]),
  };
});
