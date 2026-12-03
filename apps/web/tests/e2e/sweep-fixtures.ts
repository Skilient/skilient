import type { Browser, Page } from "@playwright/test";
import { ContentService } from "@skilient/contracts/content/v1/content_pb";
import { AccountRole } from "@skilient/contracts/identity/v1/identity_pb";
import { PeopleService } from "@skilient/contracts/people/v1/people_pb";
import { WorkService } from "@skilient/contracts/work/v1/work_pb";
import { arrange, enrolTwoFactor, totpCode } from "@skilient/e2e-stack/fixtures";
import type { SweepFixtures, SweepRole } from "./sweep-routes";
import { client, createAccount, createStudent, grantStaff, PASSWORD, signInWithPassword, sql, uniqueEmail, type TestStudent } from "./support";

/**
 * The accounts and data every whole-app sweep needs (CSP sweep, design-gate sweep): one signed-in page per
 * role, with real content behind the profile, venture and post pages, arranged through the services (W13).
 * Shared so both sweeps open the same screens in the same state. The faculty portal waits (decision 11 of
 * 2026-11-22): its sweeps are skipped.
 */

/** A signed-in page; with `secret`, the two-factor step is passed with the authenticator's next code. */
export async function signedIn(browser: Browser, who: TestStudent | null, secret: string | null = null, contextOptions: Parameters<Browser["newContext"]>[0] = {}): Promise<Page> {
  const page = await (await browser.newContext(contextOptions)).newPage();
  if (!who) return page;
  await signInWithPassword(page, who.email, who.password);
  if (!secret) return page;
  await page.getByLabel("Authenticator code").fill(totpCode(secret, Date.now() + 30_000));
  await page.getByRole("button", { name: "Continue" }).click();
  await page.waitForURL((url) => !url.pathname.startsWith("/signin"));
  return page;
}

let cached: Promise<{ student: TestStudent; fixtures: Partial<SweepFixtures> }> | null = null;

/**
 * A student with a venture and a post, so profile, venture and post pages render real content. Made once per
 * worker and reused by every sweep chunk: one post per chunk crowded other specs' posts off the NUTECH feed's
 * first page (survey.spec.ts reloads a ranked feed and expects its post there).
 */
export function studentFixtures(): Promise<{ student: TestStudent; fixtures: Partial<SweepFixtures> }> {
  cached ??= makeStudentFixtures().catch((e) => {
    cached = null;
    throw e;
  });
  return cached;
}

async function untilOnboarded<T>(run: () => Promise<T>): Promise<T> {
  for (let i = 0; i < 60; i++) {
    try {
      return await run();
    } catch (e) {
      if (!String(e).includes("finish_onboarding") || i === 59) throw e;
      await new Promise((r) => setTimeout(r, 250));
    }
  }
  throw new Error("unreachable");
}

async function makeStudentFixtures(): Promise<{ student: TestStudent; fixtures: Partial<SweepFixtures> }> {
  const student = await createStudent({ domain: "nutech.edu.pk", fullName: "Sweep Student" });
  const [venture, post, profile] = await Promise.all([
    untilOnboarded(() => client(WorkService, student.token).createVenture({ type: "project", title: "Sweep timetable", description: "A timetable planner for every batch's classes and labs." })),
    untilOnboarded(() => client(ContentService, student.token).createPost({ type: "general", audience: "university", body: "Sweep post" })),
    client(PeopleService, student.token).getMyProfile({}),
  ]);
  const unis = await client(PeopleService, student.token).listUniversities({ domain: "nutech.edu.pk" });
  const uniSlug = unis.universities.find((u) => u.id === profile.universityId)?.slug ?? "";
  return { student, fixtures: { username: student.username, studentId: student.id, venture: venture.ventureId, post: post.postId, uniSlug, uniId: profile.universityId } };
}

/** A staff account (super admin) with two-factor, signed in again to carry the role. */
async function staffAccount(fullName: string): Promise<{ who: TestStudent; secret: string; token: string }> {
  const who = await createStudent({ domain: "nutech.edu.pk", fullName });
  await grantStaff(who.id, ["super_admin"]);
  const { secret, token } = await enrolTwoFactor(who.email);
  return { who, secret, token };
}

/** The signed-in page and fixtures for one role. Recruiter and official need the portals flag on (@portals pass). */
export async function roleSession(
  browser: Browser,
  role: SweepRole,
  contextOptions: Parameters<Browser["newContext"]>[0] = {},
): Promise<{ page: Page; fixtures: Partial<SweepFixtures> }> {
  if (role === "visitor") {
    const { fixtures } = await studentFixtures();
    return { page: await signedIn(browser, null, null, contextOptions), fixtures };
  }
  if (role === "student") {
    const { student, fixtures } = await studentFixtures();
    return { page: await signedIn(browser, student, null, contextOptions), fixtures };
  }
  if (role === "faculty") throw new Error("the faculty portal waits (decision 11 of 2026-11-22): skip faculty sweeps");
  if (role === "recruiter") {
    const domain = `sweep-${Math.random().toString(36).slice(2, 8)}.example.com`;
    const email = `rita@${domain}`;
    const acct = await createAccount({ email, fullName: "Rita Sweep", role: AccountRole.RECRUITER });
    const staff = await staffAccount("Sana Accounts");
    const { secret } = await enrolTwoFactor(email);
    const org = await arrange<{ orgId: string; slug: string }>("org", { userId: acct.id, email, staffId: staff.who.id, name: "Sweep Co", domain });
    const who = { id: acct.id, email, password: PASSWORD, fullName: "Rita Sweep", username: "" };
    return { page: await signedIn(browser, who, secret, contextOptions), fixtures: { orgSlug: org.slug } };
  }
  if (role === "official") {
    // An unclaimed university that owns a faculty-and-student domain, away from the specs' own universities.
    const rows = await sql()<{ id: string; domain: string }[]>`
      select d.university_id::text as id, d.domain from people.university_domains d
       where d.kind = 'both' and d.domain not in ('nutech.edu.pk', 'nu.edu.pk', 'preston.edu.pk')
         and not exists (select 1 from market.university_owners o where o.university_id = d.university_id)
         and not exists (select 1 from market.university_claims c where c.university_id = d.university_id and c.status = 'pending')
       order by d.domain limit 1 offset ${Math.floor(Math.random() * 20)}`;
    const row = rows[0];
    if (!row) throw new Error("no unclaimed university");
    const email = `sweep-${Math.random().toString(36).slice(2, 8)}@${row.domain}`;
    const acct = await createAccount({ email, fullName: "Rida Sweep", role: AccountRole.UNIVERSITY_ADMIN });
    await arrange("uni-owner", { userId: acct.id, universityId: row.id });
    const { secret } = await enrolTwoFactor(email);
    const who = { id: acct.id, email, password: PASSWORD, fullName: "Rida Sweep", username: "" };
    return { page: await signedIn(browser, who, secret, contextOptions), fixtures: {} };
  }
  // staff
  const { fixtures } = await studentFixtures();
  const staff = await staffAccount("Sana Sweep");
  const [org] = await sql()<{ id: string }[]>`select id::text from market.organizations limit 1`;
  return { page: await signedIn(browser, staff.who, staff.secret, contextOptions), fixtures: { ...fixtures, orgId: org?.id } };
}

export { uniqueEmail };
