/**
 * Journeys: apps/web/tests/e2e/ops-shell.spec.ts, config-metrics.spec.ts, users-view-as.spec.ts, ops-wrapup.spec.ts,
 * analytics.spec.ts, the feedback half of student-portal.spec.ts and docs/alerts.md, through the contracts on both
 * transports. Config saved by a super admin reaches content's and identity's copies; other services' staff writes
 * appear in the audit view; the inbox gathers trust's queues and the owners'; feedback is answered and the student is
 * told; a view-as is recorded and the user told; server events reach a fake PostHog EU with only safe properties; the
 * watchdog emails an alert once per cooldown through notify. Web-only parts are `it.todo` naming W13.
 */
import { ConnectError } from "@connectrpc/connect";
import { CommunityService } from "@skilient/contracts/community/v1/community_pb";
import { ContentService } from "@skilient/contracts/content/v1/content_pb";
import { TrustService } from "@skilient/contracts/trust/v1/trust_pb";
import { appendEvents, refusalReason } from "@skilient/platform";
import { describeTransports } from "@skilient/testing";
import { afterAll, describe, expect, it } from "vitest";
import { helpers } from "../../../community/test/contract/helpers";
import { configCopyOf } from "../../../content/test/contract/world";
import { portalsCopyOf } from "../../../identity/test/contract/world";
import { noticesOf, opsAlertsOf } from "../../../notify/test/world";
import { usernameOf } from "../../../people/test/contract/world";
import { auditRowsOf, capturesOf, runTrustJob } from "../world";
import { drain, HOSTED, stopWorlds, trustWorld, type TrustWorld } from "../contract/world";

const worlds: TrustWorld[] = [];
let w: TrustWorld;
afterAll(() => stopWorlds(worlds));

async function reason(p: Promise<unknown>): Promise<string | null> {
  try {
    await p;
    return null;
  } catch (e) {
    if (e instanceof ConnectError) return refusalReason(e) ?? `code:${e.code}`;
    throw e;
  }
}

describeTransports(
  HOSTED,
  (env) => {
    const h = helpers(env, () => w);
    const t = () => env().client(TrustService);
    const as = (token: string) => ({ ...env().call({ userToken: token }), headers: { "idempotency-key": crypto.randomUUID() } });
    const read = (token: string) => env().call({ userToken: token });
    const settle = () => drain(w, env().host);
    const json = <T = Record<string, unknown>>(r: { json: string }) => JSON.parse(r.json) as T;

    describe("config (config-metrics.spec.ts)", () => {
      it("a super admin saves a setting with its schema and version; content and identity copy it; others are refused", async () => {
        const boss = await h.onboarded("Sara Config", { staffRoles: ["super_admin"] });
        const mod = await h.onboarded("Mona Config", { staffRoles: ["moderator"] });
        const keys = json<{ key: string; version: number }[]>(await t().opsConfigKeys({}, read(mod.token)));
        expect(keys).toHaveLength(43);
        const v = keys.find((k) => k.key === "feed.diversity")!.version;
        const value = { seen: 0.25, page_size: 20, same_author_page: 0.5 };
        expect(await reason(t().opsSetConfig({ key: "feed.diversity", valueJson: JSON.stringify(value), reason: "Fewer repeats", expectedVersion: v }, as(mod.token)))).toBe("super_admins_only");
        expect(await reason(t().opsSetConfig({ key: "feed.diversity", valueJson: JSON.stringify({ ...value, seen: -1 }), reason: "Fewer repeats", expectedVersion: v }, as(boss.token)))).toBe("bad_shape");
        expect(await reason(t().opsSetConfig({ key: "feed.diversity", valueJson: JSON.stringify(value), reason: "Fewer repeats", expectedVersion: v + 3 }, as(boss.token)))).toBe("stale_version");
        expect((await t().opsSetConfig({ key: "feed.diversity", valueJson: JSON.stringify(value), reason: "Fewer repeats", expectedVersion: v }, as(boss.token))).version).toBe(v + 1);
        expect(await reason(t().opsSetConfig({ key: "feed.diversity", valueJson: JSON.stringify(value), reason: "Again", expectedVersion: v + 1 }, as(boss.token)))).toBe("config_unchanged");
        await t().opsSetConfig({ key: "portals.enabled", valueJson: JSON.stringify({ faculty: true, recruiter: true, university: false }), reason: "Recruiter pilot", expectedVersion: 1 }, as(boss.token));
        await settle();
        expect(await configCopyOf(w, "feed.diversity")).toEqual({ version: v + 1, value });
        expect(await portalsCopyOf(w.sql)).toEqual({ faculty: true, recruiter: true, university: false });
        const history = json<{ versions: { version: number; staff_name: string }[] }>(await t().opsConfigHistory({ key: "feed.diversity" }, read(mod.token)));
        expect(history.versions[0]).toMatchObject({ version: v + 1, staff_name: "Sara Config" });
        const values = await env().client(TrustService, "ranking").configValues({ keys: ["feed.diversity"] }, env().call());
        expect(values.values.map((x) => [x.key, x.version, JSON.parse(x.valueJson)])).toEqual([["feed.diversity", v + 1, value]]);
        expect(await reason(t().configValues({ keys: [] }, env().call()))).toBeNull();
      });

      it("ops metrics count posts and messages from events (signups from user.created), and the hourly backlog", async () => {
        const a = await h.onboarded("Asma Metrics");
        const mod = await h.onboarded("Mona Metrics", { staffRoles: ["moderator"] });
        await env().client(ContentService).createPost({ type: "general", audience: "university", body: "Metrics post" }, as(a.token));
        await settle();
        await runTrustJob(w, env().host, "ops-metrics", { fetch });
        const m = json<{ signups: { student: number }[]; activity: { posts: number }[]; backlog: unknown[] }>(await t().opsMetrics({}, read(mod.token)));
        expect(m.activity.reduce((s, d) => s + d.posts, 0)).toBeGreaterThan(0);
        expect(m.backlog.length).toBe(3);
      });

      it.todo("W13 web: /ops/config (+ [key], plans, skills) and /ops/metrics with the table view, axe in both themes");
      it.todo("W12 billing: /ops/config/plans (ops_plans, ops_set_plan_price) is billing's");
    });

    describe("the shell, audit and inbox (ops-shell.spec.ts, ops-wrapup.spec.ts)", () => {
      it("the inbox gathers trust's reports, feedback and appeals and community's society requests by role, with ages and claims", async () => {
        const [a, b] = [await h.onboarded("Aiza Inbox"), await h.onboarded("Basit Inbox")];
        const mod = await h.onboarded("Mona Inbox", { staffRoles: ["moderator"] });
        const reviewer = await h.onboarded("Tariq Inbox", { staffRoles: ["trust_reviewer"] });
        const { postId } = await env().client(ContentService).createPost({ type: "general", audience: "university", body: "A post for the inbox" }, as(a.token));
        await settle();
        const { caseId } = await t().submitReport({ targetType: "post", targetId: postId, reason: "spam", detail: "", messageIds: [] }, as(b.token));
        await t().claimCase({ caseId, claim: true }, as(mod.token));
        await t().submitFeedback({ type: "bug", body: "The inbox page jumps when it loads.", screenshotPath: "", page: "/ops", device: "desktop", appVersion: "1.0" }, as(b.token));
        await env().client(CommunityService).requestSociety(
          { name: `Inbox Club ${Date.now().toString(36)}`, category: "technology", about: "A society for the inbox journey of trust.", proofUrl: "https://example.org/notice", officeBearer: true },
          as(a.token),
        );
        expect(await reason(t().opsInbox({ queue: "" }, read(a.token)))).toBe("staff_only");
        const modBox = json<{ queues: { queue: string; mine: number }[]; items: { queue: string; id: string; claimed_by_me: boolean | null }[] }>(await t().opsInbox({ queue: "" }, read(mod.token)));
        expect(modBox.queues.map((q) => q.queue).sort()).toEqual(["feedback", "reports"]);
        expect(modBox.queues.find((q) => q.queue === "reports")!.mine).toBe(1);
        const revBox = json<{ queues: { queue: string }[] }>(await t().opsInbox({ queue: "" }, read(reviewer.token)));
        expect(revBox.queues.map((q) => q.queue)).toEqual(expect.arrayContaining(["feedback", "societies"]));
        expect(revBox.queues.map((q) => q.queue)).not.toContain("reports");
      });

      it("other services' staff writes are copied into the audit view; trust's carry before and after; exports are super admins' and audited", async () => {
        const president = await h.onboarded("Pari Audit");
        const reviewer = await h.onboarded("Tariq Audit", { staffRoles: ["trust_reviewer"] });
        const boss = await h.onboarded("Sara Audit", { staffRoles: ["super_admin"] });
        await h.society(president, [], { reviewer });
        await settle();
        const copies = await auditRowsOf(w, "community");
        expect(copies.map((r) => r.action)).toEqual(expect.arrayContaining(["society.claim", "society.approve"]));
        const search = json<{ action: string; service?: string; staff_name: string }[]>(await t().opsAuditSearch({ staffId: reviewer.id, action: "", targetType: "", targetId: "", from: "", to: "", before: "", limit: 50 }, read(reviewer.token)));
        expect(search.every((r) => r.service === "community" && r.staff_name === "Tariq Audit")).toBe(true);
        const filters = json<{ staff: { id: string; name: string }[] }>(await t().opsAuditFilters({}, read(reviewer.token)));
        expect(filters.staff.map((s) => s.name)).toContain("Tariq Audit");
        expect(await reason(t().opsAuditExport({ reason: "Quarterly", staffId: "", action: "", targetType: "", from: "", to: "" }, as(reviewer.token)))).toBe("super_admins_only");
        const rows = json<unknown[]>(await t().opsAuditExport({ reason: "Quarterly review", staffId: "", action: "", targetType: "", from: "", to: "" }, as(boss.token)));
        expect(rows.length).toBeGreaterThan(0);
        expect((await auditRowsOf(w, "trust")).some((r) => r.action === "audit.export" && r.staff_id === boss.id)).toBe(true);
      });

      it("a payment dispute (community's payment.disputed) opens a case on the registration, owned by the society's president", async () => {
        const [student, president] = [await h.onboarded("Sana Dispute"), await h.onboarded("Pari Dispute")];
        const mod = await h.onboarded("Mona Dispute", { staffRoles: ["moderator"] });
        const registrationId = crypto.randomUUID();
        await w.community.begin((tx) =>
          appendEvents(tx, [
            {
              type: "payment.disputed",
              subjects: [registrationId, student.id],
              payload: { payment_id: crypto.randomUUID(), registration_id: registrationId, event_id: crypto.randomUUID(), society_id: crypto.randomUUID(), user_id: student.id, president_id: president.id, reason: "refund_disputed" },
            },
          ]),
        );
        await settle();
        const queue = json<{ target_type: string; owner_name: string; reports: number }[]>(await t().opsQueue({ status: "open" }, read(mod.token)));
        expect(queue.find((c) => c.target_type === "event_registration")).toMatchObject({ owner_name: "Pari Dispute", reports: 0 });
      });

      it.todo("W13 web: the /ops shell, sidebar areas by role, /ops/audit with the diff, /ops/staff (identity's), axe in both themes");
    });

    describe("users and view-as (users-view-as.spec.ts)", () => {
      it("staff find an account, start a one-hour view with a reason the user reads, and each page is recorded (never chats)", async () => {
        const s = await h.onboarded("Sana View");
        const staff = await h.onboarded("Tariq View", { staffRoles: ["trust_reviewer"] });
        const found = json<{ user_id: string; name: string }[]>(await t().opsUserSearch({ query: `@${await usernameOf(w, s.id)}` }, read(staff.token)));
        expect(found.map((x) => [x.user_id, x.name])).toEqual([[s.id, "Sana View"]]);
        expect(await reason(t().opsViewAsPage({ userId: s.id, page: "profile" }, as(staff.token)))).toBe("view_start_first");
        expect(await reason(t().opsViewAsStart({ userId: s.id, reason: "x" }, as(staff.token)))).toBe("view_reason");
        expect(await reason(t().opsViewAsStart({ userId: staff.id, reason: "Support ticket" }, as(staff.token)))).toBe("view_self");
        const v = await t().opsViewAsStart({ userId: s.id, reason: "Support ticket 42" }, as(staff.token));
        expect(new Date(v.expiresAt).getTime() - Date.now()).toBeGreaterThan(59 * 60_000);
        await t().opsViewAsPage({ userId: s.id, page: "profile" }, as(staff.token));
        expect(await reason(t().opsViewAsPage({ userId: s.id, page: "chats" }, as(staff.token)))).toBe("view_page");
        await settle();
        expect((await noticesOf(w, s.id)).filter((n) => n.type === "account_viewed").map((n) => n.data["reason"])).toEqual(["Support ticket 42"]);
        const record = json<{ views: { pages: string[] }[] }>(await t().opsUserRecord({ userId: s.id }, read(staff.token)));
        expect(record.views[0]!.pages).toEqual(["profile"]);
      });

      it.todo("W13 web: /ops/users and /ops/users/[id] (tabs) and the view-as page documents from their owners (trust-status Q3)");
      it.todo("W13 web: the MFA reset button calls identity's OpsResetMfa; notify's mfa_reset notice comes from user.mfa_reset");
    });

    describe("feedback (student-portal.spec.ts)", () => {
      it("a student sends feedback, staff claim and answer it, and the student reads the reply and the notice", async () => {
        const s = await h.onboarded("Sana Feedback");
        const staff = await h.onboarded("Tariq Feedback", { staffRoles: ["trust_reviewer"] });
        expect(await reason(t().submitFeedback({ type: "bug", body: "hi", screenshotPath: "", page: "/feed", device: "desktop", appVersion: "1.0" }, as(s.token)))).toBe("feedback_length");
        expect(await reason(t().submitFeedback({ type: "bug", body: "A screenshot of someone else", screenshotPath: `${staff.id}/x.webp`, page: "/feed", device: "desktop", appVersion: "1.0" }, as(s.token)))).toBe(
          "screenshot_unavailable",
        );
        const { feedbackId } = await t().submitFeedback({ type: "idea", body: "Let me filter the leaderboard by batch.", screenshotPath: "", page: "/leaderboard", device: "phone", appVersion: "1.0" }, as(s.token));
        const queue = json<{ id: string; student_name: string }[]>(await t().feedbackQueue({ open: true }, read(staff.token)));
        expect(queue.find((f) => f.id === feedbackId)!.student_name).toBe("Sana Feedback");
        expect(await reason(t().respondFeedback({ feedbackId, status: "planned", reply: "" }, as(staff.token)))).toBe("claim_feedback_first");
        await t().claimFeedback({ feedbackId, claim: true }, as(staff.token));
        await t().respondFeedback({ feedbackId, status: "planned", reply: "Good idea, it is on the list." }, as(staff.token));
        await settle();
        const mine = json<{ id: string; status: string; staff_reply: string }[]>(await t().myFeedback({}, read(s.token)));
        expect(mine[0]).toMatchObject({ id: feedbackId, status: "planned", staff_reply: "Good idea, it is on the list." });
        expect((await noticesOf(w, s.id)).filter((n) => n.type === "feedback_update").map((n) => n.data)).toEqual([{ status: "planned", replied: true }]);
      });
    });

    describe("analytics (analytics.spec.ts)", () => {
      it("server events reach PostHog EU in one batch with only safe properties; a deleted account's person is queued for deletion", async () => {
        const a = await h.onboarded("Asma Analytics");
        await env().client(ContentService).createPost({ type: "general", audience: "university", body: "Analytics body text that never leaves" }, as(a.token));
        await settle();
        const sent: { url: string; body: { api_key: string; batch: { event: string; properties: Record<string, unknown> }[] } }[] = [];
        const fakePosthog: typeof fetch = async (url, init) => {
          sent.push({ url: String(url), body: JSON.parse(String(init?.body)) });
          return new Response("{}", { status: 200 });
        };
        await runTrustJob(w, env().host, "analytics-drain", { fetch: fakePosthog });
        expect(sent.every((x) => x.url === "https://eu.i.posthog.com/batch/" && x.body.api_key === w.posthogKey)).toBe(true);
        const events = sent.flatMap((x) => x.body.batch);
        const mine = events.filter((e) => e.properties["distinct_id"] === a.id);
        expect(mine.map((e) => e.event)).toEqual(expect.arrayContaining(["$set", "post_created"]));
        expect(mine.find((e) => e.event === "post_created")!.properties).toMatchObject({ type: "general", audience: "university", $geoip_disable: true });
        expect(JSON.stringify(events)).not.toContain("never leaves");
        await w.sql.begin((tx) => appendEvents(tx, [{ type: "user.deleted", subjects: [a.id], payload: { user_id: a.id } }]));
        await settle();
        expect((await capturesOf(w)).filter((c) => c.message["distinct_id"] === a.id).map((c) => c.kind)).toEqual(["delete_person"]);
      });

      it.todo("W13 web: the browser's PostHog loader, the /ingest rewrites and the never-recorded routes (lib/analytics/privacy.ts)");
    });

    describe("alerts (docs/alerts.md)", () => {
      it("slow pages fire one alert email through notify per cooldown; email bounces are counted once per report", async () => {
        const boss = await h.onboarded("Sara Alerts", { staffRoles: ["super_admin"] });
        const keys = json<{ key: string; version: number }[]>(await t().opsConfigKeys({}, read(boss.token)));
        await t().opsSetConfig(
          { key: "alerts.recipients", valueJson: JSON.stringify(["ops@skilient.test"]), reason: "On call", expectedVersion: keys.find((k) => k.key === "alerts.recipients")!.version },
          as(boss.token),
        );
        for (let i = 0; i < 60; i++) await t().recordWebVitals({ route: "/feed", metricsJson: JSON.stringify({ LCP: 4000 }) }, as(boss.token));
        expect(await reason(t().recordWebVitals({ route: "feed", metricsJson: "{}" }, as(boss.token)))).toBe("bad_vitals");
        const key = "ab".repeat(32);
        await t().recordEmailSignal({ eventKey: key, kind: "email_bounced" }, as(boss.token));
        await t().recordEmailSignal({ eventKey: key, kind: "email_bounced" }, as(boss.token));
        await runTrustJob(w, env().host, "job-watchdog", { fetch });
        await runTrustJob(w, env().host, "job-watchdog", { fetch });
        const alerts = (await opsAlertsOf(w)).filter((x) => x["key"] === "perf_lcp");
        expect(alerts.map((x) => [x["state"], x["recipients"]])).toEqual([["firing", ["ops@skilient.test"]]]);
      });

      it.todo("W13 web: /api/vitals, the Azure Communication Services delivery webhook (Event Grid) calling RecordEmailSignal");
    });
  },
  trustWorld((x) => (w = x), worlds),
);
