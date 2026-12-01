import type { Subject } from "../domain/entitlements";
import type { Quote } from "../domain/pricing";
import { refused } from "../refusals";
import { company, type Doc, type Tx } from "./db";

/**
 * Invoices, receipts and credit notes (PRD 4b.10): numbered gapless per series and year (SKL, TEST, SKL-CN, TEST-CN)
 * under the counter row's lock, their content fixed at issue (a SHA-256 of the printed body, computed in Postgres as
 * the stack did), only the status changing after.
 */

/** `next_invoice_number(series)`: SKL-YYYY-NNNNNN, the year in Pakistan time. */
export async function nextNumber(tx: Tx, series: string): Promise<string> {
  const [r] = await tx<{ number: string }[]>`
    insert into billing.invoice_counters as c (series, year, last)
    values (${series}, extract(year from now() at time zone 'Asia/Karachi')::int, 1)
    on conflict (series, year) do update set last = c.last + 1
    returning c.series || '-' || c.year::text || '-' || lpad(c.last::text, 6, '0') as number`;
  return r!.number;
}

export interface Issue {
  type: Subject;
  id: string;
  kind: "invoice" | "receipt" | "credit_note";
  purpose: "subscription" | "add_on" | "hire_fee" | "licence" | "refund";
  quote: Pick<Quote, "lines" | "subtotal" | "tax_lines" | "tax_total" | "total" | "currency"> & { draft_reasons?: string[] };
  live: boolean;
  status: "issued" | "paid";
  dueAt?: string | Date | null;
  paymentId?: string | null;
  po?: string | null;
  credits?: string | null;
  by?: string | null;
  billTo: Doc;
}

/** `issue_invoice(...)`: returns the new document's id. */
export async function issue(tx: Tx, p: Issue): Promise<string> {
  const series = `${p.live ? "SKL" : "TEST"}${p.kind === "credit_note" ? "-CN" : ""}`;
  const number = await nextNumber(tx, series);
  const reasons = [...(p.live ? [] : ["test_mode"]), ...(p.quote.draft_reasons ?? [])];
  const seller = await company(tx);
  const q = p.quote;
  const [r] = await tx<{ id: string }[]>`
    with b as (
      select jsonb_build_object('number', ${number}::text, 'kind', ${p.kind}::text, 'lines', ${JSON.stringify(q.lines)}::text::jsonb,
                                'subtotal', ${String(q.subtotal)}::text::jsonb, 'tax_lines', ${JSON.stringify(q.tax_lines ?? [])}::text::jsonb,
                                'total', ${String(q.total)}::text::jsonb, 'currency', ${q.currency}::text, 'bill_to', ${JSON.stringify(p.billTo)}::text::jsonb,
                                'seller', ${JSON.stringify(seller)}::text::jsonb, 'po_number', ${p.po ?? null}::text) as body)
    insert into billing.invoices (number, series, kind, subject_type, subject_id, credits_invoice_id, payment_id, purpose, lines, subtotal, tax_lines, tax_total,
                                  total, currency, status, issued_at, due_at, paid_at, po_number, bill_to, seller, draft_reasons, live, content_hash, created_by)
    select ${number}, ${series}, ${p.kind}, ${p.type}, ${p.id}, ${p.credits ?? null}, ${p.paymentId ?? null}, ${p.purpose}, ${JSON.stringify(q.lines)}::text::jsonb,
           ${q.subtotal}, ${JSON.stringify(q.tax_lines ?? [])}::text::jsonb, ${q.tax_total ?? 0}, ${q.total}, ${q.currency}, ${p.status}, now(),
           ${p.dueAt instanceof Date ? p.dueAt.toISOString() : (p.dueAt ?? null)}::text::timestamptz, case when ${p.status} = 'paid' then now() end, ${p.po ?? null},
           ${JSON.stringify(p.billTo)}::text::jsonb, ${JSON.stringify(seller)}::text::jsonb, ${reasons}::text[], ${p.live},
           encode(sha256(convert_to(b.body::text, 'UTF8')), 'hex'), ${p.by ?? null}
      from b
    returning id::text`;
  return r!.id;
}

/** `document_for_payment(payment, quote, purpose)`: a paid receipt or invoice for a PKR payment (USD carries the merchant of record's). */
export async function documentForPayment(tx: Tx, paymentId: string, quote: Issue["quote"] & { document?: string }, purpose: Issue["purpose"], billTo: Doc): Promise<string | null> {
  const [pay] = await tx<{ subject_type: Subject; subject_id: string; currency: string; live: boolean }[]>`
    select subject_type::text, subject_id::text, currency, live from billing.payments where id = ${paymentId}`;
  if (!pay || pay.currency !== "PKR") return null;
  const id = await issue(tx, { type: pay.subject_type, id: pay.subject_id, kind: quote.document === "receipt" ? "receipt" : "invoice", purpose, quote, live: pay.live, status: "paid", paymentId, billTo });
  await tx`update billing.payments set invoice_id = ${id} where id = ${paymentId}`;
  return id;
}

/** `void_invoice(invoice, reason, by)`: an unpaid invoice voided with a credit note (paid ones are refunded instead). */
export async function voidInvoice(tx: Tx, invoiceId: string, reason: string, by: string | null): Promise<void> {
  const [i] = await tx<{ id: string; status: string; subject_type: Subject; subject_id: string; total: string; currency: "PKR" | "USD"; live: boolean; number: string; bill_to: Doc }[]>`
    select id::text, status, subject_type::text, subject_id::text, total::text, currency, live, number, bill_to
      from billing.invoices where id = ${invoiceId} and kind = 'invoice' for update`;
  if (!i) throw refused("invoice_not_found");
  if (i.status !== "issued") throw refused("only_an_unpaid_invoice_can_be_voided_refund");
  await tx`update billing.invoices set status = 'void', voided_at = now(), void_reason = ${reason.trim()} where id = ${i.id}`;
  const total = -Number(i.total);
  await issue(tx, {
    type: i.subject_type,
    id: i.subject_id,
    kind: "credit_note",
    purpose: "refund",
    quote: { lines: [{ description: `Cancels invoice ${i.number}`, quantity: 1, unit_amount: total, amount: total }], subtotal: total, tax_lines: [], tax_total: 0, total, currency: i.currency, draft_reasons: [] },
    live: i.live,
    status: "issued",
    credits: i.id,
    by,
    billTo: i.bill_to,
  });
  await tx`update billing.checkout_sessions set status = 'cancelled', completed_at = now() where invoice_id = ${i.id} and status = 'open'`;
}
