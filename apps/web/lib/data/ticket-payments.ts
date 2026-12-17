import "server-only";

import { billing } from "@/lib/services/billing";

export interface HostPayoutAccountView {
  id: string;
  host_type: "user" | "society" | "org";
  host_id: string;
  method: "bank" | "jazzcash" | "easypaisa" | "raast";
  bank_name: string | null;
  account_title: string;
  account_last4: string;
  provider_ref: string;
  status: "proposed" | "verified" | "rejected" | "paused";
  proposed_by: string | null;
  confirmed_by: string | null;
  verified_at: string | null;
  paused_reason: string | null;
}

export interface TicketCheckoutView {
  id: string;
  registration_id: string;
  event_id: string;
  host_type: string;
  host_id: string;
  ticket_price_pkr: number;
  skilient_fee_pkr: number;
  gateway_fee_pkr: number;
  total_buyer_pkr: number;
  net_host_pkr: number;
  fee_bearer: "buyer" | "host";
  first_paid_event: boolean;
  gateway: string;
  payment_method: string | null;
  status: string;
  expires_at: string;
  paid_at: string | null;
}

export interface EventPayoutStatementView {
  event_id: string;
  sold_count: number;
  gross_pkr: number;
  skilient_fee_pkr: number;
  gateway_fee_pkr: number;
  refunded_pkr: number;
  held_pkr: number;
  paid_out_pkr: number;
  net_payable_pkr: number;
  batches: Array<{
    id: string;
    kind: string;
    gross_pkr: number;
    fee_pkr: number;
    refund_pkr: number;
    net_pkr: number;
    status: string;
    release_after: string;
    first_payout: boolean;
  }>;
  ledger: Array<{
    id: string;
    kind: string;
    amount_pkr: number;
    note: string | null;
    created_at: string;
  }>;
}

export interface OpsTicketPayoutsView {
  batches: Array<{
    id: string;
    host_type: string;
    host_id: string;
    event_id: string;
    kind: string;
    gross_pkr: number;
    fee_pkr: number;
    refund_pkr: number;
    net_pkr: number;
    status: string;
    release_after: string;
    first_payout: boolean;
    pause_reason: string | null;
  }>;
  accounts: HostPayoutAccountView[];
}

export async function getHostPayoutAccount(
  hostType: "user" | "society" | "org",
  hostId: string,
): Promise<{ account: HostPayoutAccountView | null; ready: boolean }> {
  const r = await (await billing()).hostPayoutAccount({ hostType, hostId });
  const parsed = r.json ? (JSON.parse(r.json) as HostPayoutAccountView | null) : null;
  return { account: parsed, ready: r.ready };
}

export async function getTicketCheckoutSession(checkoutId: string): Promise<TicketCheckoutView | null> {
  if (!/^[0-9a-f-]{36}$/.test(checkoutId)) return null;
  const r = await (await billing()).ticketCheckoutSession({ checkoutId }).catch(() => null);
  return r?.json ? (JSON.parse(r.json) as TicketCheckoutView) : null;
}

export async function getEventPayoutStatement(
  eventId: string,
  hostType: "user" | "society" | "org",
  hostId: string,
): Promise<EventPayoutStatementView | null> {
  const r = await (await billing()).eventPayoutStatement({ eventId, hostType, hostId }).catch(() => null);
  return r?.json ? (JSON.parse(r.json) as EventPayoutStatementView) : null;
}

export async function getOpsTicketPayouts(status = "all"): Promise<OpsTicketPayoutsView> {
  const r = await (await billing()).opsTicketPayouts({ status });
  return r.json ? (JSON.parse(r.json) as OpsTicketPayoutsView) : { batches: [], accounts: [] };
}
