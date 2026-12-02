import { expect, type Browser, type BrowserContextOptions, type Page } from "@playwright/test";
import { AccountRole } from "@skilient/contracts/identity/v1/identity_pb";
import { IdentityService } from "@skilient/contracts/identity/v1/identity_pb";
import { arrange, client, createAccount, createStudent, enrolTwoFactor, grantStaff, PASSWORD, serviceSql, totpCode } from "@skilient/e2e-stack/fixtures";
import { signInWithPassword, type TestStudent } from "./support";

/**
 * Slice D's arrangements, through the services (never Supabase): staff and portal accounts with two-factor, a
 * verified organisation, a university owner, and reads of the audit view. Two-factor is turned on through
 * identity (so a browser sign-in lands on /signin/mfa and enters the next step's code, which identity accepts
 * once); accounts of a service's own are arranged by `arrange` (market's store functions) or a service call.
 */
export { arrange, client, enrolTwoFactor, grantStaff, serviceSql, totpCode };
export { AccountRole };

export const sleep = (ms: number) => new Promise((r) => setTimeout(r, ms));

/** Polls `read` until it returns something other than null, undefined or false (up to `ms`); throws with `what` otherwise. */
export async function until<T>(what: string, read: () => Promise<T | null | undefined | false>, ms = 20_000): Promise<T> {
  const end = Date.now() + ms;
  for (;;) {
    const v = await read().catch(() => null);
    if (v) return v;
    if (Date.now() > end) throw new Error(`timed out waiting for ${what}`);
    await sleep(250);
  }
}

/** Turns two-factor on through identity (with the ten backup codes) and signs the browser in with it. */
export async function twoFactorSession(browser: Browser, who: Pick<TestStudent, "email" | "password">, contextOptions: BrowserContextOptions = {}): Promise<{ page: Page; secret: string; token: string }> {
  const { secret, token } = await enrolTwoFactor(who.email, who.password);
  await client(IdentityService, token).createBackupCodes({});
  const page = await (await browser.newContext(contextOptions)).newPage();
  await signInWithPassword(page, who.email, who.password);
  await expect(page).toHaveURL(/\/signin\/mfa/);
  // Identity refuses a step it already accepted (the enrolment's), so use the next one.
  await page.getByLabel("Authenticator code").fill(totpCode(secret, Date.now() + 30_000));
  await page.getByRole("button", { name: "Continue" }).click();
  await page.waitForURL((u) => !u.pathname.startsWith("/signin"));
  return { page, secret, token };
}

/** A page signed in with two-factor on (aal2). */
export async function twoFactorPage(browser: Browser, who: Pick<TestStudent, "email" | "password">, contextOptions: BrowserContextOptions = {}): Promise<Page> {
  return (await twoFactorSession(browser, who, contextOptions)).page;
}

/** A student account given staff roles, with two-factor on and the browser signed in. */
export async function staffSession(
  browser: Browser,
  roles: readonly string[],
  opts: { fullName?: string; contextOptions?: BrowserContextOptions } = {},
): Promise<{ page: Page; who: Awaited<ReturnType<typeof createStudent>>; secret: string }> {
  const who = await createStudent({ domain: "nutech.edu.pk", fullName: opts.fullName ?? "Sana Staff" });
  await grantStaff(who.id, roles);
  const { page, secret } = await twoFactorSession(browser, who, opts.contextOptions);
  return { page, who, secret };
}

/** An API-only staff account: an aal2 access token for arranging state through staff methods (no browser). */
export async function staffToken(roles: readonly string[], fullName = "Api Staff"): Promise<{ id: string; token: string; email: string }> {
  const who = await createStudent({ domain: "nutech.edu.pk", fullName });
  await grantStaff(who.id, roles);
  const { token } = await enrolTwoFactor(who.email, who.password);
  return { id: who.id, token, email: who.email };
}

/** A confirmed account of any role (recruiter, official), with the profile made by people. */
export async function roleAccount(role: AccountRole, email: string, fullName: string): Promise<TestStudent & { token: string }> {
  const a = await createAccount({ email, fullName, role });
  await until("the profile", async () => (await serviceSql("people")`select 1 from people.profiles where user_id = ${a.id}`).length > 0, 30_000);
  // Market's copy follows people's profile.updated.
  await until("market's copy", async () => (await serviceSql("market")`select 1 from market.members where user_id = ${a.id}`).length > 0, 30_000).catch(() => undefined);
  return { id: a.id, email, password: PASSWORD, fullName, username: "", token: a.token };
}

/** A recruiter whose organisation is verified (market's own store functions, as its tests do). */
export async function verifiedOrg(domain: string, name: string, adminName: string, staffId: string): Promise<{ admin: TestStudent & { token: string }; orgId: string; slug: string }> {
  const admin = await roleAccount(AccountRole.RECRUITER, `admin-${Math.random().toString(36).slice(2, 8)}@${domain}`, adminName);
  const { orgId, slug } = await arrange<{ orgId: string; slug: string }>("org", { userId: admin.id, email: admin.email, staffId, name, domain });
  return { admin, orgId, slug };
}

/** An unclaimed university with exactly one domain that admits students and staff (none of the shared test universities). */
export async function freeUniversity(from: "start" | "end" | "random" = "start"): Promise<{ id: string; domain: string; slug: string; name: string }> {
  const people = serviceSql("people");
  const rows = await people<{ id: string; domain: string; slug: string; name: string }[]>`
    select u.id::text as id, d.domain, u.slug, u.name
      from people.universities u join people.university_domains d on d.university_id = u.id
     where d.kind = 'both' and d.domain not in ('nutech.edu.pk', 'nu.edu.pk', 'preston.edu.pk')
       and (select count(*) from people.university_domains x where x.university_id = u.id) = 1
     order by ${from === "random" ? people`random()` : from === "start" ? people`d.domain asc` : people`d.domain desc`}
     limit 80`;
  const market = serviceSql("market");
  for (const r of rows) {
    const [busy] = await market`
      select (exists (select 1 from market.university_owners where university_id = ${r.id}::uuid)
           or exists (select 1 from market.university_claims where university_id = ${r.id}::uuid and status = 'pending')
           or exists (select 1 from market.university_admins where university_id = ${r.id}::uuid)) as busy`;
    if (!busy?.["busy"]) return r;
  }
  throw new Error("no unclaimed university");
}

/** Rows of the /ops audit view (trust's log, with copies of every service's audit.recorded) for a staff member or a target. */
export async function auditOf(where: { staffId?: string; targetId?: string }, ready: (rows: AuditRow[]) => boolean = (r) => r.length > 0): Promise<AuditRow[]> {
  const trust = serviceSql("trust");
  return until("the audit rows", async () => {
    const rows = await trust<AuditRow[]>`
      select action, reason, staff_id::text as staff_id, target_id from trust.audit_log
       where (${where.staffId ?? null}::uuid is null or staff_id = ${where.staffId ?? null}::uuid)
         and (${where.targetId ?? null}::text is null or target_id = ${where.targetId ?? null}::text)
       order by created_at, id`;
    return ready([...rows]) ? [...rows] : null;
  });
}
export interface AuditRow {
  action: string;
  reason: string | null;
  staff_id: string | null;
  target_id: string;
}

/** Runs market's talent-index-refresh job (queued under its own role, as the schedule does) until every student is indexed. */
export async function refreshTalent(studentIds: readonly string[]): Promise<void> {
  const market = serviceSql("market");
  for (let attempt = 0; attempt < 6; attempt++) {
    await market`insert into platform.jobs (kind) values ('talent-index-refresh')`;
    const end = Date.now() + 15_000;
    while (Date.now() < end) {
      const rows = await market`select 1 from market.talent_index where student_id = any(${[...studentIds]}::uuid[])`;
      if (rows.length === studentIds.length) return;
      await sleep(400);
    }
  }
  throw new Error("market never indexed the students");
}

/** Grants an organisation or university entitlements through billing's OpsGrant (accounts staff, aal2) and waits for market's copy. */
export async function grantKeys(staffTokenValue: string, subjectType: "org" | "university", subjectId: string, grants: Record<string, unknown>): Promise<void> {
  const { BillingService } = await import("@skilient/contracts/billing/v1/billing_pb");
  const market = serviceSql("market");
  const [{ now }] = await market<{ now: Date }[]>`select now()`;
  const endsAt = new Date(Date.now() + 86_400_000).toISOString();
  for (const [key, value] of Object.entries(grants)) {
    await client(BillingService, staffTokenValue).opsGrant({ subjectType, subjectId, key, valueJson: JSON.stringify(value), endsAt, reason: "e2e" });
  }
  const want = Object.keys(grants).length;
  await until("market's copy of the grants", async () => (await market`select 1 from market.entitlements where subject_id = ${subjectId}::uuid and updated_at >= ${now}`).length >= want);
}
