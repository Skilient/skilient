import AxeBuilder from "@axe-core/playwright";
import { ContentService } from "@skilient/contracts/content/v1/content_pb";
import { expect, test, type Browser, type Page } from "@playwright/test";
import { client, createStudent, hasBackend, serviceSql, signInWithPassword, type TestStudent, pickScheme } from "./support";
import { befriend, openDm } from "./social-helpers";

/**
 * Phase 18 (PRD 5.34) done-whens, through the app: Openings shows every card's latest item,
 * with its empty state (loading and error states are rendered in tests/unit/openings-cards.test.tsx);
 * a shared post the recipient can't see renders as unavailable; push is chosen per category (the
 * 1-hour reminder arriving as a push, and stopping when the category is off, is
 * tests/worker/notify-push.test.ts with a fake push service). Axe in both themes on every new screen.
 */
const RULES = ["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22aa"];

test.describe("Community: Openings, share, push", () => {
  test.skip(!hasBackend, "needs the E2E stack");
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

  test("Share: the recipient sees the post, and 'This post isn't available' once they can't", async ({ browser }) => {
    test.setTimeout(180_000);
    const a = await createStudent({ domain: "nutech.edu.pk", fullName: "Sharer Saad" });
    const b = await createStudent({ domain: "nutech.edu.pk", fullName: `Hira Reader ${Date.now().toString(36)}` });
    await befriend(a, b);
    const thread = await openDm(a, b);
    const post = { id: (await client(ContentService, a.token).createPost({ type: "general", audience: "university", body: "How we cut our CI time in half", media: [], pinDays: 0 })).postId };

    const aPage = await pageFor(browser, a);
    await aPage.goto(`/post/${post.id}`);
    await aPage.getByTestId("post-share").filter({ visible: true }).click();
    const sheet = aPage.getByTestId("share-sheet");
    await expect(sheet.getByRole("checkbox", { name: b.fullName })).toBeVisible();
    await axeBothThemes(aPage, "post page");
    await aPage.getByTestId("post-share").filter({ visible: true }).click();
    await sheet.getByRole("checkbox", { name: b.fullName }).click();
    await sheet.getByLabel("Add a note (optional)").fill("Worth a read");
    await sheet.getByTestId("share-send").click();
    await expect(aPage.getByTestId("share-status").filter({ visible: true })).toContainText(`Sent to ${b.fullName}`);
    await expect(aPage.getByRole("button", { name: "Undo" })).toBeVisible();

    const bPage = await pageFor(browser, b);
    await bPage.goto(`/chat/${thread}`);
    await expect(bPage.getByTestId("shared-post")).toContainText("How we cut our CI time in half");
    await axeBothThemes(bPage, "chat with a share");

    // Removed by moderation: the reader's card no longer shows it.
    await serviceSql("content")`update content.posts set removed_at = now() where id = ${post.id}::uuid`;
    await bPage.reload();
    await expect(bPage.getByTestId("shared-post-unavailable")).toHaveText("This post isn't available");
    await expect(bPage.getByTestId("shared-post")).toHaveCount(0);
  });

  test("People you may know and push preferences", async ({ browser }) => {
    test.setTimeout(180_000);
    // A batch of their own, so earlier runs' students don't crowd the suggestions.
    const batch = 2040 + Math.floor(Math.random() * 50);
    const me = await createStudent({ domain: "nutech.edu.pk", fullName: "Suggest Me", graduationYear: batch });
    const peer = await createStudent({ domain: "nutech.edu.pk", fullName: `Zoya Batch ${Date.now().toString(36)}`, graduationYear: batch });
    const page = await pageFor(browser, me);
    await page.goto("/friends");
    const card = page.getByTestId("pymk-card").filter({ hasText: peer.fullName });
    await expect(card.getByTestId("pymk-reason")).toContainText("Same batch");
    await axeBothThemes(page, "friends with suggestions");
    const dismissed = page.waitForResponse(
      (r) => r.request().method() === "POST" && Boolean(r.request().headers()["next-action"]) && new URL(r.url()).pathname === "/friends" && r.ok(),
      { timeout: 15_000 },
    );
    await page.getByRole("button", { name: `Dismiss ${peer.fullName}` }).click();
    await expect(card).toHaveCount(0);
    // Dismiss commits after the 5-second undo toast window (UX-033).
    await dismissed;
    await page.reload();
    await expect(page.getByTestId("pymk-card").filter({ hasText: peer.fullName })).toHaveCount(0);

    await page.goto("/settings/notifications");
    const push = page.getByTestId("push-settings");
    await expect(push).toBeVisible();
    const societies = page.getByTestId("push-pref-societies");
    await expect(societies).toHaveAttribute("data-state", "checked");
    await societies.click();
    await expect(societies).toHaveAttribute("data-state", "unchecked");
    await page.reload();
    await expect(page.getByTestId("push-pref-societies")).toHaveAttribute("data-state", "unchecked");
    await axeBothThemes(page, "notification settings");
  });
});
