"use server";

import { z } from "zod";
import { rpcAction } from "@/lib/actions/recruit-run";
import type { ActionResult } from "@/lib/actions/result";
import { market } from "@/lib/services/market";

export async function answerHireOutcome(hireId: string, answer: "yes" | "partly" | "no" | "left"): Promise<ActionResult> {
  return rpcAction({
    name: "recruit.hire_outcome",
    schema: z.object({ hireId: z.uuid(), answer: z.enum(["yes", "partly", "no", "left"]) }),
    input: { hireId, answer },
    run: async (v) => {
      await (await market()).answerHireOutcome({ hireId: v.hireId, answer: v.answer });
    },
    revalidate: ["/recruit", "/recruit/analytics"],
  });
}
