import { createHash, createHmac } from "node:crypto";
import { CredentialsService } from "@skilient/contracts/credentials/v1/credentials_pb";
import { MediaService } from "@skilient/contracts/media/v1/media_pb";
import { z } from "zod";
import { CV_TEMPLATES } from "@/lib/cv/document";
import { renderCvPdf } from "@/lib/cv/pdf";
import { siteUrl } from "@/lib/cv/site";
import type { CvSnapshotV1 } from "@/lib/cv/types";
import type { MyCvDoc } from "@/lib/data/cv";
import { parseJson } from "@/lib/data/service-errors";
import { logger } from "@/lib/log";
import {
  extractBearerToken,
  extractRequestId,
  mapGatewayError,
  mobileErrorEnvelope,
  mobileJsonResponse,
} from "@/lib/services/mobile-gateway";
import { NO_SESSION_MESSAGE } from "@/lib/services/refusals";
import { verifyAccessToken } from "@/lib/services/session";
import { bind } from "@/lib/services/transport";

/**
 * Bearer-authenticated mobile CV PDF export route (mirrors POST /api/cv/pdf without cookies).
 * Reuses the exact CV PDF renderer, private cv-exports upload, CV_EXPORT_SECRET HMAC verification,
 * and 60-second signed download URL.
 */
export const runtime = "nodejs";
export const dynamic = "force-dynamic";
export const maxDuration = 60;

const bodySchema = z.object({
  recordId: z.uuid(),
  template: z.enum(CV_TEMPLATES),
  paper: z.enum(["a4", "letter"]),
});

export async function POST(request: Request) {
  const requestId = extractRequestId(request.headers);
  const started = performance.now();
  const log = (outcome: "ok" | "refused" | "error", fields: Record<string, unknown> = {}) =>
    logger[outcome === "error" ? "error" : outcome === "refused" ? "warn" : "info"]("mobile.cv.export_pdf", {
      request_id: requestId,
      action: "POST /api/mobile/pdf/cv",
      duration_ms: Math.round(performance.now() - started),
      outcome,
      ...fields,
    });

  const token = extractBearerToken(request.headers);
  const claims = await verifyAccessToken(token);
  if (!token || !claims) {
    log("refused", { error_code: "no_session" });
    return mobileJsonResponse(mobileErrorEnvelope("no_session", "not_signed_in", NO_SESSION_MESSAGE), 401, requestId);
  }
  const userId = claims.sub;

  const parsed = bodySchema.safeParse(await request.json().catch(() => null));
  if (!parsed.success) {
    log("refused", { error_code: "invalid_input", user_id: userId });
    return mobileJsonResponse(
      mobileErrorEnvelope("invalid_input", "invalid_input", "Choose a version, a template and a paper size."),
      400,
      requestId,
    );
  }

  const secret = process.env.CV_EXPORT_SECRET;
  if (!secret) {
    log("error", { error_code: "not_configured", user_id: userId });
    return mobileJsonResponse(
      mobileErrorEnvelope("unavailable", "not_configured", "PDF export isn't set up yet."),
      503,
      requestId,
    );
  }

  const { recordId, template, paper } = parsed.data;
  try {
    const c = bind(CredentialsService, { requestId, userToken: token });
    const m = bind(MediaService, { requestId, userToken: token });

    const rights = await c.cvExportRights({});
    if (!rights.pdfExport || (template !== "standard" && !rights.templates)) {
      log("refused", { error_code: "payment_required", user_id: userId });
      return mobileJsonResponse(
        mobileErrorEnvelope(
          "payment_required",
          "payment_required",
          template === "standard" ? "PDF export is a Student Pro feature." : "That template is a Student Pro feature.",
        ),
        402,
        requestId,
      );
    }
    if (!(await c.checkRateLimit({ scope: "cv_pdf", subjectHash: "" })).allowed) {
      log("refused", { error_code: "rate_limited", user_id: userId });
      return mobileJsonResponse(
        mobileErrorEnvelope("rate_limited", "rate_limited", "You're exporting too often. Try again in a minute."),
        429,
        requestId,
      );
    }

    const doc = parseJson<MyCvDoc>((await c.myCv({})).json);
    const record = doc?.records.find((r) => r.id === recordId);
    if (!record || record.revoked_at || !record.snapshot) {
      log("refused", { error_code: "not_found", user_id: userId });
      return mobileJsonResponse(
        mobileErrorEnvelope("not_found", "not_found", "That CV version isn't available."),
        404,
        requestId,
      );
    }

    let pdf: Uint8Array;
    try {
      pdf = await renderCvPdf({
        snapshot: record.snapshot as CvSnapshotV1,
        code: record.code,
        issuedAt: record.issued_at,
        template,
        paper,
        siteUrl: siteUrl(),
      });
    } catch (error) {
      log("error", { error_code: "render_failed", user_id: userId, error: error instanceof Error ? error.message : "unknown" });
      return mobileJsonResponse(
        mobileErrorEnvelope("unavailable", "render_failed", "We couldn't make the PDF. Try again."),
        502,
        requestId,
      );
    }

    let path: string;
    try {
      const upload = await m.createUpload({
        bucket: "cv-exports",
        mime: "application/pdf",
        bytes: BigInt(pdf.byteLength),
        folder: "",
      });
      const res = await fetch(upload.url, {
        method: "PUT",
        body: Buffer.from(pdf),
        headers: { ...upload.headers, "content-type": "application/pdf" },
      });
      if (!res.ok) throw new Error(`upload_failed_${res.status}`);
      path = upload.path;
    } catch {
      log("error", { error_code: "upload_failed", user_id: userId });
      return mobileJsonResponse(
        mobileErrorEnvelope("unavailable", "upload_failed", "We couldn't save the PDF. Try again."),
        502,
        requestId,
      );
    }

    const exportId = path.split("/").pop()!.replace(/\.pdf$/, "");
    const hash = createHash("sha256").update(pdf).digest("hex");
    const mac = createHmac("sha256", secret)
      .update(`${exportId}|${recordId}|${template}|${paper}|${hash}|${pdf.byteLength}`)
      .digest("hex");
    await c.recordCvExport({ exportId, recordId, template, paper, pdfHash: hash, bytes: pdf.byteLength, mac });
    const links = await m.downloadLinks({ bucket: "cv-exports", paths: [path], ttlSeconds: 60 });
    const url = links.links[0]?.url;
    if (!url) {
      log("error", { error_code: "sign_failed", user_id: userId });
      return mobileJsonResponse(
        mobileErrorEnvelope("unavailable", "sign_failed", "The PDF is saved; download it from your exports."),
        502,
        requestId,
      );
    }

    log("ok", { user_id: userId, bytes: pdf.byteLength, template, paper });
    return mobileJsonResponse({ url, sha256: hash, bytes: pdf.byteLength }, 200, requestId);
  } catch (error) {
    const mapped = mapGatewayError(error, "credentials");
    log(mapped.refused ? "refused" : "error", { error_code: mapped.body.error.reason, user_id: userId });
    return mobileJsonResponse(mapped.body, mapped.status, requestId);
  }
}
