import { randomInt } from "node:crypto";
import type { Browser, Page } from "@playwright/test";
import { enrolTwoFactor, totpCode } from "@skilient/e2e-stack/fixtures";
import { client, createAccount, createStudent, grantStaff, PASSWORD, serviceSql, signInWithPassword, tokenFor, type TestStudent } from "./support";
import { CommunityService } from "@skilient/contracts/community/v1/community_pb";
import { IdentityService } from "@skilient/contracts/identity/v1/identity_pb";
import { PeopleService } from "@skilient/contracts/people/v1/people_pb";

/**
 * Slice C's arrangements (W13): staff sessions and the rows a spec needs that no method writes (a GitHub
 * connection and what its harvest leaves), written through work's own connection as its test world does.
 */

/** A staff member on a two-factor session: roles granted, two-factor enrolled through identity, signed in with the code. */
export async function staffPage(browser: Browser, who: Pick<TestStudent, "id" | "email" | "password">, roles: readonly string[]): Promise<Page> {
  await grantStaff(who.id, roles);
  const { secret } = await enrolTwoFactor(who.email, who.password);
  const page = await (await browser.newContext()).newPage();
  await signInWithPassword(page, who.email, who.password);
  // Identity refuses a code from a step it already accepted, so sign in with the next step's code.
  await page.getByLabel("Authenticator code").fill(totpCode(secret, Date.now() + 30_000));
  await page.getByRole("button", { name: "Continue" }).click();
  await page.waitForURL((u) => !u.pathname.startsWith("/signin"));
  return page;
}

/** Polls until `check` returns a truthy value (events reach their consumers a moment after the write). */
export async function eventually<T>(what: string, check: () => Promise<T | null | undefined | false>, ms = 20_000): Promise<T> {
  const end = Date.now() + ms;
  for (;;) {
    const v = await check();
    if (v) return v;
    if (Date.now() > end) throw new Error(`timed out waiting for ${what}`);
    await new Promise((r) => setTimeout(r, 250));
  }
}

/** A GitHub account with an installation and two repositories (one private, one the club's), as a connect leaves them. */
export async function seedConnection(student: Pick<TestStudent, "id">) {
  const work = serviceSql("work");
  const githubId = randomInt(10_000_000, 2_000_000_000);
  const installation = randomInt(10_000_000, 2_000_000_000);
  const repos = [randomInt(10_000_000, 2_000_000_000), randomInt(10_000_000, 2_000_000_000)];
  const login = `e2e-${githubId}`;
  await work`insert into work.github_installations (installation_id, account_id, account_login, account_type) values (${installation}, ${githubId}, ${login}, 'User')`;
  await work`insert into work.github_accounts (user_id, github_id, login) values (${student.id}, ${githubId}, ${login})`;
  await work`insert into work.github_user_installations (user_id, installation_id) values (${student.id}, ${installation})`;
  await work`insert into work.github_repos (repo_id, full_name, owner_id, private) values (${repos[0]!}, ${`${login}/secret-robot`}, ${githubId}, true), (${repos[1]!}, 'club/website', 5, false)`;
  await work`insert into work.github_user_repos (user_id, repo_id, installation_id, kind) values (${student.id}, ${repos[0]!}, ${installation}, 'owned'), (${student.id}, ${repos[1]!}, ${installation}, 'collaborator')`;
  await work`insert into work.github_sync_jobs (user_id, trigger, status, repos_total, repos_done, finished_at) values (${student.id}, 'connect', 'done', 2, 2, now())`;
  return { login, repos, githubId, installation };
}

/** Counted commits on three days and their skill evidence, as the harvest leaves them. */
export async function seedCommits(student: Pick<TestStudent, "id">, repo: number, skill: string, shaOf: (n: number) => string, days: string[], extra: { held?: string } = {}) {
  const work = serviceSql("work");
  for (const [i, at] of days.entries()) {
    await work`insert into work.github_commits (user_id, repo_id, sha, occurred_at, seen_via, meaningful_lines, status, extracted_at)
               values (${student.id}, ${repo}, ${shaOf(i + 1)}, ${at}, 'harvest', 60, 'counted', ${at})`;
    await work`insert into work.skill_evidence (user_id, skill_id, repo_id, sha, detectors, paths, lines, occurred_at)
               values (${student.id}, ${skill}, ${repo}, ${shaOf(i + 1)}, ${["lines"]}, ${[`app/m${i}.py`]}, 60, ${at})`;
  }
  if (extra.held) {
    await work`insert into work.github_commits (user_id, repo_id, sha, occurred_at, seen_via, meaningful_lines, status, extracted_at)
               values (${student.id}, ${repo}, ${shaOf(9)}, ${extra.held}, 'push', 0, 'held', ${extra.held})`;
  }
}

/** Queues one of a service's jobs by kind (its worker runs it, as the scheduler would) and waits until it has run. */
export async function runJob(service: string, kind: string, timeoutMs = 30_000): Promise<void> {
  const db = serviceSql(service);
  const [job] = await db<{ id: string }[]>`insert into platform.jobs (kind, payload, dedupe_key) values (${kind}, '{}'::jsonb, ${`e2e-${kind}-${crypto.randomUUID()}`}) returning id::text`;
  await eventually(`${service}'s ${kind} job`, async () => {
    const [j] = await db<{ status: string; last_error: string | null }[]>`select status, last_error from platform.jobs where id = ${job!.id}`;
    if (j?.status === "failed") throw new Error(`${kind} failed: ${j.last_error}`);
    return j?.status === "done";
  }, timeoutMs);
}

/** Waits until work has people's copy of each student (profile events arrive a moment after onboarding). */
export async function workKnows(ids: readonly string[]): Promise<void> {
  await eventually("work's copies of the students", async () => {
    const rows = await serviceSql("work")`select 1 from work.members where user_id = any(${[...ids]}::uuid[]) and role = 'student' and onboarding_complete`;
    return rows.length === ids.length;
  });
}

/** A published ranking score at `tier` for a student (ranking's own row, as the nightly run leaves it). */
export async function publishScore(student: Pick<TestStudent, "id">, total: number, tier: string): Promise<void> {
  const ranking = serviceSql("ranking");
  const now = new Date().toISOString();
  await ranking`insert into ranking.ranking_scores (user_id, formula_version, components, proof, momentum, adjustments, total, ranked, tier, tier_met, percentile, computed_at, published_at)
    values (${student.id}, 1, '{}'::jsonb, ${total}, 0, 0, ${total}, true, ${tier}, ${tier}, 0.8, ${now}, ${now})`;
}

/** Credentials' copy of a billing grant (what billing's entitlement.changed leaves), for a paid-action spec. */
export async function grantEntitlement(student: Pick<TestStudent, "id">, key: string): Promise<void> {
  await serviceSql("credentials")`insert into credentials.entitlements (subject_id, key, value) values (${student.id}, ${key}, 'true'::jsonb)
    on conflict (subject_id, key) do update set value = 'true'::jsonb`;
}

/**
 * A verified society (request, a trust reviewer's claim and approval on a two-factor token) with `officers`
 * invited and accepted, made through community as its own contract tests do.
 */
export async function verifiedSociety(president: TestStudent, officers: TestStudent[], tag: string): Promise<{ id: string; slug: string; name: string }> {
  const name = `Test Society ${tag}`;
  const { societyId } = await client(CommunityService, president.token).requestSociety({
    name, category: "technology", about: "A society for end-to-end tests of events and tickets.", proofPath: "", proofUrl: "https://example.org/notice", officeBearer: true,
  });
  const reviewer = await createStudent({ domain: "nutech.edu.pk", fullName: `Society Reviewer ${tag}` });
  await grantStaff(reviewer.id, ["trust_reviewer"]);
  const { token } = await enrolTwoFactor(reviewer.email, reviewer.password);
  const staff = client(CommunityService, token);
  await staff.claimSociety({ societyId, claim: true });
  await staff.decideSociety({ societyId, action: "approve", reason: "" });
  const today = new Date().toISOString().slice(0, 10);
  const later = new Date(Date.now() + 200 * 86_400_000).toISOString().slice(0, 10);
  for (const o of officers) {
    const { inviteId } = await client(CommunityService, president.token).inviteOfficer({ societyId, username: o.username, title: "General Secretary", termStart: today, termEnd: later });
    await client(CommunityService, o.token).answerSocietyInvite({ inviteId, accept: true });
  }
  const officerIds = [president.id, ...officers.map((o) => o.id)];
  await eventually("content's copy of the verified society and officers", async () => {
    const content = serviceSql("content");
    const [soc] = await content`select 1 from content.societies where society_id = ${societyId} and status = 'verified'`;
    const rows = await content`
      select 1 from content.group_members
       where kind = 'society' and group_id = ${societyId} and user_id = any(${officerIds}::uuid[]) and role in ('officer', 'president')`;
    return Boolean(soc) && rows.length === officerIds.length;
  });
  const [s] = await serviceSql("community")<{ slug: string }[]>`select slug from community.societies where id = ${societyId}`;
  return { id: societyId, slug: s!.slug, name };
}

/** An onboarded student with a chosen email (createStudent makes its own address): sign-up, the emailed code, the steps. */
export async function studentWithEmail(email: string, fullName: string): Promise<TestStudent & { token: string }> {
  const account = await createAccount({ email, fullName });
  const people = client(PeopleService, account.token);
  const ob = await eventually("people's profile", async () => people.getOnboarding({}).catch(() => null));
  const username = `e2e_w${crypto.randomUUID().slice(0, 8)}`;
  await people.saveUniversityStep({ universityId: ob.profile?.universityId || ob.universities[0]?.id || "", department: "Computer Science", graduationYear: 2027, programme: "", campus: "" });
  await people.saveProfileStep({ username, bio: "" });
  await people.saveGithubStep({ choice: "later" });
  await people.saveSkillsStep({});
  await people.saveLookingForStep({ lookingFor: [], recruiterVisible: false });
  await people.completeOnboarding({});
  await people.saveTour({ tour: "student", step: 0, outcome: "skipped" });
  await eventually("identity's gate copy", async () => (await client(IdentityService, account.token).getGateState({})).onboardingComplete);
  return { id: account.id, email, password: PASSWORD, fullName, username, token: await tokenFor(email) };
}

/** Waits until credentials has sealed every pending Record entry of these students (the signing job runs behind the write). */
export async function sealed(userIds: readonly string[]): Promise<void> {
  await eventually("sealed Record entries", async () => {
    const rows = await serviceSql("credentials")`select 1 from credentials.record_entries where user_id = any(${[...userIds]}::uuid[]) and status = 'pending'`;
    return rows.length === 0;
  }, 40_000);
}
