import AxeBuilder from "@axe-core/playwright";
import { ConnectError } from "@connectrpc/connect";
import { ContentService } from "@skilient/contracts/content/v1/content_pb";
import { WorkService } from "@skilient/contracts/work/v1/work_pb";
import sharp from "sharp";
import { expect, test, type Page } from "@playwright/test";
import { client, createStudent, hasBackend, openComposer, serviceSql, signInWithPassword, watchConsole } from "./support";

/**
 * Phase 3 slice 3 (PRD 5.6, 5.28): posts with images, University vs Global audiences
 * across universities, edit window, delete, polls (one vote, results after voting),
 * events (RSVP), filter chips, the 30 s cooldown, invite posts with Apply, and venture
 * update images. No like, save or share control exists anywhere.
 */
test.describe("Posts", () => {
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

  async function photo(): Promise<{ name: string; mimeType: string; buffer: Buffer }> {
    const buffer = await sharp({ create: { width: 2600, height: 1800, channels: 3, background: "#c03910" } })
      .jpeg()
      .withExif({ IFD0: { Make: "LeakyCam" }, IFD3: { GPSLatitudeRef: "N", GPSLatitude: "33/1 41/1 0/1" } })
      .toBuffer();
    return { name: "campus.jpg", mimeType: "image/jpeg", buffer };
  }

  /** New posts start in Seed (their author's circle only); past the triggers they reach everyone. */
  async function promote(body: string) {
    await serviceSql("content")`update content.posts set stage = 'full' where body like ${`${body}%`}`;
  }

  async function post(page: Page, body: string) {
    const composer = await openComposer(page);
    await composer.getByLabel(/What's on your mind|What's happening|Question/).fill(body);
    await composer.getByRole("button", { name: "Post", exact: true }).click();
  }

  test("audiences, images, edit, delete, cooldown", async ({ page, browser }) => {
    test.setTimeout(180_000);
    const problems = watchConsole(page);
    const author = await createStudent({ domain: "nutech.edu.pk", fullName: "Parveen Poster" });
    const classmate = await createStudent({ domain: "nutech.edu.pk", fullName: "Kamran Classmate" });
    const outsider = await createStudent({ domain: "nu.edu.pk", fullName: "Omar Outsider" });
    const text = `Robotics club meets Friday ${Date.now().toString(36)}`;

    await signInWithPassword(page, author.email, author.password);
    await page.goto("/feed");
    await expect(page.getByRole("link", { name: "University Feed" })).toHaveAttribute("aria-current", "page");
    await expect(page.getByTestId("composer")).toBeVisible();
    await axe(page, "feed (empty)");
    // Nothing to like, save or react to (PRD 5.28 done-when). Share-to-chat (phase 18) is the only
    // addition, and it opens a sheet; no count is shown anywhere.
    await expect(page.getByRole("button", { name: /like|save|react/i })).toHaveCount(0);
    for (const share of await page.getByRole("button", { name: /share/i }).all()) await expect(share).toHaveAttribute("aria-haspopup", "dialog");

    // A University post with an image; the draft survives a reload until posted.
    let form = await openComposer(page);
    await form.getByLabel("What's on your mind?").fill(text);
    await page.reload();
    await expect(page.getByTestId("composer-draft-badge")).toBeVisible();
    form = await openComposer(page);
    await expect(form.getByLabel("What's on your mind?")).toHaveValue(text);
    await form.getByTestId("post-images").setInputFiles(await photo());
    await expect(form.getByRole("list", { name: "Images to post" }).getByRole("listitem")).toHaveCount(1);
    await form.getByRole("button", { name: "Post", exact: true }).click();
    const mine = page.getByTestId("post").filter({ hasText: text });
    await expect(mine).toBeVisible();
    await expect(form).toHaveCount(0);
    await expect(page.getByTestId("composer-draft-badge")).toHaveCount(0);
    const img = mine.locator("img").first();
    await expect(img).toHaveAttribute("src", /\/post-media\/.+\.webp$/);
    // The stored image is the server's re-encode: 2,000 px wide at most, no EXIF.
    const stored = await (await fetch(await img.getAttribute("src") as string)).arrayBuffer();
    const meta = await sharp(Buffer.from(stored)).metadata();
    expect(meta.width).toBeLessThanOrEqual(2000);
    expect(meta.exif).toBeUndefined();
    expect(Buffer.from(stored).toString("latin1")).not.toContain("LeakyCam");
    await axe(page, "feed (post)");

    // Cooldown: a second post straight away is refused.
    await post(page, "Too fast");
    await expect(page.getByTestId("composer-form").getByRole("alert")).toContainText("Wait 30 seconds between posts.");
    await page.keyboard.press("Escape");
    await expect(page.getByTestId("composer-form")).toHaveCount(0);

    // Edit within 15 minutes shows "edited".
    await mine.getByRole("button", { name: "Edit" }).click();
    await page.getByRole("dialog").getByLabel("Post").fill(`${text} (Lab 3)`);
    await page.getByRole("dialog").getByRole("button", { name: "Save" }).click();
    await expect(page.getByTestId("post").filter({ hasText: `${text} (Lab 3)` })).toContainText("edited");
    const postId = await page.getByTestId("post").filter({ hasText: text }).getAttribute("data-post-id");

    // A classmate sees it; another university doesn't, even by link.
    const classmatePage = await (await browser.newContext()).newPage();
    await signInWithPassword(classmatePage, classmate.email, classmate.password);
    await classmatePage.goto("/feed");
    await expect(classmatePage.getByTestId("post").filter({ hasText: text })).toBeVisible();
    const outsiderPage = await (await browser.newContext()).newPage();
    await signInWithPassword(outsiderPage, outsider.email, outsider.password);
    await outsiderPage.goto("/feed?tab=global");
    await expect(outsiderPage.getByTestId("post").filter({ hasText: text })).toHaveCount(0);
    await outsiderPage.goto(`/post/${postId}`);
    await expect(outsiderPage.getByText("This post isn't available")).toBeVisible();
    await axe(outsiderPage, "post (not visible)");
    // Over the API: another university's reader gets no card for it, and an over-long post is refused.
    const outsiderApi = client(ContentService, outsider.token);
    expect((await outsiderApi.postCards({ postIds: [postId!] })).cards).toEqual([]);
    const forged = await outsiderApi
      .createPost({ type: "general", audience: "global", body: "x".repeat(2001), media: [], pinDays: 0 })
      .then(
        () => null,
        (e: unknown) => ConnectError.from(e).metadata.get("x-refusal"),
      );
    expect(forged).toBe("post_length");

    // Delete.
    await page.reload();
    await page.getByTestId("post").filter({ hasText: text }).getByRole("button", { name: "Delete" }).click();
    await page.getByRole("dialog").getByRole("button", { name: "Delete" }).click();
    await expect(page.getByTestId("post").filter({ hasText: text })).toHaveCount(0);
    await classmatePage.goto(`/post/${postId}`);
    await expect(classmatePage.getByText("This post isn't available")).toBeVisible();

    expect(problems).toEqual([]);
  });

  test("global poll and event across universities, filters, invite with Apply, update images", async ({ page, browser }) => {
    test.setTimeout(180_000);
    const owner = await createStudent({ domain: "nutech.edu.pk", fullName: "Olivia Owner" });
    const voter = await createStudent({ domain: "nu.edu.pk", fullName: "Vikram Voter" });
    const planner = await createStudent({ domain: "nu.edu.pk", fullName: "Paras Planner" });
    const tag = Date.now().toString(36);

    // A poll to the Global Feed.
    await signInWithPassword(page, owner.email, owner.password);
    await page.goto("/feed?tab=global");
    const composer = await openComposer(page);
    await composer.getByRole("radio", { name: "Poll" }).click();
    await composer.getByLabel("Question").fill(`Best study spot ${tag}?`);
    await composer.getByLabel("Option 1").fill("Library");
    await composer.getByLabel("Option 2").fill("Cafe");
    await expect(composer.getByRole("radio", { name: "Global" })).toHaveAttribute("aria-checked", "true");
    await axe(page, "composer (poll)");
    await composer.getByRole("button", { name: "Post", exact: true }).click();
    await expect(page.getByTestId("post").filter({ hasText: `Best study spot ${tag}?` })).toBeVisible();
    await promote(`Best study spot ${tag}`);

    // Someone at another university votes once and sees results.
    const voterPage = await (await browser.newContext()).newPage();
    await signInWithPassword(voterPage, voter.email, voter.password);
    await voterPage.goto("/feed?tab=global");
    const poll = voterPage.getByTestId("post").filter({ hasText: `Best study spot ${tag}?` });
    await expect(poll.getByText("results after you vote")).toBeVisible();
    // The first click can land before the page has hydrated; repeat it until the vote shows.
    await expect(async () => {
      if (await poll.getByRole("button", { name: "Cafe" }).isVisible()) await poll.getByRole("button", { name: "Cafe" }).click();
      await expect(poll.getByText("Cafe (your vote)")).toBeVisible({ timeout: 3_000 });
    }).toPass({ timeout: 20_000 });
    await expect(poll.getByText("1 vote")).toBeVisible();
    await expect(poll.getByRole("button", { name: "Library" })).toHaveCount(0);

    // Students no longer post events (PRD 5.31): the composer has no Event type. A student event
    // post from before phase 15 stays readable and takes RSVPs, and the Events filter finds it.
    const plannerPage = await (await browser.newContext()).newPage();
    await signInWithPassword(plannerPage, planner.email, planner.password);
    await plannerPage.goto("/feed?tab=global");
    await expect((await openComposer(plannerPage)).getByRole("radio", { name: "Event" })).toHaveCount(0);
    await plannerPage.keyboard.press("Escape");
    const content = serviceSql("content");
    const [legacy] = await content<{ id: string }[]>`
      insert into content.posts (id, author_id, university_id, audience, type, body)
      values (gen_random_uuid(), ${planner.id}::uuid, null, 'global', 'event', ${`Hack night ${tag}`}) returning id::text`;
    await content`insert into content.post_events (post_id, starts_at, place) values (${legacy!.id}::uuid, now() + interval '3 days', 'FAST Lab 2')`;
    await promote(`Hack night ${tag}`);

    await page.goto("/feed?tab=global&filter=events");
    const event = page.getByTestId("post").filter({ hasText: `Hack night ${tag}` });
    await expect(event).toBeVisible();
    await expect(page.getByTestId("post").filter({ hasText: `Best study spot ${tag}?` })).toHaveCount(0);
    await expect(async () => {
      const going = event.getByRole("button", { name: "Going" });
      if ((await going.getAttribute("aria-pressed")) !== "true") await going.click();
      await expect(event.getByText("1 going · 0 interested")).toBeVisible({ timeout: 3_000 });
    }).toPass({ timeout: 20_000 });
    await expect(event.getByRole("button", { name: "Going" })).toHaveAttribute("aria-pressed", "true");
    await axe(page, "feed (events filter)");

    // A venture invite: readers get Apply, which opens the venture.
    const { ventureId } = await client(WorkService, owner.token).createVenture({
      type: "project",
      title: `Solar cart ${tag}`,
      description: "A solar golf cart for campus.",
      roles: [{ title: "Electrical engineer", skillIds: [], slots: 1 }],
    });
    await page.goto("/feed?tab=global");
    await page.waitForTimeout(30_500); // the 30 s cooldown after the poll
    const oc = await openComposer(page);
    await oc.getByRole("radio", { name: "Venture invite" }).click();
    await oc.getByLabel("What's on your mind?").fill(`We need an electrical engineer ${tag}`);
    await oc.getByRole("radio", { name: "Global" }).click();
    await oc.getByRole("button", { name: "Post", exact: true }).click();
    await expect(page.getByTestId("post").filter({ hasText: `We need an electrical engineer ${tag}` })).toBeVisible();
    await promote(`We need an electrical engineer ${tag}`);

    await voterPage.goto("/feed?tab=global&filter=ventures");
    const invite = voterPage.getByTestId("post").filter({ hasText: `Solar cart ${tag}` });
    await expect(invite.getByTestId("invite")).toContainText("Electrical engineer");
    await expect(async () => {
      if (!new RegExp(`/ventures/${ventureId}$`).test(voterPage.url())) await invite.getByRole("link", { name: "Apply" }).click();
      await expect(voterPage).toHaveURL(new RegExp(`/ventures/${ventureId}$`), { timeout: 3_000 });
    }).toPass({ timeout: 20_000 });

    // Venture updates take images too.
    await page.goto(`/ventures/${ventureId}/updates`);
    await page.getByLabel("Post an update").fill("First prototype wired up.");
    await page.getByTestId("update-images").setInputFiles(await photo());
    await expect(page.getByRole("list", { name: "Images to post" }).getByRole("listitem")).toHaveCount(1);
    await page.getByRole("button", { name: "Post update" }).click();
    // Nothing shows until the server re-encodes and stores the image, saves the update and
    // re-renders the page (router.refresh): allow for a loaded CI runner.
    await expect(page.getByText("First prototype wired up.")).toBeVisible({ timeout: 15_000 });
    await expect(page.locator('img[src*="/post-media/"]').first()).toBeVisible();
  });
});
