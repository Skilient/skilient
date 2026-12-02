"use server";

import { z } from "zod";
import { rpcAction } from "@/lib/actions/recruit-run";
import type { ActionResult } from "@/lib/actions/result";
import { AVAILABILITY } from "@/lib/recruit/constants";
import { market } from "@/lib/services/market";

const uuid = z.uuid();

export async function blockCompany(orgId: string): Promise<ActionResult> {
  return rpcAction({ name: "student.block_company", schema: uuid, input: orgId, run: async (v) => {
      await (await market()).blockCompany({ orgId: v });
    }, revalidate: ["/settings/privacy", "/openings"] });
}
export async function unblockCompany(orgId: string): Promise<ActionResult> {
  return rpcAction({ name: "student.unblock_company", schema: uuid, input: orgId, run: async (v) => {
      await (await market()).unblockCompany({ orgId: v });
    }, revalidate: ["/settings/privacy", "/openings"] });
}

const prefsSchema = z.object({
  availability: z.array(z.enum(AVAILABILITY)).max(3),
  city: z.string().trim().max(60, "Keep the city under 60 characters.").refine((c) => c === "" || c.length >= 2, "Enter at least 2 characters."),
  remote: z.boolean(),
});
export async function saveRecruiterPrefs(input: z.input<typeof prefsSchema>): Promise<ActionResult> {
  return rpcAction({
    name: "student.save_recruiter_prefs",
    schema: prefsSchema,
    input,
    run: async (v) => {
      await (await market()).saveRecruiterPrefs({ availability: v.availability, city: v.city || "", remoteOk: v.remote });
    },
    revalidate: ["/settings/profile", "/settings/privacy"],
  });
}
