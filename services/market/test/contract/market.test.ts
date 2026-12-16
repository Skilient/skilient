/**
 * Market's contract on both transports: every method classified (staff writes, staff reads, portal methods, open
 * methods, service calls), the caller rules (and the owners' new methods refusing anyone but market), the portals flag
 * (with a portal off every one of its methods refuses as not found: web returns 404; the W11 done-when), and the rule
 * "every staff method checks role and two-factor level and writes the audit log before and after".
 */
import { Code, ConnectError } from "@connectrpc/connect";
import { ContentService } from "@skilient/contracts/content/v1/content_pb";
import { CredentialsService } from "@skilient/contracts/credentials/v1/credentials_pb";
import { MarketService } from "@skilient/contracts/market/v1/market_pb";
import { NotifyService } from "@skilient/contracts/notify/v1/notify_pb";
import { PeopleService } from "@skilient/contracts/people/v1/people_pb";
import { TrustService } from "@skilient/contracts/trust/v1/trust_pb";
import { WorkService } from "@skilient/contracts/work/v1/work_pb";
import { refusalReason } from "@skilient/platform";
import { describeTransports } from "@skilient/testing";
import { afterAll, describe, expect, it } from "vitest";
import { PORTAL } from "../../src/api";
import { callers } from "../../src/authorize";
import { auditRowsOf } from "../../../trust/test/world";
import { marketAudit } from "../world";
import { helpers } from "./helpers";
import { HOSTED, marketWorld, NU, stopWorlds, type MarketWorld } from "./world";

const worlds: MarketWorld[] = [];
let w: MarketWorld;
afterAll(() => stopWorlds(worlds));

/** Staff writes and the audit action each writes (the stack's ops_audit_log actions). */
const STAFF_WRITES: Record<string, string> = {
  decideOrg: "org.verify",
  resolveSpamReview: "org.spam_clear",
  updateSalesLead: "lead.update",
  reviewCompetition: "competition.approve",
  decideUniClaim: "uni.claim_reject",
  decideUniDomain: "uni.domain_reject",
  decideFinalYearBatch: "uni.final_year_reject",
  opsAssignUniOwner: "uni.owner_assign",
  opsRemoveUniQuestion: "uni.question_remove",
};
const STAFF_READS = [
  "opsOrgs",
  "opsOrgCase",
  "opsOrgReputation",
  "opsOrgDocument",
  "opsSpamReviews",
  "opsSalesLeads",
  "opsCompetitions",
  "opsUniQueue",
  "opsUniClaim",
  "opsUniList",
  "opsUniRecord",
  "opsUniQuestions",
  "opsUniversityHides",
];
const SERVICE_CALLS = ["noticeFacts", "opsInboxQueues", "appealSubjects", "awardsFor", "billingSubjects", "staleOffers"];
const all = MarketService.methods.map((x) => x.localName);
const PORTAL_METHODS = Object.keys(PORTAL);
/** Open to signed-in users (or anyone) whatever the flag: Openings, leads, events, the /u pages, hackathon pages. */
const OPEN = all.filter((x) => !(x in STAFF_WRITES) && !STAFF_READS.includes(x) && !SERVICE_CALLS.includes(x) && !PORTAL_METHODS.includes(x));

async function reason(p: Promise<unknown>): Promise<string | null> {
  try {
    await p;
    return null;
  } catch (e) {
    if (e instanceof ConnectError) return refusalReason(e) ?? `code:${e.code}`;
    throw e;
  }
}

describe("every method is classified", () => {
  it("staff writes, staff reads, portal methods, open methods and service calls cover the contract exactly once", () => {
    const listed = [...Object.keys(STAFF_WRITES), ...STAFF_READS, ...SERVICE_CALLS, ...PORTAL_METHODS, ...OPEN].sort();
    expect(new Set(listed).size).toBe(listed.length);
    expect(listed).toEqual([...all].sort());
    expect(Object.keys(callers).sort()).toEqual([...all].sort());
    expect(OPEN.sort()).toEqual(
      [
        "acceptOrgInvite",
        "answerUniQuestion",
        "cancelRsvp",
        "checkInEvent",
        "companyPage",
        "competitionPublic",
        "createOrganization",
        "createTeam",
        "ecosphereHome",
        "ecospherePage",
        "eventDetail",
        "eventsList",
        "inviteOrgMember",
        "inviteTeamMember",
        "landingStats",
        "markOpeningsSeen",
        "myEcosphere",
        "myOrg",
        "myOrgDocument",
        "myOrgInvites",
        "myRecordViewers",
        "myUniAnnouncements",
        "myUniQuestions",
        "openings",
        "openingsOverview",
        "openingsThisWeek",
        "orgInvitePreview",
        "orgMembersList",
        "portalsState",
        "removeOrgMember",
        "respondTeamInvite",
        "revokeOrgInvite",
        "rsvpEvent",
        "setOrgMemberRole",
        "submitOrgDocument",
        "submitRepo",
        "submitSalesLead",
        "updateCompanyPage",
      ].filter((x) => OPEN.includes(x)),
    );
  });
});

describeTransports(
  HOSTED,
  (env) => {
    const h = helpers(env, () => w);
    const m = () => env().client(MarketService);

    describe("callers", () => {
      it("service reads are their caller's; the owners' new methods are market's alone", async () => {
        expect(await reason(m().noticeFacts({ noticesJson: "{}" }, env().call()))).not.toBeNull();
        expect(await reason(m().opsInboxQueues({}, env().call()))).not.toBeNull();
        expect(await reason(m().billingSubjects({ orgIds: [], universityIds: [], userId: "", query: "" }, env().call()))).not.toBeNull();
        expect(JSON.parse((await env().client(MarketService, "billing").billingSubjects({ orgIds: [], universityIds: [NU.id], userId: "", query: "" }, env().call())).json)).toMatchObject({
          universities: { [NU.id]: { claimed: false, readers: [] } },
          seat: { org: null, university: null },
        });
        expect(JSON.parse((await env().client(MarketService, "notify").noticeFacts({ noticesJson: "{}" }, env().call())).json)).toMatchObject({ organizations: {} });
        for (const p of [
          () => env().client(PeopleService).universityFacts({ universityIds: [] }, env().call()),
          () => env().client(WorkService).openingItems({ userId: crypto.randomUUID(), categories: [] }, env().call()),
          () => env().client(CredentialsService).recruiterCv({ userId: crypto.randomUUID(), code: "" }, env().call()),
          () => env().client(ContentService).universityHideTarget({ universityId: NU.id, targetType: "post", targetId: crypto.randomUUID() }, env().call()),
          () => env().client(TrustService).openUniversityCase({ targetType: "post", targetId: crypto.randomUUID(), ownerId: "", snapshotJson: "{}", universityId: NU.id, reason: "Off topic" }, env().call()),
          () => env().client(NotifyService).lastActive({ userIds: [] }, env().call()),
        ])
          expect(await reason(p())).not.toBeNull();
        expect((await env().client(PeopleService, "market").universityFacts({ universityIds: [NU.id] }, env().call())).universities[0]?.slug).toBe(NU.slug);
        expect((await env().client(NotifyService, "market").lastActive({ userIds: [] }, env().call())).users).toEqual([]);
      });
    });

    describe("the portals flag (W11 done-when)", () => {
      it("with a portal off, every one of its methods refuses as not found; with it on, they answer", async () => {
        const boss = await h.staff("Sara Portals", ["super_admin", "accounts"]);
        const s = await h.student("Sami Portals");
        await h.portals(boss, { recruiter: false, university: false });
        for (const method of PORTAL_METHODS) {
          const call = (m() as unknown as Record<string, (r: object, o: object) => Promise<unknown>>)[method]!;
          const e = await call({}, h.as(s.token)).then(
            () => null,
            (x: unknown) => x,
          );
          expect(e instanceof ConnectError ? [method, refusalReason(e), e.code] : [method, e]).toEqual([method, "portal_closed", Code.NotFound]);
        }
        // Open methods never answer portal_closed.
        expect(await reason(m().openingsOverview({}, h.read(s.token)))).toBeNull();
        expect(JSON.parse((await m().openingsOverview({}, h.read(s.token))).json).cards.map((c: { category: string }) => c.category)).not.toContain("jobs");
        await h.portals(boss, { recruiter: true, university: true });
        expect(await reason(m().myOrg({}, h.read(s.token)))).toBeNull();
        expect(await reason(m().myBlockedCompanies({}, h.read(s.token)))).toBeNull();
        expect(JSON.parse((await m().openingsOverview({}, h.read(s.token))).json).cards.map((c: { category: string }) => c.category)).toEqual(
          expect.arrayContaining(["jobs", "contact_requests", "applications", "competitions", "job_fairs"]),
        );
        expect((await m().portalsState({}, env().call())).recruiter).toBe(true);
      });
    });

    describe("staff methods audit before and after", () => {
      it("students and staff without two-factor are refused every staff method", async () => {
        const boss = await h.staff("Sara Refused", ["super_admin", "accounts"]);
        await h.portals(boss, { recruiter: true, university: true });
        const s = await h.student("Sami Refused");
        const acc = await h.account({ role: "student", fullName: "Asma Nofactor", staffRoles: ["accounts"], aal2: false });
        for (const token of [s.token, acc.token]) {
          expect(await reason(m().opsOrgs({ status: "pending" }, h.read(token)))).toBe("accounts_staff_only");
          expect(await reason(m().decideOrg({ orgId: crypto.randomUUID(), action: "verify", reason: "" }, h.as(token)))).toBe("accounts_staff_only");
          expect(await reason(m().opsSalesLeads({}, h.read(token)))).toBe("accounts_staff_only");
          expect(await reason(m().decideUniClaim({ claimId: crypto.randomUUID(), approve: false, reason: "No" }, h.as(token)))).toBe("accounts_staff_only");
          expect(await reason(m().opsUniversityHides({ caseId: "" }, h.read(token)))).toBe("moderators_only_with_two_factor_on");
          expect(await reason(m().opsOrgReputation({ orgId: crypto.randomUUID() }, h.read(token)))).toBe("staff_only_with_two_factor_on");
        }
      });

      it("each staff write leaves an audit row with the state before and after, in its transaction", async () => {
        const boss = await h.staff("Sara Audit", ["super_admin", "accounts"]);
        await h.portals(boss, { recruiter: true, university: true });
        const { orgId, admin } = await h.organisation("Kestrel Audit Labs", "kestrel-audit.test", boss);
        // A spam review, a claim, a domain and a final-year request and a question, as their own flows leave them.
        const [rev] = await w.market<{ id: string }[]>`insert into market.org_spam_reviews (org_id, requests, declined, rate) values (${orgId}, 10, 9, 0.9) returning id::text`;
        const claimant = await h.official("Uzma Claimant");
        const [claim] = await w.market<{ id: string }[]>`
          insert into market.university_claims (university_id, requester_id, title, letter_path, letter_bytes) values (${NU.id}, ${claimant.id}, 'Registrar', ${`${claimant.id}/${crypto.randomUUID()}.pdf`}, 100) returning id::text`;
        const [dom] = await w.market<{ id: string }[]>`insert into market.university_domain_requests (university_id, domain, kind, reason) values (${NU.id}, 'alumni.nu-contract.test', 'both', 'Alumni mail') returning id::text`;
        const [fy] = await w.market<{ id: string }[]>`insert into market.final_year_batch_requests (university_id, batch_year, reason) values (${NU.id}, 2026, 'Early finish') returning id::text`;
        const [q] = await w.market<{ id: string }[]>`insert into market.university_questions (university_id, prompt, options) values (${NU.id}, 'Which club?', '["Chess","Robotics"]') returning id::text`;
        const { leadId } = await m().submitSalesLead({ kind: "recruiter", name: "Lina Lead", role: "HR", organisation: "Lead Co", email: "lina@lead-co.test", message: "We hire interns every summer." }, h.as(boss.token));
        const brief = "Build a small service that ranks things fairly and explains its choices. ".repeat(2);
        const start = new Date(Date.now() + 5 * 86_400_000).toISOString().slice(0, 10);
        const end = new Date(Date.now() + 14 * 86_400_000).toISOString().slice(0, 10);
        const { competitionId } = await m().saveCompetition(
          { competitionId: "", json: JSON.stringify({ title: "Audit Cup", role: "Backend intern", skills: [{ skill: "python", min_level: 2 }], brief, starts_on: start, ends_on: end, team_size: 2, prize: "PKR 50,000", rubric: [{ criterion: "Code", weight: 60 }, { criterion: "Design", weight: 40 }] }) },
          h.as(admin.token),
        );
        await m().submitCompetition({ competitionId }, h.as(admin.token));
        const owner = await h.official("Omar Owner", { id: "9a000000-0000-4000-8000-0000000000f1", domain: "nutech-contract.test" });

        await m().resolveSpamReview({ reviewId: rev!.id, action: "clear", reason: "Seasonal hiring" }, h.as(boss.token));
        await m().updateSalesLead({ leadId, status: "contacted", note: "Called them" }, h.as(boss.token));
        await m().reviewCompetition({ competitionId, approve: true, reason: "" }, h.as(boss.token));
        await m().decideUniClaim({ claimId: claim!.id, approve: false, reason: "Letter unsigned" }, h.as(boss.token));
        await m().decideUniDomain({ requestId: dom!.id, approve: false, reason: "Not official" }, h.as(boss.token));
        await m().decideFinalYearBatch({ requestId: fy!.id, approve: false, reason: "Not yet" }, h.as(boss.token));
        await m().opsAssignUniOwner({ universityId: "9a000000-0000-4000-8000-0000000000f1", email: owner.email, reason: "Signed MoU" }, h.as(boss.token));
        await m().opsRemoveUniQuestion({ questionId: q!.id, reason: "Asks too much" }, h.as(boss.token));
        await h.settle();

        const rows = await marketAudit(w);
        for (const [method, action] of Object.entries(STAFF_WRITES)) {
          const row = rows.find((r) => r.action === action);
          expect(row, `${method} writes ${action}`).toBeDefined();
          expect(row!.after, `${method}: after`).not.toBeNull();
          // A domain decision and an owner assignment had nothing before (as on the stack).
          if (!["decideUniDomain"].includes(method)) expect(row!.before, `${method}: before`).not.toBeNull();
        }
        // Copied to trust's /ops audit view by audit.recorded.
        const copied = await auditRowsOf(w, "market");
        expect(copied.map((r) => r.action)).toEqual(expect.arrayContaining(Object.values(STAFF_WRITES)));
      });
    });
  },
  marketWorld((x) => (w = x), worlds),
);
