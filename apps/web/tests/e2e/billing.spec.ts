import AxeBuilder from "@axe-core/playwright";
import { expect, test, type Page } from "@playwright/test";
import { createStudent, hasBackend, serviceSql, signInWithPassword, watchConsole } from "./support";
import { AccountRole, freeUniversity, arrange, roleAccount, staffSession, twoFactorPage, verifiedOrg } from "./staff-helpers";

/**
 * Phase 10 (PRD 4a, 4b, 5.24): the simulated gateway end to end. A student starts the free trial, then pays for
 * Student Pro on the simulated checkout ("Payment will be done on this screen", test mode); the result travels
 * as a signed webhook through /api/billing/webhook/simulated, the database applies it and the return page
 * (which never trusts the redirect) shows it confirmed. A failed payment changes nothing. An organisation buys
 * Starter and credits; Explore's refusal opens the upgrade sheet. Staff see the billing tools and gateway
 * readiness, a university owner sees the licence page. Every new screen is checked with axe in both themes.
 */
test.describe("Billing @slice-d @portals", () => {
  test.skip(!hasBackend, "needs the E2E stack (pnpm --filter @skilient/e2e-stack serve)");
  test.beforeEach(({}, info) => {
    test.skip(info.project.name !== "desktop", "account flows run once, on desktop");
  });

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

  test("a student tries Pro, pays on the simulated checkout and gets a receipt", async ({ page }) => {
    test.setTimeout(180_000);
    const problems = watchConsole(page);
    const student = await createStudent({ domain: "nutech.edu.pk", fullName: "Bilal Billing" });
    await signInWithPassword(page, student.email, student.password);

    await page.goto("/settings/billing");
    await expect(page.getByRole("heading", { level: 1, name: "Billing" })).toBeVisible();
    await expect(page.getByTestId("plan-name")).toHaveText("Free");
    await expect(page.getByTestId("test-mode-banner")).toBeVisible();
    await axeBothThemes(page, "student billing");

    await page.getByTestId("trial-form").getByRole("button", { name: "Start my free trial" }).click();
    await expect(page.getByTestId("plan-status")).toHaveText("Free trial");
    await expect(page.getByTestId("ent-cv.pdf_export")).toHaveText("Yes");

    await page.getByTestId("checkout-student_pro_monthly").click();
    await page.waitForURL(/\/billing\/checkout\//);
    await expect(page.getByRole("heading", { level: 1, name: "Payment will be done on this screen" })).toBeVisible();
    await expect(page.getByTestId("test-mode-notice")).toHaveText("Test mode: no real money is charged.");
    await expect(page.getByTestId("checkout-amount")).toHaveText("PKR 399");
    await axeBothThemes(page, "simulated checkout");

    await page.getByTestId("sim-pay-card").click();
    await page.waitForURL(/\/billing\/return\//);
    await expect(page.getByTestId("checkout-result")).toHaveAttribute("data-status", "paid", { timeout: 60_000 });
    await axeBothThemes(page, "return page");

    await page.goto("/settings/billing");
    await expect(page.getByTestId("plan-name")).toHaveText("Student Pro (monthly)");
    await expect(page.getByTestId("plan-status")).toHaveText("Active");
    await expect(page.getByTestId("invoice-table")).toContainText(/TEST-\d{4}-\d{6}/);
    await expect(page.getByTestId("payment-table")).toContainText("PKR 399 (test)");
    const href = await page.getByTestId("invoice-table").getByRole("link").first().getAttribute("href");
    // Fetched by the page, as a browser would: Playwright's request client won't send the __Secure- session
    // cookie over the test server's plain http.
    const pdf = await page.evaluate(async (url) => {
      const res = await fetch(url);
      return { status: res.status, type: res.headers.get("content-type") };
    }, href!);
    expect(pdf).toEqual({ status: 200, type: "application/pdf" });

    const [sub] = await serviceSql("billing")`select status::text, live, payment_method from billing.subscriptions where subject_id = ${student.id} and status = 'active'`;
    expect(sub).toMatchObject({ status: "active", live: false, payment_method: "card" });
    expect(problems).toEqual([]);
  });

  test("a failed simulated payment charges nothing", async ({ page }) => {
    const student = await createStudent({ domain: "nutech.edu.pk", fullName: "Farah Failed" });
    await signInWithPassword(page, student.email, student.password);
    await page.goto("/settings/billing");
    await page.getByTestId("checkout-student_pro_yearly").click();
    await page.waitForURL(/\/billing\/checkout\//);
    await expect(page.getByTestId("checkout-amount")).toHaveText("PKR 3,499");
    await page.getByTestId("sim-pay-fail").click();
    await expect(page.getByTestId("checkout-result")).toHaveAttribute("data-status", "failed", { timeout: 60_000 });
    const payments = await serviceSql("billing")`select 1 from billing.payments where subject_id = ${student.id}`;
    expect(payments).toHaveLength(0);
  });

  test("an organisation on Explore meets the upgrade sheet, then buys Starter and credits", { tag: "@portals" }, async ({ browser }) => {
    test.setTimeout(240_000);
    const domain = `bill-${Math.random().toString(36).slice(2, 8)}.example.com`;
    // A verified organisation on Explore (market's own store functions); any account id stands for the staff decision.
    const decider = await createStudent({ domain: "nutech.edu.pk", fullName: "Dana Decider" });
    const { admin } = await verifiedOrg(domain, "Bill Co", "Ada Admin", decider.id);
    const rp = await twoFactorPage(browser, admin);

    // Explore: shortlists aren't included, and the refusal opens the upgrade sheet.
    await rp.goto("/recruit/shortlists");
    await rp.getByTestId("shortlist-name").fill("Frontend");
    await rp.getByTestId("shortlist-create").click();
    const sheet = rp.getByTestId("upgrade-sheet");
    await expect(sheet).toBeVisible();
    await expect(sheet).toContainText("Shortlists and private notes come with Starter and above");
    await sheet.getByRole("link", { name: "See plans" }).click();
    await rp.waitForURL(/\/org\/billing$/);

    await expect(rp.getByTestId("plan-name")).toHaveText("Explore (free)");
    await expect(rp.getByTestId("province-needed")).toBeVisible();
    await axeBothThemes(rp, "org billing");
    await rp.getByTestId("billing-details-form").getByRole("button", { name: "Save details" }).click();
    await expect(rp.getByTestId("province-needed")).toHaveCount(0);

    await rp.getByTestId("checkout-recruiter_starter_monthly").click();
    await rp.waitForURL(/\/billing\/checkout\//);
    await expect(rp.getByTestId("checkout-amount")).toHaveText("PKR 15,000");
    await rp.getByTestId("sim-pay-card").click();
    await expect(rp.getByTestId("checkout-result")).toHaveAttribute("data-status", "paid", { timeout: 60_000 });

    await rp.goto("/org/billing");
    await expect(rp.getByTestId("plan-name")).toHaveText("Starter (monthly)");
    await expect(rp.getByTestId("ent-recruit.shortlists")).toHaveText("Yes");
    await rp.getByTestId("credits-qty").fill("5");
    await rp.getByTestId("buy-credits").click();
    await rp.waitForURL(/\/billing\/checkout\//);
    await rp.getByTestId("sim-pay-wallet").click();
    await expect(rp.getByTestId("checkout-result")).toHaveAttribute("data-status", "paid", { timeout: 60_000 });
    await rp.goto("/org/billing");
    await expect(rp.getByTestId("ent-contact.credits")).toHaveText("30 left of 30");
    await expect(rp.getByTestId("invoice-table")).toContainText("Invoice");
  });

  test("staff see accounts, revenue and gateway readiness; a university owner sees the licence page", { tag: "@portals" }, async ({ browser }) => {
    test.setTimeout(240_000);
    const { page: sp, who: staff } = await staffSession(browser, ["accounts"], { fullName: "Sana Staff" });
    await sp.goto("/ops/billing?q=Bilal");
    await expect(sp.getByRole("heading", { level: 1, name: "Billing" })).toBeVisible();
    await axeBothThemes(sp, "ops billing accounts");
    await sp.goto("/ops/billing?tab=revenue");
    await expect(sp.getByTestId("revenue-cards")).toContainText("MRR");
    await axeBothThemes(sp, "ops billing revenue");
    await sp.goto("/ops/billing?tab=gateways");
    const ready = sp.getByTestId("gateway-readiness");
    await expect(ready).toContainText("simulated");
    await expect(ready).toContainText("SAFEPAY_API_KEY");
    await axeBothThemes(sp, "ops billing gateways");
    await sp.goto(`/ops/billing/user/${staff.id}`);
    await expect(sp.getByRole("heading", { level: 1, name: "Sana Staff" })).toBeVisible();
    await axeBothThemes(sp, "ops billing account");

    // A university owner (claimed by staff) on the free level: an unclaimed university with one domain, from the end of the list (uni.spec takes the start).
    const uni = await freeUniversity("end");
    const owner = await roleAccount(AccountRole.UNIVERSITY_ADMIN, `owner-${Math.random().toString(36).slice(2, 8)}@${uni.domain}`, "Omar Owner");
    await arrange("uni-owner", { userId: owner.id, universityId: uni.id });
    const op = await twoFactorPage(browser, owner);
    await op.goto("/uni/billing");
    await expect(op.getByTestId("plan-name")).toHaveText("Free (every university)");
    await axeBothThemes(op, "uni billing");
    await op.getByTestId("licence-request-form").getByLabel("Note (PO number, start date, contact)").fill("PO 2026-17, from January");
    await op.getByTestId("licence-request-form").getByRole("button", { name: "Send request" }).click();
    await expect(op.getByText("Sent. The Skilient team will issue the invoice")).toBeVisible();
    // Hand the university back (market's own rows) so other runs can claim it.
    const market = serviceSql("market");
    await market`delete from market.university_owners where university_id = ${uni.id}`;
    await market`delete from market.university_admins where user_id = ${owner.id}`;
  });
});
