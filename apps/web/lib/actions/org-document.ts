"use server";

import { actionContext } from "@/lib/actions/context";
import { fail, type ActionResult } from "@/lib/actions/result";
import { serviceAction } from "@/lib/services/action";
import { doc } from "@/lib/services/doc";
import { market } from "@/lib/services/market";
import { uploadFile } from "@/lib/services/media";

const MAX = 5 * 1024 * 1024;

/**
 * An organisation admin attaches a business registration document for verification (PRD 5.26,
 * decisions 2026-10-02): a PDF up to 5 MB in the private org-documents bucket, readable only by
 * the organisation's admins and accounts staff. The bytes are checked here (`%PDF-`, up to 5 MB),
 * stored in the caller's organisation folder through media, and attached by market's SubmitOrgDocument.
 */
export async function submitOrgDocument(formData: FormData): Promise<ActionResult> {
  const ctx = await actionContext("org.document_submit");
  const file = formData.get("document");
  if (!(file instanceof File) || file.size === 0) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Choose the document (a PDF).");
  }
  const bytes = new Uint8Array(await file.arrayBuffer());
  if (bytes.byteLength > MAX || Buffer.from(bytes.subarray(0, 5)).toString("latin1") !== "%PDF-") {
    ctx.done("refused", { error_code: "invalid_file" });
    return fail("invalid_file", "That file isn't a PDF we can accept (up to 5 MB).");
  }
  return serviceAction(
    ctx,
    async () => {
      const m = await market();
      const org = doc<{ id: string } | null>((await m.myOrg({})).json);
      const path = org?.id ? await uploadFile("org-documents", bytes, "application/pdf", org.id) : "";
      await m.submitOrgDocument({ path });
      return null;
    },
    { revalidate: ["/org/settings"] },
  );
}
