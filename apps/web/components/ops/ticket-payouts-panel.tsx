"use client";

import { useRouter } from "next/navigation";
import { useState, useTransition } from "react";
import { Badge, Button, FieldError, Input, useOptionalToast } from "@/components/ui";
import { opsDecideTicketPayout } from "@/lib/actions/ticket-payments";
import type { OpsTicketPayoutsView } from "@/lib/data/ticket-payments";
import { pkr } from "@/lib/societies/constants";

export function OpsTicketPayoutsPanel({ data }: { data: OpsTicketPayoutsView }) {
  const router = useRouter();
  const toast = useOptionalToast();
  const [reason, setReason] = useState("");
  const [error, setError] = useState<string | null>(null);
  const [pending, startTransition] = useTransition();

  const act = (action: "approve_batch" | "release_batch" | "pause_host" | "resume_host", opts: { batchId?: string; hostType?: string; hostId?: string }) => {
    setError(null);
    const trimmed = reason.trim();
    if (trimmed.length < 3) {
      setError("Enter an audit reason (at least 3 characters) before taking action.");
      return;
    }
    startTransition(async () => {
      const res = await opsDecideTicketPayout({ action, ...opts, reason: trimmed });
      if (res.ok) {
        toast({ title: "Payout decision recorded and audited.", tone: "success" });
        setReason("");
        router.refresh();
      } else {
        setError(res.message);
      }
    });
  };

  return (
    <section className="flex flex-col gap-5" data-testid="ops-ticket-payouts">
      <div className="flex flex-col gap-2">
        <label className="flex flex-col gap-1 text-body-sm font-semibold">
          Audit reason (required for every staff payout action)
          <Input value={reason} onChange={(e) => setReason(e.target.value)} placeholder="e.g. Verified first payout for host" />
        </label>
        {error ? <FieldError>{error}</FieldError> : null}
      </div>

      <div className="flex flex-col gap-2">
        <h3 className="text-h4">Payout batches ({data.batches.length})</h3>
        {data.batches.length === 0 ? (
          <p className="text-body-sm text-text-secondary">No ticket payout batches waiting.</p>
        ) : (
          <ul className="divide-y divide-border-muted rounded-md border border-border-default">
            {data.batches.map((b) => (
              <li key={b.id} className="flex flex-wrap items-center justify-between gap-3 p-3 text-body-sm">
                <div className="flex flex-col gap-0.5">
                  <span className="font-semibold">
                    {b.host_type} · {b.kind === "early_80" ? "80% Early" : "Final"} · Net {pkr(b.net_pkr)}
                  </span>
                  <span className="text-caption text-text-secondary">
                    Event {b.event_id.slice(0, 8)} · Release after {b.release_after.slice(0, 10)}
                    {b.first_payout ? " · First payout review" : ""}
                  </span>
                </div>
                <div className="flex flex-wrap items-center gap-2">
                  <Badge tone={b.status === "paid" ? "success" : b.status === "paused" ? "error" : "info"}>{b.status}</Badge>
                  {b.status === "pending_review" ? (
                    <Button type="button" size="sm" loading={pending} onClick={() => act("approve_batch", { batchId: b.id })}>
                      Approve
                    </Button>
                  ) : null}
                  {b.status === "approved" || b.status === "held" ? (
                    <Button type="button" size="sm" variant="secondary" loading={pending} onClick={() => act("release_batch", { batchId: b.id })}>
                      Release
                    </Button>
                  ) : null}
                  <Button
                    type="button"
                    size="sm"
                    variant="ghost"
                    loading={pending}
                    onClick={() => act(b.status === "paused" ? "resume_host" : "pause_host", { hostType: b.host_type, hostId: b.host_id })}
                  >
                    {b.status === "paused" ? "Resume host" : "Pause host"}
                  </Button>
                </div>
              </li>
            ))}
          </ul>
        )}
      </div>
    </section>
  );
}
