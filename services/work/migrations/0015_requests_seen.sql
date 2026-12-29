-- The Ventures badge clears once the owner or invitee has opened their requests (decisions 2026-12-29). Applications
-- and invites stay pending until they are answered; seen_at only says they no longer count on the badge. Forward-only.
alter table work.applications add column seen_at timestamptz;
alter table work.venture_invites add column seen_at timestamptz;
