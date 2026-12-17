import AxeBuilder from "@axe-core/playwright";
import { ConnectError } from "@connectrpc/connect";
import { ContentService } from "@skilient/contracts/content/v1/content_pb";
import { expect, test, type Page } from "@playwright/test";
import { client, createStudent, hasBackend, serviceSql, signInWithPassword, watchConsole } from "./support";

/**
 * Phase 3 slice 5 (PRD 5.28 micro-survey): the strip renders under every surveyable post
 * except your own, with no dismiss control; the question stays the same across reloads;
 * answering settles into "Answered" with a 10-minute Change; an answer before a qualified
 * view is refused over the API; a free author's Insights explains the upgrade.
 */
test.describe("Micro-survey", () => {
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

  const reasonOf = (p: Promise<unknown>) =>
    p.then(
      () => null,
      (e: unknown) => ConnectError.from(e).metadata.get("x-refusal"),
    );

  test("strip, fixed question, answer, change, insights", async ({ page, browser }) => {
    test.setTimeout(150_000);
    const problems = watchConsole(page);
    const author = await createStudent({ domain: "nutech.edu.pk", fullName: "Sara Surveyed" });
    const reader = await createStudent({ domain: "nutech.edu.pk", fullName: "Rafay Reader" });
    const late = await createStudent({ domain: "nutech.edu.pk", fullName: "Lina Late" });
    const text = `Notes from the ML workshop ${Date.now().toString(36)}`;

    await signInWithPassword(page, author.email, author.password);
    await page.goto("/feed");
    await page.getByTestId("composer").click();
    await page.getByTestId("composer-form").getByLabel("What's on your mind?").fill(text);
    await page.getByTestId("composer-form").getByRole("button", { name: "Post", exact: true }).click();
    const own = page.getByTestId("post").filter({ hasText: text });
    await expect(own).toBeVisible();
    await expect(own.getByTestId("survey-strip")).toHaveCount(0);

    // A reader sees the question in the post's footer, unboxed, once the post has been read (60% on screen for
    // 1.5 s): a question, Yes and No, nothing to dismiss or skip.
    const rPage = await (await browser.newContext()).newPage();
    await signInWithPassword(rPage, reader.email, reader.password);
    await rPage.goto("/feed");
    const card = rPage.getByTestId("post").filter({ hasText: text });
    const strip = card.locator("footer").getByTestId("survey-strip");
    // The feed can re-render as other tests' posts arrive, so bring the card on screen until the question shows.
    await expect(async () => {
      await card.scrollIntoViewIfNeeded({ timeout: 2_000 });
      await expect(strip).toHaveAttribute("data-shown", "true", { timeout: 3_000 });
    }).toPass({ timeout: 30_000 });
    await expect(strip).toBeVisible();
    const question = (await strip.locator("p").first().textContent())!.trim();
    expect(question.endsWith("?")).toBe(true);
    await expect(strip.getByRole("button")).toHaveCount(2);
    await expect(strip.getByRole("button", { name: `Yes: ${question}`, exact: true })).toBeVisible();
    await expect(strip.getByRole("button", { name: `No: ${question}`, exact: true })).toBeVisible();
    await expect(card.getByRole("button", { name: /dismiss|skip|close|hide survey/i })).toHaveCount(0);
    await axe(rPage, "feed with survey strip");

    const postId = (await serviceSql("content")<{ id: string }[]>`select id::text from content.posts where body = ${text}`)[0]!.id;

    // The question never changes, even after reloads. Use the post's own page so recording a view
    // (feed.diversity.seen = 0.3) can't push the post onto page 2 of /feed behind sibling tests' unseen posts.
    await rPage.goto(`/post/${postId}`);
    for (let i = 0; i < 2; i++) {
      await rPage.reload();
      await expect(rPage.getByTestId("post").filter({ hasText: text }).getByTestId("survey-strip").locator("p").first()).toHaveText(question);
    }

    // Answer once the post has been on screen for 1.5 s; then change it.
    // The question appears at the qualified view; an answer faster than 0.8 s after that is refused.
    await expect(async () => {
      await rPage.getByTestId("post").filter({ hasText: text }).scrollIntoViewIfNeeded({ timeout: 2_000 });
      await expect(rPage.getByTestId("post").filter({ hasText: text }).getByTestId("survey-strip")).toHaveAttribute("data-shown", "true", { timeout: 3_000 });
    }).toPass({ timeout: 30_000 });
    await rPage.waitForTimeout(1_000);
    await rPage.getByTestId("post").filter({ hasText: text }).getByRole("button", { name: `Yes: ${question}`, exact: true }).click();
    const answered = rPage.getByTestId("post").filter({ hasText: text }).getByTestId("survey-answered");
    await expect(answered).toContainText("You said Yes");
    await expect(answered.getByTestId("survey-window-note")).toHaveText("Answers are final after 10 minutes");
    await expect(answered.getByTestId("public-line")).toHaveCount(0); // under 3 ticks
    await answered.getByRole("button", { name: "Change" }).click();
    await rPage.getByTestId("post").filter({ hasText: text }).getByRole("button", { name: `No: ${question}`, exact: true }).click();
    await expect(rPage.getByTestId("post").filter({ hasText: text }).getByTestId("survey-answered")).toBeVisible();
    await rPage.reload();
    await expect(rPage.getByTestId("post").filter({ hasText: text }).getByTestId("survey-answered")).toContainText("You said No");

    // Over the API: an answer before any view is refused.
    const lateApi = client(ContentService, late.token);
    await lateApi.surveyForPosts({ postIds: [postId] });
    expect(await reasonOf(lateApi.answerSurvey({ postId, answer: true, latencyMs: 5000 }))).toBe("read_first");

    // Beta (decisions 2026-12-02, W12): every active student holds Student Pro, so the author's Insights shows the
    // breakdown and the read is allowed. (Outside the beta a free author gets the upgrade explanation.)
    await own.getByRole("button", { name: "Insights" }).click();
    await expect(page.getByRole("dialog").getByRole("columnheader", { name: "Question" })).toBeVisible();
    await axe(page, "insights dialog");
    await client(ContentService, author.token).postInsights({ postId });

    expect(problems).toEqual([]);
  });
});
