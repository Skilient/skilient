"use server";

import { z } from "zod";
import { rpcAction } from "@/lib/actions/recruit-run";
import type { ActionResult } from "@/lib/actions/result";
import { market } from "@/lib/services/market";
import { people } from "@/lib/services/people";

/**
 * University onboarding in /ops (PRD 5.26): accounts staff on two-factor assign an owner (a
 * partner that signed with Skilient, without a claim letter) and add email domains. SQL checks the
 * role, the official account, its two-factor and the one-owner rule, and audits before/after.
 */

const uuid = z.uuid();
const reason = z.string().trim().min(3, "Give a reason.").max(2000, "Keep the reason under 2,000 characters.");

const ownerSchema = z.object({ university: uuid, email: z.email("Enter the official's email.").max(320), reason });
export async function assignUniOwner(input: Record<string, unknown>): Promise<ActionResult> {
  return rpcAction({
    name: "ops.uni_owner_assign",
    schema: ownerSchema,
    input,
    run: async (v) => {
      await (await market()).opsAssignUniOwner({ universityId: v.university, email: v.email.trim().toLowerCase(), reason: v.reason });
    },
    revalidate: ["/ops/universities", `/ops/universities/${String(input.university)}`],
  });
}

const domainSchema = z.object({
  university: uuid,
  domain: z.string().trim().toLowerCase().min(4, "Enter the domain.").max(253),
  kind: z.enum(["student", "faculty", "both"], "Choose who the domain is for."),
  reason,
});
export async function addUniDomain(input: Record<string, unknown>): Promise<ActionResult> {
  return rpcAction({
    name: "ops.uni_domain_add",
    schema: domainSchema,
    input,
    run: async (v) => {
      await (await people()).opsAddUniDomain({ universityId: v.university, domain: v.domain, kind: v.kind, reason: v.reason });
    },
    revalidate: [`/ops/universities/${String(input.university)}`],
  });
}

// Closed beta (decisions 2026-10-02): students and faculty sign up only at live universities.
const liveSchema = z.object({ university: uuid, live: z.boolean(), reason });
export async function setUniversityLive(input: Record<string, unknown>): Promise<ActionResult> {
  return rpcAction({
    name: "ops.uni_set_live",
    schema: liveSchema,
    input,
    run: async (v) => {
      await (await people()).opsSetUniversityLive({ universityId: v.university, live: v.live, reason: v.reason });
    },
    revalidate: [`/ops/universities/${String(input.university)}`, "/ops/leads"],
  });
}

const openAllSchema = z.object({
  confirm: z.literal(true, { error: "Tick the box to confirm public launch." }),
  reason,
});
export async function openAllUniversities(input: Record<string, unknown>): Promise<ActionResult> {
  return rpcAction({
    name: "ops.uni_open_all",
    schema: openAllSchema,
    input,
    run: async (v) => {
      await (await people()).opsOpenAllUniversities({ reason: v.reason });
    },
    revalidate: ["/ops/universities", "/ops/leads"],
  });
}
