/** Client-safe project-idea constants (lib/data/* is server-only). Rebuilt in part 4 (docs/scope-2026-12-rework.md, section 6). */

export const DIFFICULTIES = ["intro", "intermediate", "advanced"] as const;
export type Difficulty = (typeof DIFFICULTIES)[number];
export const DIFFICULTY_LABELS: Record<Difficulty, string> = { intro: "Intro", intermediate: "Intermediate", advanced: "Advanced" };

export const AUDIENCES = ["university", "global"] as const;
export type Audience = (typeof AUDIENCES)[number];
export const AUDIENCE_LABELS: Record<Audience, string> = { university: "My university", global: "Every university" };
