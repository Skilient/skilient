import { createHash, createHmac, randomUUID } from "node:crypto";
import { CredentialsService } from "@skilient/contracts/credentials/v1/credentials_pb";
import { PeopleService } from "@skilient/contracts/people/v1/people_pb";
import { z } from "zod";
import { siteUrl } from "@/lib/cv/site";
import { dayLabel } from "@/lib/format/time";
import { logger } from "@/lib/log";
import { certificateHtml, renderRecordPdf, transcriptHtml, type PdfEntry } from "@/lib/record/pdf";
import type { RecordKind } from "@/lib/record/types";
import { REQUEST_ID_HEADER } from "@/lib/request-id";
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
 * Bearer-authenticated mobile Record certificate & transcript PDF route (mirrors POST /api/record/pdf without cookies).
 * Reuses the exact Record PDF renderer and CV_EXPORT_SECRET HMAC recording via credentials' RecordPdfExport.
 */
export const runtime = "nodejs";
export const dynamic = "force-dynamic";
export const maxDuration = 60;

const bodySchema = z.discriminatedUnion("kind", [
  z.object({ kind: z.literal("certificate"), entryId: z.uuid() }),
  z.object({ kind: z.literal("transcript") }),
]);

interface Row {
  id: string;
  kind: RecordKind;
  title: string;
  issuer_name: string;
  line: string | null;
  occurred_on: string;
  code: string | null;
  status: string;
  hidden: boolean;
  academic_year: number;
}

export async function POST(request: Request) {
  const requestId = extractRequestId(request.headers);
  const started = performance.now();
  const log = (outcome: "ok" | "refused" | "error", fields: Record<string, unknown> = {}) =>
    logger[outcome === "error" ? "error" : outcome === "refused" ? "warn" : "info"]("mobile.record.pdf", {
      request_id: requestId,
      action: "POST /api/mobile/pdf/record",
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
      mobileErrorEnvelope("invalid_input", "invalid_input", "Choose an entry or the transcript."),
      400,
      requestId,
    );
  }

  const secret = process.env.CV_EXPORT_SECRET;
  if (!secret) {
    log("error", { error_code: "not_configured", user_id: userId });
    return mobileJsonResponse(
      mobileErrorEnvelope("unavailable", "not_configured", "PDFs aren't set up yet."),
      503,
      requestId,
    );
  }

  try {
    const c = bind(CredentialsService, { requestId, userToken: token });
    const p = bind(PeopleService, { requestId, userToken: token });

    if (!(await c.checkRateLimit({ scope: "record_pdf", subjectHash: "" })).allowed) {
      log("refused", { error_code: "rate_limited", user_id: userId });
      return mobileJsonResponse(
        mobileErrorEnvelope("rate_limited", "rate_limited", "You're downloading too often. Try again in a minute."),
        429,
        requestId,
      );
    }

    const [rec, cardReply] = await Promise.all([c.myRecord({}), p.profileCards({ userIds: [userId] })]);
    const doc = JSON.parse(rec.json || "{}") as { entries?: Row[] };
    const all = (doc.entries ?? []).filter((e) => e.status === "sealed" && e.code);
    const body = parsed.data;
    const rows = body.kind === "certificate" ? all.filter((e) => e.id === body.entryId) : all.filter((e) => !e.hidden);
    if (!rows.length) {
      log("refused", { error_code: "not_found", user_id: userId });
      return mobileJsonResponse(
        mobileErrorEnvelope(
          "not_found",
          "not_found",
          body.kind === "certificate"
            ? "That entry isn't sealed on your Record."
            : "Your Record has no sealed entries to print yet.",
        ),
        404,
        requestId,
      );
    }

    const entries: PdfEntry[] = rows.map((r) => ({
      kind: r.kind,
      title: r.title,
      issuerName: r.issuer_name,
      line: r.line ?? "",
      dateLabel: dayLabel(r.occurred_on),
      code: r.code!,
      academicYear: r.academic_year,
    }));
    const me = cardReply.users.find((u) => u.userId === userId);
    const holder = me?.fullName || "Student";
    const university = me?.universityName || "";
    const department = me?.department || null;
    const exportId = randomUUID();

    let pdf: Uint8Array;
    try {
      const html =
        body.kind === "certificate"
          ? await certificateHtml({ holder, university, entry: entries[0]!, siteUrl: siteUrl() })
          : await transcriptHtml({
              holder,
              university,
              department,
              entries,
              exportId,
              issuedLabel: dayLabel(new Date().toISOString()),
              siteUrl: siteUrl(),
            });
      pdf = await renderRecordPdf(html);
    } catch (err) {
      log("error", { error_code: "render_failed", user_id: userId, error: err instanceof Error ? err.message : "unknown" });
      return mobileJsonResponse(
        mobileErrorEnvelope("unavailable", "render_failed", "We couldn't make the PDF. Try again."),
        502,
        requestId,
      );
    }

    const hash = createHash("sha256").update(pdf).digest("hex");
    const codes = entries.map((e) => e.code);
    const entryId = body.kind === "certificate" ? body.entryId : "";
    const mac = createHmac("sha256", secret)
      .update(`${exportId}|${body.kind}|${entryId}|${codes.join(",")}|${hash}|${pdf.byteLength}`)
      .digest("hex");
    await c.recordPdfExport({ exportId, kind: body.kind, entryId, codes, pdfHash: hash, bytes: pdf.byteLength, mac });
    log("ok", { user_id: userId, kind: body.kind, bytes: pdf.byteLength, entries: codes.length });
    const filename =
      body.kind === "certificate"
        ? `skilient-certificate-${codes[0]}.pdf`
        : `skilient-record-${exportId.slice(0, 8)}.pdf`;

    return new Response(pdf as BodyInit, {
      status: 200,
      headers: {
        "Content-Type": "application/pdf",
        "Content-Disposition": `attachment; filename="${filename}"`,
        "Cache-Control": "no-store",
        "X-Record-Export": exportId,
        "X-Record-Sha256": hash,
        [REQUEST_ID_HEADER]: requestId,
      },
    });
  } catch (error) {
    const mapped = mapGatewayError(error, "credentials");
    log(mapped.refused ? "refused" : "error", { error_code: mapped.body.error.reason, user_id: userId });
    if (mapped.status === 429) {
      return mobileJsonResponse(
        mobileErrorEnvelope("rate_limited", mapped.body.error.reason, "Up to 30 PDFs a day. Try again tomorrow."),
        429,
        requestId,
      );
    }
    return mobileJsonResponse(mapped.body, mapped.status, requestId);
  }
}
