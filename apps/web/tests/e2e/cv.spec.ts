import { readFileSync } from "node:fs";
import AxeBuilder from "@axe-core/playwright";
import { expect, test, type Page } from "@playwright/test";
import { CredentialsService } from "@skilient/contracts/credentials/v1/credentials_pb";
import { PeopleService } from "@skilient/contracts/people/v1/people_pb";
import { client, createStudent, hasBackend, signInWithPassword, type TestStudent, pickScheme, watchConsole } from "./support";
import { grantEntitlement, publishScore } from "./proof-helpers";

/** The formatted code ("ABCDE-12345"), as the pages show it. */
const formatCode = (code: string) => `${code.slice(0, 5)}-${code.slice(5)}`;

/**
 * Phase 5 (PRD 5.18; decisions.md 2026-10-01): the verified CV end to end. CVs are issued and signed by
 * credentials (IssueCv, W13), then the pages are driven:
 * /me/cv, a share link opened signed-out, /verify with every status, revocation, and a PDF
 * export whose one changed byte shows Altered.
 */
test.describe("Verified CV @slice-c", () => {
  test.skip(!hasBackend, "needs the E2E stack (pnpm --filter @skilient/e2e-stack serve)");
  test.beforeEach(({}, info) => {
    test.skip(info.project.name !== "desktop", "account flows run once, on desktop");
  });

  /** The first CV (ensure) or a newer version after the profile changed (the Pro on-demand refresh). */
  async function issue(student: TestStudent, source: "first" | "monthly") {
    const r = await client(CredentialsService, student.token).issueCv({ action: source === "first" ? "ensure" : "refresh" });
    if (r.status !== "issued") throw new Error(`issue: ${r.status}`);
    return r.code;
  }

  const spark = (student: TestStudent) => publishScore(student, 150, "spark");

  /** axe on the current page in the light theme and again in the dark theme. */
  async function axe(page: Page, label: string) {
    for (const scheme of ["light", "dark"] as const) {
      await pickScheme(page, scheme);
      await page.reload();
      await expect(page).toHaveTitle(/\S/);
      await expect(page.locator("html")).toHaveClass(new RegExp(scheme));
      const results = await new AxeBuilder({ page }).withTags(["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22aa"]).analyze();
      expect(results.violations.map((v) => `${label} (${scheme}): ${v.id}`)).toEqual([]);
    }
  }

  test("issue, share, verify, supersede and revoke", async ({ page, browser }) => {
    // Many steps and two-theme axe runs on long pages (phase 16 added the Record section to /me/cv).
    test.setTimeout(120_000);
    const errors = watchConsole(page);
    const student = await createStudent({ domain: "nutech.edu.pk", fullName: "Ayesha Verified" });
    await spark(student);
    const first = await issue(student, "first");

    await signInWithPassword(page, student.email, student.password);
    await page.goto("/me/cv");
    await expect(page.getByTestId("cv-paper")).toContainText("Ayesha Verified");
    await expect(page.getByTestId("cv-paper")).toContainText(formatCode(first));
    await axe(page, "/me/cv");

    // Settings are saved for the next version.
    await page.getByLabel("Endorsements", { exact: true }).click();
    await page.getByRole("button", { name: "Save CV settings" }).click();
    await expect(page.getByTestId("cv-settings-saved")).toContainText("Settings saved.");
    await expect(page.getByTestId("cv-settings-saved")).toContainText("take effect on your next signed CV on");

    // A share link, shown once, opened signed-out.
    await page.getByLabel("Label (optional)").fill("For Systems Ltd");
    await page.getByLabel("7 days").check();
    await page.getByRole("button", { name: "Make a share link" }).click();
    const url = new URL((await page.getByTestId("new-link-url").textContent()) ?? "");
    const shareUrl = `${url.pathname}${url.search}`;
    expect(shareUrl).toMatch(new RegExp(`^/cv/${student.username}\\?t=[A-Za-z0-9_-]{43}$`));
    const outsider = await (await browser.newContext()).newPage();
    await outsider.goto(shareUrl);
    await expect(outsider.getByTestId("cv-paper")).toContainText("Ayesha Verified");
    await axe(outsider, "/cv/[username]");
    await page.reload();
    await expect(page.getByTestId("cv-views")).toContainText("1 in the last 30 days");
    await expect(page.getByTestId("share-link").first()).toContainText("1 view");

    // Verify: valid, then superseded once a newer version exists; the link follows the newest.
    await outsider.goto(`/verify/${first.toLowerCase().slice(0, 5)}-${first.slice(5)}`);
    await expect(outsider.getByTestId("verify-status")).toHaveAttribute("data-status", "valid");
    await expect(outsider.getByTestId("verify-status")).toContainText("Ed25519, checked");
    // The CV reads like any CV; what was checked sits under it.
    await expect(outsider.getByTestId("cv-evidence")).toContainText("Evidence behind this CV");
    await expect(outsider.getByTestId("cv-evidence")).toContainText("Spark is the second of six Skilient tiers.");
    await axe(outsider, "/verify/[code]");
    await client(PeopleService, student.token).updateProfile({ graduationYear: 2028 });
    await grantEntitlement(student, "cv.refresh_on_demand");
    const second = await issue(student, "monthly");
    await outsider.goto(`/verify/${first}`);
    await expect(outsider.getByTestId("verify-status")).toHaveAttribute("data-status", "superseded");
    await outsider.goto(shareUrl);
    await expect(outsider.getByTestId("cv-paper")).toContainText(formatCode(second));

    // The student revokes the newest version: Revoked shows only code and dates, and the link
    // says "no longer available" rather than falling back.
    await page.goto("/me/cv");
    const current = page.getByTestId("cv-version").filter({ hasText: formatCode(second) });
    await current.getByRole("button", { name: "Revoke" }).click();
    await page.getByRole("button", { name: "Revoke this version" }).click();
    await expect(page.getByRole("heading", { name: "Your newest version is revoked" })).toBeVisible();
    await outsider.goto(`/verify/${second}`);
    await expect(outsider.getByTestId("verify-status")).toHaveAttribute("data-status", "revoked");
    await expect(outsider.getByTestId("verify-status")).toContainText(formatCode(second));
    await expect(outsider.locator("body")).not.toContainText("Ayesha Verified");
    await outsider.goto(shareUrl);
    await expect(outsider.getByText("This CV is no longer available")).toBeVisible();

    await outsider.goto("/verify/ZZZZZ-99999");
    await expect(outsider.getByTestId("verify-status")).toHaveAttribute("data-status", "not_found");
    await outsider.goto("/verify?code=zzzzz-99999");
    await expect(outsider).toHaveURL(/\/verify\/ZZZZZ99999$/);
    expect(errors).toEqual([]);
  });

  test("Raw gets 1 expiring share link (no-expiry at Spark); PDF export and refresh are Pro, free in the beta", async ({ page }) => {
    const student = await createStudent({ domain: "nutech.edu.pk", fullName: "Bilal Below Spark" });
    await issue(student, "first");
    await signInWithPassword(page, student.email, student.password);
    await page.goto("/me/cv");
    // UX-005: Raw students get 1 active expiring share link; no-expiry links and up to 10 active links open at Spark.
    await expect(page.getByTestId("share-allowance")).toContainText("1 active expiring share link at Raw");
    await expect(page.getByRole("radio", { name: /No expiry/ })).toBeDisabled();
    await page.getByRole("button", { name: "Make a share link" }).click();
    await expect(page.getByTestId("new-link-url")).toBeVisible();
    await page.reload();
    await expect(page.getByTestId("share-limit-note")).toContainText("1 active share link (the Raw limit)");
    await expect(page.getByRole("button", { name: "Make a share link" })).toBeDisabled();
    // Beta (decisions 2026-12-02, W12): every active student holds Student Pro, so the Pro tools are open.
    await expect(page.getByTestId("export-locked")).toHaveCount(0);
    await expect(page.getByRole("button", { name: "Export ATS PDF" })).toBeEnabled();
    await expect(page.getByRole("button", { name: "Refresh now" })).toBeVisible();
    await expect(page.getByTestId("refresh-locked")).toHaveCount(0);
  });

  test("a PDF export verifies, and one changed byte shows Altered", async ({ page }) => {
    const student = await createStudent({ domain: "nutech.edu.pk", fullName: "Sara Exported" });
    const code = await issue(student, "first");
    // A staff grant of the Pro PDF export (phase 10 registry).
    await grantEntitlement(student, "cv.pdf_export");

    await signInWithPassword(page, student.email, student.password);
    await page.goto("/me/cv");
    const download = page.waitForEvent("download");
    await page.getByRole("button", { name: "Export ATS PDF" }).click();
    const pdf = readFileSync((await (await download).path()) ?? "");
    expect(pdf.subarray(0, 5).toString()).toBe("%PDF-");

    await page.goto(`/verify/${code}`);
    await page.getByTestId("pdf-file").setInputFiles({ name: "cv.pdf", mimeType: "application/pdf", buffer: pdf });
    await page.getByRole("button", { name: "Check this PDF" }).click();
    await expect(page.getByTestId("pdf-result")).toContainText("matches a PDF issued under this code");
    await expect(page.getByTestId("verify-status")).toHaveAttribute("data-status", "valid");

    const altered = Buffer.from(pdf);
    altered[Math.floor(altered.length / 2)] ^= 0x01;
    await page.goto(`/verify/${code}`);
    await page.getByTestId("pdf-file").setInputFiles({ name: "cv.pdf", mimeType: "application/pdf", buffer: altered });
    await page.getByRole("button", { name: "Check this PDF" }).click();
    await expect(page.getByTestId("verify-status")).toHaveAttribute("data-status", "altered");
    await expect(page.getByTestId("pdf-result")).toContainText("doesn't match");
  });
});
