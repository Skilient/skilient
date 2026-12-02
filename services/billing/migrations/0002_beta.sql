-- billing (W12 follow-up, 2026-12-02): the beta switch, as trust holds it (config.changed keeps it current). While
-- `free_pro` is true every active student holds Student Pro's grants, derived and never bought.
insert into billing.config (key, value) values ('billing.beta', '{"free_pro": true}');
