import AxeBuilder from "@axe-core/playwright";
import { ContentService } from "@skilient/contracts/content/v1/content_pb";
import sharp from "sharp";
import { expect, test, type Page } from "@playwright/test";
import { client, createStudent, hasBackend, serviceSql, signInWithPassword, watchConsole } from "./support";

/**
 * December rework, part 2 (scope sections 7 and 10): a shared post link works without an account (a Global post in
 * full with its first three comments, a University post as a blurred teaser, the sign-up bar under both, link
 * previews, never indexed), and photos open in a viewer with the post and its comments beside them: over the feed
 * as a modal (Esc and Back close it), or as a page of their own when the link is opened directly.
 */
test.describe("Public post and photo viewer", () => {
  test.skip(!hasBackend, "needs the E2E stack");
  test.beforeEach(({}, info) => {
    test.skip(info.project.name !== "desktop", "account flows run once, on desktop");
  });

  async function axe(page: Page, label: string) {
    await expect(page).toHaveTitle(/\S/);
    const results = await new AxeBuilder({ page }).withTags(["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22aa"]).analyze();
    expect(results.violations.map((v) => `${label} ${v.id}: ${v.nodes.map((n) => n.target.join(" ")).join(", ")}`)).toEqual([]);
  }

  async function photo(colour: string, name: string) {
    const buffer = await sharp({ create: { width: 1200, height: 800, channels: 3, background: colour } }).jpeg().toBuffer();
    return { name, mimeType: "image/jpeg", buffer };
  }

  /** Comments go straight into the table: the API allows one per person every 10 seconds. */
  async function comment(postId: string, authorId: string, body: string, minutesAgo: number) {
    await serviceSql("content")`insert into content.post_comments (id, post_id, author_id, body, created_at)
      values (gen_random_uuid(), ${postId}::uuid, ${authorId}::uuid, ${body}, now() - make_interval(mins => ${minutesAgo}))`;
  }

  test("a shared Global post, a University teaser, and photos with comments beside them", async ({ page, browser }) => {
    test.setTimeout(150_000);
    const problems = watchConsole(page);
    const tag = Date.now().toString(36);
    const author = await createStudent({ domain: "nutech.edu.pk", fullName: "Hira Photos" });
    const friend = await createStudent({ domain: "nutech.edu.pk", fullName: "Omar Comments" });
    const text = `Robotics lab open day ${tag}`;

    // A Global post with two photos, from the feed's composer.
    await signInWithPassword(page, author.email, author.password);
    await page.goto("/feed?tab=global");
    await page.getByTestId("composer").click();
    const composer = page.getByTestId("composer-form");
    await composer.getByRole("radio", { name: "Global" }).click();
    await expect(composer.getByRole("radio", { name: "Global" })).toHaveAttribute("aria-checked", "true");
    await composer.getByLabel("What's on your mind?").fill(text);
    await composer.getByTestId("post-images").setInputFiles([await photo("#c03910", "one.jpg"), await photo("#1d4ed8", "two.jpg")]);
    await expect(composer.getByRole("list", { name: "Images to post" }).getByRole("listitem")).toHaveCount(2);
    await composer.getByRole("button", { name: "Post", exact: true }).click();
    await expect(composer).toHaveCount(0);
    const card = page.getByTestId("post").filter({ hasText: text });
    await expect(card).toBeVisible();
    const postId = (await card.getAttribute("data-post-id"))!;
    for (let i = 1; i <= 4; i++) await comment(postId, friend.id, `Comment number ${i} ${tag}`, 10 - i);

    // Photos open in the viewer over the feed, never as a raw storage link in a new tab.
    const first = card.getByTestId("post-photo").first();
    await expect(first).toHaveAttribute("href", `/post/${postId}/photo/1`);
    await expect(first).not.toHaveAttribute("target", /.+/);
    await first.click();
    const dialog = page.getByRole("dialog");
    await expect(dialog.getByTestId("photo-viewer")).toBeVisible();
    await expect(page).toHaveURL(new RegExp(`/post/${postId}/photo/1$`));
    await expect(page.getByTestId("composer")).toHaveCount(1); // the feed is still underneath
    await expect(dialog.getByTestId("photo-counter")).toHaveText("1 / 2");
    const panel = dialog.getByTestId("photo-panel");
    await expect(panel).toContainText(text);
    await expect(panel.getByText(`Comment number 4 ${tag}`)).toBeVisible();
    await axe(page, "photo viewer (modal)");

    // Arrow keys move between photos and keep the address in step; the panel folds away and back.
    await page.keyboard.press("ArrowRight");
    await expect(dialog.getByTestId("photo-counter")).toHaveText("2 / 2");
    await expect(page).toHaveURL(new RegExp(`/post/${postId}/photo/2$`));
    await dialog.getByTestId("photo-panel-toggle").click();
    await expect(panel).toBeHidden();
    await dialog.getByTestId("photo-panel-toggle").click();
    await expect(panel).toBeVisible();

    // Esc closes it and returns to the feed where it was.
    await page.keyboard.press("Escape");
    await expect(page.getByRole("dialog")).toHaveCount(0);
    await expect(page).toHaveURL(/\/feed\?tab=global$/);
    await expect(card).toBeVisible();

    // Opened directly (a reload or a shared link), the photo is a page of its own; Close goes to the post.
    await page.goto(`/post/${postId}/photo/2`);
    await expect(page.getByTestId("photo-viewer")).toBeVisible();
    await expect(page.getByTestId("photo-counter")).toHaveText("2 / 2");
    await page.getByTestId("photo-close").click();
    await expect(page).toHaveURL(new RegExp(`/post/${postId}$`));
    // The app streams, so a missing page shows the not-found screen (with noindex) rather than a 404 status.
    await page.goto(`/post/${postId}/photo/3`);
    await expect(page.getByRole("heading", { name: "We couldn't find that page" })).toBeVisible();

    // Signed out, the shared link shows the post, its first three comments and the sign-up bar.
    const visitor = await (await browser.newContext()).newPage();
    const visitorProblems = watchConsole(visitor);
    await visitor.goto(`/post/${postId}`);
    await expect(visitor.getByTestId("post").filter({ hasText: text })).toBeVisible();
    const shown = visitor.getByTestId("public-comment");
    await expect(shown).toHaveCount(3);
    await expect(shown.nth(0)).toContainText(`Comment number 1 ${tag}`);
    await expect(visitor.getByTestId("public-comments")).toContainText("4 comments");
    const bar = visitor.getByTestId("public-post-cta");
    await expect(bar).toContainText("Discover more of what's going on in your university's social sphere");
    await expect(bar.getByRole("link", { name: "Sign up" })).toHaveAttribute("href", `/signup?next=${encodeURIComponent(`/post/${postId}`)}`);
    await expect(bar.getByRole("link", { name: "Sign in" })).toBeVisible();
    // Link previews name the author; the page is never indexed.
    await expect(visitor.locator('meta[property="og:title"]')).toHaveAttribute("content", /Hira Photos/);
    const ogImage = visitor.locator('meta[property="og:image"]').first();
    await expect(ogImage).toHaveAttribute("content", new RegExp(`/post/${postId}/opengraph-image`));
    await expect(visitor.locator('meta[name="robots"]')).toHaveAttribute("content", /noindex/);
    const ogUrl = new URL((await ogImage.getAttribute("content"))!);
    const og = await visitor.request.get(`${ogUrl.pathname}${ogUrl.search}`);
    expect(og.status()).toBe(200);
    expect(og.headers()["content-type"]).toContain("image/png");
    await axe(visitor, "public post (global)");

    // The visitor's photo viewer shows the same three comments, read-only.
    await visitor.goto(`/post/${postId}/photo/1`);
    await expect(visitor.getByTestId("photo-viewer")).toBeVisible();
    await expect(visitor.getByTestId("photo-panel").getByTestId("public-comment")).toHaveCount(3);
    await expect(visitor.getByTestId("photo-panel").getByRole("textbox")).toHaveCount(0);

    // A University post (from another author: one post per person every 30 s): a teaser only. Its text past the
    // first line and its photo stay on campus.
    const campus = await client(ContentService, friend.token!).createPost({
      type: "general",
      audience: "university",
      body: `Lab 4 keys are with the guard ${tag}\nThe code for the cupboard is 4471`,
      media: [],
      pinDays: 0,
    });
    await visitor.goto(`/post/${campus.postId}`);
    const teaser = visitor.getByTestId("post-teaser");
    await expect(teaser).toContainText(`Lab 4 keys are with the guard ${tag}`);
    await expect(teaser).not.toContainText("4471");
    await expect(visitor.getByTestId("post-teaser-note")).toContainText("students. Sign up with your university email to see it.");
    await expect(visitor.getByTestId("public-post-cta")).toBeVisible();
    await expect(visitor.getByTestId("public-comments")).toHaveCount(0);
    await axe(visitor, "public post (teaser)");
    await visitor.goto(`/post/${campus.postId}/photo/1`);
    await expect(visitor).toHaveURL(new RegExp(`/post/${campus.postId}$`));

    // A post that doesn't exist is still a 404.
    await visitor.goto("/post/00000000-0000-4000-8000-000000000000");
    await expect(visitor.getByRole("heading", { name: "We couldn't find that page" })).toBeVisible();

    expect(problems).toEqual([]);
    expect(visitorProblems).toEqual([]);
  });
});
