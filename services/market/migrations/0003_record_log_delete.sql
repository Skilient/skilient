-- market (found by W12's deletion journey): a deleted student's rows in the student record access log go, as the
-- stack's `on delete cascade` from auth.users removed them; market's user.deleted handler deletes them but the table
-- was granted select, insert and update only. The log stays append-only otherwise.
grant delete on market.student_record_access_log to svc_market;
