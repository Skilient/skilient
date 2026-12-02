import AxeBuilder from "@axe-core/playwright";
import { randomInt } from "node:crypto";
import { expect, test, type Page } from "@playwright/test";
import { WorkService } from "@skilient/contracts/work/v1/work_pb";
import { client, createStudent, hasBackend, serviceSql, watchConsole } from "./support";
import { eventually, staffPage } from "./proof-helpers";

/**
 * Phase 4 slice 5 (PRD 5.13 anti-gaming and decay, 5.26): accounts staff enter and remove a
 * university's exam period in /ops/exam-periods; a trust reviewer upholds a fast gain (a
 * negative adjustment of the same size) and clears an endorsement ring in /ops/evidence.
 * The nightly run that raises these flags is tested in pgTAP (34_ranking_nightly); here the
 * flags are recorded directly, as the run would leave them.
 */
test.describe("Ranking in /ops @slice-c", () => {
  test.skip(!hasBackend, "needs the E2E stack (pnpm --filter @skilient/e2e-stack serve)");
  test.beforeEach(({}, info) => {
    test.skip(info.project.name !== "desktop", "account flows run once, on desktop");
  });

  async function axe(page: Page, label: string) {
    await expect(page).toHaveTitle(/\S/);
    const results = await new AxeBuilder({ page }).withTags(["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22aa"]).analyze();
    expect(results.violations.map((v) => `${label} ${v.id}: ${v.nodes.map((n) => n.target.join(" ")).join(", ")}`)).toEqual([]);
  }

  test("accounts staff enter and remove an exam period, audited", async ({ browser }) => {
    test.setTimeout(120_000);
    const accounts = await createStudent({ domain: "nutech.edu.pk", fullName: "Ayesha Accounts" });
    const page = await staffPage(browser, accounts, ["accounts"]);
    const problems = watchConsole(page);

    // Accounts staff open their own area from the ops sidebar.
    await page.goto("/ops");
    await page.getByTestId("ops-sidebar").getByRole("link", { name: "Exam periods" }).click();
    await expect(page).toHaveURL(/\/ops\/exam-periods$/);
    await expect(page.getByRole("heading", { level: 1, name: "Exam periods" })).toBeVisible();
    await axe(page, "exam periods");

    // A far-future window of its own, so reruns never overlap.
    const year = 2090 + randomInt(0, 10);
    const month = String(randomInt(1, 12)).padStart(2, "0");
    const form = page.getByRole("region", { name: "Add an exam period" });
    await form.getByLabel("University").selectOption({ label: "National University of Technology (NUTECH)" });
    await form.getByLabel("First day").fill(`${year}-${month}-01`);
    await form.getByLabel("Last day").fill(`${year}-${month}-20`);
    await form.getByLabel("Reason").fill("Mid-terms, from the registrar's calendar");
    await form.getByRole("button", { name: "Add exam period" }).click();
    await expect(form.getByRole("status")).toContainText("Added");
    const row = page.getByTestId("exam-period-row").filter({ hasText: `${year}` }).filter({ hasText: "NUTECH" });
    await expect(row).toContainText("20 days");
    await axe(page, "exam periods (one added)");

    // Overlapping dates are refused with the reason.
    await form.getByLabel("University").selectOption({ label: "National University of Technology (NUTECH)" });
    await form.getByLabel("First day").fill(`${year}-${month}-10`);
    await form.getByLabel("Last day").fill(`${year}-${month}-25`);
    await form.getByLabel("Reason").fill("Duplicate entry");
    await form.getByRole("button", { name: "Add exam period" }).click();
    await expect(form.getByRole("alert")).toContainText("overlaps");

    // Removing asks for a reason.
    await row.getByRole("button", { name: /^Remove / }).click();
    const dialog = page.getByRole("dialog", { name: "Remove this exam period?" });
    await dialog.getByRole("button", { name: "Remove" }).click();
    await expect(dialog).toContainText("Give a reason.");
    await dialog.getByLabel("Reason").fill("Entered for the wrong term");
    await dialog.getByRole("button", { name: "Remove" }).click();
    await expect(page.getByRole("dialog")).toHaveCount(0);
    await expect(page.getByTestId("exam-period-row").filter({ hasText: `${year}` })).toHaveCount(0);

    const audit = await serviceSql("ranking")`select action from ranking.audit_log where staff_id = ${accounts.id} order by action`;
    expect(audit.map((a) => a.action)).toEqual(["exam_period.add", "exam_period.remove"]);
    expect(problems).toEqual([]);
  });

  test("a trust reviewer upholds a fast gain and clears a ring", async ({ browser }) => {
    test.setTimeout(150_000);
    const tag = Date.now().toString(36);
    const reviewer = await createStudent({ domain: "nutech.edu.pk", fullName: "Tariq Trust" });
    const fast = await createStudent({ domain: "nutech.edu.pk", fullName: `Sadia Sudden ${tag}` });
    const ringA = await createStudent({ domain: "nutech.edu.pk", fullName: `Rafay Ring ${tag}` });
    const ringB = await createStudent({ domain: "nutech.edu.pk", fullName: `Rida Ring ${tag}` });
    const ranking = serviceSql("ranking");

    // What the nightly run leaves: a held gain of 220 points...
    const now = new Date().toISOString();
    await ranking`insert into ranking.ranking_scores (user_id, formula_version, components, proof, momentum, adjustments, total, ranked, tier, held, held_total, computed_at, published_at)
      values (${fast.id}, 1, '{}'::jsonb, 40, 0, 0, 40, true, 'raw', true, 260, ${now}, ${now})`;
    const from = { work: 0, skills: 40, endorsements: 0, credentials: 0, momentum: 0, adjustments: 0, total: 40 };
    const to = { ...from, skills: 260, total: 260 };
    const gainId = crypto.randomUUID();
    await ranking`insert into ranking.anti_gaming_flags (id, kind, user_id, members, detail)
      values (${gainId}, 'rapid_gain', ${fast.id}, ${[fast.id]}::uuid[], ${ranking.json({ reason: "gain", from_total: 40, to_total: 260, gain: 220, exempt: 0, completions: 0, from, to })})`;
    const gain = { id: gainId };

    // ...and a ring: two teammates who endorsed each other on a venture with no outside evidence (made through
    // work; ranking hears of the venture and the endorsements by event, and the flag names those endorsements).
    const wa = client(WorkService, ringA.token);
    const wb = client(WorkService, ringB.token);
    const { ventureId } = await wa.createVenture({ type: "project", title: `Ring venture ${tag}`, description: "d", skillIds: ["react"] });
    const { applicationId } = await wb.applyToVenture({ ventureId, roleId: "", message: "In", answers: [] });
    await wa.decideApplication({ applicationId, accept: true });
    await wa.transitionVenture({ ventureId, to: "in_progress" });
    await wa.endorse({ endorseeId: ringB.id, ventureId, items: [{ skillId: "react", evidenceId: "" }], note: "" });
    await wb.endorse({ endorseeId: ringA.id, ventureId, items: [{ skillId: "react", evidenceId: "" }], note: "" });
    const endorsementIds = await eventually("ranking's copy of both endorsements", async () => {
      const rows = await ranking<{ id: string }[]>`select id::text from ranking.endorsements where venture_id = ${ventureId} order by id`;
      return rows.length === 2 ? rows.map((r) => r.id) : null;
    });
    const members = [ringA.id, ringB.id].sort();
    const ringId = crypto.randomUUID();
    await ranking`insert into ranking.anti_gaming_flags (id, kind, members, endorsement_ids, detail)
      values (${ringId}, 'ring', ${members}::uuid[], ${endorsementIds}::uuid[], ${ranking.json({ window_days: 180 })})`;
    const ring = { id: ringId };

    const page = await staffPage(browser, reviewer, ["trust_reviewer"]);
    const problems = watchConsole(page);
    await page.goto("/ops/evidence?tab=ranking");
    const queue = page.getByTestId("ranking-flag-queue");
    await expect(queue.getByTestId("ranking-flag-row").filter({ hasText: `Sadia Sudden ${tag}` })).toContainText("+220.00 (40.00 to 260.00)");
    await expect(queue.getByTestId("ranking-flag-row").filter({ hasText: `Rafay Ring ${tag}` })).toContainText("2 endorsements");
    await axe(page, "ops ranking flags");

    // The fast gain: claim, uphold.
    await page.goto(`/ops/evidence/ranking/${gain.id}`);
    await expect(page.getByRole("heading", { level: 1, name: "Fast gain" })).toBeVisible();
    await expect(page.getByTestId("gain-table")).toContainText("260.00");
    await page.getByRole("button", { name: "Claim" }).click();
    await page.getByRole("radio", { name: /^Uphold/ }).check();
    await page.getByRole("textbox", { name: "Reason" }).fill("Skill levels set without the commits behind them");
    await axe(page, "ops fast gain (claimed)");
    await page.getByRole("button", { name: "Save decision" }).click();
    await expect(page.getByTestId("flag-outcome")).toContainText("Upheld by Tariq Trust");
    const [adjustment] = await ranking`select kind, points::float8 as points from ranking.ranking_adjustments where user_id = ${fast.id}`;
    expect(adjustment).toEqual({ kind: "rapid_gain", points: -220 });

    // The ring: claim, clear.
    await page.goto(`/ops/evidence/ranking/${ring.id}`);
    await expect(page.getByRole("heading", { level: 1, name: "Endorsement ring" })).toBeVisible();
    await expect(page.getByTestId("flag-members")).toContainText(`Rida Ring ${tag}`);
    await expect(page.getByText(`via Ring venture ${tag}`).first()).toBeVisible();
    await page.getByRole("button", { name: "Claim" }).click();
    await page.getByRole("radio", { name: /^Clear/ }).check();
    await page.getByRole("textbox", { name: "Reason" }).fill("Classmates who really built it together");
    await axe(page, "ops ring (claimed)");
    await page.getByRole("button", { name: "Save decision" }).click();
    await expect(page.getByTestId("flag-outcome")).toContainText("Cleared by Tariq Trust");

    await page.goto("/ops/evidence?tab=ranking_reviewed");
    await expect(page.getByTestId("ranking-flag-row").filter({ hasText: `Sadia Sudden ${tag}` })).toContainText("Upheld");
    const audit = await ranking`select action from ranking.audit_log where staff_id = ${reviewer.id} order by action`;
    expect(audit.map((a) => a.action)).toEqual(["ranking_flag.claim", "ranking_flag.claim", "ranking_flag.clear", "ranking_flag.uphold"]);
    expect(problems).toEqual([]);
  });
});
