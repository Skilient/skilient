import AxeBuilder from "@axe-core/playwright";
import { WorkService } from "@skilient/contracts/work/v1/work_pb";
import { expect, test, type Page } from "@playwright/test";
import { client, createStudent, hasBackend, signInWithPassword, watchConsole } from "./support";
import { refusalOf } from "./social-helpers";

/**
 * Phase 4 slice 2 (PRD 5.5 L3/L4): a member tags a contribution with a skill, a teammate
 * confirms it and the skill shows L3 with the confirmation behind it; two teammates from two
 * ventures vouch for it tied to entries that show it, and it becomes L4.
 */
test.describe("L3 and L4 levels @slice-c", () => {
  test.skip(!hasBackend, "needs the E2E stack (pnpm --filter @skilient/e2e-stack serve)");
  test.beforeEach(({}, info) => {
    test.skip(info.project.name !== "desktop", "account flows run once, on desktop");
  });

  async function axe(page: Page, label: string) {
    await expect(page).toHaveTitle(/\S/);
    const results = await new AxeBuilder({ page }).withTags(["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22aa"]).analyze();
    expect(results.violations.map((v) => `${label} ${v.id}: ${v.nodes.map((n) => n.target.join(" ")).join(", ")}`)).toEqual([]);
  }

  test("a confirmed tagged entry makes L3; two evidence-tied endorsements from two ventures make L4", async ({ page, browser }) => {
    test.setTimeout(180_000);
    const problems = watchConsole(page);
    const a = await createStudent({ domain: "nutech.edu.pk", fullName: "Ali Owner" });
    const b = await createStudent({ domain: "nutech.edu.pk", fullName: "Bano Builder" });
    const c = await createStudent({ domain: "nutech.edu.pk", fullName: "Chand Second" });
    const tag = Date.now().toString(36);
    const [aWork, bWork, cWork] = [a, b, c].map((x) => client(WorkService, x.token));

    async function team(owner: typeof aWork, title: string) {
      const { ventureId } = await owner.createVenture({ type: "project", title, description: "d", skillIds: ["react", "typescript"] });
      const { applicationId } = await bWork.applyToVenture({ ventureId, roleId: "", message: "In", answers: [] });
      await owner.decideApplication({ applicationId, accept: true });
      await owner.transitionVenture({ ventureId, to: "in_progress" });
      return ventureId;
    }
    const v1 = await team(aWork, `Hostel app ${tag}`);
    const v2 = await team(cWork, `Library app ${tag}`);

    // B logs work on v1 and tags it React.
    await signInWithPassword(page, b.email, b.password);
    await page.goto(`/ventures/${v1}/contributions`);
    await page.getByRole("button", { name: "Log contribution" }).click();
    const sheet = page.getByRole("dialog", { name: "Log a contribution" });
    await sheet.getByLabel("What you did").fill(`Built the room booking screen ${tag}`);
    await sheet.getByRole("checkbox", { name: "React" }).check();
    await axe(page, "log contribution with skills");
    await sheet.getByRole("button", { name: "Log contribution" }).click();
    const entry = page.getByRole("listitem", { name: /Bano Builder/ }).filter({ hasText: `room booking screen ${tag}` });
    await expect(entry.getByRole("list", { name: "Skills it shows" }).getByText("React")).toBeVisible();

    // Not yet L3: nobody confirmed it.
    await page.goto(`/profile/${b.username}/skills`);
    await expect(page.getByRole("button", { name: /^React\b.*, level 3:/ })).toHaveCount(0);

    // A confirms from the Contributions tab.
    const aContext = await browser.newContext();
    const aPage = await aContext.newPage();
    await signInWithPassword(aPage, a.email, a.password);
    await aPage.goto(`/ventures/${v1}/contributions`);
    await aPage.getByRole("button", { name: "Confirm Bano Builder's entry" }).click();
    await aPage.getByRole("dialog").getByRole("button", { name: "Confirm entry" }).click();
    await expect(aPage.getByText("You confirmed this.")).toBeVisible();

    // B's React is L3, and the drawer shows why.
    await page.reload();
    await page.getByRole("button", { name: /^React\b.*, level 3:/ }).click();
    const drawer = page.getByRole("dialog", { name: "React" });
    await expect(drawer.getByText("Confirmed contribution")).toBeVisible();
    await expect(drawer.getByText(`Built the room booking screen ${tag}`)).toBeVisible();
    await axe(page, "skill drawer with proofs");
    await drawer.getByRole("button", { name: "Close" }).click();

    // Two teammates from two ventures vouch, tied to entries that show React: L4.
    const entries = (await bWork.contributions({ ventureId: v1 })).contributions.filter((x) => x.userId === b.id);
    const { contributionId: e2 } = await bWork.logContribution({ ventureId: v2, kind: "code", description: "Built the catalogue", evidenceUrl: "", hours: 0, skillIds: ["react"] });
    // Evidence that doesn't show the skill is refused.
    expect(await refusalOf(aWork.endorse({ endorseeId: b.id, ventureId: v1, items: [{ skillId: "typescript", evidenceId: entries[0]!.id }], note: "" }))).toBe("evidence_skill");
    await aWork.endorse({ endorseeId: b.id, ventureId: v1, items: [{ skillId: "react", evidenceId: entries[0]!.id }], note: "" });
    await cWork.endorse({ endorseeId: b.id, ventureId: v2, items: [{ skillId: "react", evidenceId: e2 }], note: "" });
    await page.reload();
    await expect(page.getByRole("button", { name: /^React\b.*, level 4: .*peer-verified/ })).toBeVisible();

    // A classmate sees the level, not the proofs.
    await aPage.goto(`/profile/${b.username}/skills`);
    await aPage.getByRole("button", { name: /^React\b.*, level 4/ }).click();
    await expect(aPage.getByRole("dialog", { name: "React" }).getByText("Confirmed contribution")).toHaveCount(0);

    await aContext.close();
    expect(problems).toEqual([]);
  });
});
