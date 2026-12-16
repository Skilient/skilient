import type { Metadata, Route } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { Badge, buttonClass } from "@/components/ui";
import { getTicketCheckoutSession } from "@/lib/data/ticket-payments";
import { pkr } from "@/lib/societies/constants";

export const metadata: Metadata = { title: "Ticket payment status" };
export const dynamic = "force-dynamic";

export default async function TicketReturnPage({ params }: PageProps<"/billing/ticket-return/[id]">) {
  const { id } = await params;
  const checkout = await getTicketCheckoutSession(id);
  if (!checkout) notFound();
  const paid = checkout.status === "paid";
  return (
    <main className="mx-auto flex w-full max-w-prose flex-col gap-5 px-[var(--page-gutter)] py-8" data-testid="ticket-return">
      <section className="neu-card flex flex-col gap-4 p-6">
        <div className="flex items-center justify-between gap-2">
          <h1 className="font-display text-h2">{paid ? "Ticket confirmed" : "Payment not completed"}</h1>
          <Badge tone={paid ? "success" : "warning"}>{checkout.status}</Badge>
        </div>
        <p className="text-body-sm text-text-secondary">
          {paid
            ? `Paid ${pkr(checkout.total_buyer_pkr)}${checkout.payment_method ? ` via ${checkout.payment_method}` : ""}. Your signed ticket QR is ready.`
            : "No charge was recorded. You can retry checkout while your hold is still active."}
        </p>
        <div className="flex flex-wrap gap-3">
          <Link href={`/events/${checkout.event_id}/ticket` as Route} className={buttonClass("primary", "md")}>
            View ticket
          </Link>
          <Link href={`/events/${checkout.event_id}` as Route} className={buttonClass("secondary", "md")}>
            Back to event
          </Link>
        </div>
      </section>
    </main>
  );
}
