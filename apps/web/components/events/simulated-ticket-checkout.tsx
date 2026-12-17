"use client";

import type { Route } from "next";
import { useRouter } from "next/navigation";
import { useState, useTransition } from "react";
import { Badge, Button, FieldError } from "@/components/ui";
import { completeSimulatedTicketCheckout } from "@/lib/actions/ticket-payments";
import type { TicketCheckoutView } from "@/lib/data/ticket-payments";
import { pkr } from "@/lib/societies/constants";

const METHODS = [
  { id: "jazzcash", label: "Pay with JazzCash" },
  { id: "easypaisa", label: "Pay with Easypaisa" },
  { id: "card", label: "Pay with Card" },
  { id: "raast", label: "Pay with Raast" },
] as const;

export function SimulatedTicketCheckout({ checkout }: { checkout: TicketCheckoutView }) {
  const router = useRouter();
  const [error, setError] = useState<string | null>(null);
  const [pending, startTransition] = useTransition();

  const submit = (outcome: "paid" | "failed" | "cancelled", method: "jazzcash" | "easypaisa" | "card" | "raast") => {
    setError(null);
    startTransition(async () => {
      const res = await completeSimulatedTicketCheckout({ checkoutId: checkout.id, outcome, method });
      if (!res.ok) {
        setError(res.message);
        return;
      }
      router.push(`/billing/ticket-return/${checkout.id}` as Route);
      router.refresh();
    });
  };

  return (
    <section className="neu-card flex flex-col gap-5 p-6" data-testid="simulated-ticket-checkout">
      <div className="flex flex-wrap items-center justify-between gap-2">
        <h1 className="font-display text-h2">Ticket checkout</h1>
        <Badge tone="info">Simulated gateway</Badge>
      </div>
      <p className="text-body-sm text-text-secondary">
        Your seat is held for 15 minutes. No real money is charged while the simulated payment gateway is active.
      </p>

      <dl className="neu-well grid grid-cols-2 gap-y-2 p-4 text-body-sm">
        <dt className="text-text-secondary">Ticket price</dt>
        <dd className="text-right font-mono">{pkr(checkout.ticket_price_pkr)}</dd>
        <dt className="text-text-secondary">Skilient fee{checkout.first_paid_event ? " (First event free)" : ""}</dt>
        <dd className="text-right font-mono">{checkout.fee_bearer === "buyer" ? pkr(checkout.skilient_fee_pkr) : "Absorbed by host"}</dd>
        <dt className="border-t border-border-muted pt-2 font-semibold">Total to pay</dt>
        <dd className="border-t border-border-muted pt-2 text-right font-mono font-semibold">{pkr(checkout.total_buyer_pkr)}</dd>
      </dl>

      {error ? <FieldError>{error}</FieldError> : null}

      <div className="grid gap-2 sm:grid-cols-2">
        {METHODS.map((m) => (
          <Button key={m.id} type="button" loading={pending} onClick={() => submit("paid", m.id)} data-testid={`sim-pay-${m.id}`}>
            {m.label}
          </Button>
        ))}
      </div>

      <div className="flex flex-wrap gap-2 border-t border-border-muted pt-4">
        <Button type="button" variant="secondary" size="sm" loading={pending} onClick={() => submit("failed", "card")}>
          Simulate payment failure
        </Button>
        <Button type="button" variant="ghost" size="sm" loading={pending} onClick={() => submit("cancelled", "card")}>
          Cancel checkout
        </Button>
      </div>
    </section>
  );
}
