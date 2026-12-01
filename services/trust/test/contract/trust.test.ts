/**
 * Trust's contract on both transports: every method classified (staff writes, staff reads, user calls, service calls),
 * the caller rules, the owners' reads added for trust (ReportTargets, AppealSubjects) refusing anyone but trust, and
 * the rule "every staff method checks role and two-factor level and writes the audit log before and after": each staff
 * write runs once and leaves a row with its before and after, and staff without two-factor are refused.
 */
import { ConnectError } from "@connectrpc/connect";
import { CommunityService } from "@skilient/contracts/community/v1/community_pb";
import { ContentService } from "@skilient/contracts/content/v1/content_pb";
import { CredentialsService } from "@skilient/contracts/credentials/v1/credentials_pb";
import { MessagingService } from "@skilient/contracts/messaging/v1/messaging_pb";
import { PeopleService } from "@skilient/contracts/people/v1/people_pb";
import { TrustService } from "@skilient/contracts/trust/v1/trust_pb";
import { WorkService } from "@skilient/contracts/work/v1/work_pb";
import { refusalReason } from "@skilient/platform";
import { describeTransports } from "@skilient/testing";
import { afterAll, describe, expect, it } from "vitest";
import { helpers } from "../../../community/test/contract/helpers";
import { callers } from "../../src/authorize";
import { auditRowsOf } from "../world";
import { drain, HOSTED, stopWorlds, trustWorld, type TrustWorld } from "./world";

const worlds: TrustWorld[] = [];
let w: TrustWorld;
afterAll(() => stopWorlds(worlds));

/** Staff writes and the audit action each writes (the stack's ops_audit_log actions). */
const STAFF_WRITES: Record<string, string> = {
  claimCase: "report.claim",
  resolveCase: "report.dismiss",
  sanctionUser: "sanction.warn",
  sanctionOrg: "sanction.org_throttle",
  liftSanction: "sanction.lift",
  opsFileAppeal: "appeal.file_for_user",
  claimAppeal: "appeal.claim",
  decideAppeal: "appeal.upheld",
  opsAuditExport: "audit.export",
  opsViewAsStart: "view_as.start",
  opsSetConfig: "config.set",
  claimFeedback: "feedback.claim",
  respondFeedback: "feedback.respond",
};
/** Staff reads (and the view-as page, which records the page in the session; the session's start is audited). */
const STAFF_READS = [
  "opsQueue",
  "opsCase",
  "opsCaseOwner",
  "opsSanctions",
  "opsFindAccount",
  "opsAppeals",
  "opsAppealCase",
  "opsAuditSearch",
  "opsAuditFilters",
  "opsInbox",
  "opsUserSearch",
  "opsUserRecord",
  "opsViewAsPage",
  "opsConfigKeys",
  "opsConfigHistory",
  "feedbackQueue",
  "feedbackCase",
  "opsMetrics",
];
const USER_CALLS = ["submitReport", "myModerationNotice", "myRestriction", "myAppealable", "myAppeals", "submitAppeal", "submitFeedback", "myFeedback", "recordWebVitals", "recordEmailSignal"];
const SERVICE_CALLS = ["configValues", "recordServiceSignal", "noticeFacts", "openUniversityCase"];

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
  it("staff writes, staff reads, user calls and service calls cover the contract exactly once", () => {
    const all = [...Object.keys(STAFF_WRITES), ...STAFF_READS, ...USER_CALLS, ...SERVICE_CALLS].sort();
    expect(new Set(all).size).toBe(all.length);
    expect(all).toEqual(Object.keys(callers).sort());
    expect(TrustService.methods.map((m) => m.localName).sort()).toEqual(all);
  });
});

describeTransports(
  HOSTED,
  (env) => {
    const h = helpers(env, () => w);
    const t = () => env().client(TrustService);
    const as = (token: string) => ({ ...env().call({ userToken: token }), headers: { "idempotency-key": crypto.randomUUID() } });
    const read = (token: string) => env().call({ userToken: token });
    const settle = () => drain(w, env().host);

    describe("callers", () => {
      it("signed-out calls are refused; NoticeFacts is notify's; the owners' new reads are trust's alone", async () => {
        expect(await reason(t().submitReport({ targetType: "post", targetId: crypto.randomUUID(), reason: "spam", detail: "", messageIds: [] }, { ...env().call(), headers: { "idempotency-key": crypto.randomUUID() } }))).toBe("not_signed_in");
        expect(await reason(t().myRestriction({}, env().call()))).toBe("not_signed_in");
        expect(await reason(t().noticeFacts({ caseIds: [], viewSessionIds: [] }, env().call()))).not.toBeNull();
        expect((await env().client(TrustService, "notify").noticeFacts({ caseIds: [], viewSessionIds: [] }, env().call())).cases).toEqual([]);
        // OpenUniversityCase is market's (W11; its journey opens and resolves one).
        expect(await reason(t().openUniversityCase({ targetType: "post", targetId: crypto.randomUUID(), ownerId: "", snapshotJson: "{}", universityId: crypto.randomUUID(), reason: "Off topic" }, env().call()))).not.toBeNull();
        const target = { viewerId: crypto.randomUUID(), targets: [] };
        for (const p of [
          () => env().client(ContentService).reportTargets(target, env().call()),
          () => env().client(MessagingService).reportTargets({ ...target, contextIds: [] }, env().call()),
          () => env().client(PeopleService).reportTargets(target, env().call()),
          () => env().client(WorkService).reportTargets(target, env().call()),
          () => env().client(CommunityService).reportTargets(target, env().call()),
          () => env().client(CredentialsService).reportTargets(target, env().call()),
          () => env().client(WorkService).appealSubjects({ userId: "", subjects: [] }, env().call()),
          () => env().client(CredentialsService).appealSubjects({ userId: "", subjects: [] }, env().call()),
        ])
          expect(await reason(p())).not.toBeNull();
        expect((await env().client(ContentService, "trust").reportTargets(target, env().call())).facts).toEqual([]);
        expect((await env().client(WorkService, "trust").appealSubjects({ userId: crypto.randomUUID(), subjects: [] }, env().call())).subjects).toEqual([]);
      });
    });

    describe("staff methods audit before and after", () => {
      it("staff without two-factor, and students, are refused every staff method", async () => {
        const mod = await h.onboarded("Mona Nofactor", { staffRoles: ["moderator", "super_admin"] });
        const aal1 = await w.token(mod.id, "aal1");
        const s = await h.onboarded("Sami Student");
        for (const token of [aal1, s.token]) {
          expect(await reason(t().opsQueue({ status: "open" }, read(token)))).toBe("moderators_only");
          expect(await reason(t().opsInbox({ queue: "" }, read(token)))).toBe("staff_only");
          expect(await reason(t().opsSetConfig({ key: "feed.diversity", valueJson: "{}", reason: "x", expectedVersion: 1 }, as(token)))).toBe("super_admins_only");
          expect(await reason(t().sanctionUser({ userId: s.id, kind: "warn", until: "", reason: "Be kind", caseId: "" }, as(token)))).toBe("moderators_only");
          expect(await reason(t().claimFeedback({ feedbackId: crypto.randomUUID(), claim: true }, as(token)))).toBe("staff_only");
        }
      });

      it("each staff write leaves an audit row with the state before and after, in its transaction", async () => {
        const [a, b, c] = [await h.onboarded("Amna Audit"), await h.onboarded("Bilal Audit"), await h.onboarded("Chen Audit")];
        const [mod, mod2] = [await h.onboarded("Mona Audit", { staffRoles: ["moderator"] }), await h.onboarded("Omar Audit", { staffRoles: ["moderator"] })];
        const boss = await h.onboarded("Sara Audit", { staffRoles: ["super_admin", "accounts"] });
        const { postId } = await env().client(ContentService).createPost({ type: "general", audience: "university", body: "A post for the audit contract" }, as(a.token));
        await settle();
        const { caseId } = await t().submitReport({ targetType: "post", targetId: postId, reason: "spam", detail: "", messageIds: [] }, as(b.token));
        await t().claimCase({ caseId, claim: true }, as(mod.token));
        await t().resolveCase({ caseId, action: "dismiss", reason: "Ordinary post", severity: "" }, as(mod.token));
        const { sanctionId } = await t().sanctionUser({ userId: c.id, kind: "warn", until: "", reason: "Mind the rules", caseId: "" }, as(mod.token));
        await t().sanctionOrg({ orgId: crypto.randomUUID(), kind: "throttle", until: "", perDay: 5, reason: "Spam contacts" }, as(boss.token));
        const susp = (await t().sanctionUser({ userId: c.id, kind: "suspend", until: new Date(Date.now() + 86_400_000).toISOString(), reason: "Cool off", caseId: "" }, as(mod.token))).sanctionId;
        await t().liftSanction({ sanctionId: susp, reason: "Lifted early" }, as(mod.token));
        const { appealId } = await t().opsFileAppeal({ decisionType: "sanction", decisionId: sanctionId, body: "Filed by phone for the student.", reason: "Phone call" }, as(mod2.token));
        void appealId;
        const susp2 = (await t().sanctionUser({ userId: c.id, kind: "suspend", until: new Date(Date.now() + 86_400_000).toISOString(), reason: "Cool off again", caseId: "" }, as(mod.token))).sanctionId;
        const ap2 = (await t().opsFileAppeal({ decisionType: "sanction", decisionId: susp2, body: "Filed by phone for the student.", reason: "Phone call" }, as(mod2.token))).appealId;
        await t().claimAppeal({ appealId: ap2, claim: true }, as(mod2.token));
        await t().decideAppeal({ appealId: ap2, outcome: "upheld", reason: "It stands" }, as(mod2.token));
        await t().opsAuditExport({ reason: "Contract test", staffId: "", action: "", targetType: "", from: "", to: "" }, as(boss.token));
        await t().opsViewAsStart({ userId: a.id, reason: "Support ticket" }, as(mod.token));
        const keys = JSON.parse((await t().opsConfigKeys({}, read(boss.token))).json) as { key: string; version: number }[];
        await t().opsSetConfig({ key: "survey.public_min", valueJson: "4", reason: "Fewer answers", expectedVersion: keys.find((k) => k.key === "survey.public_min")!.version }, as(boss.token));
        const { feedbackId } = await t().submitFeedback({ type: "bug", body: "Audit contract feedback", screenshotPath: "", page: "/feed", device: "desktop", appVersion: "1.0" }, as(a.token));
        await t().claimFeedback({ feedbackId, claim: true }, as(mod.token));
        await t().respondFeedback({ feedbackId, status: "reviewing", reply: "" }, as(mod.token));
        const rows = await w.trust<{ action: string; before: unknown; after: unknown }[]>`select action, before, after from trust.audit_log where service = 'trust'`;
        for (const [method, action] of Object.entries(STAFF_WRITES)) {
          const row = rows.find((r) => r.action === action);
          expect(row, `${method} writes ${action}`).toBeDefined();
          expect(row!.after, `${method}: after`).not.toBeNull();
          // Before is the state replaced; a new thing (an appeal filed, a view started, an org throttle) had none.
          if (!["opsFileAppeal", "opsViewAsStart", "sanctionOrg"].includes(method)) expect(row!.before, `${method}: before`).not.toBeNull();
        }
        expect((await auditRowsOf(w, "trust")).length).toBeGreaterThanOrEqual(Object.keys(STAFF_WRITES).length);
      });
    });
  },
  trustWorld((x) => (w = x), worlds),
);
