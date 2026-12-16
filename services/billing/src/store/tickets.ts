import { uuidv7, type NewEvent } from "@skilient/platform";
import {
  computePayoutSchedule,
  computeRefund,
  parseTicketFeeConfig,
  quoteTicketCheckout,
  type CancelledBy,
  type FeeBearer,
  type HostType,
  type PayoutMethod,
  type TicketFeeConfig,
} from "../domain/tickets";
import { refused } from "../refusals";
import { audit, now, publish, stamp, type Db, type Doc, type Tx } from "./db";

/**
 * Paid event tickets store (December 2026 rework, part 3b):
 * - Host payout accounts (provider ref + last 4 digits; two-officer confirmation for societies)
 * - Ticket checkouts (15-min hold, idempotent on registration_id, fee config from billing.config)
 * - Append-only balanced ticket ledger entries
 * - Payout batches (verified early 80% + final release + hold days; first-payout manual review)
 * - Staff payout queue and audited decisions
 */

interface PayoutAccountRow {
  id: string;
  host_type: HostType;
  host_id: string;
  method: PayoutMethod;
  bank_name: string | null;
  account_title: string;
  account_last4: string;
  provider_ref: string;
  status: "proposed" | "verified" | "rejected" | "paused";
  proposed_by: string | null;
  confirmed_by: string | null;
  verified_at: Date | null;
  paused_reason: string | null;
  created_at: Date;
  updated_at: Date;
}

interface TicketCheckoutRow {
  id: string;
  registration_id: string;
  event_id: string;
  host_type: HostType;
  host_id: string;
  host_verified: boolean;
  buyer_user_id: string | null;
  buyer_email_hash: string | null;
  ticket_price_pkr: number;
  skilient_fee_pkr: number;
  gateway_fee_pkr: number;
  total_buyer_pkr: number;
  net_host_pkr: number;
  fee_bearer: FeeBearer;
  first_paid_event: boolean;
  gateway: string;
  payment_method: string | null;
  live: boolean;
  status: "pending" | "paid" | "failed" | "cancelled" | "refunded" | "expired";
  expires_at: Date;
  event_ends_at: Date;
  paid_at: Date | null;
  refunded_at: Date | null;
  refund_pkr: number;
  refund_cancelled_by: CancelledBy | null;
  created_at: Date;
  updated_at: Date;
}

interface PayoutBatchRow {
  id: string;
  host_type: HostType;
  host_id: string;
  event_id: string;
  kind: "early_80" | "final_release";
  gross_pkr: number;
  fee_pkr: number;
  refund_pkr: number;
  net_pkr: number;
  status: "held" | "pending_review" | "approved" | "paid" | "paused";
  release_after: Date;
  first_payout: boolean;
  reviewed_by: string | null;
  reviewed_at: Date | null;
  paid_at: Date | null;
  pause_reason: string | null;
  created_at: Date;
  updated_at: Date;
}

interface LedgerRow {
  id: string;
  event_id: string;
  checkout_id: string | null;
  host_type: HostType;
  host_id: string;
  kind: string;
  amount_pkr: number;
  note: string | null;
  created_at: Date;
}

const formatAccount = (a: PayoutAccountRow): Doc => ({
  id: a.id,
  host_type: a.host_type,
  host_id: a.host_id,
  method: a.method,
  bank_name: a.bank_name,
  account_title: a.account_title,
  account_last4: a.account_last4,
  provider_ref: a.provider_ref,
  status: a.status,
  proposed_by: a.proposed_by,
  confirmed_by: a.confirmed_by,
  verified_at: stamp(a.verified_at),
  paused_reason: a.paused_reason,
  created_at: stamp(a.created_at),
  updated_at: stamp(a.updated_at),
});

const formatBatch = (b: PayoutBatchRow): Doc => ({
  id: b.id,
  host_type: b.host_type,
  host_id: b.host_id,
  event_id: b.event_id,
  kind: b.kind,
  gross_pkr: b.gross_pkr,
  fee_pkr: b.fee_pkr,
  refund_pkr: b.refund_pkr,
  net_pkr: b.net_pkr,
  status: b.status,
  release_after: stamp(b.release_after),
  first_payout: b.first_payout,
  reviewed_by: b.reviewed_by,
  reviewed_at: stamp(b.reviewed_at),
  paid_at: stamp(b.paid_at),
  pause_reason: b.pause_reason,
  created_at: stamp(b.created_at),
  updated_at: stamp(b.updated_at),
});

const formatLedger = (l: LedgerRow): Doc => ({
  id: l.id,
  event_id: l.event_id,
  checkout_id: l.checkout_id,
  host_type: l.host_type,
  host_id: l.host_id,
  kind: l.kind,
  amount_pkr: l.amount_pkr,
  note: l.note,
  created_at: stamp(l.created_at),
});

/** Loads events.ticket_fee from billing.config, falling back to safe defaults. */
export async function ticketFeeConfig(db: Db): Promise<TicketFeeConfig> {
  const [r] = await db<{ value: unknown }[]>`select value from billing.config where key = 'events.ticket_fee'`;
  return parseTicketFeeConfig(r?.value);
}

// ---------------------------------------------------------------------------------------------------------------
// Host payout accounts
// ---------------------------------------------------------------------------------------------------------------

export async function saveHostPayoutAccount(
  tx: Tx,
  callerId: string,
  p: {
    hostType: HostType;
    hostId: string;
    method: PayoutMethod;
    bankName: string | null;
    accountTitle: string;
    accountLast4: string;
    providerRef: string;
    immediateVerify: boolean;
  },
): Promise<{ accountId: string; status: "proposed" | "verified" }> {
  const [paused] = await tx`
    select 1 from billing.host_payout_accounts
     where host_type = ${p.hostType} and host_id = ${p.hostId} and status = 'paused'
     limit 1`;
  if (paused) throw refused("payout_account_paused");

  const status: "proposed" | "verified" = p.hostType === "society" ? "proposed" : p.immediateVerify ? "verified" : "proposed";
  if (status === "verified") {
    await tx`
      update billing.host_payout_accounts
         set status = 'rejected', updated_at = now()
       where host_type = ${p.hostType} and host_id = ${p.hostId} and status in ('verified', 'proposed')`;
  }

  const accountId = uuidv7();
  await tx`
    insert into billing.host_payout_accounts (
      id, host_type, host_id, method, bank_name, account_title, account_last4, provider_ref,
      status, proposed_by, confirmed_by, verified_at
    ) values (
      ${accountId}, ${p.hostType}, ${p.hostId}, ${p.method}, ${p.bankName}, ${p.accountTitle}, ${p.accountLast4}, ${p.providerRef},
      ${status}, ${callerId}, ${status === "verified" ? callerId : null}, ${status === "verified" ? tx`now()` : null}
    )`;

  return { accountId, status };
}

export async function confirmHostPayoutAccount(tx: Tx, callerId: string, accountId: string, accept: boolean): Promise<void> {
  const [row] = await tx<PayoutAccountRow[]>`
    select id::text, host_type, host_id::text, method, bank_name, account_title, account_last4, provider_ref,
           status, proposed_by::text, confirmed_by::text, verified_at, paused_reason, created_at, updated_at
      from billing.host_payout_accounts
     where id = ${accountId}
       for update`;
  if (!row || row.status !== "proposed") throw refused("payout_account_not_found");

  const [paused] = await tx`
    select 1 from billing.host_payout_accounts
     where host_type = ${row.host_type} and host_id = ${row.host_id} and status = 'paused'
     limit 1`;
  if (paused) throw refused("payout_account_paused");

  if (row.proposed_by === callerId) throw refused("second_officer_required");

  if (accept) {
    await tx`
      update billing.host_payout_accounts
         set status = 'rejected', updated_at = now()
       where host_type = ${row.host_type} and host_id = ${row.host_id} and status = 'verified' and id <> ${accountId}`;
    await tx`
      update billing.host_payout_accounts
         set status = 'verified', confirmed_by = ${callerId}, verified_at = now(), updated_at = now()
       where id = ${accountId}`;
  } else {
    await tx`
      update billing.host_payout_accounts
         set status = 'rejected', confirmed_by = ${callerId}, updated_at = now()
       where id = ${accountId}`;
  }
}

export async function hostPayoutAccount(db: Db, hostType: HostType, hostId: string): Promise<{ doc: Doc; ready: boolean }> {
  const rows = await db<PayoutAccountRow[]>`
    select id::text, host_type, host_id::text, method, bank_name, account_title, account_last4, provider_ref,
           status, proposed_by::text, confirmed_by::text, verified_at, paused_reason, created_at, updated_at
      from billing.host_payout_accounts
     where host_type = ${hostType} and host_id = ${hostId}
     order by created_at desc
     limit 10`;

  const paused = rows.find((r) => r.status === "paused") ?? null;
  const verified = rows.find((r) => r.status === "verified") ?? null;
  const pending = rows.find((r) => r.status === "proposed") ?? null;
  const active = paused ?? verified ?? pending ?? rows[0] ?? null;
  const ready = Boolean(verified && !paused);

  return {
    doc: {
      account: active ? formatAccount(active) : null,
      pending: pending && pending.id !== active?.id ? formatAccount(pending) : null,
      ready,
    },
    ready,
  };
}

// ---------------------------------------------------------------------------------------------------------------
// Ticket checkouts
// ---------------------------------------------------------------------------------------------------------------

export async function createTicketCheckout(
  tx: Tx,
  p: {
    registrationId: string;
    eventId: string;
    hostType: HostType;
    hostId: string;
    hostVerified: boolean;
    buyerUserId: string | null;
    buyerEmailHash: string | null;
    pricePkr: number;
    feeBearer: FeeBearer;
    eventEndsAt: Date;
    origin: string;
  },
): Promise<{
  checkoutId: string;
  redirectUrl: string;
  totalPkr: number;
  skilientFeePkr: number;
  gatewayFeePkr: number;
  netHostPkr: number;
  expiresAt: string;
}> {
  const [paused] = await tx`
    select 1 from billing.host_payout_accounts
     where host_type = ${p.hostType} and host_id = ${p.hostId} and status = 'paused'
     limit 1`;
  if (paused) throw refused("payout_account_paused");

  const cfg = await ticketFeeConfig(tx);

  // Q42: 0% Skilient fee on a host's first paid event (no earlier paid checkout on a different event).
  const [earlier] = await tx`
    select 1 from billing.ticket_checkouts
     where host_type = ${p.hostType} and host_id = ${p.hostId}
       and event_id <> ${p.eventId}
       and status in ('paid', 'refunded')
     limit 1`;
  const firstPaidEvent = !earlier;

  const quote = quoteTicketCheckout({
    pricePkr: p.pricePkr,
    feeBearer: p.feeBearer,
    firstPaidEvent,
    config: cfg,
  });

  const [existing] = await tx<TicketCheckoutRow[]>`
    select id::text, registration_id::text, event_id::text, host_type, host_id::text, host_verified,
           buyer_user_id::text, buyer_email_hash, ticket_price_pkr, skilient_fee_pkr, gateway_fee_pkr,
           total_buyer_pkr, net_host_pkr, fee_bearer, first_paid_event, gateway, payment_method, live,
           status, expires_at, event_ends_at, paid_at, refunded_at, refund_pkr, refund_cancelled_by,
           created_at, updated_at
      from billing.ticket_checkouts
     where registration_id = ${p.registrationId}
       for update`;

  const baseOrigin = p.origin.replace(/\/+$/, "");

  if (existing && (existing.status === "paid" || existing.status === "refunded")) {
    return {
      checkoutId: existing.id,
      redirectUrl: `${baseOrigin}/billing/ticket-checkout/${existing.id}`,
      totalPkr: existing.total_buyer_pkr,
      skilientFeePkr: existing.skilient_fee_pkr,
      gatewayFeePkr: existing.gateway_fee_pkr,
      netHostPkr: existing.net_host_pkr,
      expiresAt: existing.expires_at.toISOString(),
    };
  }

  let checkoutId: string;
  let expiresAt: Date;

  if (existing) {
    const [updated] = await tx<{ id: string; expires_at: Date }[]>`
      update billing.ticket_checkouts
         set event_id = ${p.eventId},
             host_type = ${p.hostType},
             host_id = ${p.hostId},
             host_verified = ${p.hostVerified},
             buyer_user_id = ${p.buyerUserId},
             buyer_email_hash = ${p.buyerEmailHash},
             ticket_price_pkr = ${quote.ticketPricePkr},
             skilient_fee_pkr = ${quote.skilientFeePkr},
             gateway_fee_pkr = ${quote.gatewayFeePkr},
             total_buyer_pkr = ${quote.totalBuyerPkr},
             net_host_pkr = ${quote.netHostPkr},
             fee_bearer = ${quote.feeBearer},
             first_paid_event = ${quote.firstPaidEvent},
             status = 'pending',
             expires_at = now() + interval '15 minutes',
             event_ends_at = ${p.eventEndsAt},
             updated_at = now()
       where id = ${existing.id}
       returning id::text, expires_at`;
    checkoutId = updated!.id;
    expiresAt = updated!.expires_at;
  } else {
    const newId = uuidv7();
    const [inserted] = await tx<{ id: string; expires_at: Date }[]>`
      insert into billing.ticket_checkouts (
        id, registration_id, event_id, host_type, host_id, host_verified,
        buyer_user_id, buyer_email_hash, ticket_price_pkr, skilient_fee_pkr, gateway_fee_pkr,
        total_buyer_pkr, net_host_pkr, fee_bearer, first_paid_event, gateway, live,
        status, expires_at, event_ends_at
      ) values (
        ${newId}, ${p.registrationId}, ${p.eventId}, ${p.hostType}, ${p.hostId}, ${p.hostVerified},
        ${p.buyerUserId}, ${p.buyerEmailHash}, ${quote.ticketPricePkr}, ${quote.skilientFeePkr}, ${quote.gatewayFeePkr},
        ${quote.totalBuyerPkr}, ${quote.netHostPkr}, ${quote.feeBearer}, ${quote.firstPaidEvent}, 'simulated', false,
        'pending', now() + interval '15 minutes', ${p.eventEndsAt}
      )
      returning id::text, expires_at`;
    checkoutId = inserted!.id;
    expiresAt = inserted!.expires_at;
  }

  return {
    checkoutId,
    redirectUrl: `${baseOrigin}/billing/ticket-checkout/${checkoutId}`,
    totalPkr: quote.totalBuyerPkr,
    skilientFeePkr: quote.skilientFeePkr,
    gatewayFeePkr: quote.gatewayFeePkr,
    netHostPkr: quote.netHostPkr,
    expiresAt: expiresAt.toISOString(),
  };
}

export async function ticketCheckoutSession(db: Db, checkoutId: string, callerUserId: string | null, isAccountsStaff: boolean): Promise<Doc> {
  const [row] = await db<TicketCheckoutRow[]>`
    select id::text, registration_id::text, event_id::text, host_type, host_id::text, host_verified,
           buyer_user_id::text, buyer_email_hash, ticket_price_pkr, skilient_fee_pkr, gateway_fee_pkr,
           total_buyer_pkr, net_host_pkr, fee_bearer, first_paid_event, gateway, payment_method, live,
           status, expires_at, event_ends_at, paid_at, refunded_at, refund_pkr, refund_cancelled_by,
           created_at, updated_at
      from billing.ticket_checkouts
     where id = ${checkoutId}`;
  if (!row) throw refused("checkout_not_found");
  if (row.buyer_user_id && callerUserId !== row.buyer_user_id && !isAccountsStaff) throw refused("checkout_not_found");

  const currentNow = await now(db);
  const status = row.status === "pending" && row.expires_at.getTime() <= currentNow.getTime() ? "expired" : row.status;

  return {
    id: row.id,
    registration_id: row.registration_id,
    event_id: row.event_id,
    host_type: row.host_type,
    host_id: row.host_id,
    ticket_price_pkr: row.ticket_price_pkr,
    skilient_fee_pkr: row.skilient_fee_pkr,
    gateway_fee_pkr: row.gateway_fee_pkr,
    total_buyer_pkr: row.total_buyer_pkr,
    net_host_pkr: row.net_host_pkr,
    fee_bearer: row.fee_bearer,
    first_paid_event: row.first_paid_event,
    gateway: row.gateway,
    payment_method: row.payment_method,
    live: row.live,
    status,
    expires_at: stamp(row.expires_at),
    event_ends_at: stamp(row.event_ends_at),
    paid_at: stamp(row.paid_at),
    refunded_at: stamp(row.refunded_at),
    refund_pkr: row.refund_pkr,
    refund_cancelled_by: row.refund_cancelled_by,
  };
}

export async function completeSimulatedTicketCheckout(
  tx: Tx,
  p: {
    checkoutId: string;
    outcome: "paid" | "failed" | "cancelled";
    method: string | null;
    callerUserId: string | null;
    isAccountsStaff: boolean;
  },
): Promise<{ status: string }> {
  const [row] = await tx<TicketCheckoutRow[]>`
    select id::text, registration_id::text, event_id::text, host_type, host_id::text, host_verified,
           buyer_user_id::text, buyer_email_hash, ticket_price_pkr, skilient_fee_pkr, gateway_fee_pkr,
           total_buyer_pkr, net_host_pkr, fee_bearer, first_paid_event, gateway, payment_method, live,
           status, expires_at, event_ends_at, paid_at, refunded_at, refund_pkr, refund_cancelled_by,
           created_at, updated_at
      from billing.ticket_checkouts
     where id = ${p.checkoutId}
       for update`;
  if (!row) throw refused("checkout_not_found");
  if (row.buyer_user_id && p.callerUserId !== row.buyer_user_id && !p.isAccountsStaff) throw refused("checkout_not_found");

  // Idempotent on already completed/refunded/closed checkouts.
  if (row.status === "paid" || row.status === "refunded") return { status: row.status };
  if (row.status !== "pending") return { status: row.status };

  const currentNow = await now(tx);
  if (row.expires_at.getTime() <= currentNow.getTime()) {
    await tx`update billing.ticket_checkouts set status = 'expired', updated_at = now() where id = ${row.id}`;
    return { status: "expired" };
  }

  if (p.outcome !== "paid") {
    await tx`
      update billing.ticket_checkouts
         set status = ${p.outcome}, payment_method = ${p.method}, updated_at = now()
       where id = ${row.id}`;
    return { status: p.outcome };
  }

  const paymentMethod = p.method || "card";
  await tx`
    update billing.ticket_checkouts
       set status = 'paid', paid_at = now(), payment_method = ${paymentMethod}, updated_at = now()
     where id = ${row.id}`;

  // Append balanced double-entry ledger entries (sum = 0).
  const ledgerRows = [
    { id: uuidv7(), kind: "buyer_paid", amount_pkr: row.total_buyer_pkr, note: `simulated:${paymentMethod}` },
    { id: uuidv7(), kind: "skilient_fee", amount_pkr: row.skilient_fee_pkr ? -row.skilient_fee_pkr : 0, note: row.first_paid_event ? "first_paid_event_waived" : null },
    { id: uuidv7(), kind: "gateway_fee", amount_pkr: row.gateway_fee_pkr ? -row.gateway_fee_pkr : 0, note: `simulated:${paymentMethod}` },
    { id: uuidv7(), kind: "payable_host", amount_pkr: row.net_host_pkr ? -row.net_host_pkr : 0, note: null },
  ];
  await tx`
    insert into billing.ticket_ledger_entries (id, event_id, checkout_id, host_type, host_id, kind, amount_pkr, note)
    select * from unnest(
      ${ledgerRows.map((l) => l.id)}::uuid[],
      ${ledgerRows.map(() => row.event_id)}::uuid[],
      ${ledgerRows.map(() => row.id)}::uuid[],
      ${ledgerRows.map(() => row.host_type)}::text[],
      ${ledgerRows.map(() => row.host_id)}::uuid[],
      ${ledgerRows.map((l) => l.kind)}::text[],
      ${ledgerRows.map((l) => l.amount_pkr)}::integer[],
      ${ledgerRows.map((l) => l.note)}::text[]
    )`;

  // Compute payout schedule and upsert open payout batches for this event.
  const cfg = await ticketFeeConfig(tx);
  const [hadPaidBatch] = await tx`
    select 1 from billing.payout_batches
     where host_type = ${row.host_type} and host_id = ${row.host_id} and status = 'paid'
     limit 1`;
  const [pausedAccount] = await tx`
    select 1 from billing.host_payout_accounts
     where host_type = ${row.host_type} and host_id = ${row.host_id} and status = 'paused'
     limit 1`;
  const [monthlyTotal] = await tx<{ total: number }[]>`
    select coalesce(sum(net_pkr), 0)::int as total
      from billing.payout_batches
     where host_type = ${row.host_type} and host_id = ${row.host_id}
       and created_at >= date_trunc('month', now())`;

  const isFirstPayout = !hadPaidBatch;
  const overMonthlyCap = (monthlyTotal?.total ?? 0) + row.net_host_pkr > cfg.monthly_payout_cap_pkr;
  const slices = computePayoutSchedule({
    netHostPkr: row.net_host_pkr,
    hostVerified: row.host_verified,
    eventEndsAt: row.event_ends_at,
    config: cfg,
    isFirstPayout,
    now: currentNow,
  });

  const totalFees = row.skilient_fee_pkr + row.gateway_fee_pkr;
  let remGross = row.ticket_price_pkr;
  let remFee = totalFees;

  for (let i = 0; i < slices.length; i++) {
    const s = slices[i]!;
    const last = i === slices.length - 1;
    const share = row.net_host_pkr > 0 ? s.amountPkr / row.net_host_pkr : 1 / slices.length;
    const sliceGross = last ? remGross : Math.round(row.ticket_price_pkr * share);
    const sliceFee = last ? remFee : Math.round(totalFees * share);
    remGross -= sliceGross;
    remFee -= sliceFee;

    const batchStatus = pausedAccount ? "paused" : overMonthlyCap ? "pending_review" : s.status;

    await tx`
      insert into billing.payout_batches (
        id, host_type, host_id, event_id, kind, gross_pkr, fee_pkr, refund_pkr, net_pkr,
        status, release_after, first_payout
      ) values (
        ${uuidv7()}, ${row.host_type}, ${row.host_id}, ${row.event_id}, ${s.kind},
        ${sliceGross}, ${sliceFee}, 0, ${s.amountPkr},
        ${batchStatus}, ${s.releaseAfter}, ${s.firstPayout}
      )
      on conflict (event_id, kind) where status <> 'paid' do update set
        gross_pkr = billing.payout_batches.gross_pkr + excluded.gross_pkr,
        fee_pkr = billing.payout_batches.fee_pkr + excluded.fee_pkr,
        net_pkr = billing.payout_batches.net_pkr + excluded.net_pkr,
        status = case
          when billing.payout_batches.status = 'paused' then 'paused'
          when excluded.status = 'paused' then 'paused'
          when excluded.status = 'pending_review' then 'pending_review'
          else billing.payout_batches.status
        end,
        updated_at = now()`;
  }

  await publish(tx, [
    {
      type: "ticket.paid",
      subjects: [row.event_id, row.registration_id, ...(row.buyer_user_id ? [row.buyer_user_id] : [])],
      payload: {
        checkout_id: row.id,
        registration_id: row.registration_id,
        event_id: row.event_id,
        host_type: row.host_type,
        host_id: row.host_id,
        amount_pkr: row.total_buyer_pkr,
        fee_pkr: totalFees,
        net_host_pkr: row.net_host_pkr,
        live: row.live,
      },
    },
  ]);

  return { status: "paid" };
}

// ---------------------------------------------------------------------------------------------------------------
// Batch refunds
// ---------------------------------------------------------------------------------------------------------------

export async function refundTicketsBatch(
  tx: Tx,
  p: {
    eventId: string;
    registrationIds: readonly string[];
    cancelledBy: CancelledBy;
    reason: string;
  },
): Promise<{ refundedCount: number; totalRefundedPkr: number }> {
  const uniqueIds = [...new Set(p.registrationIds)];
  if (uniqueIds.length === 0) return { refundedCount: 0, totalRefundedPkr: 0 };

  // Lock all matching paid checkouts in a single ordered query (deadlock-safe, no per-item loops).
  const checkouts = await tx<TicketCheckoutRow[]>`
    select id::text, registration_id::text, event_id::text, host_type, host_id::text, host_verified,
           buyer_user_id::text, buyer_email_hash, ticket_price_pkr, skilient_fee_pkr, gateway_fee_pkr,
           total_buyer_pkr, net_host_pkr, fee_bearer, first_paid_event, gateway, payment_method, live,
           status, expires_at, event_ends_at, paid_at, refunded_at, refund_pkr, refund_cancelled_by,
           created_at, updated_at
      from billing.ticket_checkouts
     where event_id = ${p.eventId}
       and registration_id = any(${uniqueIds}::uuid[])
       and status = 'paid'
     order by id
       for update`;

  if (checkouts.length === 0) return { refundedCount: 0, totalRefundedPkr: 0 };

  const note = p.reason.trim() || null;
  const updatedIds: string[] = [];
  const refundAmounts: number[] = [];
  const ledgerIds: string[] = [];
  const ledgerEvents: string[] = [];
  const ledgerCheckouts: string[] = [];
  const ledgerHostTypes: string[] = [];
  const ledgerHostIds: string[] = [];
  const ledgerKinds: string[] = [];
  const ledgerAmounts: number[] = [];
  const ledgerNotes: (string | null)[] = [];
  const outEvents: NewEvent[] = [];

  let totalRefundedPkr = 0;
  let totalHostDeductPkr = 0;

  const pushLedger = (c: TicketCheckoutRow, kind: string, amountPkr: number) => {
    ledgerIds.push(uuidv7());
    ledgerEvents.push(c.event_id);
    ledgerCheckouts.push(c.id);
    ledgerHostTypes.push(c.host_type);
    ledgerHostIds.push(c.host_id);
    ledgerKinds.push(kind);
    ledgerAmounts.push(amountPkr);
    ledgerNotes.push(note);
  };

  for (const c of checkouts) {
    const r = computeRefund({
      totalBuyerPkr: c.total_buyer_pkr,
      ticketPricePkr: c.ticket_price_pkr,
      gatewayFeePkr: c.gateway_fee_pkr,
      cancelledBy: p.cancelledBy,
    });

    updatedIds.push(c.id);
    refundAmounts.push(r.refundBuyerPkr);
    totalRefundedPkr += r.refundBuyerPkr;

    // Host payable reversal: host loses the ticket's net payout; if host cancelled and buyer had paid the
    // gateway fee upfront, host also absorbs that gateway fee (Q46).
    const buyerPaidGatewayUpfront = c.fee_bearer === "buyer" && c.total_buyer_pkr > c.ticket_price_pkr + c.skilient_fee_pkr;
    const hostDeduct = c.net_host_pkr + (p.cancelledBy === "host" && buyerPaidGatewayUpfront ? r.hostGatewayFeePkr : 0);
    totalHostDeductPkr += hostDeduct;

    pushLedger(c, "refund_buyer", -r.refundBuyerPkr);
    if (p.cancelledBy === "host" && r.hostGatewayFeePkr > 0) {
      pushLedger(c, "refund_fee_host", -r.hostGatewayFeePkr);
    } else if (p.cancelledBy === "buyer" && r.buyerGatewayFeePkr > 0) {
      pushLedger(c, "refund_fee_buyer", r.buyerGatewayFeePkr);
    }

    outEvents.push({
      type: "ticket.refunded",
      subjects: [c.event_id, c.registration_id, ...(c.buyer_user_id ? [c.buyer_user_id] : [])],
      payload: {
        checkout_id: c.id,
        registration_id: c.registration_id,
        event_id: c.event_id,
        refunded_pkr: r.refundBuyerPkr,
        cancelled_by: p.cancelledBy,
      },
    });
  }

  // Batch update all refunded checkouts in ONE query.
  await tx`
    update billing.ticket_checkouts c
       set status = 'refunded',
           refunded_at = now(),
           refund_pkr = v.refund_pkr,
           refund_cancelled_by = ${p.cancelledBy},
           updated_at = now()
      from unnest(${updatedIds}::uuid[], ${refundAmounts}::integer[]) as v(id, refund_pkr)
     where c.id = v.id`;

  // Batch insert all ledger rows in ONE query.
  await tx`
    insert into billing.ticket_ledger_entries (id, event_id, checkout_id, host_type, host_id, kind, amount_pkr, note)
    select * from unnest(
      ${ledgerIds}::uuid[],
      ${ledgerEvents}::uuid[],
      ${ledgerCheckouts}::uuid[],
      ${ledgerHostTypes}::text[],
      ${ledgerHostIds}::uuid[],
      ${ledgerKinds}::text[],
      ${ledgerAmounts}::integer[],
      ${ledgerNotes}::text[]
    )`;

  // Adjust open payout batches for this event (deduct from final_release first, then early_80).
  const openBatches = await tx<PayoutBatchRow[]>`
    select id::text, host_type, host_id::text, event_id::text, kind, gross_pkr, fee_pkr, refund_pkr, net_pkr,
           status, release_after, first_payout, reviewed_by::text, reviewed_at, paid_at, pause_reason,
           created_at, updated_at
      from billing.payout_batches
     where event_id = ${p.eventId} and status <> 'paid'
     order by case kind when 'final_release' then 0 else 1 end, created_at
       for update`;

  let remainingDeduct = totalHostDeductPkr;
  let remainingRefundRecord = totalRefundedPkr;
  for (let i = 0; i < openBatches.length && (remainingDeduct > 0 || remainingRefundRecord > 0); i++) {
    const b = openBatches[i]!;
    const isLast = i === openBatches.length - 1;
    const deductFromNet = Math.min(b.net_pkr, remainingDeduct);
    const refundRecorded = isLast ? remainingRefundRecord : Math.min(deductFromNet, remainingRefundRecord);
    remainingDeduct -= deductFromNet;
    remainingRefundRecord -= refundRecorded;

    await tx`
      update billing.payout_batches
         set refund_pkr = refund_pkr + ${refundRecorded},
             net_pkr = greatest(0, net_pkr - ${deductFromNet}),
             updated_at = now()
       where id = ${b.id}`;
  }

  await publish(tx, outEvents);

  return { refundedCount: checkouts.length, totalRefundedPkr };
}

// ---------------------------------------------------------------------------------------------------------------
// Event payout statement & ops queue
// ---------------------------------------------------------------------------------------------------------------

export async function eventPayoutStatement(db: Db, eventId: string, hostType: HostType, hostId: string): Promise<Doc> {
  const [agg] = await db<{
    sold_count: number;
    refunded_count: number;
    gross_pkr: number;
    skilient_fee_pkr: number;
    gateway_fee_pkr: number;
    refunded_pkr: number;
    net_payable_pkr: number;
  }[]>`
    select count(*) filter (where status = 'paid')::int as sold_count,
           count(*) filter (where status = 'refunded')::int as refunded_count,
           coalesce(sum(total_buyer_pkr) filter (where status in ('paid', 'refunded')), 0)::int as gross_pkr,
           coalesce(sum(skilient_fee_pkr) filter (where status in ('paid', 'refunded')), 0)::int as skilient_fee_pkr,
           coalesce(sum(gateway_fee_pkr) filter (where status in ('paid', 'refunded')), 0)::int as gateway_fee_pkr,
           coalesce(sum(refund_pkr) filter (where status = 'refunded'), 0)::int as refunded_pkr,
           coalesce(sum(net_host_pkr) filter (where status = 'paid'), 0)::int as net_payable_pkr
      from billing.ticket_checkouts
     where event_id = ${eventId} and host_type = ${hostType} and host_id = ${hostId}`;

  const batches = await db<PayoutBatchRow[]>`
    select id::text, host_type, host_id::text, event_id::text, kind, gross_pkr, fee_pkr, refund_pkr, net_pkr,
           status, release_after, first_payout, reviewed_by::text, reviewed_at, paid_at, pause_reason,
           created_at, updated_at
      from billing.payout_batches
     where event_id = ${eventId} and host_type = ${hostType} and host_id = ${hostId}
     order by created_at asc`;

  const ledger = await db<LedgerRow[]>`
    select id::text, event_id::text, checkout_id::text, host_type, host_id::text, kind, amount_pkr, note, created_at
      from billing.ticket_ledger_entries
     where event_id = ${eventId} and host_type = ${hostType} and host_id = ${hostId}
     order by created_at desc
     limit 200`;

  const acct = await hostPayoutAccount(db, hostType, hostId);

  const heldPkr = batches.filter((b) => b.status !== "paid").reduce((sum, b) => sum + b.net_pkr, 0);
  const paidOutPkr = batches.filter((b) => b.status === "paid").reduce((sum, b) => sum + b.net_pkr, 0);

  return {
    event_id: eventId,
    host_type: hostType,
    host_id: hostId,
    sold_count: agg?.sold_count ?? 0,
    refunded_count: agg?.refunded_count ?? 0,
    gross_pkr: agg?.gross_pkr ?? 0,
    skilient_fee_pkr: agg?.skilient_fee_pkr ?? 0,
    gateway_fee_pkr: agg?.gateway_fee_pkr ?? 0,
    refunded_pkr: agg?.refunded_pkr ?? 0,
    held_pkr: heldPkr,
    paid_out_pkr: paidOutPkr,
    net_payable_pkr: agg?.net_payable_pkr ?? 0,
    payout_account: acct.doc,
    batches: batches.map(formatBatch),
    ledger: ledger.map(formatLedger),
  };
}

export async function opsTicketPayouts(db: Db, statusFilter: string): Promise<Doc> {
  const filter = statusFilter === "" || statusFilter === "all" ? null : statusFilter;
  const batches = await db<PayoutBatchRow[]>`
    select id::text, host_type, host_id::text, event_id::text, kind, gross_pkr, fee_pkr, refund_pkr, net_pkr,
           status, release_after, first_payout, reviewed_by::text, reviewed_at, paid_at, pause_reason,
           created_at, updated_at
      from billing.payout_batches
     where ${filter}::text is null or status = ${filter}
     order by case status
                when 'pending_review' then 0
                when 'paused' then 1
                when 'held' then 2
                when 'approved' then 3
                else 4
              end,
              release_after asc
     limit 200`;

  const hostIds = [...new Set(batches.map((b) => b.host_id))];
  const accounts = await db<PayoutAccountRow[]>`
    select id::text, host_type, host_id::text, method, bank_name, account_title, account_last4, provider_ref,
           status, proposed_by::text, confirmed_by::text, verified_at, paused_reason, created_at, updated_at
      from billing.host_payout_accounts
     where host_id = any(${hostIds}::uuid[]) or status in ('paused', 'proposed')
     order by created_at desc
     limit 200`;

  return {
    batches: batches.map(formatBatch),
    accounts: accounts.map(formatAccount),
  };
}

export async function opsDecideTicketPayout(
  tx: Tx,
  staffId: string,
  p: {
    action: "approve_batch" | "release_batch" | "pause_host" | "resume_host";
    batchId: string | null;
    hostType: HostType | null;
    hostId: string | null;
    reason: string;
  },
): Promise<void> {
  if (p.action === "approve_batch" || p.action === "release_batch") {
    if (!p.batchId) throw refused("payout_batch_not_found");
    const [batch] = await tx<PayoutBatchRow[]>`
      select id::text, host_type, host_id::text, event_id::text, kind, gross_pkr, fee_pkr, refund_pkr, net_pkr,
             status, release_after, first_payout, reviewed_by::text, reviewed_at, paid_at, pause_reason,
             created_at, updated_at
        from billing.payout_batches
       where id = ${p.batchId}
         for update`;
    if (!batch) throw refused("payout_batch_not_found");

    const before = formatBatch(batch);

    if (p.action === "approve_batch") {
      if (batch.status === "paused") throw refused("payout_account_paused");
      if (batch.status !== "held" && batch.status !== "pending_review") throw refused("invalid_input");

      const [updated] = await tx<PayoutBatchRow[]>`
        update billing.payout_batches
           set status = 'approved', reviewed_by = ${staffId}, reviewed_at = now(), updated_at = now()
         where id = ${batch.id}
         returning id::text, host_type, host_id::text, event_id::text, kind, gross_pkr, fee_pkr, refund_pkr, net_pkr,
                   status, release_after, first_payout, reviewed_by::text, reviewed_at, paid_at, pause_reason,
                   created_at, updated_at`;
      await audit(tx, {
        staffId,
        action: "billing.ticket_payout_approve",
        targetType: "payout_batch",
        targetId: batch.id,
        reason: p.reason,
        before,
        after: formatBatch(updated!),
      });
      return;
    }

    // release_batch
    const [pausedAccount] = await tx`
      select 1 from billing.host_payout_accounts
       where host_type = ${batch.host_type} and host_id = ${batch.host_id} and status = 'paused'
       limit 1`;
    if (batch.status === "paused" || pausedAccount) throw refused("payout_account_paused");
    if (batch.status === "paid") throw refused("invalid_input");

    const [updated] = await tx<PayoutBatchRow[]>`
      update billing.payout_batches
         set status = 'paid',
             reviewed_by = coalesce(reviewed_by, ${staffId}),
             reviewed_at = coalesce(reviewed_at, now()),
             paid_at = now(),
             updated_at = now()
       where id = ${batch.id}
       returning id::text, host_type, host_id::text, event_id::text, kind, gross_pkr, fee_pkr, refund_pkr, net_pkr,
                 status, release_after, first_payout, reviewed_by::text, reviewed_at, paid_at, pause_reason,
                 created_at, updated_at`;

    await tx`
      insert into billing.ticket_ledger_entries (id, event_id, checkout_id, host_type, host_id, kind, amount_pkr, note)
      values (${uuidv7()}, ${batch.event_id}, null, ${batch.host_type}, ${batch.host_id}, 'payout_released', ${batch.net_pkr ? -batch.net_pkr : 0}, ${p.reason.trim() || null})`;

    await audit(tx, {
      staffId,
      action: "billing.ticket_payout_release",
      targetType: "payout_batch",
      targetId: batch.id,
      reason: p.reason,
      before,
      after: formatBatch(updated!),
    });
    return;
  }

  // pause_host | resume_host
  if (!p.hostType || !p.hostId) throw refused("invalid_input");

  const accountsBefore = await tx<PayoutAccountRow[]>`
    select id::text, host_type, host_id::text, method, bank_name, account_title, account_last4, provider_ref,
           status, proposed_by::text, confirmed_by::text, verified_at, paused_reason, created_at, updated_at
      from billing.host_payout_accounts
     where host_type = ${p.hostType} and host_id = ${p.hostId}
     order by created_at desc
       for update`;
  const batchesBefore = await tx<PayoutBatchRow[]>`
    select id::text, host_type, host_id::text, event_id::text, kind, gross_pkr, fee_pkr, refund_pkr, net_pkr,
           status, release_after, first_payout, reviewed_by::text, reviewed_at, paid_at, pause_reason,
           created_at, updated_at
      from billing.payout_batches
     where host_type = ${p.hostType} and host_id = ${p.hostId} and status <> 'paid'
     order by created_at desc
       for update`;

  const before = {
    accounts: accountsBefore.map(formatAccount),
    batches: batchesBefore.map(formatBatch),
  };

  if (p.action === "pause_host") {
    const trimmed = p.reason.trim();
    await tx`
      update billing.host_payout_accounts
         set status = 'paused', paused_reason = ${trimmed}, updated_at = now()
       where host_type = ${p.hostType} and host_id = ${p.hostId} and status in ('verified', 'proposed')`;
    await tx`
      update billing.payout_batches
         set status = 'paused', pause_reason = ${trimmed}, updated_at = now()
       where host_type = ${p.hostType} and host_id = ${p.hostId} and status in ('held', 'pending_review', 'approved')`;
  } else {
    // resume_host: restore at most one verified account to satisfy the partial unique index.
    const alreadyVerified = accountsBefore.some((a) => a.status === "verified");
    const toVerify = alreadyVerified ? null : (accountsBefore.find((a) => a.status === "paused" && a.verified_at !== null) ?? null);
    if (toVerify) {
      await tx`
        update billing.host_payout_accounts
           set status = 'verified', paused_reason = null, updated_at = now()
         where id = ${toVerify.id}`;
    }
    await tx`
      update billing.host_payout_accounts
         set status = case when verified_at is not null then 'rejected' else 'proposed' end,
             paused_reason = null,
             updated_at = now()
       where host_type = ${p.hostType} and host_id = ${p.hostId}
         and status = 'paused'
         and (${toVerify?.id ?? null}::uuid is null or id <> ${toVerify?.id ?? null}::uuid)`;
    await tx`
      update billing.payout_batches
         set status = case when first_payout and reviewed_at is null then 'pending_review' else 'held' end,
             pause_reason = null,
             updated_at = now()
       where host_type = ${p.hostType} and host_id = ${p.hostId} and status = 'paused'`;
  }

  const accountsAfter = await tx<PayoutAccountRow[]>`
    select id::text, host_type, host_id::text, method, bank_name, account_title, account_last4, provider_ref,
           status, proposed_by::text, confirmed_by::text, verified_at, paused_reason, created_at, updated_at
      from billing.host_payout_accounts
     where host_type = ${p.hostType} and host_id = ${p.hostId}
     order by created_at desc`;
  const batchesAfter = await tx<PayoutBatchRow[]>`
    select id::text, host_type, host_id::text, event_id::text, kind, gross_pkr, fee_pkr, refund_pkr, net_pkr,
           status, release_after, first_payout, reviewed_by::text, reviewed_at, paid_at, pause_reason,
           created_at, updated_at
      from billing.payout_batches
     where host_type = ${p.hostType} and host_id = ${p.hostId} and status <> 'paid'
     order by created_at desc`;

  await audit(tx, {
    staffId,
    action: p.action === "pause_host" ? "billing.ticket_payout_pause_host" : "billing.ticket_payout_resume_host",
    targetType: p.hostType,
    targetId: p.hostId,
    reason: p.reason,
    before,
    after: {
      accounts: accountsAfter.map(formatAccount),
      batches: batchesAfter.map(formatBatch),
    },
  });
}
