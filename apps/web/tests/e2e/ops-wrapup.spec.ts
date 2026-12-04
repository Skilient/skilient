import AxeBuilder from "@axe-core/playwright";
import { expect, test, type Page } from "@playwright/test";
import { MarketService } from "@skilient/contracts/market/v1/market_pb";
import { client, hasBackend, watchConsole } from "./support";
import { AccountRole, auditOf, freeUniversity, roleAccount, staffSession, twoFactorSession, until } from "./staff-helpers";

/**
 * Phase 11 slice 5 (PRD 5.26): an organisation admin uploads a registration document that only
 * accounts staff can open; accounts staff onboard a university from the list (assign an owner
 * who has two-factor, add a domain) and read its tabs. axe in both themes on each new page.
 */
test.describe("Org documents and university onboarding @slice-d", { tag: "@portals" }, () => {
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

  test("documents for accounts staff only; onboarding a university", async ({ browser }) => {
    test.setTimeout(240_000);
    const tag = Math.random().toString(36).slice(2, 8);

    // An unclaimed university (the stack's seeded HEC list; people owns universities, so none is made here) and
    // a pending organisation of our own.
    const uni = await freeUniversity("random");
    const uniName = uni.name;
    const official = await roleAccount(AccountRole.UNIVERSITY_ADMIN, `registrar-${tag}@${uni.domain}`, `Rida Registrar ${tag}`);

    const orgDomain = `wrapupco-${tag}.pk`;
    const recruiter = await roleAccount(AccountRole.RECRUITER, `hr-${tag}@${orgDomain}`, `Hina Recruiter ${tag}`);
    // The recruiter's two-factor session (aal2) sets the organisation up through market, as the join form does.
    const { page: rPage, token: recruiterToken } = await twoFactorSession(browser, recruiter);
    const { orgId } = await client(MarketService, recruiterToken).createOrganization({
      json: JSON.stringify({ name: `Wrapup Co ${tag}`, website: `https://${orgDomain}`, size: "11-50", industry: "Software", city: "Lahore", signer_role: "Founder" }),
    });
    const org = { id: orgId };
    await until("the organisation", async () => (await client(MarketService, recruiterToken).myOrg({})).json);

    const { page, who: staff } = await staffSession(browser, ["accounts"], { fullName: `Amna Accounts ${tag}` });

    // The organisation admin uploads a registration document.
    await rPage.goto("/org/settings");
    const docForm = rPage.getByTestId("org-document-form");
    await docForm.getByLabel("PDF, up to 5 MB").setInputFiles({
      name: "registration.pdf",
      mimeType: "application/pdf",
      buffer: Buffer.from("%PDF-1.4\n1 0 obj << /Type /Catalog >> endobj\ntrailer << /Root 1 0 R >>\n%%EOF\n"),
    });
    await docForm.getByRole("button", { name: "Upload document" }).click();
    await expect(docForm.getByRole("status")).toContainText("Document received");
    await expect(docForm).toContainText("Uploaded");
    await axeBothThemes(rPage, "org settings");

    // Accounts staff see it on the organisation's case.
    const problems = watchConsole(page);
    await page.goto(`/ops/orgs/${org.id}`);
    await expect(page.getByTestId("org-document").getByRole("link", { name: "Open the PDF" })).toBeVisible();

    // The official turns on two-factor, then staff onboard the university.
    const { page: oPage } = await twoFactorSession(browser, official);
    await oPage.close();
    await page.goto(`/ops/universities?q=${encodeURIComponent(uniName)}`);
    await page.getByTestId("ops-unis").getByRole("link", { name: uniName, exact: true }).click();
    await expect(page.getByTestId("uni-not-onboarded")).toBeVisible();
    await axeBothThemes(page, "university");
    const assign = page.getByTestId("assign-owner");
    await assign.getByLabel("Official's email").fill(official.email);
    await assign.getByLabel(/^Reason/).fill("MoU signed with Skilient on 1 October");
    await assign.getByRole("button", { name: "Make owner" }).click();
    await expect(page.getByText(`Owner: Rida Registrar ${tag}`)).toBeVisible();
    await expect(page.getByTestId("uni-admins")).toContainText("owner");

    const add = page.getByTestId("add-domain");
    await add.getByLabel("Domain").fill(`students.${uni.domain}`);
    await add.getByLabel("For").selectOption("student");
    await add.getByLabel("Reason").fill("Student mail server");
    await add.getByRole("button", { name: "Add domain" }).click();
    await expect(page.getByTestId("uni-domains")).toContainText(`students.${uni.domain}`);
    await expect(page.getByTestId("uni-domains")).toContainText("Skilient staff");

    for (const tab of ["Ecosphere", "Exam calendar", "Invoices"]) {
      await page.getByRole("navigation", { name: "University sections" }).getByRole("link", { name: tab }).click();
      await expect(page.getByRole("link", { name: tab, exact: true })).toHaveAttribute("aria-current", "page");
      await axeBothThemes(page, `university ${tab}`);
    }

    const audit = await auditOf({ staffId: staff.id, targetId: uni.id }, (r) => r.length >= 2);
    const actions = audit.map((a) => a.action);
    expect(actions).toContain("uni.owner_assign");
    expect(actions.some((a) => /domain/.test(a))).toBe(true);
    expect(problems).toEqual([]);
  });
});
