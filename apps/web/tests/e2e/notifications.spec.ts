import AxeBuilder from "@axe-core/playwright";
import { expect, test, type Page } from "@playwright/test";
import { ConnectError } from "@connectrpc/connect";
import { EmailChannel, NotifyService } from "@skilient/contracts/notify/v1/notify_pb";
import { client, createStudent, hasBackend, signInWithPassword, watchConsole } from "./support";

/**
 * Phase 3 slice 2 (PRD 5.11): a friend request lights the receiver's bell live; opening
 * the notification marks it read and lands on the request; the sender hears about the
 * accept; mark all read; email settings per category (no instant email for team news).
 */
test.describe("Notifications", () => {
  test.skip(!hasBackend, "needs the E2E stack");
  test.beforeEach(({}, info) => {
    test.skip(info.project.name !== "desktop", "account flows run once, on desktop");
  });

  async function axe(page: Page, label: string) {
    // Next streams page metadata: wait for the <title> before checking the document.
    await expect(page).toHaveTitle(/\S/);
    const results = await new AxeBuilder({ page }).withTags(["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22aa"]).analyze();
    expect(results.violations.map((v) => `${label} ${v.id}: ${v.nodes.map((n) => n.target.join(" ")).join(", ")}`)).toEqual([]);
  }

  test("bell, list; opening the page reads them all and the dot stays gone", async ({ page, browser }) => {
    test.setTimeout(150_000);
    const problems = watchConsole(page);
    const sender = await createStudent({ domain: "nutech.edu.pk", fullName: "Nadia Notifier" });
    const receiver = await createStudent({ domain: "nu.edu.pk", fullName: "Rashid Receiver" });

    const receiverPage = await (await browser.newContext()).newPage();
    await signInWithPassword(receiverPage, receiver.email, receiver.password);
    await receiverPage.goto("/notifications");
    await expect(receiverPage.getByText("You're all caught up")).toBeVisible();
    await axe(receiverPage, "notifications (empty)");
    await expect(receiverPage.getByTestId("notification-count")).toHaveCount(0);

    await signInWithPassword(page, sender.email, sender.password);
    await page.goto("/friends");
    await page.getByLabel("Add a friend by username").fill(receiver.username);
    await page.getByRole("button", { name: "Send request" }).click();
    await expect(page.getByText(`Request sent to @${receiver.username}.`)).toBeVisible();

    // Live: the bell counts it without a reload (BadgePill includes sr-only "unread" for WCAG 2.5.3).
    await expect(receiverPage.getByTestId("notification-count")).toHaveText("1 unread", { timeout: 15_000 });
    await expect(receiverPage.getByRole("link", { name: /^Notifications,?\s+1 unread$/ })).toBeVisible();
    await receiverPage.reload();
    const item = receiverPage.getByTestId("notification").first();
    await expect(item).toContainText(`${sender.fullName} sent you a friend request.`);
    await expect(item).toHaveAttribute("data-read", "false");
    await expect(receiverPage.getByRole("heading", { name: "Today" })).toBeVisible();
    await axe(receiverPage, "notifications (unread)");
    // Looking at the page is reading it: the dot goes, and doesn't come back on the next page or a reload.
    await expect(receiverPage.getByTestId("notification-count")).toHaveCount(0);

    await item.getByRole("link").click();
    await expect(receiverPage).toHaveURL(/\/friends\?tab=received$/);
    await expect(receiverPage.getByTestId("notification-count")).toHaveCount(0);
    await receiverPage.getByRole("button", { name: `Accept ${sender.fullName}'s request` }).click();
    await expect(receiverPage.getByText("No requests waiting")).toBeVisible();

    // The sender hears about the accept; opening the page clears it.
    await expect(page.getByTestId("notification-count")).toHaveText("1 unread", { timeout: 15_000 });
    await page.goto("/notifications");
    await expect(page.getByTestId("notification").first()).toContainText(`${receiver.fullName} accepted your friend request.`);
    await expect(page.getByTestId("notification-count")).toHaveCount(0);
    await page.goto("/feed");
    await expect(page.getByTestId("nav-notifications")).toBeVisible();
    await expect(page.getByTestId("notification-count")).toHaveCount(0);
    await page.goto("/notifications");
    await expect(page.getByTestId("notification").first()).toHaveAttribute("data-read", "true");
    await expect(page.getByText("All caught up.")).toBeVisible();

    expect(problems).toEqual([]);
  });

  test("email settings per category; direct writes refused", async ({ page }) => {
    const student = await createStudent({ domain: "nutech.edu.pk", fullName: "Sadia Settings" });
    await signInWithPassword(page, student.email, student.password);
    await page.goto("/settings");
    await page.getByRole("main").getByRole("link", { name: /Notifications/ }).click();
    await expect(page).toHaveURL(/\/settings\/notifications$/);
    await expect(page.getByRole("heading", { level: 1, name: "Notifications" })).toBeVisible();

    const friends = page.getByTestId("pref-friend_requests");
    await expect(friends.getByRole("radio", { name: "Instant email" })).toBeChecked();
    const team = page.getByTestId("pref-team");
    await expect(team.getByRole("radio", { name: "Off" })).toBeChecked();
    await expect(team.getByRole("radio", { name: "Instant email" })).toHaveCount(0);
    await axe(page, "notification settings");

    await friends.getByText("Daily digest").click();
    await expect(friends.getByRole("status")).toContainText("Saved: daily digest for friend requests.");
    await page.reload();
    await expect(page.getByTestId("pref-friend_requests").getByRole("radio", { name: "Daily digest" })).toBeChecked();

    // Keyboard: arrows move between choices and save.
    await page.getByTestId("pref-team").getByRole("radio", { name: "Off" }).focus();
    await page.keyboard.press("ArrowLeft");
    await expect(page.getByTestId("pref-team").getByRole("status")).toContainText("Saved: daily digest for your teams.");

    // No method writes a notification (only notify's own consumers do); a team notice can't be set to instant email.
    const refused = await client(NotifyService, student.token)
      .setPref({ category: "team", channel: EmailChannel.INSTANT_EMAIL })
      .then(
        () => null,
        (e: unknown) => ConnectError.from(e).metadata.get("x-refusal"),
      );
    expect(refused).toBe("not_instant");
  });
});
