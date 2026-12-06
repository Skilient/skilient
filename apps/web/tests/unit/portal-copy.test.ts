import { describe, expect, it } from "vitest";
import {
  agreementPortalNotice,
  billingSubtitle,
  isStudentProKeyVisible,
  landingCopy,
  visibleStudentProKeys,
  welcomeDescription,
} from "@/lib/portals/copy";
import { TIP_IDS, tipFor } from "@/lib/tips";

const OFF = { recruiter: false, university: false };
const RECRUITER_ONLY = { recruiter: true, university: false };
const UNIVERSITY_ONLY = { recruiter: false, university: true };
const ALL_ON = { recruiter: true, university: true };

describe("portal-gated copy (UX-046)", () => {
  it("drops recruiter promises from landing copy while the recruiter portal is off", () => {
    const off = landingCopy(OFF);
    expect(off.heroSubline).not.toMatch(/recruiter/i);
    expect(off.trustGapClosing).not.toMatch(/recruiter/i);
    expect(off.climbBody).not.toMatch(/recruiter/i);
    expect(off.signedBody).not.toMatch(/recruiter/i);
    expect(off.tiersLadder.find((t) => t.id === "shine")?.meaning).not.toMatch(/recruiter/i);

    const recruitersRow = off.forOrgsRows.find((r) => r.label === "Recruiters");
    expect(recruitersRow?.text).toContain("aren't open yet");
    const universitiesRow = off.forOrgsRows.find((r) => r.label === "Universities");
    expect(universitiesRow?.text).toContain("aren't open yet");

    const on = landingCopy(ALL_ON);
    expect(on.heroSubline).toMatch(/recruiter/i);
    expect(on.trustGapClosing).toMatch(/recruiter/i);
    expect(on.climbBody).toMatch(/recruiter/i);
    expect(on.signedBody).toMatch(/recruiter/i);
    expect(on.tiersLadder.find((t) => t.id === "shine")?.meaning).toMatch(/recruiter/i);
    expect(on.faqItems.find((i) => i.q === "Can recruiters find me on Skilient?")?.a).toContain("turn recruiter visibility on");
  });

  it("gates the welcome description on /onboarding/done without losing the opening sentence", () => {
    const off = welcomeDescription(false);
    expect(off).toContain("This is where students prove what they can do.");
    expect(off).not.toMatch(/recruiter/i);

    const on = welcomeDescription(true);
    expect(on).toContain("This is where students prove what they can do.");
    expect(on).toMatch(/recruiters trust/i);
  });

  it("adds a scope note above the legal agreement whenever a portal is closed", () => {
    expect(agreementPortalNotice(OFF)).toMatch(/recruiter.*university/i);
    expect(agreementPortalNotice(RECRUITER_ONLY)).toMatch(/university/i);
    expect(agreementPortalNotice(RECRUITER_ONLY)).not.toMatch(/recruiter/i);
    expect(agreementPortalNotice(UNIVERSITY_ONLY)).toMatch(/recruiter/i);
    expect(agreementPortalNotice(UNIVERSITY_ONLY)).not.toMatch(/university/i);
    expect(agreementPortalNotice(ALL_ON)).toBeNull();
  });

  it("gates Student Pro entitlement keys and billing subtitle by portal flags", () => {
    const keys = [
      "cv.pdf_export",
      "cv.refresh_on_demand",
      "cv.templates",
      "cv.insights",
      "cv.viewer_names",
      "privacy.record_viewers",
      "insights.post_survey",
    ];
    expect(visibleStudentProKeys(keys, OFF)).not.toContain("cv.viewer_names");
    expect(visibleStudentProKeys(keys, OFF)).not.toContain("privacy.record_viewers");
    expect(visibleStudentProKeys(keys, RECRUITER_ONLY)).toContain("cv.viewer_names");
    expect(visibleStudentProKeys(keys, RECRUITER_ONLY)).not.toContain("privacy.record_viewers");
    expect(visibleStudentProKeys(keys, UNIVERSITY_ONLY)).not.toContain("cv.viewer_names");
    expect(visibleStudentProKeys(keys, UNIVERSITY_ONLY)).toContain("privacy.record_viewers");
    expect(isStudentProKeyVisible("cv.pdf_export", OFF)).toBe(true);

    expect(billingSubtitle(false)).not.toMatch(/being found/i);
    expect(billingSubtitle(true)).toMatch(/being found/i);
  });

  it("gates first-visit tip copy on cv and privacy behind the recruiter portal flag", () => {
    expect(tipFor("cv", { recruiter: false }).body).not.toMatch(/recruiter/i);
    expect(tipFor("privacy", { recruiter: false }).body).not.toMatch(/recruiter/i);
    expect(tipFor("cv", { recruiter: true }).body).toMatch(/recruiter/i);
    expect(tipFor("privacy", { recruiter: true }).body).toMatch(/recruiter/i);
  });

  it("never introduces em-dashes in any portal-gated UI string", () => {
    const samples: string[] = [];
    for (const flags of [OFF, RECRUITER_ONLY, UNIVERSITY_ONLY, ALL_ON]) {
      const l = landingCopy(flags);
      samples.push(
        l.heroSubline,
        l.trustGapClosing,
        l.climbBody,
        l.signedBody,
        ...l.tiersLadder.map((t) => t.meaning),
        ...l.forOrgsRows.map((r) => r.text),
        ...l.faqItems.map((i) => `${i.q} ${i.a}`),
        welcomeDescription(flags.recruiter),
        billingSubtitle(flags.recruiter),
        agreementPortalNotice(flags) ?? "",
        ...TIP_IDS.map((id) => {
          const tip = tipFor(id, flags);
          return `${tip.title} ${tip.body} ${tip.more}`;
        }),
      );
    }
    for (const s of samples) expect(s).not.toMatch(/\u2014/);
  });
});
