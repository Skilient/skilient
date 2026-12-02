"use server";

import { z } from "zod";
import { rpcAction } from "@/lib/actions/recruit-run";
import type { ActionResult } from "@/lib/actions/result";
import { CONTACT_LIMITS } from "@/lib/recruit/constants";
import { market } from "@/lib/services/market";

// The SQL functions enforce organisation access, student ownership, limits and quotas.
// These schemas give callers fast feedback without replacing those checks.
const uuid = z.uuid();
const contactSchema = z.object({
  studentId: uuid,
  role: z.string().trim().min(2, "Role or opportunity: at least 2 characters.").max(80, "Role or opportunity: at most 80 characters."),
  message: z.string().trim()
    .min(CONTACT_LIMITS.minMessage, `Write at least ${CONTACT_LIMITS.minMessage} characters about the role.`)
    .max(CONTACT_LIMITS.maxMessage, `Keep the message under ${CONTACT_LIMITS.maxMessage} characters.`),
});

export type SendContactRequestInput = z.input<typeof contactSchema>;

export async function sendContactRequest(input: SendContactRequestInput): Promise<ActionResult<string>> {
  return rpcAction<typeof contactSchema, string>({
    name: "recruit.send_contact", entitlement: "contact.credits",
    schema: contactSchema,
    input,
    run: async (v) => (await (await market()).sendContactRequest({ studentId: v.studentId, roleTitle: v.role, message: v.message })).contactRequestId,
    revalidate: [`/recruit/candidates/${input.studentId}`, "/recruit/contacts", "/org/plan"],
  });
}

export async function respondContactRequest(id: string, accept: boolean, reason = ""): Promise<ActionResult<string | null>> {
  return rpcAction<z.ZodObject<{ id: z.ZodUUID; accept: z.ZodBoolean; reason: z.ZodString }>, string | null>({
    name: "student.respond_contact",
    schema: z.object({ id: uuid, accept: z.boolean(), reason: z.string().trim().max(500, "Keep the reason under 500 characters.") }),
    input: { id, accept, reason },
    run: async (v) => (await (await market()).respondContactRequest({ contactRequestId: v.id, accept: v.accept, reason: v.reason })).threadId || null,
    revalidate: ["/openings/contact-requests", "/chat"],
  });
}

export async function closeContactChat(id: string): Promise<ActionResult> {
  return rpcAction({ name: "student.close_contact_chat", schema: uuid, input: id, run: async (v) => {
      await (await market()).closeContactChat({ contactRequestId: v });
    }, revalidate: ["/chat", "/openings/contact-requests"] });
}
