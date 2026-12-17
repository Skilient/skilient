-- Paid tickets through billing's gateway (December 2026 rework, part 3b; scope section 5b).
-- Forward-only. Keeps interim society receipt-upload tables intact until provider cutover (Ahmed, Q52).

alter table community.events
  add column if not exists fee_bearer text not null default 'buyer'
    check (fee_bearer in ('buyer', 'host'));

alter table community.event_registrations
  add column if not exists gateway_checkout_id uuid;

create index if not exists event_registrations_gateway_checkout_idx
  on community.event_registrations (gateway_checkout_id)
  where gateway_checkout_id is not null;

insert into community.config (key, version, value)
values (
  'events.ticket_fee',
  1,
  '{"rate_pct":0,"gateway_fee_pct":2.5,"pass_gateway_fee":false,"monthly_payout_cap_pkr":500000,"payout_hold_days":3,"verified_early_pct":80,"gateway_enabled":false}'::jsonb
)
on conflict (key) do nothing;
