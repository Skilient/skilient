import AxeBuilder from "@axe-core/playwright";
import { expect, test, type Browser, type Page } from "@playwright/test";
import { createStudent, hasBackend, pickScheme, serviceSql, signInWithPassword, type TestStudent, watchConsole } from "./support";

/**
 * December rework part 3.1: any student hosts an event as themself. The short form by default; the account must be
 * 14 days old to publish; the event shows "Hosted by" the student and says students don't issue certificates; a
 * student invited by username accepts from the event page. Axe in both themes on /events/new and the event page.
 */
const RULES = ["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22aa"];

test.describe("Students host events @slice-c", () => {
  test.skip(!hasBackend, "needs the E2E stack (pnpm --filter @skilient/e2e-stack serve)");
  test.beforeEach(({}, info) => {
    test.skip(info.project.name !== "desktop", "account flows run once, on desktop");
  });
  test.use({ timezoneId: "Asia/Karachi" });

  async function axeBothThemes(page: Page, label: string) {
    for (const scheme of ["light", "dark"] as const) {
      await pickScheme(page, scheme);
      await page.reload();
      await expect(page.locator("html")).toHaveClass(new RegExp(scheme));
      const results = await new AxeBuilder({ page }).withTags(RULES).analyze();
      expect(results.violations.map((v) => `${label} (${scheme}) ${v.id}: ${v.nodes.map((n) => n.target.join(" ")).join(", ")}`)).toEqual([]);
    }
    await pickScheme(page, "light");
  }

  async function pageFor(browser: Browser, who: TestStudent): Promise<Page> {
    const page = await (await browser.newContext({ timezoneId: "Asia/Karachi" })).newPage();
    await signInWithPassword(page, who.email, who.password);
    return page;
  }

  /** "2026-11-03T18:30" in Pakistan time, for datetime-local inputs. */
  function pkt(ms: number): string {
    const parts = Object.fromEntries(
      new Intl.DateTimeFormat("en-CA", { timeZone: "Asia/Karachi", year: "numeric", month: "2-digit", day: "2-digit", hour: "2-digit", minute: "2-digit", hourCycle: "h23" })
        .formatToParts(new Date(ms))
        .map((p) => [p.type, p.value]),
    );
    return `${parts.year}-${parts.month}-${parts.day}T${parts.hour}:${parts.minute}`;
  }

  /** Makes an account old enough to publish (community counts days since it joined). */
  async function age(who: TestStudent, days: number) {
    await serviceSql("community")`update community.members set joined_at = now() - make_interval(days => ${days}) where user_id = ${who.id}`;
  }

  async function fillShortForm(page: Page, title: string, cohost?: string) {
    await expect(page.getByTestId("simple-event-form")).toBeVisible();
    await page.getByLabel("Title", { exact: true }).fill(title);
    await page.getByLabel("Starts", { exact: true }).fill(pkt(Date.now() + 2 * 86_400_000));
    await page.getByLabel("Ends", { exact: true }).fill(pkt(Date.now() + 2 * 86_400_000 + 2 * 3600_000));
    await page.getByLabel("Place", { exact: true }).fill("Cafeteria terrace");
    await page.getByLabel("Seats", { exact: true }).fill("25");
    if (cohost) {
      await page.getByRole("switch", { name: "More options" }).click();
      for (let i = 0; i < 5; i++) await page.getByRole("button", { name: "Continue" }).click();
      await page.getByLabel("Co-hosting students (optional)").fill(cohost);
      await page.getByRole("button", { name: "Continue" }).click();
    }
  }

  test("a student hosts a free event as themself; a new account can't publish yet", async ({ browser }) => {
    const tag = Date.now().toString(36);
    const host = await createStudent({ domain: "nutech.edu.pk", fullName: `Zara Host ${tag}` });
    const guest = await createStudent({ domain: "nutech.edu.pk", fullName: `Ali Attendee ${tag}` });
    const fresh = await createStudent({ domain: "nutech.edu.pk", fullName: `Noor New ${tag}` });
    await age(host, 30);

    // A new account saves a draft, but publishing waits until it is 14 days old.
    const newbie = await pageFor(browser, fresh);
    await newbie.goto("/events");
    await newbie.getByTestId("host-event").click();
    await expect(newbie).toHaveURL(/\/events\/new$/);
    await fillShortForm(newbie, `Too soon ${tag}`);
    await newbie.getByTestId("publish-event").click();
    await expect(newbie.getByTestId("event-stepper").getByRole("alert")).toContainText("14 days");
    await expect(newbie).toHaveURL(/\/events\/new$/);
    await expect(newbie.getByTestId("save-event")).toHaveText("Save changes");

    const page = await pageFor(browser, host);
    const problems = watchConsole(page);
    await page.goto("/events/new");
    await axeBothThemes(page, "/events/new");
    await fillShortForm(page, `Chai and code ${tag}`);
    await expect(page.getByText("Events hosted by students don't issue certificates.", { exact: false })).toBeVisible();
    await expect(page.getByRole("checkbox", { name: /Paid/ })).toHaveCount(0);
    await page.getByTestId("publish-event").click();
    await expect(page).toHaveURL(/\/events\/([0-9a-f-]{36})\/manage$/);
    await expect(page.getByTestId("event-manage")).toContainText(`Hosted by Zara Host ${tag}`);
    const eventId = /\/events\/([0-9a-f-]{36})\/manage/.exec(page.url())![1]!;
    expect(problems).toEqual([]);

    // Another student at the university sees who hosts it and that it issues no certificates.
    const other = await pageFor(browser, guest);
    await other.goto("/events");
    await expect(other.getByTestId("event-card").filter({ hasText: `Chai and code ${tag}` })).toContainText(`Zara Host ${tag}`);
    await other.goto(`/events/${eventId}`);
    await expect(other.getByTestId("event-host")).toContainText(`Zara Host ${tag}`);
    await expect(other.getByText("Events hosted by students don't issue certificates.", { exact: false })).toBeVisible();
    await axeBothThemes(other, "/events/[id] (student host)");
  });

  test("a student invited by username accepts from the event page and can manage it", async ({ browser }) => {
    const tag = Date.now().toString(36);
    const host = await createStudent({ domain: "nutech.edu.pk", fullName: `Maha Host ${tag}` });
    const friend = await createStudent({ domain: "nutech.edu.pk", fullName: `Sana Cohost ${tag}` });
    await age(host, 30);

    const page = await pageFor(browser, host);
    await page.goto("/events/new");
    await fillShortForm(page, `Robotics night ${tag}`, friend.username);
    await expect(page.getByText(friend.username)).toBeVisible();
    await page.getByTestId("publish-event").click();
    await expect(page).toHaveURL(/\/events\/([0-9a-f-]{36})\/manage$/);
    const eventId = /\/events\/([0-9a-f-]{36})\/manage/.exec(page.url())![1]!;

    const co = await pageFor(browser, friend);
    await co.goto(`/events/${eventId}`);
    await expect(co.getByTestId("cohost-invites")).toContainText("You were asked to co-host this event.");
    await axeBothThemes(co, "/events/[id] (co-host invitation)");
    await co.getByTestId("cohost-accept").click();
    await expect(co.getByTestId("cohost-invites")).toHaveCount(0);
    await expect(co.getByTestId("manage-event")).toBeVisible();
    await co.getByTestId("manage-event").click();
    await expect(co.getByTestId("event-manage")).toBeVisible();
    // Only the host edits.
    await expect(co.getByRole("link", { name: "Edit" })).toHaveCount(0);
  });
});
