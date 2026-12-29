-- The Friends badge clears once the receiver has looked at their requests (decisions 2026-12-29). A request stays
-- pending until it is answered; seen_at only says it no longer counts on the badge. Forward-only.
alter table people.friend_requests add column seen_at timestamptz;
