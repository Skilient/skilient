-- trust (W12 follow-up, 2026-12-02): the beta switch for billing. While `free_pro` is true every active student holds
-- Student Pro at no charge (billing derives the grant; nothing is bought), and billing's pages say "Pro plans available
-- for free during beta phase". Staff turn it off on /ops/config; billing copies it (config.changed).
insert into trust.config_keys (key, area, description, applies, schema) values
  ('billing.beta', 'billing', 'Beta phase: Student Pro free for every active student while free_pro is true.', 'now',
   '{"type": "object", "required": ["free_pro"], "properties": {"free_pro": {"type": "boolean"}}, "additionalProperties": false}');
insert into trust.config (key, version, value, reason) values
  ('billing.beta', 1, '{"free_pro": true}', 'Beta phase: Pro plans free for students (decision 2026-12-02)');
