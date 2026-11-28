-- Trust's moderation of ventures (W10): "unlist" keeps the visibility it replaced, so an overturned appeal restores
-- it (the stack read it back from ops_audit_log; the audit row is trust's now). Forward-only.
alter table work.ventures add column unlisted_from text check (unlisted_from is null or unlisted_from in ('public', 'university'));
