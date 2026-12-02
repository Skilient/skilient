import AxeBuilder from "@axe-core/playwright";
import { MediaService } from "@skilient/contracts/media/v1/media_pb";
import { WorkService } from "@skilient/contracts/work/v1/work_pb";
import sharp from "sharp";
import { expect, test, type Page } from "@playwright/test";
import { client, createStudent, hasBackend, serviceSql, signInWithPassword, watchConsole } from "./support";
import { staffPage } from "./proof-helpers";
import { refusalOf } from "./social-helpers";

/**
 * Phase 4 slice 3 (PRD 5.19, 5.26): a student adds a PDF and a photo of a certificate (the
 * photo's EXIF is stripped); a trust reviewer on two-factor claims each in /ops/evidence,
 * approves one as a recognised issuer and rejects the other with a reason; the student and
 * a classmate see the outcome. Files stay private to the student and the reviewer.
 */
test.describe("Credentials @slice-c", () => {
  test.skip(!hasBackend, "needs the E2E stack (pnpm --filter @skilient/e2e-stack serve)");
  test.beforeEach(({}, info) => {
    test.skip(info.project.name !== "desktop", "account flows run once, on desktop");
  });

  async function axe(page: Page, label: string) {
    await expect(page).toHaveTitle(/\S/);
    const results = await new AxeBuilder({ page }).withTags(["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22aa"]).analyze();
    expect(results.violations.map((v) => `${label} ${v.id}: ${v.nodes.map((n) => n.target.join(" ")).join(", ")}`)).toEqual([]);
  }

  const PDF = Buffer.from(
    "%PDF-1.4\n1 0 obj<</Type/Catalog/Pages 2 0 R>>endobj\n2 0 obj<</Type/Pages/Kids[3 0 R]/Count 1>>endobj\n" +
      "3 0 obj<</Type/Page/Parent 2 0 R/MediaBox[0 0 200 200]>>endobj\ntrailer<</Root 1 0 R>>\n%%EOF\n",
  );

  async function fill(page: Page, title: string, issuer: string) {
    await page.getByLabel("Title").fill(title);
    await page.getByLabel("Issued by").fill(issuer);
    await page.getByLabel("Issued on").fill("2026-03-15");
  }

  test("upload, staff review in /ops, outcome on the profile; files stay private", async ({ page, browser }) => {
    test.setTimeout(180_000);
    const problems = watchConsole(page);
    const tag = Date.now().toString(36);
    const student = await createStudent({ domain: "nutech.edu.pk", fullName: "Sana Certified" });
    const classmate = await createStudent({ domain: "nutech.edu.pk", fullName: "Kamran Classmate" });
    const reviewer = await createStudent({ domain: "nutech.edu.pk", fullName: "Tahir Trust" });

    // The student adds a PDF and a photo with EXIF, and a fake "PDF" that is refused.
    await signInWithPassword(page, student.email, student.password);
    await page.goto("/me/credentials");
    await expect(page.getByRole("heading", { level: 1, name: "Credentials" })).toBeVisible();
    await expect(page.getByText("No credentials yet")).toBeVisible();
    await axe(page, "credentials (empty)");

    await page.getByLabel("Certificate file").setInputFiles({ name: "fake.pdf", mimeType: "application/pdf", buffer: Buffer.from("not a pdf at all") });
    await fill(page, `Fake ${tag}`, "Nobody");
    await page.getByRole("button", { name: "Send for review" }).click();
    await expect(page.getByText("Choose a PDF up to 5 MB.")).toBeVisible();

    await page.getByLabel("Certificate file").setInputFiles({ name: "aws.pdf", mimeType: "application/pdf", buffer: PDF });
    await fill(page, `AWS Cloud Practitioner ${tag}`, "Amazon Web Services");
    await page.getByRole("button", { name: "Send for review" }).click();
    await expect(page.getByText("Sent for review.")).toBeVisible();
    const pdfItem = page.getByRole("listitem", { name: `AWS Cloud Practitioner ${tag}` });
    await expect(pdfItem.getByText("Waiting for review")).toBeVisible();

    const photo = await sharp({ create: { width: 900, height: 600, channels: 3, background: "#e8e0d0" } })
      .jpeg()
      .withExif({ IFD0: { Copyright: "Sana", Make: "PhoneCam" } })
      .toBuffer();
    await page.getByLabel("Certificate file").setInputFiles({ name: "java.jpg", mimeType: "image/jpeg", buffer: photo });
    await fill(page, `Oracle Java ${tag}`, "Oracle");
    await page.getByRole("button", { name: "Send for review" }).click();
    await expect(page.getByRole("listitem", { name: `Oracle Java ${tag}` }).getByText("Waiting for review")).toBeVisible();
    await axe(page, "credentials (pending)");

    // Stored privately (work's row, media's private bucket); the photo was re-encoded without its EXIF; nothing
    // reaches the profile yet.
    const rows = await serviceSql("work")<{ id: string; title: string; file_path: string; file_type: string }[]>`select id::text, title, file_path, file_type from work.credentials where user_id = ${student.id}`;
    expect(rows).toHaveLength(2);
    const imageRow = rows.find((r) => r.file_type === "image")!;
    const pdfRow = rows.find((r) => r.file_type === "pdf")!;
    const mine = await client(MediaService, student.token).downloadLinks({ bucket: "credentials", paths: [imageRow.file_path], ttlSeconds: 0 });
    expect(mine.links).toHaveLength(1);
    const stored = await fetch(mine.links[0]!.url);
    expect(stored.ok).toBe(true);
    const meta = await sharp(Buffer.from(await stored.arrayBuffer())).metadata();
    expect(meta.format).toBe("webp");
    expect(meta.exif).toBeUndefined();
    const classmateMedia = await client(MediaService, classmate.token).downloadLinks({ bucket: "credentials", paths: [pdfRow.file_path], ttlSeconds: 0 }).then(
      (r) => r.links,
      () => [],
    );
    expect(classmateMedia).toEqual([]);
    const classmateWork = client(WorkService, classmate.token);
    expect(await refusalOf(classmateWork.opsReviewCredential({ credentialId: pdfRow.id, approve: true, reason: "mine now", issuerId: "" }))).not.toBeNull();
    expect((await classmateWork.credentialsFor({ userId: student.id })).credentials).toEqual([]);

    // The reviewer works on a two-factor session.
    const tPage = await staffPage(browser, reviewer, ["trust_reviewer"]);
    // The inbox lists the pending credential; the Evidence area has the full queue.
    await tPage.goto("/ops");
    await expect(tPage.getByTestId("inbox-item").filter({ hasText: `AWS Cloud Practitioner ${tag}` })).toBeVisible();
    await tPage.goto("/ops/evidence");
    await expect(tPage.getByTestId("storage-use")).toContainText("of 1 GB");
    const queue = tPage.getByTestId("credential-queue");
    await expect(queue.getByTestId("credential-row").filter({ hasText: `AWS Cloud Practitioner ${tag}` })).toContainText("Nobody yet");
    await axe(tPage, "ops evidence");

    await queue.getByRole("link", { name: `AWS Cloud Practitioner ${tag}` }).click();
    await expect(tPage.getByRole("heading", { level: 1, name: `AWS Cloud Practitioner ${tag}` })).toBeVisible();
    await expect(tPage.getByRole("link", { name: /Open the file/ })).toHaveAttribute("href", /\/credentials\/.*sig=/);
    await tPage.getByRole("button", { name: "Claim" }).click();
    await tPage.getByRole("radio", { name: /Approve/ }).check();
    await expect(tPage.getByLabel("Recognised issuer", { exact: true })).toHaveValue("aws");
    await tPage.getByRole("textbox", { name: "Reason" }).fill("Verified on the issuer's badge site");
    await axe(tPage, "ops credential");
    await tPage.getByRole("button", { name: "Save decision" }).click();
    await expect(tPage.getByRole("heading", { level: 2, name: "Approved" })).toBeVisible();

    await tPage.goto(`/ops/evidence/credentials/${imageRow.id}`);
    await expect(tPage.getByRole("img", { name: `The uploaded certificate: Oracle Java ${tag}` })).toBeVisible();
    await tPage.getByRole("button", { name: "Claim" }).click();
    await tPage.getByRole("radio", { name: /Reject/ }).check();
    await tPage.getByRole("textbox", { name: "Reason" }).fill("The name on the certificate doesn't match your profile");
    await tPage.getByRole("button", { name: "Save decision" }).click();
    await expect(tPage.getByRole("heading", { level: 2, name: "Not approved" })).toBeVisible();
    const audit = await serviceSql("work")<{ action: string }[]>`select action from work.audit_log where staff_id = ${reviewer.id} order by action`;
    expect(audit.map((a) => a.action)).toEqual(["credential.approve", "credential.claim", "credential.claim", "credential.reject"]);

    // The student sees both outcomes; a classmate sees the approved one on the profile.
    await page.reload();
    await expect(pdfItem.getByText("Approved")).toBeVisible();
    await expect(pdfItem.getByText("Recognised issuer: counts 1.5× in your score.")).toBeVisible();
    await expect(page.getByText("The name on the certificate doesn't match your profile")).toBeVisible();
    const cPage = await (await browser.newContext()).newPage();
    await signInWithPassword(cPage, classmate.email, classmate.password);
    await cPage.goto(`/profile/${student.username}`);
    const section = cPage.getByRole("region", { name: "Credentials" });
    await expect(section.getByText(`AWS Cloud Practitioner ${tag}`)).toBeVisible();
    await expect(section.getByText("Amazon Web Services (AWS)")).toBeVisible();
    await expect(section.getByText(`Oracle Java ${tag}`)).toHaveCount(0);

    // Deleting removes it everywhere.
    await pdfItem.getByRole("button", { name: `Delete AWS Cloud Practitioner ${tag}` }).click();
    await page.getByRole("dialog").getByRole("button", { name: "Delete" }).click();
    // The open dialog hides the list from assistive tech, so wait for it to close first.
    await expect(page.getByRole("dialog")).toHaveCount(0);
    await expect(page.getByText(`AWS Cloud Practitioner ${tag}`)).toHaveCount(0);
    await cPage.reload();
    await expect(cPage.getByText(`AWS Cloud Practitioner ${tag}`)).toHaveCount(0);

    expect(problems).toEqual([]);
  });
});
