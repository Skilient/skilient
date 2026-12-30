import { requireCaptcha } from "@skilient/platform";
import { z } from "zod";
import { isIntegrityToken, MAX_INTEGRITY_TOKEN, type HumanCheck, type PlayIntegrityCheck } from "./domain/play-integrity";

interface HumanCheckDeps {
  turnstileSecret?: string;
  playIntegrity?: PlayIntegrityCheck;
}

/** A Turnstile token, or the app's longer `pi1:` one. */
export const CaptchaToken = z
  .string()
  .max(MAX_INTEGRITY_TOKEN)
  .refine((t) => t.length <= 4096 || isIntegrityToken(t));

/** Checks the Android app's `pi1:` token. False when there is none, or Play Integrity isn't configured. */
export async function checkIntegrityToken(deps: HumanCheckDeps, check: HumanCheck): Promise<boolean> {
  if (!deps.playIntegrity || !isIntegrityToken(check.token)) return false;
  await deps.playIntegrity(check);
  return true;
}

/** The check that a person is asking: Play Integrity for the Android app's tokens, Turnstile for every other. */
export async function requireHumanCheck(deps: HumanCheckDeps, check: HumanCheck, ipHash: string | null = null): Promise<void> {
  if (!(await checkIntegrityToken(deps, check))) await requireCaptcha(deps.turnstileSecret, check.token, ipHash);
}

/** The address identity's emails link to (the web app), from IDENTITY_APP_URL or APP_URL. */
export function appUrl(): string {
  return (process.env["IDENTITY_APP_URL"] ?? process.env["APP_URL"] ?? "http://127.0.0.1:3000").replace(/\/$/, "");
}
