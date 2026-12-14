"use server";

import { z } from "zod";
import { actionContext } from "@/lib/actions/context";
import { fail, ok, type ActionResult } from "@/lib/actions/result";
import { communityPublic } from "@/lib/services/community";
import { actionError, reasonOf } from "@/lib/services/refusals";

/**
 * Registering for an event without an account (December 2026 rework, part 3.2). Community checks the form, Turnstile,
 * who may come and the limits per address and network, then identity emails a 6-digit code; the seat is taken once
 * the code is right. The guest's ticket page acts by the token from their email.
 */

const Answer = z.union([z.string().max(2000), z.array(z.string().max(200)).max(10)]);
const startSchema = z.object({
  eventId: z.uuid(),
  name: z.string().trim().min(1, "Enter your name.").max(120),
  email: z.string().trim().toLowerCase().max(254).pipe(z.email("Enter a valid email address.")),
  ticketTypeId: z.uuid(),
  answers: z.array(Answer).max(20),
  turnstileToken: z.string().max(4096).optional(),
});

/** The form, then a code to the address: the pending registration to confirm with that code. */
export async function startGuestRegistration(input: unknown): Promise<ActionResult<{ pendingId: string; minutes: number }>> {
  const ctx = await actionContext("events.guest_start");
  const parsed = startSchema.safeParse(input);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    const fields: Record<string, string> = {};
    for (const i of parsed.error.issues) fields[String(i.path[0])] ??= i.message;
    return fail("invalid_input", "Check the highlighted fields.", { fields });
  }
  const v = parsed.data;
  try {
    const r = await (await communityPublic()).startGuestRegistration({
      eventId: v.eventId,
      name: v.name,
      email: v.email,
      ticketTypeId: v.ticketTypeId,
      answersJson: JSON.stringify(v.answers.map((a) => (Array.isArray(a) ? JSON.stringify(a) : a))),
      captchaToken: v.turnstileToken ?? "",
      ipHash: ctx.ipHash ?? "",
    });
    ctx.done("ok");
    return ok({ pendingId: r.pendingId, minutes: r.minutes });
  } catch (error) {
    const reason = reasonOf(error);
    if (reason && /^captcha_/.test(reason)) {
      ctx.done("refused", { error_code: reason });
      return fail("captcha", "Complete the check that you're human, then try again.");
    }
    ctx.done(reason ? "refused" : "error", { error_code: reason ?? "unavailable" });
    return actionError(error, ctx.requestId);
  }
}

/** The code from the email: the seat is taken (or the waitlist), and the guest's ticket link comes back. */
export async function confirmGuestRegistration(input: unknown): Promise<ActionResult<{ status: string; eventId: string; token: string; waitlistPosition: number | null }>> {
  const ctx = await actionContext("events.guest_confirm");
  const parsed = z.object({ pendingId: z.uuid(), code: z.string().trim().regex(/^\d{6}$/, "Enter the 6-digit code.") }).safeParse(input);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Enter the 6-digit code from the email.", { fields: { code: "Enter the 6-digit code." } });
  }
  try {
    const r = await (await communityPublic()).confirmGuestRegistration(parsed.data);
    ctx.done("ok", { status: r.status });
    return ok({ status: r.status, eventId: r.eventId, token: r.token, waitlistPosition: r.waitlistPosition || null });
  } catch (error) {
    ctx.done(reasonOf(error) ? "refused" : "error", { error_code: reasonOf(error) ?? "unavailable" });
    return actionError(error, ctx.requestId);
  }
}

/** From the guest's ticket page: cancel, or turn reminders and messages off and on. */
export async function updateGuestRegistration(input: unknown): Promise<ActionResult<{ status: string }>> {
  const ctx = await actionContext("events.guest_update");
  const parsed = z.object({ token: z.string().max(200), action: z.enum(["cancel", "emails_off", "emails_on"]) }).safeParse(input);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "That link isn't right. Use the link in your latest email.");
  }
  try {
    const r = await (await communityPublic()).updateGuestRegistration(parsed.data);
    ctx.done("ok", { action: parsed.data.action });
    return ok({ status: r.status });
  } catch (error) {
    ctx.done(reasonOf(error) ? "refused" : "error", { error_code: reasonOf(error) ?? "unavailable" });
    return actionError(error, ctx.requestId);
  }
}
