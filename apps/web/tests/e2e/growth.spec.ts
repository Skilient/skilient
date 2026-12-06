import AxeBuilder from "@axe-core/playwright";
import { createHash } from "node:crypto";
import { WorkService } from "@skilient/contracts/work/v1/work_pb";
import { expect, test, type Browser, type Page } from "@playwright/test";
import { client, createStudent, hasBackend, serviceSql, signInWithPassword, watchConsole, type TestStudent } from "./support";
import { eventually, runJob, seedCommits, seedConnection, workKnows } from "./proof-helpers";
import { befriend } from "./social-helpers";

/**
 * Phase 17 (PRD 5.32) done-whens, through the app: a path shows the starter order with no data and
 * the data order once 10 seniors qualify; a task linked to a repository that proves the skill
 * completes without a peer (the github-worker's own run is tests/worker/github-worker.test.ts;
 * here its check runs over a direct connection); a peer can't review a friend's task; a swap with a
 * confirmed session issues exactly one Taught entry. (Every cross-user write is refused in pgTAP 59.)
 * Axe in both themes on every new screen.
 */
const RULES = ["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22aa"];

test.describe("Growth: paths, proof tasks, skill swap @slice-c", () => {
  test.skip(!hasBackend, "needs the E2E stack (pnpm --filter @skilient/e2e-stack serve)");
  test.beforeEach(({}, info) => {
    test.skip(info.project.name !== "desktop", "account flows run once, on desktop");
  });
  test.use({ timezoneId: "Asia/Karachi" });

  const work = () => serviceSql("work");

  async function axeBothThemes(page: Page, label: string) {
    for (const scheme of ["light", "dark"] as const) {
      await page.emulateMedia({ colorScheme: scheme });
      await page.reload();
      await expect(page.locator("html")).toHaveClass(new RegExp(scheme));
      const results = await new AxeBuilder({ page }).withTags(RULES).analyze();
      expect(results.violations.map((v) => `${label} (${scheme}) ${v.id}: ${v.nodes.map((n) => n.target.join(" ")).join(", ")}`)).toEqual([]);
    }
    await page.emulateMedia({ colorScheme: "light" });
  }

  async function pageFor(browser: Browser, who: TestStudent): Promise<Page> {
    const page = await (await browser.newContext({ timezoneId: "Asia/Karachi" })).newPage();
    await signInWithPassword(page, who.email, who.password);
    return page;
  }

  test("paths: starter order, then the data order at 10 seniors; a GitHub-proved task; a peer never reviews a friend", async ({ browser }) => {
    test.setTimeout(300_000);
    const tag = Math.random().toString(36).slice(2, 7);
    const student = await createStudent({ domain: "nutech.edu.pk", fullName: `Hira Path ${tag}` });
    const peer = await createStudent({ domain: "nu.edu.pk", fullName: `Rehan Peer ${tag}` });
    const friend = await createStudent({ domain: "nutech.edu.pk", fullName: `Faraz Friend ${tag}` });
    const seniors = Array.from({ length: 10 }, () => crypto.randomUUID());

    // A run that timed out never reached its cleanup: drop its seniors first.
    const dropSeniors = async () => {
      await work()`delete from work.user_skills where user_id in (select user_id from work.members where department_hash = 'e2e-path-senior')`;
      await work()`delete from work.ranking_tiers where user_id in (select user_id from work.members where department_hash = 'e2e-path-senior')`;
      await work()`delete from work.members where department_hash = 'e2e-path-senior'`;
    };
    await dropSeniors();
    await runJob("work", "paths-weekly");
    try {
      // --- The starter path ------------------------------------------------------------
      const page = await pageFor(browser, student);
      const problems = watchConsole(page);
      await page.goto("/me/paths?role=devops");
      await expect(page.getByRole("heading", { name: "Paths", exact: true })).toBeVisible();
      await expect(page.getByTestId("path-source")).toContainText("Starter path");
      await expect(page.getByTestId("path-square").first()).toHaveAttribute("data-skill", "shell");
      await expect(page.getByTestId("paths-no-github")).toBeVisible();
      await axeBothThemes(page, "/me/paths");

      // --- 10 seniors (Shine, 7 of DevOps' 11 skills at L2 (60%, rounded up), Docker first) switch it -----------
      // Their rows, as work's copies of people and ranking leave them (the weekly job reads only work's own schema).
      await work()`insert into work.members (user_id, role, status, onboarding_complete, department_hash) select x, 'student', 'active', true, 'e2e-path-senior' from unnest(${seniors}::uuid[]) x`;
      await work()`insert into work.ranking_tiers (user_id, tier, ranked) select x, 'shine', true from unnest(${seniors}::uuid[]) x`;
      await work()`insert into work.user_skills (user_id, skill_id, level, l2_at)
                select x, s.skill, 2, now() - interval '300 days' + make_interval(days => s.d)
                  from unnest(${seniors}::uuid[]) x,
                       (values ('docker', 0), ('shell', 20), ('github-actions', 40), ('nginx', 60), ('terraform', 80), ('aws', 100), ('docker-compose', 120)) as s(skill, d)`;
      await runJob("work", "paths-weekly");
      await page.reload();
      await expect(page.getByTestId("path-source")).toContainText("Based on 10 seniors' records");
      await expect(page.getByTestId("path-square").first()).toHaveAttribute("data-skill", "docker");

      // Follow it; the progress card's next step points at the next square.
      await page.getByTestId("follow-devops").click();
      await expect(page.getByTestId("unfollow-devops")).toBeVisible();
      await expect(page.locator('[data-testid="path-square"][data-state="next"]')).toHaveAttribute("data-skill", "docker");

      // --- A proof task proved by GitHub, without a peer ----------------------------------
      // The drawer offers at most 3 tasks: earlier runs' test tasks are switched off first.
      await work()`update work.proof_tasks set active = false where title like 'Ship a container %' or title like 'Chart a service %'`;
      await work()`
        insert into work.proof_tasks (skill_id, title, difficulty, brief, checklist)
        values ('docker', ${`Ship a container ${tag}`}, 'starter', 'Write a Dockerfile for one of your projects so it runs with one command anywhere.',
                ${work().json(["docker build works from a clean checkout", "The image runs as a non-root user", "The README has the command"])})`;
      const { login, repos } = await seedConnection(student);
      await page.reload();
      await page.locator('[data-testid="path-square"][data-skill="docker"]').click();
      const drawer = page.getByTestId("skill-drawer");
      await expect(drawer).toBeVisible();
      await expect(drawer).toContainText("Why it's here");
      await drawer.getByTestId("drawer-task").filter({ hasText: `Ship a container ${tag}` }).getByTestId("start-task").click();
      await page.waitForURL(/\/me\/tasks\/[0-9a-f-]{36}$/);
      await expect(page.getByTestId("task-status")).toHaveText("Started");
      await axeBothThemes(page, "/me/tasks/[id]");
      await page.getByTestId("task-repo").selectOption({ label: `${login}/secret-robot` });
      await page.getByTestId("task-submit").click();
      await expect(page.getByTestId("task-status")).toHaveText("Verifying with GitHub");
      // The rescan finds a counted Docker commit made since the task started; the proof-tasks tick (after GitHub's
      // wait) runs the check, as the harvest does after a recompute.
      await seedCommits(student, repos[0]!, "docker", (n) => createHash("sha1").update(`docker-${tag}-${n}`).digest("hex"), [new Date().toISOString()]);
      const ghAttempt = page.url().split("/").pop()!;
      await work()`update work.task_attempts set submitted_at = now() - interval '2 hours' where id = ${ghAttempt}`;
      await runJob("work", "proof-tasks-tick");
      await page.reload();
      await expect(page.getByTestId("task-done")).toContainText("verified by GitHub");
      const [{ n: peersAsked }] = await work()<{ n: number }[]>`select count(*)::int as n from work.task_reviews where attempt_id = ${ghAttempt}`;
      expect(peersAsked).toBe(0);
      // The Record entry is credentials' own, issued from work's task.completed event.
      const entry = await eventually("the proof task's Record entry", async () => {
        const [e] = await serviceSql("credentials")<{ kind: string; issuer_name: string }[]>`select kind, issuer_name from credentials.record_entries where source_id = ${ghAttempt}`;
        return e;
      });
      expect(entry).toEqual({ kind: "proof_task", issuer_name: "Skilient" });

      // --- A peer can't review a friend's task --------------------------------------------
      // Helm at L2 for the peer and the friend only, so the offer is theirs to get.
      await workKnows([student.id, peer.id, friend.id]);
      await work()`delete from work.user_skills where skill_id = 'helm' and level >= 2 and user_id not in (${peer.id}, ${friend.id})`;
      await work()`insert into work.user_skills (user_id, skill_id, level) values (${peer.id}, 'helm', 2), (${friend.id}, 'helm', 2)`;
      await befriend(student, friend);
      await eventually("work's copy of the friendship", async () => (await work()`select 1 from work.friendships where user_id_a = least(${student.id}::uuid, ${friend.id}::uuid) and user_id_b = greatest(${student.id}::uuid, ${friend.id}::uuid)`).length > 0);
      const [helmTask] = await work()<{ id: string }[]>`
        insert into work.proof_tasks (skill_id, title, difficulty, brief, checklist)
        values ('helm', ${`Chart a service ${tag}`}, 'core', 'Package one of your services as a Helm chart with values for two environments.',
                ${work().json(["The chart installs with helm install", "Values differ for staging and production", "The README explains the values"])})
        returning id::text`;
      const studentWork = client(WorkService, student.token);
      const { attemptId: attempt } = await studentWork.startTask({ taskId: helmTask!.id });
      await studentWork.linkTaskRepo({ attemptId: attempt, repoId: BigInt(repos[0]!) });
      await studentWork.submitTask({ attemptId: attempt });
      await work()`update work.task_attempts set submitted_at = now() - interval '2 hours' where id = ${attempt}`;
      await runJob("work", "proof-tasks-tick");
      const offered = await work()<{ reviewer_id: string }[]>`select reviewer_id::text from work.task_reviews where attempt_id = ${attempt}`;
      expect(offered.map((r) => r.reviewer_id)).toEqual([peer.id]);

      // The friend, even with an offer forced in, is refused.
      const [forced] = await work()<{ id: string }[]>`insert into work.task_reviews (attempt_id, reviewer_id, round) values (${attempt}, ${friend.id}, 1) returning id::text`;
      const friendPage = await pageFor(browser, friend);
      await friendPage.goto(`/me/tasks/reviews/${forced.id}`);
      await friendPage.getByTestId("review-accept").click();
      await expect(friendPage.getByText("You can't review this task.")).toBeVisible();

      // The peer accepts from /me/paths, then confirms against the checklist.
      const peerPage = await pageFor(browser, peer);
      await peerPage.goto("/me/paths");
      await peerPage.getByTestId("review-offers").getByRole("link").first().click();
      await expect(peerPage.getByRole("heading", { level: 1 })).toContainText(`Can you check Hira's Helm task?`);
      await axeBothThemes(peerPage, "/me/tasks/reviews/[id]");
      await peerPage.getByTestId("review-accept").click();
      await expect(peerPage.getByTestId("review-tick")).toHaveCount(3);
      for (const tick of await peerPage.getByTestId("review-tick").all()) await tick.click();
      await peerPage.getByTestId("review-confirm").click();
      await expect(peerPage.getByTestId("review-closed")).toContainText("You confirmed this task");
      const [peerDone] = await work()<{ verified_by: string }[]>`select verified_by from work.task_attempts where id = ${attempt}`;
      expect(peerDone.verified_by).toBe("peer");
      expect(problems).toEqual([]);
    } finally {
      await dropSeniors();
      await runJob("work", "paths-weekly");
      await work()`update work.proof_tasks set active = false where title like ${`% ${tag}`}`;
    }
  });

  test("skill swap: request, accept, DM, a confirmed session, a thank-you note, one Taught entry", async ({ browser }) => {
    test.setTimeout(240_000);
    const tag = Math.random().toString(36).slice(2, 7);
    const teacher = await createStudent({ domain: "nutech.edu.pk", fullName: `Ayesha Teach ${tag}` });
    const learner = await createStudent({ domain: "nutech.edu.pk", fullName: `Hira Learn ${tag}` });
    await workKnows([teacher.id, learner.id]);
    await work()`insert into work.user_skills (user_id, skill_id, level) values (${teacher.id}, 'kotlin', 3)
              on conflict (user_id, skill_id) do update set level = 3`;

    // The teacher offers Kotlin (L3 verified).
    const tPage = await pageFor(browser, teacher);
    const problems = watchConsole(tPage);
    await tPage.goto("/swaps?tab=teach");
    await tPage.getByTestId("offer-kotlin").click();
    await expect(tPage.locator('[data-testid="teachable"][data-skill="kotlin"]')).toContainText("Offered");
    await axeBothThemes(tPage, "/swaps (teach)");

    // The learner wants Kotlin, finds the teacher, asks.
    const lPage = await pageFor(browser, learner);
    await lPage.goto("/swaps");
    await lPage.getByTestId("want-skill").fill("Kotlin");
    await lPage.locator('[data-testid="want-skill-option"][data-skill="kotlin"]').click();
    await lPage.getByTestId("want-add").click();
    const row = lPage.getByTestId("teacher").filter({ hasText: `Ayesha Teach ${tag}` });
    await expect(row).toContainText("L3 Kotlin");
    await axeBothThemes(lPage, "/swaps (learn)");
    await row.getByTestId("swap-ask").click();
    await lPage.getByTestId("swap-note").fill("I want to build an Android app.");
    await lPage.getByTestId("swap-times").fill("Weekday evenings");
    await lPage.getByTestId("swap-send").click();
    await expect(row.getByText("Asked")).toBeVisible();

    // The teacher accepts: a DM opens.
    await tPage.goto("/swaps?tab=teach");
    await tPage.getByTestId("swap-request").filter({ hasText: `Hira Learn ${tag}` }).getByTestId("swap-accept").click();
    await expect(tPage.getByTestId("swap-request").filter({ hasText: `Hira Learn ${tag}` })).toHaveCount(0);
    // The DM is messaging's, allowed on demand once work's swap event lands in messaging.dm_allowances.
    const [swap] = await work()<{ id: string; status: string }[]>`
      select id::text, status from work.swaps where teacher_id = ${teacher.id} and learner_id = ${learner.id}`;
    expect(swap?.status).toBe("accepted");
    const [a, b] = [teacher.id, learner.id].sort();
    await eventually("the swap's DM allowance", async () => {
      const [row] = await serviceSql("messaging")<{ reason: string }[]>`
        select reason from messaging.dm_allowances where user_id_a = ${a}::uuid and user_id_b = ${b}::uuid and reason = 'swap'`;
      return row ?? null;
    });

    // The learner proposes a session; the teacher accepts it.
    await lPage.goto(`/swaps/${swap.id}`);
    await expect(lPage.getByTestId("swap-chat")).toBeVisible();
    const at = new Date(Date.now() + 2 * 86_400_000 + 5 * 3_600_000).toISOString().slice(0, 16); // UTC+5 wall time
    // Filled again until it sticks: a fill that lands before hydration is reset by React.
    await expect(async () => {
      await lPage.getByTestId("session-at").fill(at);
      await lPage.getByTestId("session-place").fill("Library, room 2");
      await expect(lPage.getByTestId("session-at")).toHaveValue(at, { timeout: 1_000 });
    }).toPass();
    await lPage.getByTestId("session-propose").click();
    await expect(lPage.getByTestId("swap-session")).toContainText("Proposed");
    await tPage.goto(`/swaps/${swap.id}`);
    await tPage.getByTestId("session-accept").click();
    await expect(tPage.getByTestId("swap-session")).toContainText("Booked");

    // It happened: the learner confirms 90 minutes with a thank-you note.
    await work()`update work.swap_sessions set starts_at = now() - interval '3 hours' where swap_id = ${swap.id}`;
    await lPage.reload();
    await axeBothThemes(lPage, "/swaps/[id]");
    await lPage.getByTestId("confirm-minutes").fill("90");
    await lPage.getByTestId("confirm-note").fill("Thank you, coroutines finally make sense!");
    await lPage.getByTestId("confirm-session").click();
    await expect(lPage.getByTestId("swap-session")).toContainText("Happened");

    // The teacher approves the note and ends the swap.
    await tPage.reload();
    await tPage.getByTestId("note-approve").click();
    await expect(tPage.getByTestId("swap-note")).toContainText("On the profile");
    await tPage.getByTestId("swap-end").click();
    await tPage.getByTestId("confirm-dialog-confirm").click();
    await expect(tPage.getByTestId("swap-closed")).toBeVisible();

    const entries = await eventually("the Taught entry", async () => {
      const rows = await serviceSql("credentials")<{ title: string; line: string; user_id: string }[]>`
        select title, evidence ->> 'line' as line, user_id::text from credentials.record_entries where kind = 'taught' and source_id = ${swap.id}`;
      return rows.length ? rows : null;
    });
    expect(entries).toEqual([{ title: "Taught Kotlin to Hira", line: "1 session · 1.5 h", user_id: teacher.id }]);

    // The note is on the teacher's profile for others.
    await lPage.goto(`/profile/${teacher.username}`);
    await expect(lPage.getByTestId("swap-notes")).toContainText("Thank you, coroutines finally make sense!");
    expect(problems).toEqual([]);
  });
});
