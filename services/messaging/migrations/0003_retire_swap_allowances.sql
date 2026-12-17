-- The skill swap is retired (docs/scope-2026-12-rework.md, section 3): the DMs a swap opened without friendship
-- close (threads already started stay, as when an application's allowance ends). Forward-only.

delete from messaging.dm_allowances where reason = 'swap';

alter table messaging.dm_allowances drop constraint dm_allowances_reason_check;
alter table messaging.dm_allowances add constraint dm_allowances_reason_check check (reason in ('application'));
