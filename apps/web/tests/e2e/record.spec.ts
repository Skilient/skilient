import AxeBuilder from "@axe-core/playwright";
import { CommunityService } from "@skilient/contracts/community/v1/community_pb";
import { PDFParse } from "pdf-parse";
import { expect, test, type Browser, type Page } from "@playwright/test";
import { client, createStudent, hasBackend, serviceSql, signInWithPassword, uniqueEmail, watchConsole, type TestStudent } from "./support";
import { eventually, sealed, studentWithEmail, verifiedSociety } from "./proof-helpers";

/** The formatted code ("ABCDE-12345"), as the pages show it. */
const formatCode = (code: string) => `${code.slice(0, 5)}-${code.slice(5)}`;

/**
 * Phase 16 (PRD 5.30) done-whens: a check-in at a verified society's event becomes a sealed entry
 * that verifies at /verify/[code], and a revoked one shows revoked; an officer can't issue to
 * themselves without a second officer; a claim email turns into entries after signup with the same
 * address and never with a different one; the transcript PDF verifies every entry on it. (Formula
 * v2's hand-worked scores and "attendance never adds rank" are pgTAP 32 and 58.) Credentials seals
 * each entry in its own job (W13); the specs wait for it.
 * Axe in both themes on every new screen.
 */
const RULES = ["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22aa"];

test.describe("The Record @slice-c", () => {
  test.skip(!hasBackend, "needs the E2E stack (pnpm --filter @skilient/e2e-stack serve)");
  test.beforeEach(({}, info) => {
    test.skip(info.project.name !== "desktop", "account flows run once, on desktop");
  });
  test.use({ timezoneId: "Asia/Karachi" });

  const community = () => serviceSql("community");
  const credentials = () => serviceSql("credentials");

  async function axeBothThemes(page: Page, label: string) {
    for (const scheme of ["light", "dark"] as const) {
      await page.emulateMedia({ colorScheme: scheme });
      await page.reload();
      await expect(page.locator("html")).toHaveClass(new RegExp(scheme));
      const results = await new AxeBuilder({ page }).withTags(RULES).analyze();
      expect(results.violations.map((v) => `${label} (${scheme}) ${v.id}: ${v.nodes.map((n) => n.target.join(" ")).join(", ")}`)).toEqual([]);
    }
    await page.emulateMedia({ colorScheme: "light" });
  }

  async function pageFor(browser: Browser, who: TestStudent): Promise<Page> {
    const page = await (await browser.newContext({ timezoneId: "Asia/Karachi", acceptDownloads: true })).newPage();
    await signInWithPassword(page, who.email, who.password);
    return page;
  }

  test("check-in to sealed entry, second officer, verify, CV, share, transcript, revoke and appeal", async ({ browser }) => {
    test.setTimeout(300_000);
    const tag = Math.random().toString(36).slice(2, 7);
    const president = await createStudent({ domain: "nutech.edu.pk", fullName: `Rida President ${tag}` });
    const officer = await createStudent({ domain: "nutech.edu.pk", fullName: `Rafay Officer ${tag}` });
    const student = await createStudent({ domain: "nutech.edu.pk", fullName: `Rumi Student ${tag}` });

    // A verified society, verified long enough ago that its merit entries count.
    const soc = await verifiedSociety(president, [officer], tag);
    await community()`update community.societies set verified_at = now() - interval '60 days' where id = ${soc.id}`;

    // The officer runs an event; the student and the officer attend; a walk-in is added by email.
    const off = client(CommunityService, officer.token);
    const { eventId } = await off.saveSocietyEvent({
      societyId: soc.id, eventId: "", type: "workshop", title: `Build with React ${tag}`, description: "Hands-on.", location: "Hall B",
      sessions: [{ title: "", startsAt: new Date(Date.now() + 3600_000).toISOString(), endsAt: new Date(Date.now() + 3 * 3600_000).toISOString() }],
      ticketTypes: [{ name: "Participant", capacity: 10, pricePkr: 0 }], eligibility: { scope: "university", departments: [], batches: [] }, approvalMode: "automatic", recordKinds: ["attended"],
    });
    await off.publishEvent({ eventId });
    const [ticket] = await community()<{ id: string }[]>`select id::text from community.event_ticket_types where event_id = ${eventId}`;
    for (const who of [student, officer]) {
      const api = client(CommunityService, who.token);
      await api.registerEvent({ eventId, ticketTypeId: ticket!.id, answersJson: "[]", teamCreate: "", teamCode: "" });
      const t = JSON.parse((await api.eventTicket({ eventId })).json) as { payload: string };
      expect((JSON.parse((await off.checkInScan({ eventId, sessionId: "", payload: t.payload })).json) as { result: string }).result).toBe("green");
    }
    const walkIn = uniqueEmail("nutech.edu.pk", "walkin");
    await off.checkInEmail({ eventId, sessionId: "", email: walkIn });

    // Close-out: the officer issues from the manage page.
    await community()`update community.event_sessions set starts_at = now() - interval '3 hours', ends_at = now() - interval '1 hour' where event_id = ${eventId}`;
    await community()`update community.events set starts_at = now() - interval '3 hours', ends_at = now() - interval '1 hour', status = 'ended' where id = ${eventId}`;
    const officerPage = await pageFor(browser, officer);
    await officerPage.goto(`/events/${eventId}/manage?tab=closeout`);
    await officerPage.getByTestId("issue-entries").click();
    await officerPage.getByTestId("confirm-dialog-confirm").click();
    await expect(officerPage.getByText(/Issued /)).toBeVisible();

    // No officer issues to themselves alone: the officer's own entry waits for a second officer.
    const own = await eventually("the officer's own entry", async () => (await credentials()<{ status: string }[]>`select status from credentials.record_entries where user_id = ${officer.id} and source_id = ${eventId}`)[0]);
    expect(own.status).toBe("awaiting");
    await officerPage.goto(`/societies/${soc.slug}/manage#record`);
    await expect(officerPage.getByTestId("record-awaiting")).toContainText("Another officer confirms");
    const presidentPage = await pageFor(browser, president);
    const problems = watchConsole(presidentPage);
    await presidentPage.goto(`/societies/${soc.slug}/manage#record`);
    await presidentPage.getByTestId("confirm-entry").click();
    await expect(presidentPage.getByTestId("record-awaiting")).toHaveCount(0);
    await sealed([student.id, officer.id]);

    // The student's entry is sealed with a code that verifies.
    const page = await pageFor(browser, student);
    watchConsole(page);
    await page.goto("/me/record");
    await expect(page.getByRole("heading", { name: "Your Record", exact: true })).toBeVisible();
    const row = page.getByTestId("record-entry").filter({ hasText: `Build with React ${tag}` });
    await expect(row).toContainText("Sealed");
    await expect(row).toContainText("Checked in");
    const [entry] = await credentials()<{ id: string; code: string }[]>`select id::text, code from credentials.record_entries where user_id = ${student.id} and source_id = ${eventId}`;
    await expect(row).toContainText(formatCode(entry.code));
    await axeBothThemes(page, "/me/record");

    const visitor = await (await browser.newContext()).newPage();
    await visitor.goto(`/verify/${entry.code}`);
    await expect(visitor.getByTestId("verify-status")).toHaveAttribute("data-status", "valid");
    await expect(visitor.getByTestId("entry-title")).toContainText(`Attended: Build with React ${tag}`);
    await expect(visitor.getByText("Ed25519, checked")).toBeVisible();
    await axeBothThemes(visitor, "/verify/[code] (entry)");

    // The CV's "Leadership and activities": the student picks the entry.
    await page.goto("/me/cv#activities");
    if (await page.getByTestId("save-cv-activities").count()) {
      await page.getByRole("checkbox", { name: new RegExp(`Build with React ${tag}`) }).check();
      await page.getByTestId("save-cv-activities").click();
      await expect(page.getByText(/Saved\./)).toBeVisible();
      const [cv] = await credentials()<{ record_entries: string[] }[]>`select record_entries::text[] from credentials.cv_settings where user_id = ${student.id}`;
      expect(cv.record_entries).toEqual([entry.id]);
    }

    // A share link, opened signed-out.
    await page.goto("/me/record");
    await page.getByTestId("record-share-create").click();
    const url = (await page.getByTestId("record-new-link-url").textContent())!.trim();
    await visitor.goto(url.replace(/^https?:\/\/[^/]+/, ""));
    await expect(visitor.getByTestId("shared-record")).toContainText(student.fullName);
    await expect(visitor.getByRole("link", { name: new RegExp(`: verify Build with React ${tag}$`) })).toBeVisible();
    await axeBothThemes(visitor, "/record/[username]");

    // The transcript PDF verifies every entry on it.
    const pdf = await page.request.post("/api/record/pdf", { data: { kind: "transcript" } });
    expect(pdf.status()).toBe(200);
    const exportId = pdf.headers()["x-record-export"];
    const parser = new PDFParse({ data: Buffer.from(await pdf.body()) });
    const text = (await parser.getText()).text.replace(/\s+/g, " ");
    await parser.destroy();
    expect(text).toContain(student.fullName);
    expect(text).toContain(entry.code);
    expect(text).toContain(`/verify/transcript/${exportId}`);
    await visitor.goto(`/verify/transcript/${exportId}`);
    await expect(visitor.getByTestId("verify-status")).toHaveAttribute("data-status", "valid");
    await expect(visitor.getByTestId("transcript-entries").locator("li")).toHaveCount(1);
    await axeBothThemes(visitor, "/verify/transcript/[id]");
    const cert = await page.request.post("/api/record/pdf", { data: { kind: "certificate", entryId: entry.id } });
    expect(cert.status()).toBe(200);
    expect(cert.headers()["content-type"]).toBe("application/pdf");
    const stranger = await createStudent({ domain: "nutech.edu.pk", fullName: `Raza Other ${tag}` });
    const strangerPage = await pageFor(browser, stranger);
    expect((await strangerPage.request.post("/api/record/pdf", { data: { kind: "certificate", entryId: entry.id } })).status()).toBe(404);

    // Revoked by an officer, with a reason: verify shows revoked, the student can appeal.
    await officerPage.goto(`/societies/${soc.slug}/manage#record`);
    await officerPage.getByTestId("record-entries").getByRole("row", { name: new RegExp(student.fullName) }).getByTestId("revoke-entry").click();
    await officerPage.getByRole("radio", { name: "Not earned" }).check();
    await officerPage.getByLabel("Reason the student sees").fill("Checked in but left after ten minutes.");
    await officerPage.getByTestId("revoke-confirm").click();
    await expect(officerPage.getByTestId("record-entries")).toContainText("Revoked");
    await axeBothThemes(officerPage, "/societies/[slug]/manage (record)");
    await visitor.goto(`/verify/${entry.code}`);
    await expect(visitor.getByTestId("verify-status")).toHaveAttribute("data-status", "revoked");
    await expect(visitor.getByTestId("revoked-on")).toContainText("Not earned");
    await expect(visitor.getByTestId("entry-title")).toHaveCount(0);
    await axeBothThemes(visitor, "/verify/[code] (revoked entry)");
    await page.goto("/me/record?status=revoked");
    await expect(page.getByTestId("record-entry").first()).toContainText("Checked in but left after ten minutes.");
    await expect(page.getByRole("button", { name: /Appeal: Revoked/ })).toBeVisible();

    // The formula v2 note on the score page.
    await page.goto("/me/score");
    await expect(page.getByTestId("formula-v2")).toContainText("Attendance and paid tickets never add rank");
    expect(problems).toEqual([]);
  });

  test("a claim email turns into entries after signup with the same address, never with another", async ({ browser }) => {
    test.setTimeout(180_000);
    const tag = Math.random().toString(36).slice(2, 7);
    const president = await createStudent({ domain: "nutech.edu.pk", fullName: `Claim President ${tag}` });
    const officer = await createStudent({ domain: "nutech.edu.pk", fullName: `Claim Officer ${tag}` });
    const soc = await verifiedSociety(president, [officer], `c${tag}`);
    await community()`update community.societies set verified_at = now() - interval '60 days' where id = ${soc.id}`;
    const off = client(CommunityService, officer.token);
    const { eventId } = await off.saveSocietyEvent({
      societyId: soc.id, eventId: "", type: "talk", title: `Careers talk ${tag}`, description: "", location: "Auditorium",
      sessions: [{ title: "", startsAt: new Date(Date.now() + 3600_000).toISOString(), endsAt: new Date(Date.now() + 2 * 3600_000).toISOString() }],
      ticketTypes: [{ name: "General", capacity: 50, pricePkr: 0 }], eligibility: { scope: "university", departments: [], batches: [] }, approvalMode: "automatic", recordKinds: ["attended"],
    });
    await off.publishEvent({ eventId });
    const walkIn = uniqueEmail("nutech.edu.pk", "walkin");
    await off.checkInEmail({ eventId, sessionId: "", email: walkIn });
    await community()`update community.event_sessions set starts_at = now() - interval '3 hours', ends_at = now() - interval '1 hour' where event_id = ${eventId}`;
    await community()`update community.events set starts_at = now() - interval '3 hours', ends_at = now() - interval '1 hour', status = 'ended' where id = ${eventId}`;
    await off.issueEventEntries({ eventId });

    // One claim is kept for the walk-in's address (the email itself is notify's).
    const queued = await eventually("the walk-in's claim", async () => (await credentials()<{ n: number }[]>`select count(*)::int as n from credentials.record_claims where event_id = ${eventId}`)[0]!.n || null);
    expect(queued).toBe(1);

    // Someone with a different address sees nothing waiting.
    const other = await createStudent({ domain: "nutech.edu.pk", fullName: `Other Person ${tag}` });
    const otherPage = await pageFor(browser, other);
    await otherPage.goto("/onboarding/done");
    await expect(otherPage.getByRole("heading", { name: /Welcome to Skilient/ })).toBeAttached();
    await expect(otherPage.getByTestId("claim-card")).toHaveCount(0);

    // The walk-in signs up with the same (verified) address: "1 entry waiting" → Claim.
    // The walk-in signs up with the same address (confirmed by its emailed code).
    const walker = await studentWithEmail(walkIn, `Walk In ${tag}`);
    const page = await pageFor(browser, walker);
    await page.goto("/onboarding/done");
    // The welcome film reveals the card near its end; skip to the end state.
    await page.keyboard.press("Escape"); // any key ends the film
    await expect(page.getByTestId("claim-card")).toContainText("1 entry waiting");
    await axeBothThemes(page, "/onboarding/done (claim)");
    await page.getByTestId("claim-entries").click();
    await expect(page.getByTestId("claim-card")).toContainText("1 entry added to your Record");
    await sealed([walker.id]);
    await page.goto("/me/record");
    await expect(page.getByTestId("record-entry").filter({ hasText: `Careers talk ${tag}` })).toContainText("Sealed");
    const [held] = await credentials()<{ n: number }[]>`select count(*)::int as n from credentials.record_entries where source_id = ${eventId} and status = 'held'`;
    expect(held.n).toBe(0);
  });

  test("the empty Record points to the next event", async ({ browser }) => {
    const student = await createStudent({ domain: "nutech.edu.pk", fullName: "Empty Record" });
    const page = await pageFor(browser, student);
    await page.goto("/me/record");
    await expect(page.getByText("Your first entry is one event away")).toBeVisible();
    await axeBothThemes(page, "/me/record (empty)");
  });
});
