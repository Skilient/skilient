import AxeBuilder from "@axe-core/playwright";
import { expect, test, type Browser, type Page } from "@playwright/test";
import { codeFrom, createStudent, hasBackend, latestEmail, pickScheme, serviceSql, signInWithPassword, type TestStudent, watchConsole } from "./support";

/**
 * December rework part 3.2: people without an account. An event open to everyone shows its whole page to anyone
 * with the link; a guest registers with their name, their email and a six-digit code, lands on their ticket page
 * (QR, calendar file, reminders off) and is listed for the host as a guest with their address, who checks them in
 * by search. Any other event shows a teaser and "Sign up to register". Axe in both themes on the public page and
 * the guest's ticket.
 */
const RULES = ["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22aa"];

test.describe("Guests register by email @slice-c", () => {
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

  async function visitor(browser: Browser): Promise<Page> {
    return (await browser.newContext({ timezoneId: "Asia/Karachi" })).newPage();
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

  /** A student host publishes an event open to anyone, through "More options" → "Who can come". */
  async function publishPublicEvent(page: Page, title: string): Promise<string> {
    await page.goto("/events/new");
    await expect(page.getByTestId("simple-event-form")).toBeVisible();
    await page.getByLabel("Title", { exact: true }).fill(title);
    await page.getByLabel("Description", { exact: true }).fill("Bring a project, or come to watch. Chai on us.");
    await page.getByLabel("Starts", { exact: true }).fill(pkt(Date.now() + 2 * 86_400_000));
    await page.getByLabel("Ends", { exact: true }).fill(pkt(Date.now() + 2 * 86_400_000 + 2 * 3600_000));
    await page.getByLabel("Place", { exact: true }).fill("Hall B");
    await page.getByLabel("Seats", { exact: true }).fill("25");
    await page.getByRole("switch", { name: "More options" }).click();
    for (let i = 0; i < 3; i++) await page.getByRole("button", { name: "Continue" }).click();
    await page.getByRole("radio", { name: "Anyone, including people without an account" }).check();
    await expect(page.getByText("people without an account", { exact: false }).first()).toBeVisible();
    for (let i = 0; i < 3; i++) await page.getByRole("button", { name: "Continue" }).click();
    await page.getByTestId("publish-event").click();
    await expect(page).toHaveURL(/\/events\/([0-9a-f-]{36})\/manage$/);
    return /\/events\/([0-9a-f-]{36})\/manage/.exec(page.url())![1]!;
  }

  test("a guest registers with an emailed code, gets a ticket, and is checked in by the host", async ({ browser }) => {
    const tag = Date.now().toString(36);
    const host = await createStudent({ domain: "nutech.edu.pk", fullName: `Hira Host ${tag}` });
    await serviceSql("community")`update community.members set joined_at = now() - interval '30 days' where user_id = ${host.id}`;
    const hostPage = await pageFor(browser, host);
    const title = `Open demo night ${tag}`;
    const eventId = await publishPublicEvent(hostPage, title);

    // Anyone with the link sees the whole page, with the sign-up bar.
    const page = await visitor(browser);
    const problems = watchConsole(page);
    await page.goto(`/events/${eventId}`);
    await expect(page.getByTestId("public-event")).toContainText(title);
    await expect(page.getByTestId("public-event")).toContainText("Hall B");
    await expect(page.getByTestId("public-event")).toContainText("Chai on us");
    await expect(page.getByTestId("event-teaser-note")).toHaveCount(0);
    await axeBothThemes(page, "/events/[id] (public, signed out)");

    // Register: name and email, then the code from the email.
    const email = `bilal.${tag}@example.com`;
    const since = Date.now();
    await page.getByTestId("guest-register").click();
    await page.getByLabel("Your name").fill(`Bilal Visitor ${tag}`);
    await page.getByLabel("Email", { exact: true }).fill(email);
    await expect(page.getByTestId("guest-privacy")).toContainText(`Hira Host ${tag} will see your name and email`);
    await page.getByTestId("guest-send-code").click();
    const mail = await latestEmail(email, since);
    await page.getByLabel("Code", { exact: true }).fill(codeFrom(mail.text));
    await page.getByTestId("guest-confirm").click();

    // The ticket page: QR, calendar file, and reminders off.
    await expect(page).toHaveURL(new RegExp(`/events/${eventId}/guest\\?t=SKG1\\.`));
    await expect(page.getByTestId("guest-ticket")).toContainText(`Bilal Visitor ${tag}`);
    await expect(page.getByTestId("ticket-qr")).toBeVisible();
    const calendar = await page.request.get(await page.getByTestId("add-to-calendar").getAttribute("href").then((h) => h!));
    expect(calendar.headers()["content-type"]).toContain("text/calendar");
    expect(await calendar.text()).toContain(`SUMMARY:${title}`);
    await page.getByTestId("guest-emails").click();
    await expect(page.getByTestId("guest-emails")).toHaveText("Turn reminders and messages on");
    await axeBothThemes(page, "/events/[id]/guest");
    // The registration email itself is notify's: the stack sends only identity's mail to Mailpit, so notify's
    // email journey covers it (services/notify/test/journeys/email.journey.test.ts, "Robotics night").
    expect(problems).toEqual([]);

    // The host sees the guest with their address, and checks them in by search once check-in opens.
    await hostPage.goto(`/events/${eventId}/manage`);
    const row = hostPage.getByTestId("registrations").getByRole("row").filter({ hasText: `Bilal Visitor ${tag}` });
    await expect(row.getByTestId("guest-badge")).toBeVisible();
    await expect(row).toContainText(email);
    await serviceSql("community")`
      update community.events set starts_at = now() + interval '30 minutes', ends_at = now() + interval '3 hours' where id = ${eventId}`;
    await serviceSql("community")`
      update community.event_sessions set starts_at = now() + interval '30 minutes', ends_at = now() + interval '3 hours' where event_id = ${eventId}`;
    await hostPage.goto(`/events/${eventId}/check-in`);
    await hostPage.getByTestId("check-in-search").fill("Bilal");
    await hostPage.getByTestId("check-in-console").getByRole("button", { name: "Search", exact: true }).click();
    const found = hostPage.getByTestId("check-in-guest").filter({ hasText: `Bilal Visitor ${tag}` });
    await found.getByRole("button", { name: "Check in" }).click();
    await expect(hostPage.getByTestId("check-in-result")).toHaveAttribute("data-result", "green");
    await expect(hostPage.getByTestId("check-in-result")).toContainText(`Guest · Bilal Visitor ${tag}`);
  });

  test("an event for one university shows a teaser and asks visitors to sign up", async ({ browser }) => {
    const tag = Date.now().toString(36);
    const host = await createStudent({ domain: "nutech.edu.pk", fullName: `Omar Host ${tag}` });
    await serviceSql("community")`update community.members set joined_at = now() - interval '30 days' where user_id = ${host.id}`;
    const eventId = await publishPublicEvent(await pageFor(browser, host), `Campus quiz ${tag}`);
    await serviceSql("community")`update community.events set eligibility = '{"scope": "groups", "departments": ["Physics"]}'::jsonb where id = ${eventId}`;

    const page = await visitor(browser);
    await page.goto(`/events/${eventId}`);
    await expect(page.getByTestId("event-teaser-note")).toBeVisible();
    await expect(page.getByTestId("public-event")).not.toContainText("Hall B");
    await expect(page.getByTestId("guest-register")).toHaveCount(0);
    await expect(page.getByTestId("signup-to-register")).toBeVisible();
    await expect(page.locator('meta[name="robots"]')).toHaveAttribute("content", /noindex/);

    // A made-up ticket link shows the not-found state, not an error.
    await page.goto(`/events/${eventId}/guest?t=SKG1.${eventId}.${"0".repeat(32)}`);
    await expect(page.getByRole("heading", { name: "We couldn't find that ticket" })).toBeVisible();
  });
});
