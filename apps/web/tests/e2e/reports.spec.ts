import AxeBuilder from "@axe-core/playwright";
import { ContentService } from "@skilient/contracts/content/v1/content_pb";
import { MessagingService } from "@skilient/contracts/messaging/v1/messaging_pb";
import { expect, test, type Page } from "@playwright/test";
import { client, createStudent, hasBackend, serviceSql, signInWithPassword, watchConsole } from "./support";
import { befriend, openDm } from "./social-helpers";
import { auditOf, staffSession, until } from "./staff-helpers";

/**
 * Phase 3 slice 9 (PRD 5.12, 5.26): a reader reports a post and hears only "thanks";
 * a chat message is reported with an earlier message attached; a moderator with
 * two-factor sees both cases in /ops with only the attached messages, claims, removes
 * one and warns on the other; the owner is told and the removed message is gone;
 * every decision is in the audit log; students can't open /ops.
 */
test.describe("Reports and /ops @slice-d", () => {
  test.skip(!hasBackend, "needs the E2E stack (pnpm --filter @skilient/e2e-stack serve)");
  test.beforeEach(({}, info) => {
    test.skip(info.project.name !== "desktop", "account flows run once, on desktop");
  });

  async function axe(page: Page, label: string) {
    await expect(page).toHaveTitle(/\S/);
    const results = await new AxeBuilder({ page }).withTags(["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22aa"]).analyze();
    expect(results.violations.map((v) => `${label} ${v.id}: ${v.nodes.map((n) => n.target.join(" ")).join(", ")}`)).toEqual([]);
  }

  test("report a post and a message; a moderator removes and warns", async ({ page, browser }) => {
    test.setTimeout(180_000);
    const problems = watchConsole(page);
    const tag = Date.now().toString(36);
    const author = await createStudent({ domain: "nutech.edu.pk", fullName: "Rashid Reported" });
    const reader = await createStudent({ domain: "nutech.edu.pk", fullName: "Rabia Reader" });
    const friend = await createStudent({ domain: "nutech.edu.pk", fullName: "Farid Friend" });
    await befriend(author, friend);

    await client(ContentService, author.token).createPost({ type: "general", audience: "university", body: `Buy exam leaks ${tag}`, media: [], ventureId: "", societyId: "", pinDays: 0 });
    const dm = await openDm(author, friend);
    await client(MessagingService, author.token).sendMessage({ threadId: dm, body: `Earlier context ${tag}`, replyToId: "" });
    await new Promise((r) => setTimeout(r, 50));
    await client(MessagingService, author.token).sendMessage({ threadId: dm, body: `Rude message ${tag}`, replyToId: "" });

    // A reader reports the post; only a thank-you comes back.
    await signInWithPassword(page, reader.email, reader.password);
    await page.goto("/feed");
    const card = page.getByTestId("post").filter({ hasText: `Buy exam leaks ${tag}` });
    await expect(async () => {
      if (!(await card.getByRole("menuitem", { name: "Report" }).isVisible())) await card.getByRole("button", { name: "More for this post" }).click();
      await expect(card.getByRole("menuitem", { name: "Report" })).toBeVisible({ timeout: 2_000 });
    }).toPass({ timeout: 20_000 });
    await card.getByRole("menuitem", { name: "Report" }).click();
    const dialog = page.getByRole("dialog", { name: "Report this post" });
    await dialog.getByRole("radio", { name: "Spam" }).check();
    await dialog.getByLabel("Anything else?").fill("Selling leaked papers");
    await axe(page, "report dialog");
    await dialog.getByRole("button", { name: "Send report" }).click();
    await expect(page.getByRole("dialog")).toContainText("Thanks — we usually review reports within 2 days and notify you of the outcome.");
    await page.getByRole("button", { name: "Close" }).first().click();
    // A second report on the same post is refused politely.
    await card.getByRole("button", { name: "More for this post" }).click();
    await card.getByRole("menuitem", { name: "Report" }).click();
    await page.getByRole("dialog").getByRole("radio", { name: "Other" }).check();
    await page.getByRole("dialog").getByRole("button", { name: "Send report" }).click();
    await expect(page.getByRole("dialog").getByRole("alert")).toContainText("already reported");
    await page.keyboard.press("Escape");
    // Students never see /ops (it needs two-factor first, then a staff role).
    await page.goto("/ops");
    await expect(page).not.toHaveURL(/\/ops$/);

    // The friend reports the rude message, attaching the earlier one.
    const fPage = await (await browser.newContext()).newPage();
    await signInWithPassword(fPage, friend.email, friend.password);
    await fPage.goto(`/chat/${dm}`);
    const rude = fPage.getByTestId("message").filter({ has: fPage.locator("p", { hasText: `Rude message ${tag}` }) });
    await rude.getByRole("button", { name: "Message options" }).click();
    await fPage.getByRole("menuitem", { name: "Report" }).click();
    const mDialog = fPage.getByRole("dialog", { name: "Report this message" });
    await mDialog.getByRole("radio", { name: "Harassment" }).check();
    await mDialog.getByRole("checkbox", { name: new RegExp(`Earlier context ${tag}`) }).check();
    await mDialog.getByRole("button", { name: "Send report" }).click();
    await expect(fPage.getByRole("dialog")).toContainText("Thanks — we usually review reports within 2 days and notify you of the outcome.");

    // The moderator (two-factor on through identity, a moderator role) works the queue.
    const { page: mPage, who: mod } = await staffSession(browser, ["moderator"], { fullName: "Maryam Moderator" });
    await mPage.goto("/ops/reports");
    await expect(mPage.getByTestId("staff-marker").locator("visible=true")).toBeVisible({ timeout: 15_000 });
    const queue = mPage.getByTestId("ops-queue");
    await expect(queue.getByTestId("ops-case").filter({ hasText: `Rude message ${tag}` })).toBeVisible();
    await expect(queue.getByTestId("ops-case").filter({ hasText: `Buy exam leaks ${tag}` })).toContainText("Spam");
    await axe(mPage, "ops queue");

    // Message case: only the attached messages; claim, then remove.
    await queue.getByTestId("ops-case").filter({ hasText: `Rude message ${tag}` }).getByRole("link", { name: "Chat message" }).click();
    const context = mPage.getByTestId("case-messages");
    await expect(context.getByRole("listitem")).toHaveCount(2);
    await expect(context).toContainText(`Earlier context ${tag}`);
    await expect(mPage.getByTestId("case-reports")).toContainText("Harassment");
    await mPage.getByRole("button", { name: "Claim" }).click();
    await mPage.getByRole("radio", { name: /Remove content/ }).check();
    await mPage.getByRole("radio", { name: /^Medium/ }).check();
    await mPage.getByLabel("Reason", { exact: true }).fill("Insulting another student");
    await axe(mPage, "ops case (claimed)");
    await mPage.getByRole("button", { name: "Confirm decision" }).click();
    await expect(mPage.getByTestId("case-outcome")).toContainText("Removed by Maryam Moderator");

    // Post case: warn the author.
    await mPage.goto("/ops/reports");
    await mPage.getByTestId("ops-case").filter({ hasText: `Buy exam leaks ${tag}` }).getByRole("link", { name: "Post" }).click();
    await mPage.getByRole("button", { name: "Claim" }).click();
    await mPage.getByRole("radio", { name: /Warn the owner/ }).check();
    await mPage.getByLabel("Reason", { exact: true }).fill("Promoting exam leaks");
    // Upholding a report needs a severity (PRD 5.13 penalties).
    await mPage.getByRole("button", { name: "Confirm decision" }).click();
    await expect(mPage.getByText("Choose a severity.")).toBeVisible();
    await mPage.getByRole("radio", { name: /^Low/ }).check();
    await mPage.getByRole("button", { name: "Confirm decision" }).click();
    await expect(mPage.getByTestId("case-outcome")).toContainText("Owner warned");
    // Ranking's penalties arrive from trust's case.resolved events.
    const penalties = await until("both penalties", async () => {
      const rows = await serviceSql("ranking")<{ severity: string }[]>`select severity from ranking.ranking_adjustments where user_id = ${author.id} order by severity`;
      return rows.length >= 2 ? rows.map((r) => r.severity) : null;
    });
    expect(penalties).toEqual(["low", "medium"]);
    await mPage.goto("/ops/reports?status=resolved");
    await expect(mPage.getByTestId("ops-case").filter({ hasText: `Rude message ${tag}` })).toContainText("Removed");

    // The friend's chat shows the message as deleted; the author hears why.
    await fPage.reload();
    await expect(fPage.getByTestId("message").filter({ hasText: `Rude message ${tag}` })).toHaveCount(0);
    const aPage = await (await browser.newContext()).newPage();
    await signInWithPassword(aPage, author.email, author.password);
    await aPage.goto("/notifications");
    await expect(aPage.getByText("A moderator removed your message for breaking the community guidelines.")).toBeVisible();
    await aPage.getByText("A moderator sent you a warning about your post.").click();
    await expect(aPage.getByRole("heading", { name: "A warning about your post" })).toBeVisible();
    await expect(aPage.getByText("Promoting exam leaks")).toBeVisible();
    await axe(aPage, "moderation notice");

    // Every decision and claim is in the audit log.
    const audit = await auditOf({ staffId: mod.id }, (r) => r.length >= 4);
    expect(audit.map((a) => a.action).sort()).toEqual(["report.claim", "report.claim", "report.remove", "report.warn"]);

    expect(problems).toEqual([]);
  });
});
