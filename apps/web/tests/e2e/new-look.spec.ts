import AxeBuilder from "@axe-core/playwright";
import { expect, test, type Browser, type Page } from "@playwright/test";
import { SWEEP, sweepPath, type SweepFixtures, type SweepRole } from "./sweep-routes";
import { ContentService } from "@skilient/contracts/content/v1/content_pb";
import { PeopleService } from "@skilient/contracts/people/v1/people_pb";
import { WorkService } from "@skilient/contracts/work/v1/work_pb";
import { client, createStudent, hasBackend, signInWithPassword, watchConsole, type TestStudent } from "./support";

/**
 * Phase 14 "New look" (decisions 2026-11-02, "How the app looks"): the shell (two-tier sidebar,
 * header with ⌘K, phone dock), the post card's ⋯ menu and Share stub, and axe on every screen in
 * light and dark: every visitor, student and faculty page in tests/e2e/sweep-routes.ts. /ops keeps
 * PRD 9 and has its own axe sweep (ops-shell.spec.ts).
 */
const RULES = ["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22aa"];

async function studentWithContent(): Promise<{ student: TestStudent; fixtures: Partial<SweepFixtures> }> {
  const student = await createStudent({ domain: "nutech.edu.pk", fullName: "Neha Look" });
  const [venture, post, profile] = await Promise.all([
    client(WorkService, student.token).createVenture({ type: "project", title: "Look timetable", description: "A timetable planner for the new look." }),
    client(ContentService, student.token).createPost({ type: "general", audience: "university", body: "Look post" }),
    client(PeopleService, student.token).getMyProfile({}),
  ]);
  const unis = await client(PeopleService, student.token).listUniversities({ domain: "nutech.edu.pk" });
  const uniSlug = unis.universities.find((u) => u.id === profile.universityId)?.slug ?? "";
  return { student, fixtures: { username: student.username, studentId: student.id, venture: venture.ventureId, post: post.postId, uniSlug } };
}

async function axeSweep(browser: Browser, who: TestStudent | null, role: SweepRole, fixtures: Partial<SweepFixtures>, colorScheme: "light" | "dark") {
  const failures: string[] = [];
  {
    // Less motion: every screen is measured in its end state (the welcome film would otherwise be mid-way).
    const page = await (await browser.newContext({ colorScheme, reducedMotion: "reduce" })).newPage();
    if (who) await signInWithPassword(page, who.email, who.password);
    for (const entry of SWEEP.filter((s) => s.role === role)) {
      const path = sweepPath(entry, fixtures);
      await page.goto(path, { waitUntil: "load" });
      await page.waitForLoadState("networkidle", { timeout: 3_000 }).catch(() => undefined);
      // Let first-paint motion settle so contrast is measured on the end state.
      await page.waitForTimeout(200);
      const results = await new AxeBuilder({ page }).withTags(RULES).analyze();
      for (const v of results.violations) failures.push(`${path} (${colorScheme}) ${v.id}: ${v.nodes.slice(0, 3).map((n) => n.target.join(" ")).join(", ")}`);
    }
    await page.context().close();
  }
  expect(failures).toEqual([]);
}

test.describe("New look: axe on every screen, light and dark", () => {
  test.skip(!hasBackend, "needs the local Supabase stack");
  test.beforeEach(({}, info) => {
    test.skip(info.project.name !== "desktop", "runs once, on desktop");
  });

  // One test per role and theme, so each stays well inside its timeout on a busy CI shard.
  for (const scheme of ["light", "dark"] as const) {
    test(`visitor pages (${scheme})`, async ({ browser }) => {
      test.setTimeout(400_000);
      await axeSweep(browser, null, "visitor", {}, scheme);
    });

    test(`student pages (${scheme})`, async ({ browser }) => {
      test.setTimeout(600_000);
      const { student, fixtures } = await studentWithContent();
      await axeSweep(browser, student, "student", fixtures, scheme);
    });

    test(`faculty pages (${scheme})`, async ({ browser }) => {
      test.setTimeout(400_000);
      // The faculty portal waits (decision 11 of 2026-11-22).
      test.skip(true, "the faculty portal waits");
      void browser;
    });
  }
});

test.describe("New look: the shell", () => {
  test.skip(!hasBackend, "needs the local Supabase stack");

  async function signedIn(page: Page) {
    const { student, fixtures } = await studentWithContent();
    await signInWithPassword(page, student.email, student.password);
    return { student, fixtures };
  }

  test("⌘K jumps anywhere; the rail and its levels follow the place", async ({ page }, info) => {
    test.skip(info.project.name !== "desktop", "the rail is desktop and tablet");
    const problems = watchConsole(page);
    await signedIn(page);
    await page.goto("/feed");
    // The badge may count openings other tests created ("Openings, 3 waiting").
    await expect(page.getByTestId("nav-openings")).toHaveAttribute("aria-label", /^Openings(, \d+ waiting)?$/);
    await page.keyboard.press("Control+k");
    const menu = page.getByTestId("command-menu");
    await expect(menu).toBeVisible();
    await menu.getByRole("combobox").fill("score");
    await expect(menu.getByRole("option", { name: /Score/ })).toBeVisible();
    await page.keyboard.press("Enter");
    await page.waitForURL(/\/me\/score$/);
    await expect(page.getByTestId("nav-me")).toHaveAttribute("aria-current", "page");
    await expect(page.getByTestId("sidebar-levels").getByRole("link", { name: "Score" })).toHaveAttribute("aria-current", "page");
    // The search well opens the same menu, and Escape closes it.
    await page.getByTestId("command-trigger").click();
    await expect(menu).toBeVisible();
    await page.keyboard.press("Escape");
    await expect(menu).toHaveCount(0);
    expect(problems).toEqual([]);
  });

  test("the phone dock has the five places, Openings among them", async ({ page }, info) => {
    test.skip(info.project.name !== "phone", "the dock is for phones");
    await signedIn(page);
    await page.goto("/feed");
    for (const key of ["home", "openings", "ventures", "chat", "me"]) await expect(page.getByTestId(`tab-${key}`)).toBeVisible();
    await expect(page.getByTestId("tab-home")).toHaveAttribute("aria-current", "page");
    await page.getByTestId("tab-ventures").click();
    await page.waitForURL(/\/ventures$/);
    await expect(page.getByTestId("tab-ventures")).toHaveAttribute("aria-current", "page");
  });

  test("a post: Comment and Share stay visible; Not for me, Mute and Report sit in ⋯", async ({ browser }, info) => {
    test.skip(info.project.name !== "desktop", "account flows run once, on desktop");
    const author = await signedIn(await (await browser.newContext()).newPage());
    const reader = await createStudent({ domain: "nutech.edu.pk", fullName: "Rafay Reader" });
    const page = await (await browser.newContext()).newPage();
    await signInWithPassword(page, reader.email, reader.password);
    await page.goto(`/post/${author.fixtures.post}`);
    const card = page.getByTestId("post").first();
    // Share opens the share-to-chat sheet (phase 18).
    await expect(card.getByTestId("post-share")).toHaveAttribute("aria-haspopup", "dialog");
    await expect(card.getByRole("menuitem", { name: "Not for me" })).toHaveCount(0);
    await card.getByRole("button", { name: "More for this post" }).click();
    await expect(card.getByRole("button", { name: "More for this post" })).toHaveAttribute("aria-expanded", "true");
    for (const name of ["Not for me", "Mute Neha", "Report"]) await expect(card.getByRole("menuitem", { name })).toBeVisible();
    await page.keyboard.press("Escape");
    await expect(card.getByRole("menuitem", { name: "Not for me" })).toHaveCount(0);
  });
});
