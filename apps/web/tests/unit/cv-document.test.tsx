import { renderToStaticMarkup } from "react-dom/server";
import { describe, expect, it } from "vitest";
import { CvDocument } from "@/components/cv/cv-document";
import { cvDate, cvDocumentHtml, CV_TEMPLATES, cvCss, type CvDocumentInput } from "@/lib/cv/document";
import { FULL_SNAPSHOT } from "@/lib/cv/sample";
import type { CvSnapshotV1 } from "@/lib/cv/types";

describe("CV document", () => {
  it("escapes every value from the snapshot", () => {
    const evil = `<script>alert(1)</script>"'&`;
    const s = structuredClone(FULL_SNAPSHOT);
    s.person.name = evil;
    s.person.department = evil;
    s.summary = evil;
    s.skills[0].name = evil;
    s.projects[0].title = evil;
    s.projects[0].description = evil;
    s.projects[0].repository = evil;
    s.open_source[0].repository = evil;
    s.endorsements[0].note = evil;
    s.endorsements[0].endorser = evil;
    s.credentials[0].title = evil;
    s.education.university = evil;
    const html = cvDocumentHtml({ snapshot: s, code: "ABCDE12345", issuedAt: "2026-10-01T19:30:00Z", template: "standard", siteUrl: "https://skilient.com" });
    expect(html).not.toContain("<script");
    expect(html).not.toContain(`"'&<`);
    expect(html).toContain("&lt;script&gt;alert(1)&lt;/script&gt;&quot;&#x27;&amp;");
    // The web renderer (React) escapes the same way and draws the same markup.
    const input: CvDocumentInput = { snapshot: s, code: "ABCDE12345", issuedAt: "2026-10-01T19:30:00Z", template: "standard", siteUrl: "https://skilient.com" };
    expect(renderToStaticMarkup(<CvDocument {...input} />)).toBe(cvDocumentHtml(input));
  });

  it("web and PDF markup are identical for every template, with and without the QR code", () => {
    for (const template of CV_TEMPLATES) {
      for (const qrDataUri of [undefined, "data:image/svg+xml;base64,PHN2Zy8+"]) {
        const input: CvDocumentInput = { snapshot: FULL_SNAPSHOT, code: "ABCDE12345", issuedAt: "2026-10-01T19:30:00Z", template, siteUrl: "https://skilient.com", qrDataUri };
        expect(renderToStaticMarkup(<CvDocument {...input} />), template).toBe(cvDocumentHtml(input));
      }
    }
    const partial = { ...FULL_SNAPSHOT, credentials: [], endorsements: [], standing: { tier: null, top_percent: null }, person: { ...FULL_SNAPSHOT.person, email: "a@nutech.edu.pk" } };
    const input: CvDocumentInput = { snapshot: partial, code: "ABCDE12345", issuedAt: "2026-10-01T19:30:00Z", template: "modern", siteUrl: "https://skilient.com" };
    expect(renderToStaticMarkup(<CvDocument {...input} />)).toBe(cvDocumentHtml(input));
  });

  const at = (snapshot: CvSnapshotV1): CvDocumentInput => ({ snapshot, code: "ABCDE12345", issuedAt: "2026-10-01T19:30:00Z", template: "standard", siteUrl: "https://skilient.com" });
  const text = (html: string) => html.replace(/<[^>]+>/g, " ").replace(/\s+/g, " ");

  it("groups skills by kind, with no levels, counts or AI labels", () => {
    const html = cvDocumentHtml(at(FULL_SNAPSHOT));
    const skills = text(html.slice(html.indexOf(">Skills<"), html.indexOf(">Endorsements<")));
    expect(skills).toContain("Languages: TypeScript, Python, Kotlin, Go, Rust");
    expect(skills).toContain("Frameworks and libraries: React, Django, Tailwind CSS, GraphQL, Flutter");
    expect(skills).toContain("Tools and platforms: PostgreSQL, Docker, Node.js, Redis, Figma");
    expect(skills).not.toMatch(/Level|AI-assisted|repositor|active day|endorsement/);
  });

  it("prints older skills without a category as one line", () => {
    const s = structuredClone(FULL_SNAPSHOT);
    for (const k of s.skills) delete k.category;
    const html = cvDocumentHtml(at(s));
    expect(html).toContain(`<p>${s.skills.map((k) => k.name).join(", ")}</p>`);
    expect(renderToStaticMarkup(<CvDocument {...at(s)} />)).toBe(html);
  });

  it("puts confirmed notes as bullets, and no AI-assisted label (retired December 2026)", () => {
    const html = cvDocumentHtml(at({ ...FULL_SNAPSHOT, projects: FULL_SNAPSHOT.projects.map((p) => ({ ...p, ai_assisted: true })) }));
    expect(text(html)).toContain("Developer · Startup · Team of 4");
    expect(text(html)).toContain("Creator, Team lead · Project · Team of 3 A timetable planner");
    expect(html).not.toMatch(/AI-assisted/);
    expect(html).toContain('<ul class="cv-points"><li>Built the timetable parser');
    expect(html).toContain('<p class="cv-dates">Jun 2026 – Sep 2026</p>');
    expect(html).toContain('<p class="cv-dates">Aug 2026 – Present</p>');
  });

  it("keeps evidence and our own bracketed wording off the CV", () => {
    const s = structuredClone(FULL_SNAPSHOT);
    s.person.university = "National University of Technology";
    for (const c of s.credentials) c.issuer = c.issuer.replace(/ \(AWS\)/, "");
    const all = text(cvDocumentHtml(at(s)));
    expect(all).not.toMatch(/peer-verified|verified deliverable|Checked by Skilient|Repository:|Description by the team|note by|Level \d/);
    expect(all).not.toContain("(");
    expect(all).toContain("Flare tier on Skilient · Top 18% of students");
    expect(all).toContain("Contact through Skilient");
    expect(all).toContain("Evidence for every item: https://skilient.com/verify/ABCDE12345");
  });

  it("prints the issue date as the day in Pakistan", () => {
    // 19:30 UTC on 1 October is 00:30 on 2 October in Pakistan.
    expect(cvDocumentHtml(at(FULL_SNAPSHOT))).toContain("issued by Skilient on 2 Oct 2026.");
  });

  it("leaves out empty sections and keeps the chosen order", () => {
    const s = { ...FULL_SNAPSHOT, credentials: [], sections: ["credentials", "education", "skills"] as typeof FULL_SNAPSHOT.sections };
    const html = cvDocumentHtml({ snapshot: s, code: "ABCDE12345", issuedAt: "2026-10-01T19:30:00Z", template: "compact", siteUrl: "https://skilient.com/" });
    expect(html).not.toContain(">Credentials<");
    expect(html.indexOf(">Education<")).toBeLessThan(html.indexOf(">Skills<"));
    expect(html).not.toContain(">Summary<");
    expect(html).toContain("https://skilient.com/verify/ABCDE12345");
    expect(html).toContain("ABCDE-12345");
  });

  it("formats dates and has CSS for every template", () => {
    expect(cvDate("2026-06")).toBe("Jun 2026");
    expect(cvDate("2026-09-05")).toBe("5 Sep 2026");
    expect(cvDate(null)).toBe("");
    for (const t of CV_TEMPLATES) expect(cvCss(t)).toContain("font-variant-ligatures: none");
  });

  it("UX-026: hides tier below Spark (raw / unranked) on header and summary while showing Spark+", () => {
    const rawSnap = structuredClone(FULL_SNAPSHOT);
    rawSnap.standing = { tier: "raw", top_percent: null };
    rawSnap.summary = "Computer Science student at NUST, class of 2027. Raw tier on Skilient.";
    const rawHtml = cvDocumentHtml(at(rawSnap));
    expect(rawHtml).not.toContain("cv-standing");
    expect(text(rawHtml)).not.toContain("Raw tier on Skilient");
    expect(text(rawHtml)).toContain("Computer Science student at NUST, class of 2027.");
    expect(renderToStaticMarkup(<CvDocument {...at(rawSnap)} />)).toBe(rawHtml);

    for (const tier of ["spark", "flare", "shine", "radiant", "luminary"] as const) {
      const s = structuredClone(FULL_SNAPSHOT);
      s.standing = { tier, top_percent: null };
      const html = cvDocumentHtml(at(s));
      expect(html).toContain("cv-standing");
      expect(text(html)).toContain(`${tier[0].toUpperCase()}${tier.slice(1)} tier on Skilient`);
    }
  });

  it("UX-101: shows Creator/Founder only for original creator and Owner for transferred ownership", () => {
    const s = structuredClone(FULL_SNAPSHOT);
    s.projects = [
      { ...s.projects[0], id: "p-orig", title: "Original Project", type: "project", owner: true, creator: true, role: "lead" },
      { ...s.projects[0], id: "p-xfer", title: "Transferred Project", type: "project", owner: true, creator: false, role: "lead" },
      { ...s.projects[0], id: "s-xfer", title: "Transferred Startup", type: "startup", owner: true, creator: false, role: "developer" },
      { ...s.projects[0], id: "s-founder", title: "Founded Startup", type: "startup", owner: false, creator: true, role: "developer" },
    ];
    const html = cvDocumentHtml(at(s));
    const plain = text(html);
    expect(plain).toContain("Original Project");
    expect(plain).toContain("Creator, Team lead · Project");
    expect(plain).toContain("Owner, Team lead · Project");
    expect(plain).toContain("Owner, Developer · Startup");
    expect(plain).toContain("Founder, Developer · Startup");
    expect(plain).not.toContain("Creator, Developer · Startup");
    expect(renderToStaticMarkup(<CvDocument {...at(s)} />)).toBe(html);
  });
});
