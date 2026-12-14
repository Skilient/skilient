import { createHmac, randomUUID } from "node:crypto";
import AxeBuilder from "@axe-core/playwright";
import { expect, test, type Page } from "@playwright/test";
import { PeopleService } from "@skilient/contracts/people/v1/people_pb";
import { client, createStudent, hasBackend, serviceSql, signInWithPassword, watchConsole } from "./support";
import { seedCommits, seedConnection } from "./proof-helpers";

/**
 * Phase 2 slice 1 (PRD 5.5 P0): connecting GitHub never trusts the browser, Settings →
 * GitHub shows the connection, and webhooks are signed and idempotent. The real code
 * exchange runs in the github-link Edge Function (covered by tests/worker with a fake
 * GitHub); here it has no App secrets, so a correct callback ends in "couldn't connect".
 */
test.describe("GitHub connection @slice-c", () => {
  test.skip(!hasBackend, "needs the E2E stack (pnpm --filter @skilient/e2e-stack serve)");
  test.beforeEach(({}, info) => {
    test.skip(info.project.name !== "desktop", "account flows run once, on desktop");
  });

  async function axe(page: Page, label: string) {
    // Next streams page metadata: wait for the <title> before checking the document.
    await expect(page).toHaveTitle(/\S/);
    const results = await new AxeBuilder({ page }).withTags(["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22aa"]).analyze();
    expect(results.violations.map((v) => `${label} ${v.id}: ${v.nodes.map((n) => n.target.join(" ")).join(", ")}`)).toEqual([]);
  }

  /** Stubs github.com and returns the `state` the app sent there. */
  async function connect(page: Page): Promise<URL> {
    await page.route("https://github.com/**", (route) => route.fulfill({ status: 200, contentType: "text/html", body: "<title>GitHub</title>" }));
    await page.getByRole("button", { name: "Connect GitHub" }).click();
    await page.waitForURL(/^https:\/\/github\.com\//);
    return new URL(page.url());
  }

  test("connecting sends a per-user state to GitHub, and the callback refuses a state that isn't yours", async ({ page, browser }) => {
    const problems = watchConsole(page);
    const student = await createStudent({ domain: "nutech.edu.pk", fullName: "Gul GitHub" });
    await signInWithPassword(page, student.email, student.password);
    await page.goto("/settings");
    await page.getByRole("main").getByRole("link", { name: /^GitHub/ }).click();
    await expect(page.getByRole("heading", { level: 1, name: "GitHub" })).toBeVisible();
    await axe(page, "settings/github (not connected)");

    const github = await connect(page);
    expect(github.pathname).toBe("/apps/skilient-e2e/installations/new");
    const state = github.searchParams.get("state") ?? "";
    expect(state).toMatch(/^[0-9a-f]{32}$/);

    // Another student's session can't use this state.
    const other = await createStudent({ domain: "nutech.edu.pk", fullName: "Other Student" });
    const otherPage = await (await browser.newContext()).newPage();
    await signInWithPassword(otherPage, other.email, other.password);
    await otherPage.goto(`/api/github/callback?code=stolen&installation_id=1&state=${state}`);
    await expect(otherPage).toHaveURL(/\/settings\/github\?github=state$/);
    await expect(otherPage.getByRole("main").getByRole("alert")).toContainText("expired or was opened in another account");

    // The right student with the right state gets as far as the Edge Function.
    await page.goto(`/api/github/callback?code=abc123&installation_id=1&setup_action=install&state=${state}`);
    await expect(page).toHaveURL(/\/settings\/github\?github=failed$/);
    await expect(page.getByRole("main").getByRole("alert")).toContainText("Couldn't connect GitHub");
    // The state is single-use.
    await page.goto(`/api/github/callback?code=abc123&state=${state}`);
    await expect(page).toHaveURL(/\/settings\/github\?github=state$/);
    const accounts = await serviceSql("work")`select user_id from work.github_accounts where user_id = any(${[student.id, other.id]}::uuid[])`;
    expect(accounts).toEqual([]);
    expect(problems).toEqual([]);
  });

  test("a connected student sees their repositories, can exclude one and can disconnect", async ({ page, browser }) => {
    const student = await createStudent({ domain: "nutech.edu.pk", fullName: "Hina Connected" });
    const { login } = await seedConnection(student);
    await signInWithPassword(page, student.email, student.password);
    await page.goto("/settings/github");
    await expect(page.getByRole("heading", { name: `Connected as @${login}` })).toBeVisible();
    await expect(page.getByText(/Up to date: 2 repos/)).toBeVisible();
    await expect(page.getByText(`${login}/secret-robot`)).toBeVisible();
    await axe(page, "settings/github (connected)");

    const exclude = page.getByRole("switch", { name: "club/website" });
    await exclude.click();
    await expect(page.getByTestId("exclude-repo-dialog")).toBeVisible();
    await page.getByTestId("confirm-dialog-confirm").click();
    await expect(page.getByText("Excluded")).toBeVisible();
    // The switch flips at once and stays disabled until the save finishes; reload after that.
    await expect(exclude).toBeEnabled();
    await page.reload();
    await expect(page.getByRole("switch", { name: "club/website" })).not.toBeChecked();

    // A classmate never sees the private repository's name, even on the same university.
    const classmate = await createStudent({ domain: "nutech.edu.pk", fullName: "Classmate" });
    const classmatePage = await (await browser.newContext()).newPage();
    await signInWithPassword(classmatePage, classmate.email, classmate.password);
    await classmatePage.goto(`/profile/${student.username}`);
    await expect(classmatePage.getByRole("heading", { level: 1, name: "Hina Connected" })).toBeVisible();
    expect(await classmatePage.content()).not.toContain("secret-robot");

    await page.getByRole("button", { name: "Disconnect" }).click();
    await page.getByRole("dialog").getByRole("button", { name: "Disconnect" }).click();
    await expect(page.getByRole("button", { name: "Connect GitHub" })).toBeVisible();
    const data = await serviceSql("work")`select repo_id from work.github_user_repos where user_id = ${student.id}`;
    expect(data).toEqual([]);
  });

  test("skills show their level to classmates, and their evidence and next step to the owner", async ({ page, browser }) => {
    const problems = watchConsole(page);
    const student = await createStudent({ domain: "nutech.edu.pk", fullName: "Sana Skills" });
    const { login, repos } = await seedConnection(student);
    const sha = (n: number) => n.toString(16).padStart(40, "a");
    const days = [3, 2, 1].map((d) => new Date(Date.now() - d * 86_400_000).toISOString());
    await seedCommits(student, repos[0]!, "python", sha, days, { held: days[2] });
    await serviceSql("work")`insert into work.skill_evidence (user_id, skill_id, repo_id, sha, detectors, paths, lines, occurred_at)
      values (${student.id}, 'fastapi', ${repos[0]!}, ${sha(1)}, ${["import"]}, ${["app/m0.py"]}, 0, ${days[0]!})`;
    await serviceSql("work")`insert into work.user_skills (user_id, skill_id, level, active_days, lines, hits, repos, last_used_at) values
      (${student.id}, 'python', 2, 3, 180, 0, 1, ${days[2]!}),
      (${student.id}, 'fastapi', 1, 1, 0, 1, 1, ${days[0]!})`;

    // The owner: grouped chips, the drawer with counts, evidence and the next step.
    await signInWithPassword(page, student.email, student.password);
    await page.goto(`/profile/${student.username}/skills`);
    await expect(page.getByRole("heading", { name: "Languages" })).toBeVisible();
    await expect(page.getByText("Some of your activity is being reviewed (1 commit)")).toBeVisible();
    await axe(page, "profile/skills (owner)");
    await page.getByRole("button", { name: /^FastAPI\b.*, level 1/ }).click();
    const drawer = page.getByRole("dialog", { name: "FastAPI" });
    await expect(drawer.getByText("Active days", { exact: true })).toBeVisible();
    await expect(drawer.getByText("To reach L2, commit it on 2 more days (1 of 3) and import or add it in 2 more commits (1 of 3).")).toBeVisible();
    await expect(drawer.getByText(`${login}/secret-robot`)).toBeVisible();
    await expect(drawer.getByRole("link", { name: /^aaaaaaa/ })).toHaveAttribute("href", new RegExp(`/${login}/secret-robot/commit/`));
    await axe(page, "skill drawer (owner)");
    await page.keyboard.press("Escape");
    await expect(drawer).toBeHidden();
    await page.goto(`/profile/${student.username}`);
    await expect(page.getByRole("heading", { name: "Top skills" })).toBeVisible();
    await expect(page.getByRole("link", { name: new RegExp(`${login} on GitHub`) })).toHaveAttribute("href", `https://github.com/${login}`);
    await page.goto("/settings/github");
    await expect(page.getByText("Some of your activity is being reviewed")).toBeVisible();

    // A classmate: the level and when it was last used, never the evidence or the counts.
    const classmate = await createStudent({ domain: "nutech.edu.pk", fullName: "Classmate Viewer" });
    const other = await (await browser.newContext()).newPage();
    await signInWithPassword(other, classmate.email, classmate.password);
    await other.goto(`/profile/${student.username}/skills`);
    await other.getByRole("button", { name: /^Python\b.*, level 2: Written by them/ }).click();
    const theirs = other.getByRole("dialog", { name: "Python" });
    await expect(theirs.getByText("The commits behind this level are private to Sana.")).toBeVisible();
    // The owner-only counts (exact labels: the L2 rule itself mentions "lines of code").
    await expect(theirs.getByText("Lines of code", { exact: true })).toHaveCount(0);
    await expect(theirs.getByText("Active days", { exact: true })).toHaveCount(0);
    expect(await other.content()).not.toContain("secret-robot");
    await expect(other.getByText("being reviewed")).toHaveCount(0);
    await axe(other, "skill drawer (classmate)");
    expect(problems).toEqual([]);
  });

  test("onboarding offers Connect GitHub, and skipping still works", async ({ page }) => {
    const student = await createStudent({ domain: "nu.edu.pk", fullName: "Onboarding GitHub", onboarded: false });
    // The first two steps through people, so the wizard resumes at GitHub.
    const people = client(PeopleService, student.token);
    const ob = await people.getOnboarding({});
    await people.saveUniversityStep({ universityId: ob.profile?.universityId || ob.universities[0]?.id || "", department: "Computer Science", graduationYear: 2027, programme: "", campus: "" });
    await people.saveProfileStep({ username: `e2e_${randomUUID().slice(0, 8)}`, bio: "" });
    // Identity's gate copy follows people's event; sign in once it has the saved step.
    await expect
      .poll(async () => (await serviceSql("identity")<{ s: number }[]>`select onboarding_step as s from identity.profile_facts where user_id = ${student.id}`)[0]?.s, { timeout: 15_000 })
      .toBe(3);
    await signInWithPassword(page, student.email, student.password);
    await expect(page).toHaveURL(/\/onboarding\/github$/);
    await expect(page.getByRole("button", { name: "Connect GitHub" })).toBeVisible();
    await axe(page, "onboarding/github");
    await page.getByRole("button", { name: "Skip for now" }).click();
    await expect(page).toHaveURL(/\/onboarding\/skills$/);
  });
});

test.describe("GitHub webhook @slice-c", () => {
  const secret = process.env.GITHUB_WEBHOOK_SECRET;
  test.skip(!hasBackend || !secret, "needs the local stack and a webhook secret");
  test.beforeEach(({}, info) => {
    test.skip(info.project.name !== "desktop", "runs once");
  });

  test("refuses a bad signature, records a delivery once and ignores its replay", async ({ request }) => {
    const body = JSON.stringify({ action: "removed", installation: { id: 1 }, repositories_removed: [{ id: 1 }] });
    const signature = `sha256=${createHmac("sha256", secret!).update(body).digest("hex")}`;
    const delivery = randomUUID();
    const headers = { "content-type": "application/json", "x-github-event": "installation_repositories", "x-github-delivery": delivery };

    const bad = await request.post("/api/github/webhook", { data: body, headers: { ...headers, "x-hub-signature-256": "sha256=00" } });
    expect(bad.status()).toBe(401);
    const first = await request.post("/api/github/webhook", { data: body, headers: { ...headers, "x-hub-signature-256": signature } });
    expect(first.status()).toBe(202);
    const replay = await request.post("/api/github/webhook", { data: body, headers: { ...headers, "x-hub-signature-256": signature } });
    expect(replay.status()).toBe(202);
    const ping = await request.post("/api/github/webhook", {
      data: body,
      headers: { ...headers, "x-github-event": "ping", "x-hub-signature-256": signature },
    });
    expect(ping.status()).toBe(200);
  });
});
