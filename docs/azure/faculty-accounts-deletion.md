# Deleting the faculty accounts in production (December 2026 rework, part 1)

The faculty portal was removed on 2026-12-14 (`docs/decisions.md`, that date). Since that release:

- identity refuses every faculty signup;
- the web gate signs out any faculty account that is left (`/signin?error=portal_closed`).

The accounts themselves are still in production. Ahmed decided on "delete immediately" (scope round 3). They are deleted only when he says go, because production is never changed from a coding session.

## What deletes them

Nothing new. Identity's hourly `account-deletion` job deletes every account with `status = 'deleting'` and `delete_after <= now()`. It deletes at most 20 per run.

For each account it:

1. refuses the account's tokens;
2. deletes the identity row;
3. publishes `user.deleted` (ids only).

Every service then deletes its own data for that user and confirms. A daily check logs any service that hasn't confirmed after 24 hours. Faculty accounts take the same path as a student who deletes their own account. The only difference is that there are no 14 days of grace.

## Steps

Run these only after the release containing this file is deployed. Otherwise a faculty account could sign up again, or sign in between the steps.

You need a SQL session on `skilient-pg` as an Entra admin. For example, recreate the temporary `skilient-jump` tunnel the cutover used (`docs/azure/cutover-status.md`, row 8), and delete it afterwards.

1. **Count them** and write the number down:

   ```sql
   select count(*) from identity.users where role = 'faculty' and status <> 'deleting';
   ```

2. **Mark them due**, in one transaction:

   ```sql
   begin;
   update identity.users
      set status = 'deleting', delete_after = now(), deletion_requested_at = now(), updated_at = now()
    where role = 'faculty' and status <> 'deleting';
   -- The row count must equal step 1's number; if it doesn't, roll back and stop.
   commit;
   ```

3. **Wait for the hourly run.** Each run deletes up to 20 accounts, so N accounts take about N / 20 hours. Check progress with:

   ```sql
   select count(*) from identity.users where role = 'faculty';
   ```

   The count reaches 0 when every account is gone.

4. **The next day**, check that every service confirmed. The daily check logs `deletion.unconfirmed` in Log Analytics; there should be none for these accounts.

No email is sent: the accounts were never told about a portal that never opened. If you want them told, ask before step 2, and the email goes out through notify first.

## Afterwards

Once no faculty account is left, a follow-up change can remove the role value `faculty` from:

- identity's `users.role` check;
- `AccountRole` in `identity.proto` (reserved, not deleted);
- the services' copies (people, market, content and messaging tolerate it today).

That change is not part of part 1.
