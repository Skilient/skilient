-- events.ticket_fee (December 2026 rework, part 3b): paid event ticket fee split, payout caps,
-- hold windows, verified-host early release, and gateway cutover switch.
-- Billing keeps the same default in its own config (services/billing/migrations/0004_ticket_payments.sql).
-- Forward-only.

insert into trust.config_keys (key, area, description, applies, schema) values
  ('events.ticket_fee', 'events', 'Paid event tickets: Skilient fee rate, gateway fee rate, whether buyer bears gateway fee, monthly payout cap, hold days, verified early-release percentage, and gateway cutover toggle.', 'now',
   '{"type": "object", "required": ["rate_pct", "gateway_fee_pct", "pass_gateway_fee", "monthly_payout_cap_pkr", "payout_hold_days", "verified_early_pct", "gateway_enabled"], "properties": {"rate_pct": {"type": "number", "minimum": 0, "maximum": 30}, "gateway_fee_pct": {"type": "number", "minimum": 0, "maximum": 15}, "pass_gateway_fee": {"type": "boolean"}, "monthly_payout_cap_pkr": {"type": "integer", "minimum": 0}, "payout_hold_days": {"type": "integer", "minimum": 0, "maximum": 30}, "verified_early_pct": {"type": "integer", "minimum": 0, "maximum": 100}, "gateway_enabled": {"type": "boolean"}}, "additionalProperties": false}'::jsonb);

insert into trust.config (key, version, value, reason) values
  ('events.ticket_fee', 1, '{"rate_pct": 0, "gateway_fee_pct": 2.5, "pass_gateway_fee": false, "monthly_payout_cap_pkr": 500000, "payout_hold_days": 3, "verified_early_pct": 80, "gateway_enabled": false}'::jsonb,
   'December 2026 rework, part 3b (Q50/Q52): Skilient fee starts at 0%, gateway_enabled starts false until provider/legal cutover.');
