import AxeBuilder from "@axe-core/playwright";
import { expect, test, type Page } from "@playwright/test";
import { BillingService } from "@skilient/contracts/billing/v1/billing_pb";
import { client, createStudent, hasBackend, serviceSql, signInWithPassword, type TestStudent } from "./support";
import { AccountRole, freeUniversity, roleAccount, staffSession, staffToken, twoFactorPage, until } from "./staff-helpers";

/**
 * Phase 9 (PRD 5.23): a university official signs up, turns on two-factor and claims an unclaimed
 * university with a letter; Skilient accounts staff approve it; the owner runs the portal (a colour
 * failing contrast is refused, departments, an announcement, an event); on Growth (a test plan set
 * by SQL) a record view is logged; a student RSVPs and opens the ecosphere. Every new screen is
 * checked with axe in both themes.
 */
test.describe("University portal @slice-d", { tag: "@portals" }, () => {
  test.skip(!hasBackend, "needs the E2E stack (pnpm --filter @skilient/e2e-stack serve)");
  test.beforeEach(({}, info) => {
    test.skip(info.project.name !== "desktop", "account flows run once, on desktop");
  });
  test.describe.configure({ mode: "serial", timeout: 240_000 });

  const RULES = ["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22aa"];

  async function axeBothThemes(page: Page, label: string) {
    for (const scheme of ["light", "dark"] as const) {
      await page.emulateMedia({ colorScheme: scheme });
      await page.reload();
      await expect(page).toHaveTitle(/\S/);
      await expect(page.locator("html")).toHaveClass(new RegExp(scheme));
      const results = await new AxeBuilder({ page }).withTags(RULES).analyze();
      expect(results.violations.map((v) => `${label} (${scheme}) ${v.id}: ${v.nodes.map((n) => n.target.join(" ")).join(", ")}`)).toEqual([]);
    }
  }

  const tag = Math.random().toString(36).slice(2, 8);
  let uni = { id: "", domain: "", slug: "" };
  let owner: TestStudent;
  let student: TestStudent;
  let ownerPage: Page;

  test.beforeAll(async () => {
    test.skip(!hasBackend);
    // An unclaimed university with one domain that admits both students and staff (people's seeded HEC list).
    const row = await freeUniversity("start");
    uni = { id: row.id, domain: row.domain, slug: row.slug };
    owner = await roleAccount(AccountRole.UNIVERSITY_ADMIN, `registrar-${tag}@${uni.domain}`, "Rida Registrar");
    student = await createStudent({ domain: uni.domain, fullName: "Sami Student" });
  });

  test("an official claims the university and staff approve it", async ({ browser }) => {
    ownerPage = await twoFactorPage(browser, owner);
    await ownerPage.goto("/uni");
    await ownerPage.waitForURL("**/uni/claim");
    await expect(ownerPage.getByTestId("claim-form")).toBeVisible();
    await axeBothThemes(ownerPage, "claim");
    await ownerPage.getByLabel("Your job title").fill("Registrar");
    await ownerPage.getByLabel("Authorisation letter or signed MoU").setInputFiles({ name: "letter.pdf", mimeType: "application/pdf", buffer: Buffer.from("%PDF-1.4\n1 0 obj<<>>endobj\ntrailer<<>>\n%%EOF\n") });
    await ownerPage.getByRole("button", { name: "Send for verification" }).click();
    await expect(ownerPage.getByTestId("claim-pending")).toBeVisible();

    const { page: staffPage } = await staffSession(browser, ["accounts"], { fullName: "Sara Staff" });
    await staffPage.goto("/ops/universities");
    await axeBothThemes(staffPage, "ops universities");
    await staffPage.getByTestId("ops-claims").getByRole("link").filter({ hasText: /./ }).last().click();
    await staffPage.getByLabel("Approve: make them the owner").check();
    await staffPage.getByLabel("Reason (the requester reads it)").fill("Letter matches the registrar's page");
    await staffPage.getByRole("button", { name: "Record decision" }).click();
    await staffPage.waitForURL("**/ops/universities");
    const [claimed] = await serviceSql("market")<{ owner_id: string }[]>`select owner_id::text from market.university_owners where university_id = ${uni.id}`;
    expect(claimed?.owner_id).toBe(owner.id);
  });

  test("the owner runs the portal; a colour failing contrast is refused", async () => {
    await ownerPage.goto("/uni");
    await expect(ownerPage.getByTestId("uni-plan")).toHaveText("Free");
    await axeBothThemes(ownerPage, "uni home");

    await ownerPage.goto("/uni/settings/branding");
    await axeBothThemes(ownerPage, "branding");
    const form = ownerPage.getByTestId("branding-form");
    await form.getByLabel("Light mode").first().fill("#f5f5f5");
    await form.getByRole("button", { name: "Save branding" }).click();
    await expect(form.getByRole("alert")).toContainText("4.5:1");
    await form.getByLabel("Light mode").first().fill("#1f4e79");
    await form.getByRole("button", { name: "Save branding" }).click();
    await expect(form.getByRole("status")).toHaveText("Saved.");

    await ownerPage.goto("/uni/people");
    await ownerPage.getByTestId("add-department").getByLabel("Department name").fill("Computer Science");
    await ownerPage.getByTestId("add-department").getByRole("button", { name: "Add department" }).click();
    await expect(ownerPage.getByTestId("departments")).toContainText("Computer Science");
    await axeBothThemes(ownerPage, "people");

    for (const [path, label] of [
      ["/uni/settings/ecosphere", "ecosphere"], ["/uni/settings/calendar", "calendar"], ["/uni/settings/domains", "domains"],
      ["/uni/settings/admins", "admins"], ["/uni/moderation", "moderation"], ["/uni/students", "students (locked)"],
      ["/uni/dashboard/adoption", "dashboard (locked)"], ["/uni/sponsorship", "sponsorship"], ["/uni/billing", "billing"],
    ] as const) {
      await ownerPage.goto(path);
      await axeBothThemes(ownerPage, label);
    }
    await ownerPage.goto("/uni/settings/admins");
    await expect(ownerPage.getByTestId("seats")).toContainText("1 of 1");

    await ownerPage.goto("/uni/announcements");
    await ownerPage.getByTestId("announce-form").getByLabel("Announcement").fill("Welcome week starts Monday.");
    await ownerPage.getByTestId("announce-form").getByRole("button", { name: "Post announcement" }).click();
    await expect(ownerPage.getByTestId("announcements")).toContainText("Welcome week");
    await axeBothThemes(ownerPage, "announcements");

    await ownerPage.goto("/uni/events");
    const ev = ownerPage.getByTestId("event-form");
    await ev.getByLabel("Title").fill("Career talk");
    const start = new Date(Date.now() + 3 * 86_400_000);
    const pkt = (d: Date) => new Date(d.getTime() + 5 * 3_600_000).toISOString().slice(0, 16);
    await ev.getByLabel("Starts").fill(pkt(start));
    await ev.getByLabel("Ends").fill(pkt(new Date(start.getTime() + 2 * 3_600_000)));
    await ev.getByLabel("Place").fill("Main hall");
    await ev.getByRole("button", { name: "Create event" }).click();
    await expect(ownerPage.getByTestId("uni-events")).toContainText("Career talk");
    await axeBothThemes(ownerPage, "events admin");
  });

  test("on Growth a record view is logged; a student RSVPs and sees the ecosphere", async ({ browser }) => {
    // A staff grant of the Growth licence's entitlements (billing's OpsCompPlan by accounts staff, aal2).
    const staff = await staffToken(["accounts"], "Grant Staff");
    await client(BillingService, staff.token).opsCompPlan({ subjectType: "university", subjectId: uni.id, planId: "uni_growth_yearly", months: 1, reason: "e2e", poNumber: "" });
    // Market's copy of the grants follows billing's entitlement.changed.
    await until("market's copy of the grants", async () => (await serviceSql("market")`select 1 from market.entitlements where subject_id = ${uni.id} and key = 'uni.student_records'`).length > 0);

    await ownerPage.goto("/uni/students");
    await axeBothThemes(ownerPage, "students");
    await ownerPage.getByTestId("students").getByRole("link", { name: "Sami Student" }).click();
    await expect(ownerPage.getByTestId("student-record")).toContainText("This view was logged");
    const logged = await serviceSql("market")`select 1 from market.student_record_access_log where student_id = ${student.id}`;
    expect(logged.length).toBeGreaterThanOrEqual(1);
    await ownerPage.goto("/uni/dashboard/adoption");
    await axeBothThemes(ownerPage, "dashboard");
    await ownerPage.goto("/uni/fairs");
    await axeBothThemes(ownerPage, "fairs");
    await ownerPage.goto("/uni/hackathons");
    await axeBothThemes(ownerPage, "hackathons");

    const page = await (await browser.newContext()).newPage();
    await signInWithPassword(page, student.email, student.password);
    await page.goto("/events");
    await expect(page.getByTestId("event-card").filter({ hasText: "Career talk" })).toBeVisible();
    await axeBothThemes(page, "events");
    await page.getByTestId("event-card").filter({ hasText: "Career talk" }).getByTestId("rsvp").click();
    await expect(page.getByTestId("event-card").filter({ hasText: "Career talk" })).toContainText("You're going");

    await page.goto(`/u/${uni.slug}`);
    await expect(page.getByTestId("ecosphere")).toBeVisible();
    await axeBothThemes(page, "ecosphere");

    await page.goto("/settings/privacy");
    await expect(page.getByTestId("record-viewers-locked")).toBeVisible();
  });
});
