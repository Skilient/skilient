/**
 * Market's pure rules, as the stack's functions computed them: talent filters, rubrics and skill requirements, brand
 * colours' contrast, page blocks, the sensitive-topic check, small-group suppression, webhook signatures and sealed
 * secrets, slugs and hosts, rubric totals.
 */
import { createHmac, randomBytes } from "node:crypto";
import { describe, expect, it } from "vitest";
import { newSecret, openSecret, sealSecret, signWebhook } from "../../src/domain/webhooks";
import { rubricOk, rubricTotal } from "../../src/store/competitions";
import { brandColourError, contrast, pageBlocksError, sensitiveTopic } from "../../src/store/ecosphere";
import { suppressGroups } from "../../src/store/fairs";
import { validRequirements } from "../../src/store/hiring";
import { PORTAL } from "../../src/api";
import { campusApi } from "../../src/api/campus";
import { events as marketEvents } from "../../src/events";
import { emailDomain, hostOf, memberChanged, orgStatusChanged, slugify } from "../../src/store/orgs";
import { checkFilters } from "../../src/store/talent";
import { REFUSALS } from "../../src/refusals";

const reason = (f: () => unknown) => {
  try {
    f();
    return null;
  } catch (e) {
    return (e as { metadata?: Headers }).metadata?.get("x-refusal") ?? "thrown";
  }
};

describe("talent_filters", () => {
  it("allows the listed keys and shapes", () => {
    expect(reason(() => checkFilters({ skills: [{ skill: "python", min_level: 2 }], universities: ["99c10000-0000-4000-8000-00000000000a"], batch_from: "2025", active_days: 90, availability: ["internship"], city: "Lahore", remote: false }))).toBeNull();
  });
  it("refuses unknown keys, bad levels, tiers, days and too many skills", () => {
    expect(reason(() => checkFilters({ salary: 1 }))).toBe("you_can_t_filter_by");
    expect(reason(() => checkFilters({ code_check: true }))).toBe("you_can_t_filter_by"); // retired with code checks (December 2026)
    expect(reason(() => checkFilters([]))).toBe("filters_must_be_an_object");
    expect(reason(() => checkFilters({ skills: [{ skill: "python", min_level: 5 }] }))).toBe("each_skill_needs_a_name_and_a_level_from");
    expect(reason(() => checkFilters({ skills: Array.from({ length: 11 }, () => ({ skill: "go" })) }))).toBe("pick_up_to_10_skills");
    expect(reason(() => checkFilters({ min_tier: "gold" }))).toBe("unknown_tier");
    expect(reason(() => checkFilters({ active_days: 7 }))).toBe("activity_is_30_90_or_180_days");
    expect(reason(() => checkFilters({ city: "L" }))).toBe("check_the_city_and_the_yes_no_filters");
  });
});

describe("requirements and rubrics", () => {
  it("valid_skill_requirements: up to 10, each a slug and a level 1 to 4", () => {
    expect(validRequirements([{ skill: "react", min_level: 2 }])).toBe(true);
    expect(validRequirements([{ skill: "React", min_level: 2 }])).toBe(false);
    expect(validRequirements([{ skill: "react", min_level: 0 }])).toBe(false);
    expect(validRequirements({})).toBe(false);
  });
  it("rubric_ok: 2 to 6 criteria adding up to 100", () => {
    expect(rubricOk([{ criterion: "Code", weight: 60 }, { criterion: "Design", weight: 40 }])).toBe(true);
    expect(rubricOk([{ criterion: "Code", weight: 100 }])).toBe(false);
    expect(rubricOk([{ criterion: "Code", weight: 50 }, { criterion: "Design", weight: 40 }])).toBe(false);
  });
  it("a score's total is weighted and rounded to two places; every criterion 0 to 10", () => {
    const r = [{ criterion: "Code", weight: 60 }, { criterion: "Design", weight: 40 }];
    expect(rubricTotal(r, { Code: 7.5, Design: "9" })).toBe(81);
    expect(reason(() => rubricTotal(r, { Code: 11, Design: 1 }))).toBe("score_every_criterion_from_0_to_10");
  });
});

describe("the ecosphere", () => {
  it("contrast ratio as WCAG computes it", () => {
    expect(contrast("#000000", "#ffffff")!.toFixed(2)).toBe("21.00");
  });
  it("brand colours need 4.5:1 against the page in each theme, worded with the ratio", () => {
    expect(brandColourError({ primary: { light: "#0E0D0B", dark: "#F0EFED" } })).toBeNull();
    expect(brandColourError({ primary: { light: "#ffffff", dark: "#000000" } })).toMatch(/^the primary colour for light mode is only 1\.\d\d:1 against the page; it needs 4\.5:1$/);
    expect(brandColourError({ accent: { light: "red", dark: "#000000" } })).toBe("colours are #RRGGBB, one for light and one for dark");
  });
  it("page blocks", () => {
    const u = "99c10000-0000-4000-8000-00000000000a";
    expect(pageBlocksError(u, [{ type: "text", text: "Hello" }, { type: "events", count: 3 }, { type: "links", items: [{ label: "Site", url: "https://x.test" }] }])).toBeNull();
    expect(pageBlocksError(u, [{ type: "image", path: "other/x.webp" }])).toBe("upload the image first (captions up to 200 characters)");
    expect(pageBlocksError(u, [{ type: "events", count: 11 }])).toBe("show 1 to 10 items");
    expect(pageBlocksError(u, [{ type: "video" }])).toBe("unknown block type");
  });
  it("onboarding questions never ask about religion, ethnicity, health, politics or income (word starts, any case)", () => {
    expect(sensitiveTopic("Which Religion do you follow?")).toBe(true);
    expect(sensitiveTopic("Your political party")).toBe(true);
    expect(sensitiveTopic("Which club would you join?")).toBe(false);
    expect(sensitiveTopic("unhealthy")).toBe(false);
  });
});

describe("small groups", () => {
  it("hides counts under 5, and the next smallest when only one is hidden", () => {
    expect(suppressGroups([{ label: "CS", count: 9 }, { label: "EE", count: 3 }, { label: "ME", count: 6 }])).toEqual([
      { label: "CS", count: 9 },
      { label: "EE", count: null },
      { label: "ME", count: null },
    ]);
    expect(suppressGroups([{ label: "A", count: 2 }, { label: "B", count: 1 }, { label: "C", count: 7 }])).toEqual([
      { label: "A", count: null },
      { label: "B", count: null },
      { label: "C", count: 7 },
    ]);
  });
});

describe("webhooks", () => {
  it("signs t.body with HMAC-SHA256, as receivers rebuild it", () => {
    const secret = newSecret();
    expect(signWebhook(secret, "{}", 1700000000)).toBe(`t=1700000000,v1=${createHmac("sha256", secret).update("1700000000.{}").digest("hex")}`);
  });
  it("seals the secret under a key bound to the webhook", () => {
    const key = randomBytes(32);
    const s = sealSecret(key, "whsec_abc", "w1");
    expect(openSecret(key, s, "w1")).toBe("whsec_abc");
    expect(() => openSecret(key, s, "w2")).toThrow();
  });
});

describe("organisations", () => {
  it("slugs, hosts and email domains as the stack's helpers", () => {
    expect(slugify("Kestrel  Labs (Pvt.) Ltd")).toBe("kestrel-labs-pvt-ltd");
    expect(hostOf("https://www.Kestrel.test/careers")).toBe("kestrel.test");
    expect(emailDomain(" Amna@Kestrel.TEST ")).toBe("kestrel.test");
  });
  it("opens organisation workspace methods while keeping recruiting gated behind recruiter portal", () => {
    const openWorkspace = [
      "createOrganization",
      "myOrg",
      "inviteOrgMember",
      "acceptOrgInvite",
      "myOrgInvites",
      "orgInvitePreview",
      "orgMembersList",
      "removeOrgMember",
      "revokeOrgInvite",
      "setOrgMemberRole",
      "submitOrgDocument",
      "myOrgDocument",
      "companyPage",
      "updateCompanyPage",
    ] as const;
    for (const method of openWorkspace) expect(PORTAL[method]).toBeUndefined();
    const gatedRecruit = [
      "orgActivity",
      "orgAnalytics",
      "talentExplore",
      "searchTalent",
      "saveJob",
      "publishJob",
      "hiresList",
      "sendContactRequest",
      "createShortlist",
      "saveSearch",
      "myRecruiterPrefs",
      "saveCompetition",
      "apiSettings",
      "createWebhook",
    ] as const;
    for (const method of gatedRecruit) expect(PORTAL[method]).toEqual(["recruiter"]);
  });
  it("builds org.member_changed and org.status_changed events for identity, community, credentials, and ranking", () => {
    expect(marketEvents.publishes).toContain("org.status_changed");
    const u = "00000000-0000-4000-8000-000000000001";
    const org = "00000000-0000-4000-8000-000000000002";
    expect(memberChanged(u, "acme.test", org, true)).toEqual({
      type: "org.member_changed",
      subjects: [u],
      payload: { user_id: u, org_domain: "acme.test", org_id: org, active: true },
    });
    expect(memberChanged(u, null, org, false)).toEqual({
      type: "org.member_changed",
      subjects: [u],
      payload: { user_id: u, org_domain: null, org_id: org, active: false },
    });
    expect(memberChanged(u, "acme.test")).toEqual({
      type: "org.member_changed",
      subjects: [u],
      payload: { user_id: u, org_domain: "acme.test", org_id: null, active: true },
    });
    const ts = new Date("2026-12-16T00:00:00.000Z");
    expect(orgStatusChanged({ id: org, name: "Acme", slug: "acme", status: "verified", verified_at: ts })).toEqual({
      type: "org.status_changed",
      subjects: [org],
      payload: { org_id: org, title: "Acme", slug: "acme", logo_path: null, status: "verified", verified_at: "2026-12-16T00:00:00.000Z" },
    });
    expect(orgStatusChanged({ id: org, name: "Acme", slug: "acme", logo_path: "org/logo.webp", status: "pending", verified_at: null })).toEqual({
      type: "org.status_changed",
      subjects: [org],
      payload: { org_id: org, title: "Acme", slug: "acme", logo_path: "org/logo.webp", status: "pending", verified_at: null },
    });
  });
  it("every refusal has a reason, a kind, wording and a SQLSTATE", () => {
    for (const [k, v] of Object.entries(REFUSALS)) expect([k, v.text.length > 0, /^[0-9A-Z]{5}$/.test(v.sqlstate)]).toEqual([k, true, true]);
  });
  it("retires university hackathons and judging with portal_closed while keeping recruiter competitions gated", async () => {
    const api = campusApi({} as never);
    const retired = ["saveHackathon", "uniHackathons", "finishHackathon", "judgeScoreTeam", "myJudging", "judgeHackathon"] as const;
    for (const method of retired) {
      const fn = api[method] as (() => Promise<unknown>) | undefined;
      expect(fn, method).toBeDefined();
      const got = await fn!().then(
        () => null,
        (e: unknown) => (e as { metadata?: Headers }).metadata?.get("x-refusal") ?? "thrown",
      );
      expect(got, method).toBe("portal_closed");
    }
    const recruiterCompetitions = ["saveCompetition", "submitCompetition", "competitionManage", "competitionsForOrg", "scoreTeam", "finishCompetition"] as const;
    for (const method of recruiterCompetitions) expect(PORTAL[method]).toEqual(["recruiter"]);
  });
});
