-- events.limits (December 2026 rework, part 3): students may host events. A student holds at most
-- student_upcoming upcoming published events, and publishes only once the account is student_account_days old.
-- Community keeps the same default in its own config (services/community/migrations/0005_event_hosts.sql).
-- Forward-only.

insert into trust.config_keys (key, area, description, applies, schema) values
  ('events.limits', 'events', 'Limits on students hosting events: upcoming published events at once, and how old the account must be to publish.', 'now',
   '{"type": "object", "required": ["student_upcoming", "student_account_days"], "properties": {"student_upcoming": {"type": "integer", "minimum": 1, "maximum": 20}, "student_account_days": {"type": "integer", "minimum": 0, "maximum": 90}}, "additionalProperties": false}'::jsonb);

insert into trust.config (key, version, value, reason) values
  ('events.limits', 1, '{"student_upcoming": 3, "student_account_days": 14}'::jsonb,
   'December 2026 rework, part 3 (Ahmed, Q14): at most 3 upcoming events per student; accounts younger than 14 days cannot publish.');
