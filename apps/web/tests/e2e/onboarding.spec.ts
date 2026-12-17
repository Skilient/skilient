import { mkdtemp, writeFile } from "node:fs/promises";
import { tmpdir } from "node:os";
import { join } from "node:path";
import AxeBuilder from "@axe-core/playwright";
import { expect, test, type Page } from "@playwright/test";
import { PeopleService } from "@skilient/contracts/people/v1/people_pb";
import { readState } from "@skilient/e2e-stack/state";
import sharp from "sharp";
import {
  client,
  codeFrom,
  createStudent,
  hasBackend,
  latestEmail,
  PASSWORD,
  serviceSql,
  signInWithPassword,
  tokenFor,
  uniqueEmail,
  watchConsole,
} from "./support";

/**
 * Phase 1 done-when (build plan): two students at different universities sign up and
 * onboard; neither can read the other's university data (UI and direct API); plus resume,
 * visibility, image re-encode and axe on the new screens.
 */
test.describe("onboarding and profiles", () => {
  test.skip(!hasBackend, "needs the local Supabase stack");
  test.beforeEach(({}, info) => {
    test.skip(info.project.name !== "desktop", "account flows run once, on desktop");
  });

  async function axe(page: Page, label: string) {
    // Next streams page metadata: wait for the <title> before checking the document.
    await expect(page).toHaveTitle(/\S/);
    const results = await new AxeBuilder({ page }).withTags(["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22aa"]).analyze();
    expect(results.violations.map((v) => `${label} ${v.id}: ${v.nodes.map((n) => n.target.join(" ")).join(", ")}`)).toEqual([]);
  }

  async function photoWithGps(): Promise<string> {
    const dir = await mkdtemp(join(tmpdir(), "skilient-e2e-"));
    const file = join(dir, "photo.jpg");
    const buffer = await sharp({ create: { width: 1200, height: 900, channels: 3, background: "#2a6f97" } })
      .jpeg()
      .withExif({ IFD0: { Make: "TestCam" }, IFD3: { GPSLatitudeRef: "N", GPSLatitude: "33/1 41/1 0/1" } })
      .toBuffer();
    await writeFile(file, buffer);
    return file;
  }

  async function pick(page: Page, testId: string, option: string) {
    await page.getByTestId(testId).click();
    await page.getByRole("option", { name: option, exact: true }).click();
  }

  /** Full signup + all six steps through the UI. Returns the chosen username. */
  async function signUpAndOnboard(page: Page, domain: "nutech.edu.pk" | "nu.edu.pk", fullName: string, bio: string) {
    const email = uniqueEmail(domain);
    const started = Date.now();
    await page.goto("/signup");
    await page.getByLabel("Full name").fill(fullName);
    await page.getByLabel("University email").fill(email);
    await page.getByLabel("Password", { exact: true }).fill(PASSWORD);
    await page.getByRole("checkbox", { name: /I agree/ }).check();
    await page.getByRole("button", { name: "Create account" }).click();
    await expect(page).toHaveURL(/\/signup\/verify$/);
    await page.getByLabel("6-digit code").fill(codeFrom((await latestEmail(email, started - 1000)).subject));
    await page.getByRole("button", { name: "Confirm email" }).click();

    // 1. University details
    await expect(page).toHaveURL(/\/onboarding\/university$/);
    await expect(page.getByText("Step 1 of 6")).toBeVisible();
    // How long is left, and the profile taking shape beside the step (empty so far).
    await expect(page.getByTestId("wizard-progress")).toContainText("about 6 min left");
    const preview = page.getByTestId("profile-preview").filter({ visible: true });
    await expect(preview.getByTestId("preview-count")).toHaveText("0 of 5");
    await axe(page, "step 1");
    await pick(page, "department", "Computer Science");
    await page.getByLabel("Programme").fill("BS Computer Science");
    await pick(page, "batch", `Batch of ${new Date().getFullYear() + 1}`);
    await page.getByRole("button", { name: "Continue" }).click();

    // 2. Profile basics, with a photo that carries GPS data
    await expect(page).toHaveURL(/\/onboarding\/profile$/);
    await page.getByTestId("avatar-file").setInputFiles(await photoWithGps());
    await expect(page.getByRole("dialog", { name: "Crop your photo" })).toBeVisible();
    await page.getByRole("dialog").getByRole("button", { name: "Save" }).click();
    await expect(page.getByRole("dialog")).toBeHidden({ timeout: 15_000 });
    const username = `e2e_${Date.now().toString(36)}${Math.floor(Math.random() * 1000)}`;
    // Step 1 is in the preview now; the handle and intro appear in it as they are typed.
    await expect(preview.getByTestId("preview-count")).toHaveText("1 of 5");
    await expect(preview).toContainText("BS Computer Science");
    await page.getByLabel("Username").fill(username);
    await expect(page.getByText("Available")).toBeVisible();
    await expect(preview.getByTestId("preview-username")).toHaveText(`@${username}`);
    await expect(preview.getByTestId("preview-count")).toHaveText("2 of 5");
    await page.getByLabel("One-line intro (optional)").fill(bio);
    await expect(preview.getByTestId("preview-bio")).toHaveText(bio);
    await axe(page, "step 2");
    await page.getByRole("button", { name: "Continue" }).click();

    // 3. GitHub (skippable), 4. Skills
    await expect(page).toHaveURL(/\/onboarding\/github$/);
    await page.getByRole("button", { name: "Skip for now" }).click();
    await expect(page).toHaveURL(/\/onboarding\/skills$/);
    await page.getByRole("button", { name: "Continue" }).click();

    // 5. Looking for
    await expect(page).toHaveURL(/\/onboarding\/looking-for$/);
    await page.getByRole("checkbox", { name: "An internship" }).check();
    // The recruiter portal is off (phase 14): the visibility switch waits with it.
    await expect(page.getByRole("switch", { name: "Let recruiters find me" })).toHaveCount(0);
    await axe(page, "step 5");
    await page.getByRole("button", { name: "Continue" }).click();

    // 6. Find your people, then finish
    await expect(page).toHaveURL(/\/onboarding\/people$/);
    await axe(page, "step 6");
    await page.getByRole("button", { name: "Finish" }).click();
    await expect(page).toHaveURL(/\/onboarding\/done$/);
    // Welcome to Skilient: the film can be skipped, and "Skip to Home" also skips the tour.
    await expect(page.getByRole("heading", { name: /Welcome to Skilient/ })).toBeAttached();
    await page.keyboard.press("Escape"); // any key ends the film
    await expect(page.getByTestId("welcome-description")).toBeVisible();
    await expect(page.getByTestId("start-tour")).toBeVisible();
    await axe(page, "welcome");
    await page.getByTestId("skip-to-home").click();
    await expect(page).toHaveURL(/\/feed$/);
    await expect(page.getByTestId("tour-popover")).toHaveCount(0);
    return { email, username };
  }

  test("two students at different universities sign up, onboard, and can't read each other's university data", async ({ browser }) => {
    test.setTimeout(180_000);
    const nutechContext = await browser.newContext();
    const fastContext = await browser.newContext();
    const aPage = await nutechContext.newPage();
    const bPage = await fastContext.newPage();
    const problems = [...watchConsole(aPage), ...watchConsole(bPage)];

    const a = await signUpAndOnboard(aPage, "nutech.edu.pk", "Amna Nutech", "A's secret intro about robotics");
    const b = await signUpAndOnboard(bPage, "nu.edu.pk", "Bashir Fast", "B's private note on compilers");

    // Own profile: everything, with the re-encoded photo.
    await aPage.goto(`/profile/${a.username}`);
    await expect(aPage.getByRole("heading", { level: 1, name: "Amna Nutech" })).toBeVisible();
    await expect(aPage.getByText("A's secret intro about robotics")).toBeVisible();
    await expect(aPage.getByText("National University of Technology (NUTECH)")).toBeVisible();
    await axe(aPage, "own profile");

    // Other university, default visibility "university": only the public card.
    await bPage.goto(`/profile/${a.username}`);
    await expect(bPage.getByRole("heading", { level: 1, name: "Amna Nutech" })).toBeVisible();
    await expect(bPage.getByTestId("restricted-card")).toBeVisible();
    await expect(bPage.getByText("Computer Science")).toBeVisible();
    await expect(bPage.getByText("A's secret intro about robotics")).toHaveCount(0);
    await expect(bPage.getByText("National University of Technology (NUTECH)")).toHaveCount(0);
    await aPage.goto(`/profile/${b.username}`);
    await expect(aPage.getByTestId("restricted-card")).toBeVisible();
    await expect(aPage.getByText("B's private note on compilers")).toHaveCount(0);

    // Through the services as B (W13: the database is no longer reachable from the browser): people answers B
    // with A's restricted card only, never A's intro, university or photo.
    const [aToken, bToken] = await Promise.all([tokenFor(a.email, PASSWORD), tokenFor(b.email, PASSWORD)]);
    const asB = await client(PeopleService, bToken).getProfile({ username: a.username });
    expect(asB.result.case).toBe("card");
    expect(JSON.stringify(asB.result.value, (_k, v) => (typeof v === "bigint" ? String(v) : v))).not.toContain("secret intro");
    const aRow = await client(PeopleService, aToken).getMyProfile({});

    // The stored photo was re-encoded server-side: WebP, 512×512, no EXIF/GPS (read from the public files' address).
    expect(aRow.avatarPath).toMatch(new RegExp(`^${aRow.userId}/[0-9a-f-]{36}\\.webp$`));
    const res = await fetch(`${readState()!.mediaUrl}/avatars/${aRow.avatarPath}`);
    const meta = await sharp(Buffer.from(await res.arrayBuffer())).metadata();
    expect([meta.format, meta.width, meta.height, meta.exif]).toEqual(["webp", 512, 512, undefined]);

    expect(problems).toEqual([]);
    await nutechContext.close();
    await fastContext.close();
  });

  test("onboarding resumes at the saved step after signing out; Back works, skipping ahead doesn't", async ({ page }) => {
    const student = await createStudent({ domain: "nu.edu.pk", fullName: "Resume Case", onboarded: false });
    await signInWithPassword(page, student.email, student.password);
    await expect(page).toHaveURL(/\/onboarding\/university$/);
    await page.getByTestId("department").click();
    await page.getByRole("option", { name: "Software Engineering", exact: true }).click();
    await page.getByTestId("batch").click();
    await page.getByRole("option", { name: `Batch of ${new Date().getFullYear() + 2}`, exact: true }).click();
    await page.getByRole("button", { name: "Continue" }).click();
    await expect(page).toHaveURL(/\/onboarding\/profile$/);

    await page.goto("/onboarding/people");
    await expect(page).toHaveURL(/\/onboarding\/profile$/);
    await page.goto("/feed");
    await expect(page).toHaveURL(/\/onboarding\/profile$/);

    await page.getByRole("button", { name: "Sign out", exact: true }).click();
    await expect(page).toHaveURL(/\/$/);
    await signInWithPassword(page, student.email, student.password);
    await expect(page).toHaveURL(/\/onboarding\/profile$/);

    await page.getByRole("link", { name: "Back" }).click();
    await expect(page).toHaveURL(/\/onboarding\/university$/);
    await expect(page.getByTestId("department")).toContainText("Software Engineering");
  });

  test("visibility decides who reads the full profile", async ({ browser }) => {
    const a = await createStudent({ domain: "nutech.edu.pk", fullName: "Vis Owner" });
    const b = await createStudent({ domain: "nu.edu.pk", fullName: "Vis Viewer" });
    await client(PeopleService, a.token).updateProfile({ bio: "Only for the right people" });

    const aPage = await (await browser.newContext()).newPage();
    const bPage = await (await browser.newContext()).newPage();
    await signInWithPassword(bPage, b.email, b.password);
    await expect(bPage).toHaveURL(/\/feed$/);
    await bPage.goto(`/profile/${a.username}`);
    await expect(bPage.getByTestId("restricted-card")).toBeVisible();

    await signInWithPassword(aPage, a.email, a.password);
    await aPage.goto("/settings/profile");
    await axe(aPage, "settings/profile");
    await aPage.getByRole("radio", { name: /Everyone on Skilient/ }).check();
    await expect(aPage.getByText("Unsaved changes")).toBeVisible();
    await aPage.getByRole("button", { name: "Save changes" }).click();
    await expect(aPage.getByText("Saved.")).toBeVisible();

    await bPage.reload();
    await expect(bPage.getByText("Only for the right people")).toBeVisible();
    await expect(bPage.getByTestId("restricted-card")).toHaveCount(0);
  });

  test("replacing or removing a photo leaves no orphan files; /profile/edit redirects", async ({ page }) => {
    const student = await createStudent({ domain: "nutech.edu.pk", fullName: "Photo Swapper" });
    // Media's records of the student's avatars that are still kept (a replaced or removed photo is released, then deleted).
    const stored = async () =>
      (await serviceSql("media")<{ path: string }[]>`
        select path from media.files where bucket = 'avatars' and owner_id = ${student.id} and status in ('pending', 'stored') order by created_at`).map((f) => f.path);
    const upload = async () => {
      await page.getByTestId("avatar-file").setInputFiles(await photoWithGps());
      await page.getByRole("dialog").getByRole("button", { name: "Save" }).click();
      await expect(page.getByRole("dialog")).toBeHidden({ timeout: 15_000 });
    };

    await signInWithPassword(page, student.email, student.password);
    await page.goto("/profile/edit");
    await expect(page).toHaveURL(/\/settings\/profile$/);

    await upload();
    const first = await stored();
    expect(first).toHaveLength(1);
    await upload();
    const second = await stored();
    expect(second).toHaveLength(1);
    expect(second[0]).not.toBe(first[0]);

    await page.getByRole("button", { name: "Remove" }).click();
    await expect(page.getByRole("button", { name: "Add a photo" })).toBeVisible();
    await expect.poll(stored).toEqual([]);
  });

  test("profile edit refuses a taken username with a named fix", async ({ page }) => {
    test.setTimeout(120_000);
    const make = async (fullName: string) => {
      try {
        return await createStudent({ domain: "nutech.edu.pk", fullName });
      } catch (e) {
        // Under busy CI shards, identity's 12s gate-copy settle window can occasionally lag once.
        if (e instanceof Error && e.message.includes("gate copy never caught up")) {
          return createStudent({ domain: "nutech.edu.pk", fullName });
        }
        throw e;
      }
    };
    const a = await make("Name Taker");
    const b = await make("Name Wanter");
    await signInWithPassword(page, b.email, b.password);
    await page.goto("/settings/profile");
    await page.getByLabel("Username").fill(a.username);
    await expect(page.getByText("That username is taken. Try another.")).toBeVisible();
  });
});

test("a signed-out visitor can't open a profile", async ({ page }) => {
  await page.goto("/profile/anyone");
  await expect(page).toHaveURL(/\/signin\?next=%2Fprofile%2Fanyone$/);
});
