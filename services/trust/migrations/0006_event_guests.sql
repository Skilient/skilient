-- events.guests (December 2026 rework, part 3.2): guests register for events by email. keep_days: how long after
-- the event a guest's name and address are kept unless they signed up; per_email_hour and per_network_hour: guest
-- forms started (each sends a 6-digit code) per address and per network an hour.
-- Community keeps the same default in its own config (services/community/migrations/0006_event_guests.sql).
-- Forward-only.

insert into trust.config_keys (key, area, description, applies, schema) values
  ('events.guests', 'events', 'Guests registering by email: how long their name and address are kept after the event, and registrations started per address and per network an hour.', 'now',
   '{"type": "object", "required": ["keep_days", "per_email_hour", "per_network_hour"], "properties": {"keep_days": {"type": "integer", "minimum": 30, "maximum": 365}, "per_email_hour": {"type": "integer", "minimum": 1, "maximum": 20}, "per_network_hour": {"type": "integer", "minimum": 1, "maximum": 200}}, "additionalProperties": false}'::jsonb);

insert into trust.config (key, version, value, reason) values
  ('events.guests', 1, '{"keep_days": 180, "per_email_hour": 5, "per_network_hour": 20}'::jsonb,
   'December 2026 rework, part 3.2 (scope 5.1 to 5.3): guests register by email with a 6-digit code; their details are erased 180 days after the event.');
