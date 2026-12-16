import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { SimulatedTicketCheckout } from "@/components/events/simulated-ticket-checkout";
import { getTicketCheckoutSession } from "@/lib/data/ticket-payments";

export const metadata: Metadata = { title: "Ticket checkout" };
export const dynamic = "force-dynamic";

export default async function TicketCheckoutPage({ params }: PageProps<"/billing/ticket-checkout/[id]">) {
  const { id } = await params;
  const checkout = await getTicketCheckoutSession(id);
  if (!checkout) notFound();
  return (
    <main className="mx-auto flex w-full max-w-prose flex-col gap-6 px-[var(--page-gutter)] py-8">
      <SimulatedTicketCheckout checkout={checkout} />
    </main>
  );
}
