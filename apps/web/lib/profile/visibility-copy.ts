import type { Visibility } from "@/lib/profile/options";

export type ViewAsAudience = "own" | "friend" | "university" | "anyone";

export const VIEW_AS_OPTIONS: readonly { value: ViewAsAudience; label: string }[] = [
  { value: "own", label: "Own" },
  { value: "friend", label: "Friend" },
  { value: "university", label: "University" },
  { value: "anyone", label: "Anyone" },
];

/**
 * Exact "why hidden" message for a restricted profile card (UX-052): matches the profile's actual
 * visibility setting (`friends` vs `university`) instead of an ambiguous catch-all.
 */
export function restrictedProfileNote(fullName: string, visibility: Visibility | null | undefined): string {
  if (visibility === "friends") {
    return `${fullName} shares their full profile with friends only.`;
  }
  if (visibility === "university") {
    return `${fullName} shares their full profile with students at their university only.`;
  }
  return `${fullName} shares their full profile with their university or friends only.`;
}

/** Whether a viewer in `audience` sees the full profile or only the restricted card (UX-155). */
export function canAudienceViewFullProfile(visibility: Visibility, audience: ViewAsAudience): boolean {
  if (audience === "own" || audience === "friend") return true;
  if (audience === "university") return visibility === "global" || visibility === "university";
  return visibility === "global";
}
