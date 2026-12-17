"use client";

import { DownloadSimple } from "@phosphor-icons/react";
import { Badge, Button, StatTile } from "@/components/ui";
import type { EventPayoutStatementView } from "@/lib/data/ticket-payments";
import { pkr } from "@/lib/societies/constants";

function csvCell(v: string | number | null | undefined): string {
  const s = String(v ?? "");
  const safe = /^[=+\-@\t\r]/.test(s) ? `'${s}` : s;
  return `"${safe.replace(/"/g, '""')}"`;
}

export function PayoutStatement({ statement, eventTitle }: { statement: EventPayoutStatementView; eventTitle: string }) {
  const downloadCsv = () => {
    const header = ["Date", "Kind", "Amount (PKR)", "Note"];
    const rows = statement.ledger.map((l) => [l.created_at, l.kind, l.amount_pkr, l.note ?? ""]);
    const csv = [header, ...rows].map((row) => row.map(csvCell).join(",")).join("\n");
    const blob = new Blob([csv], { type: "text/csv;charset=utf-8" });
    const url = URL.createObjectURL(blob);
    const a = document.createElement("a");
    a.href = url;
    a.download = `payout-statement-${statement.event_id.slice(0, 8)}.csv`;
    a.click();
    URL.revokeObjectURL(url);
  };

  return (
    <section className="neu-card flex flex-col gap-4 p-5" aria-labelledby="payout-statement-h" data-testid="payout-statement">
      <div className="flex flex-wrap items-center justify-between gap-2">
        <div>
          <h3 id="payout-statement-h" className="text-h4">
            Gateway payout statement
          </h3>
          <p className="text-body-sm text-text-secondary">
            Ticket sales, fees, refunds and payout batches for {eventTitle}.
          </p>
        </div>
        <Button type="button" variant="secondary" size="sm" onClick={downloadCsv}>
          <DownloadSimple aria-hidden weight="bold" className="size-4" />
          Download CSV
        </Button>
      </div>

      <div className="grid grid-cols-2 gap-3 sm:grid-cols-4">
        <StatTile label="Tickets sold" value={String(statement.sold_count)} />
        <StatTile label="Gross sales" value={pkr(statement.gross_pkr)} />
        <StatTile label="Fees & refunds" value={pkr(statement.skilient_fee_pkr + statement.gateway_fee_pkr + statement.refunded_pkr)} />
        <StatTile label="Net payable" value={pkr(statement.net_payable_pkr)} />
      </div>

      {statement.batches.length ? (
        <div className="flex flex-col gap-2">
          <h4 className="text-body-sm font-semibold">Payout batches</h4>
          <ul className="divide-y divide-border-muted rounded-md border border-border-default">
            {statement.batches.map((b) => (
              <li key={b.id} className="flex flex-wrap items-center justify-between gap-2 px-3 py-2 text-body-sm">
                <span>
                  <strong>{b.kind === "early_80" ? "Weekly early payout (80%)" : "Final release"}</strong> · Net {pkr(b.net_pkr)}
                  {b.first_payout ? " · First-payout staff review" : ""}
                </span>
                <Badge tone={b.status === "paid" ? "success" : b.status === "paused" ? "error" : "info"}>{b.status}</Badge>
              </li>
            ))}
          </ul>
        </div>
      ) : (
        <p className="text-body-sm text-text-secondary">No online gateway ticket sales yet.</p>
      )}
    </section>
  );
}
