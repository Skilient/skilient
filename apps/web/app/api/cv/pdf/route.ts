import { createHash, createHmac } from "node:crypto";
import { z } from "zod";
import { CV_TEMPLATES } from "@/lib/cv/document";
import { renderCvPdf } from "@/lib/cv/pdf";
import { siteUrl } from "@/lib/cv/site";
import type { CvSnapshotV1 } from "@/lib/cv/types";
import { readMyCvDoc } from "@/lib/data/cv";
import { logger, requestIdFrom } from "@/lib/log";
import { newRequestId } from "@/lib/request-id";
import { localLimit } from "@/lib/security/local-limit";
import { credentials } from "@/lib/services/credentials";
import { media, uploadFile } from "@/lib/services/media";
import { translate } from "@/lib/services/refusals";
import { viewerId } from "@/lib/services/server";

/**
 * PDF export (PRD 5.18, Student Pro; entitlement cv.pdf_export): prints one CV version with a template,
 * stores it in the private cv-exports bucket through media, records its SHA-256 with a MAC only this route
 * can make (CV_EXPORT_SECRET) through credentials' RecordCvExport, and returns a 60-second download link.
 * Credentials checks the entitlement, the version's owner and the daily limit again.
 */
export const runtime = "nodejs";
export const dynamic = "force-dynamic";
export const maxDuration = 60;

const bodySchema = z.object({
  recordId: z.uuid(),
  template: z.enum(CV_TEMPLATES),
  paper: z.enum(["a4", "letter"]),
});

const STATUS: Record<string, number> = { forbidden: 402, not_found: 404, rate_limited: 429 };

export async function POST(request: Request) {
  const requestId = requestIdFrom(request.headers) ?? newRequestId();
  const started = performance.now();
  const log = (outcome: "ok" | "refused" | "error", fields: Record<string, unknown> = {}) =>
    logger[outcome === "error" ? "error" : outcome === "refused" ? "warn" : "info"]("cv.export_pdf", {
      request_id: requestId,
      action: "POST /api/cv/pdf",
      duration_ms: Math.round(performance.now() - started),
      outcome,
      ...fields,
    });
  const json = (status: number, body: Record<string, unknown>) => Response.json(body, { status, headers: { "Cache-Control": "no-store" } });

  const parsed = bodySchema.safeParse(await request.json().catch(() => null));
  if (!parsed.success) {
    log("refused", { error_code: "invalid_input" });
    return json(400, { error: "invalid_input", message: "Choose a version, a template and a paper size." });
  }
  const userId = await viewerId();
  if (!userId) {
    log("refused", { error_code: "no_session" });
    return json(401, { error: "no_session", message: "Your session expired. Sign in again to continue." });
  }
  const secret = process.env.CV_EXPORT_SECRET;
  if (!secret) {
    log("error", { error_code: "not_configured", user_id: userId });
    return json(503, { error: "not_configured", message: "PDF export isn't set up yet." });
  }

  const { recordId, template, paper } = parsed.data;
  try {
    const c = await credentials();
    const rights = await c.cvExportRights({});
    if (!rights.pdfExport || (template !== "standard" && !rights.templates)) {
      log("refused", { error_code: "payment_required", user_id: userId });
      return json(402, { error: "payment_required", message: template === "standard" ? "PDF export is a Student Pro feature." : "That template is a Student Pro feature." });
    }
    if (!localLimit("cv_pdf", userId, 5, 60)) {
      log("refused", { error_code: "rate_limited", user_id: userId });
      return json(429, { error: "rate_limited", message: "You're exporting too often. Try again in a minute." });
    }
    // Ownership: the CV page only holds the student's own versions; revoked ones aren't exported.
    const doc = await readMyCvDoc();
    const record = doc?.records.find((r) => r.id === recordId);
    if (!record || record.revoked_at || !record.snapshot) {
      log("refused", { error_code: "not_found", user_id: userId });
      return json(404, { error: "not_found", message: "That CV version isn't available." });
    }

    let pdf: Uint8Array;
    try {
      pdf = await renderCvPdf({ snapshot: record.snapshot as CvSnapshotV1, code: record.code, issuedAt: record.issued_at, template, paper, siteUrl: siteUrl() });
    } catch (error) {
      log("error", { error_code: "render_failed", user_id: userId, error: error instanceof Error ? error.message : "unknown" });
      return json(502, { error: "unavailable", message: "We couldn't make the PDF. Try again.", requestId });
    }

    let path: string;
    try {
      path = await uploadFile("cv-exports", pdf, "application/pdf");
    } catch {
      log("error", { error_code: "upload_failed", user_id: userId });
      return json(502, { error: "unavailable", message: "We couldn't save the PDF. Try again.", requestId });
    }
    const exportId = path.split("/").pop()!.replace(/\.pdf$/, "");
    const hash = createHash("sha256").update(pdf).digest("hex");
    const mac = createHmac("sha256", secret).update(`${exportId}|${recordId}|${template}|${paper}|${hash}|${pdf.byteLength}`).digest("hex");
    await c.recordCvExport({ exportId, recordId, template, paper, pdfHash: hash, bytes: pdf.byteLength, mac });
    const links = await (await media()).downloadLinks({ bucket: "cv-exports", paths: [path], ttlSeconds: 60 });
    const url = links.links[0]?.url;
    if (!url) {
      log("error", { error_code: "sign_failed", user_id: userId });
      return json(502, { error: "unavailable", message: "The PDF is saved; download it from your exports.", requestId });
    }
    log("ok", { user_id: userId, bytes: pdf.byteLength, template, paper });
    return json(200, { url, sha256: hash, bytes: pdf.byteLength });
  } catch (error) {
    const t = translate(error, "credentials");
    log(t.refused ? "refused" : "error", { error_code: t.code, user_id: userId });
    const status = STATUS[t.code];
    return status ? json(status, { error: "refused", message: t.message }) : json(502, { error: "unavailable", message: "Something went wrong on our side. Try again.", requestId });
  }
}
