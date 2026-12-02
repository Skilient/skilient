import { createHash, createHmac, randomUUID } from "node:crypto";
import { z } from "zod";
import { siteUrl } from "@/lib/cv/site";
import { cardsFor } from "@/lib/data/person-cards";
import { dayLabel } from "@/lib/format/time";
import { logger, requestIdFrom } from "@/lib/log";
import { certificateHtml, renderRecordPdf, transcriptHtml, type PdfEntry } from "@/lib/record/pdf";
import type { RecordKind } from "@/lib/record/types";
import { newRequestId } from "@/lib/request-id";
import { localLimit } from "@/lib/security/local-limit";
import { credentials } from "@/lib/services/credentials";
import { translate } from "@/lib/services/refusals";
import { viewerId } from "@/lib/services/server";

/**
 * Certificate and transcript PDFs (PRD 5.30): the student downloads them from their own account only. The
 * route prints the PDF, records its SHA-256 and the codes on it with a MAC only it can make
 * (CV_EXPORT_SECRET) through credentials' RecordPdfExport, and returns the file. Nothing is stored: the
 * transcript's QR opens /verify/transcript/[id], which checks every entry on it today.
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
  const requestId = requestIdFrom(request.headers) ?? newRequestId();
  const started = performance.now();
  const log = (outcome: "ok" | "refused" | "error", fields: Record<string, unknown> = {}) =>
    logger[outcome === "error" ? "error" : outcome === "refused" ? "warn" : "info"]("record.pdf", {
      request_id: requestId,
      action: "POST /api/record/pdf",
      duration_ms: Math.round(performance.now() - started),
      outcome,
      ...fields,
    });
  const json = (status: number, body: Record<string, unknown>) => Response.json(body, { status, headers: { "Cache-Control": "no-store" } });

  const parsed = bodySchema.safeParse(await request.json().catch(() => null));
  if (!parsed.success) {
    log("refused", { error_code: "invalid_input" });
    return json(400, { error: "invalid_input", message: "Choose an entry or the transcript." });
  }
  const userId = await viewerId();
  if (!userId) {
    log("refused", { error_code: "no_session" });
    return json(401, { error: "no_session", message: "Your session expired. Sign in again to continue." });
  }
  const secret = process.env.CV_EXPORT_SECRET;
  if (!secret) {
    log("error", { error_code: "not_configured", user_id: userId });
    return json(503, { error: "not_configured", message: "PDFs aren't set up yet." });
  }
  if (!localLimit("record_pdf", userId, 5, 60)) {
    log("refused", { error_code: "rate_limited", user_id: userId });
    return json(429, { error: "rate_limited", message: "You're downloading too often. Try again in a minute." });
  }

  try {
    const c = await credentials();
    // Ownership: the Record page holds only the student's own entries.
    const [rec, cards] = await Promise.all([c.myRecord({}), cardsFor([userId])]);
    const doc = JSON.parse(rec.json || "{}") as { entries?: Row[] };
    const all = (doc.entries ?? []).filter((e) => e.status === "sealed" && e.code);
    const body = parsed.data;
    const rows = body.kind === "certificate" ? all.filter((e) => e.id === body.entryId) : all.filter((e) => !e.hidden);
    if (!rows.length) {
      log("refused", { error_code: "not_found", user_id: userId });
      return json(404, { error: "not_found", message: parsed.data.kind === "certificate" ? "That entry isn't sealed on your Record." : "Your Record has no sealed entries to print yet." });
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
    const me = cards.get(userId);
    const holder = me?.name ?? "Student";
    const university = me?.university ?? "";
    const exportId = randomUUID();

    let pdf: Uint8Array;
    try {
      const html =
        parsed.data.kind === "certificate"
          ? await certificateHtml({ holder, university, entry: entries[0]!, siteUrl: siteUrl() })
          : await transcriptHtml({ holder, university, department: me?.department ?? null, entries, exportId, issuedLabel: dayLabel(new Date().toISOString()), siteUrl: siteUrl() });
      pdf = await renderRecordPdf(html);
    } catch (err) {
      log("error", { error_code: "render_failed", user_id: userId, error: err instanceof Error ? err.message : "unknown" });
      return json(502, { error: "unavailable", message: "We couldn't make the PDF. Try again.", requestId });
    }

    const hash = createHash("sha256").update(pdf).digest("hex");
    const codes = entries.map((e) => e.code);
    const entryId = parsed.data.kind === "certificate" ? parsed.data.entryId : "";
    const mac = createHmac("sha256", secret).update(`${exportId}|${parsed.data.kind}|${entryId}|${codes.join(",")}|${hash}|${pdf.byteLength}`).digest("hex");
    await c.recordPdfExport({ exportId, kind: parsed.data.kind, entryId, codes, pdfHash: hash, bytes: pdf.byteLength, mac });
    log("ok", { user_id: userId, kind: parsed.data.kind, bytes: pdf.byteLength, entries: codes.length });
    const name = parsed.data.kind === "certificate" ? `skilient-certificate-${codes[0]}.pdf` : `skilient-record-${exportId.slice(0, 8)}.pdf`;
    return new Response(pdf as BodyInit, {
      status: 200,
      headers: {
        "Content-Type": "application/pdf",
        "Content-Disposition": `attachment; filename="${name}"`,
        "Cache-Control": "no-store",
        "X-Record-Export": exportId,
        "X-Record-Sha256": hash,
      },
    });
  } catch (error) {
    const t = translate(error, "credentials");
    log(t.refused ? "refused" : "error", { error_code: t.code, user_id: userId });
    if (t.code === "rate_limited") return json(429, { error: "refused", message: "Up to 30 PDFs a day. Try again tomorrow." });
    if (t.code === "not_found") return json(404, { error: "refused", message: t.message });
    return json(502, { error: "refused", message: "Something went wrong on our side. Try again.", requestId });
  }
}
