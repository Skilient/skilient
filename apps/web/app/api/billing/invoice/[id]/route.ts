import { NextResponse, type NextRequest } from "next/server";
import { renderInvoicePdf, type InvoiceDocument } from "@/lib/billing/invoices";
import { logger, requestIdFrom } from "@/lib/log";
import { newRequestId } from "@/lib/request-id";
import { billing } from "@/lib/services/billing";
import { doc as parse, refusalState } from "@/lib/services/doc";
import { viewerId } from "@/lib/services/server";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";
export const maxDuration = 60;

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/**
 * An invoice, receipt or credit note as PDF (PRD 4b.10). billing's InvoiceDocument decides who may read it (the
 * student, an organisation's admin and billing members, a university's owner, accounts staff; two-factor where
 * the portal needs it). Rendered on demand from the immutable row; nothing is stored.
 */
export async function GET(request: NextRequest, ctx: RouteContext<"/api/billing/invoice/[id]">) {
  const started = performance.now();
  const requestId = requestIdFrom(request.headers) ?? newRequestId();
  const { id } = await ctx.params;
  const log = (outcome: "ok" | "refused" | "error", fields: Record<string, unknown> = {}) =>
    logger[outcome === "error" ? "error" : outcome === "refused" ? "warn" : "info"]("billing.invoice_pdf", {
      request_id: requestId,
      action: "GET /api/billing/invoice",
      duration_ms: Math.round(performance.now() - started),
      outcome,
      ...fields,
    });
  if (!UUID.test(id)) return NextResponse.json({ error: "not_found" }, { status: 404 });
  const userId = await viewerId();
  if (!userId) {
    log("refused", { error_code: "no_session" });
    return NextResponse.json({ error: "no_session" }, { status: 401 });
  }
  let doc: InvoiceDocument;
  try {
    doc = parse<InvoiceDocument>((await (await billing()).invoiceDocument({ invoiceId: id })).json);
    if (!doc) throw new Error("not_found");
  } catch (error) {
    log("refused", { error_code: refusalState(error) ?? "not_found", user_id: userId });
    return NextResponse.json({ error: "not_found" }, { status: 404 });
  }
  try {
    const pdf = await renderInvoicePdf(doc);
    log("ok", { user_id: userId, bytes: pdf.byteLength });
    return new NextResponse(pdf as unknown as BodyInit, {
      headers: {
        "content-type": "application/pdf",
        "content-disposition": `inline; filename="${doc.number}.pdf"`,
        "cache-control": "private, no-store",
      },
    });
  } catch (e) {
    log("error", { error_code: "render_failed", user_id: userId, error: e instanceof Error ? e.message.slice(0, 200) : "unknown" });
    return NextResponse.json({ error: "render_failed" }, { status: 500 });
  }
}
