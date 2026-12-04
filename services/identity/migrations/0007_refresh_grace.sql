-- 10-second refresh-token reuse grace (W13 Q1): when a token rotates, the next session is stored
-- sealed (AES-256-GCM under identity-totp-key, bound to token_hash) so concurrent refreshes across
-- web replicas within 10 seconds receive the same next session instead of ending the session family.
-- Forward-only.
alter table identity.refresh_tokens
  add column if not exists grace_session bytea;
