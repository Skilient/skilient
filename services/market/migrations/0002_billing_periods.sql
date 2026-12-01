-- market (W12 follow-up): billing publishes each limit key's counter period with its grant (entitlement.changed
-- `period_start`: contact credits' billing period, competitions' quarter, university fairs' and hackathons' licence
-- year), so market's own usage counter and licence-year counts start where the stack's did (market Q7).
alter table market.entitlements add column period_start timestamptz;
