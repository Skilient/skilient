/**
 * Journeys: apps/web/tests/e2e/reports.spec.ts and sanctions-appeals.spec.ts through the contracts on both
 * transports. A student reports a post, comment, message and profile (what was reported read from each owner); a
 * moderator claims and removes (content hides it, ranking takes the penalty, notify tells the owner); the owner
 * appeals and another moderator overturns (the post comes back, the penalty and the case's sanctions go). Sanctions:
 * moderators warn and suspend (at most 7 days, identity ends the sessions), super admins ban, lifts by role. Web-only
 * parts are `it.todo` naming W13.
 */
import { ConnectError } from "@connectrpc/connect";
import { ContentService } from "@skilient/contracts/content/v1/content_pb";
import { MessagingService } from "@skilient/contracts/messaging/v1/messaging_pb";
import { PeopleService } from "@skilient/contracts/people/v1/people_pb";
import { TrustService } from "@skilient/contracts/trust/v1/trust_pb";
import { WorkService } from "@skilient/contracts/work/v1/work_pb";
import { refusalReason } from "@skilient/platform";
import { describeTransports } from "@skilient/testing";
import { afterAll, describe, expect, it } from "vitest";
import { helpers } from "../../../community/test/contract/helpers";
import { postModerationOf } from "../../../content/test/contract/world";
import { sanctionMarksOf } from "../../../identity/test/contract/world";
import { noticesOf } from "../../../notify/test/world";
import { bioOf, friendRequestId, usernameOf } from "../../../people/test/contract/world";
import { penaltiesOf } from "../../../ranking/test/contract/world";
import { ventureVisibilityOf } from "../../../work/test/contract/world";
import { caseOn } from "../world";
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
    const post = async (token: string, body: string) => (await env().client(ContentService).createPost({ type: "general", audience: "university", body }, as(token))).postId;

    describe("reports (reports.spec.ts)", () => {
      it("a post is reported by two students, removed by a moderator, and the owner is told; content, ranking and notify follow", async () => {
        const author = await h.onboarded("Amna Report");
        const [b, c] = [await h.onboarded("Bilal Report"), await h.onboarded("Chen Report")];
        const mod = await h.onboarded("Mona Moderator", { staffRoles: ["moderator"] });
        const postId = await post(author.token, "Selling answers to the midterm, message me.");
        await settle();
        expect(await reason(t().submitReport({ targetType: "post", targetId: postId, reason: "spam", detail: "", messageIds: [] }, as(author.token)))).toBe("own_content");
        expect(await reason(t().submitReport({ targetType: "post", targetId: crypto.randomUUID(), reason: "spam", detail: "", messageIds: [] }, as(b.token)))).toBe("not_reportable");
        expect(await reason(t().submitReport({ targetType: "post", targetId: postId, reason: "rude", detail: "", messageIds: [] }, as(b.token)))).toBe("choose_reason");
        const { caseId } = await t().submitReport({ targetType: "post", targetId: postId, reason: "spam", detail: "Asks for money.", messageIds: [] }, as(b.token));
        expect(await reason(t().submitReport({ targetType: "post", targetId: postId, reason: "spam", detail: "", messageIds: [] }, as(b.token)))).toBe("already_reported");
        await t().submitReport({ targetType: "post", targetId: postId, reason: "inappropriate", detail: "", messageIds: [] }, as(c.token));
        await settle();
        expect((await postModerationOf(w, postId))!.reports).toBe(2);
        // The queue and the case: the snapshot is content's with the author's name from people.
        expect(await reason(t().opsQueue({ status: "open" }, read(b.token)))).toBe("moderators_only");
        const queue = json<{ id: string; owner_name: string; reports: number; reasons: string[] }[]>(await t().opsQueue({ status: "open" }, read(mod.token)));
        expect(queue.find((x) => x.id === caseId)).toMatchObject({ owner_name: "Amna Report", reports: 2, reasons: ["spam", "inappropriate"] });
        const kase = json<{ snapshot: Record<string, unknown>; reports: unknown[] }>(await t().opsCase({ caseId }, read(mod.token)));
        expect(kase.snapshot).toMatchObject({ body: "Selling answers to the midterm, message me.", author: "Amna Report", author_username: await usernameOf(w, author.id), images: 0 });
        expect(kase.reports).toHaveLength(2);
        // Claim, remove with a severity.
        expect(await reason(t().resolveCase({ caseId, action: "remove", reason: "Selling answers", severity: "medium" }, as(mod.token)))).toBe("claim_case_first");
        await t().claimCase({ caseId, claim: true }, as(mod.token));
        expect(await reason(t().resolveCase({ caseId, action: "remove", reason: "Selling answers", severity: "" }, as(mod.token)))).toBe("choose_severity");
        await t().resolveCase({ caseId, action: "remove", reason: "Selling answers", severity: "medium" }, as(mod.token));
        await settle();
        expect(await postModerationOf(w, postId)).toMatchObject({ removed: true, reports: 0 });
        expect(await penaltiesOf(w, caseId)).toEqual([{ user_id: author.id, severity: "medium" }]);
        const notices = await noticesOf(w, author.id);
        expect(notices.filter((n) => n.type === "content_removed").map((n) => n.data)).toEqual([
          { target_type: "post", action: "removed", excerpt: "Selling answers to the midterm, message me." },
        ]);
        expect(await t().myModerationNotice({ caseId }, read(author.token))).toMatchObject({ found: true, action: "remove", status: "removed", reason: "Selling answers" });
        expect((await t().myModerationNotice({ caseId }, read(b.token))).found).toBe(false);
      });

      it("a message is reported with earlier messages of the same chat as context; the moderator removes it from messaging", async () => {
        const [a, b] = [await h.onboarded("Aiza Chat"), await h.onboarded("Basit Chat")];
        const mod = await h.onboarded("Mona Chat", { staffRoles: ["moderator"] });
        await env().client(PeopleService).sendFriendRequest({ username: await usernameOf(w, a.id) }, as(b.token));
        await env().client(PeopleService).respondFriendRequest({ requestId: await friendRequestId(w, b.id, a.id), accept: true }, as(a.token));
        await settle();
        const { threadId } = await env().client(MessagingService).getOrCreateDm({ username: await usernameOf(w, b.id) }, as(a.token));
        const m = env().client(MessagingService);
        const first = (await m.sendMessage({ threadId, body: "hello", replyToId: "" }, as(b.token))).messageId;
        const bad = (await m.sendMessage({ threadId, body: "pay me or else", replyToId: "" }, as(b.token))).messageId;
        await settle();
        expect(await reason(t().submitReport({ targetType: "post", targetId: bad, reason: "harassment", detail: "", messageIds: [first] }, as(a.token)))).not.toBeNull();
        const { caseId } = await t().submitReport({ targetType: "message", targetId: bad, reason: "harassment", detail: "", messageIds: [first] }, as(a.token));
        const kase = json<{ messages: { body: string; is_reported: boolean; sender: string }[] }>(await t().opsCase({ caseId }, read(mod.token)));
        expect(kase.messages.map((x) => [x.body, x.is_reported, x.sender])).toEqual([
          ["hello", false, "Basit Chat"],
          ["pay me or else", true, "Basit Chat"],
        ]);
        await t().claimCase({ caseId, claim: true }, as(mod.token));
        await t().resolveCase({ caseId, action: "remove", reason: "Threats in chat", severity: "high" }, as(mod.token));
        await settle();
        const after = await m.threadMessages({ threadId, before: "", limit: 0 }, read(a.token));
        expect(after.messages.find((x) => x.id === bad)?.body ?? "").toBe("");
      });

      it("a profile's bio and photo are cleared with a warning; a venture is unlisted and comes back when the appeal is overturned", async () => {
        const [owner, reporter, reporter2] = [await h.onboarded("Omer Profile"), await h.onboarded("Rida Profile"), await h.onboarded("Zara Profile")];
        const [mod, mod2] = [await h.onboarded("Mona Profiles", { staffRoles: ["moderator"] }), await h.onboarded("Omar Profiles", { staffRoles: ["moderator"] })];
        await env().client(PeopleService).updateProfile({ bio: "Buy followers at my site" }, as(owner.token));
        const profileCase = (await t().submitReport({ targetType: "profile", targetId: owner.id, reason: "spam", detail: "", messageIds: [] }, as(reporter.token))).caseId;
        await t().claimCase({ caseId: profileCase, claim: true }, as(mod.token));
        expect(await reason(t().resolveCase({ caseId: profileCase, action: "remove", reason: "Spam bio", severity: "low" }, as(mod.token)))).toBe("remove_profile_venture");
        await t().resolveCase({ caseId: profileCase, action: "clear_profile", reason: "Spam bio", severity: "low" }, as(mod.token));
        await settle();
        expect(await bioOf(w, owner.id)).toEqual({ bio: null, avatar_path: null });
        expect((await noticesOf(w, owner.id)).map((n) => n.type)).toEqual(expect.arrayContaining(["content_removed", "moderation_warning"]));
        // A venture: unlisted, appealed, overturned by another moderator; its visibility returns.
        const { ventureId } = await env()
          .client(WorkService)
          .createVenture({ type: "project", title: "Follower Farm", description: "A project the contract tests report.", visibility: "public", teamSize: 3 }, as(owner.token));
        await settle();
        const ventureCase = (await t().submitReport({ targetType: "venture", targetId: ventureId, reason: "spam", detail: "", messageIds: [] }, as(reporter2.token))).caseId;
        await t().claimCase({ caseId: ventureCase, claim: true }, as(mod.token));
        await t().resolveCase({ caseId: ventureCase, action: "unlist", reason: "Spam venture", severity: "" }, as(mod.token));
        await settle();
        expect(await ventureVisibilityOf(w, ventureId)).toBe("unlisted");
        const { appealId } = await t().submitAppeal({ decisionType: "report_case", decisionId: ventureCase, body: "It is a real project about social media research." }, as(owner.token));
        expect(await reason(t().claimAppeal({ appealId, claim: true }, as(mod.token)))).toBe("original_decider");
        await t().claimAppeal({ appealId, claim: true }, as(mod2.token));
        await t().decideAppeal({ appealId, outcome: "overturned", reason: "Real research project" }, as(mod2.token));
        await settle();
        expect(await ventureVisibilityOf(w, ventureId)).toBe("public");
        expect((await noticesOf(w, owner.id)).filter((n) => n.type === "appeal_decided").map((n) => n.data)).toEqual([{ outcome: "overturned", decision_type: "report_case" }]);
      });

      it.todo("W13 web: the report sheet on posts, comments, messages, profiles, ventures, societies, events and entries; /ops/reports and /moderation/[id], axe in both themes");
    });

    describe("sanctions and appeals (sanctions-appeals.spec.ts)", () => {
      it("moderators warn and suspend (identity ends sessions); one restriction at a time; a super admin bans and lifts", async () => {
        const [s, other] = [await h.onboarded("Sana Sanction"), await h.onboarded("Omar Other")];
        const mod = await h.onboarded("Mona Sanctions", { staffRoles: ["moderator"] });
        const boss = await h.onboarded("Sara Boss", { staffRoles: ["super_admin"] });
        const days = (n: number) => new Date(Date.now() + n * 86_400_000).toISOString();
        expect(await reason(t().sanctionUser({ userId: s.id, kind: "suspend", until: days(8), reason: "Cool off", caseId: "" }, as(mod.token)))).toBe("suspend_limit");
        expect(await reason(t().sanctionUser({ userId: s.id, kind: "ban", until: "", reason: "Spam", caseId: "" }, as(mod.token)))).toBe("ban_super");
        expect(await reason(t().sanctionUser({ userId: mod.id, kind: "warn", until: "", reason: "Self", caseId: "" }, as(mod.token)))).toBe("self_sanction");
        expect(await reason(t().sanctionUser({ userId: s.id, kind: "warn", until: "", reason: "Be kind", caseId: "" }, as(other.token)))).toBe("moderators_only");
        const { sanctionId } = await t().sanctionUser({ userId: s.id, kind: "suspend", until: days(3), reason: "Cool off", caseId: "" }, as(mod.token));
        expect(await reason(t().sanctionUser({ userId: s.id, kind: "suspend", until: days(1), reason: "More", caseId: "" }, as(mod.token)))).toBe("already_restricted");
        // Identity ended the sessions and bumped the token version: the student signs in again.
        const sToken = await w.token(s.id, "aal1");
        expect(json(await t().myRestriction({}, read(sToken)))).toMatchObject({ id: sanctionId, kind: "suspend", reason: "Cool off" });
        expect(await sanctionMarksOf(w.sql, s.id)).toEqual([{ sanction_id: sanctionId, kind: "suspend", lifted: false }]);
        await settle();
        expect((await noticesOf(w, s.id)).filter((n) => n.type === "account_restricted").map((n) => n.data["kind"])).toEqual(["suspend"]);
        // The suspension is appealed; a reviewer has no say, another moderator upholds it.
        const appealable = json<{ type: string; id: string }[]>(await t().myAppealable({}, read(sToken)));
        expect(appealable.map((x) => [x.type, x.id])).toEqual([["sanction", sanctionId]]);
        await t().submitAppeal({ decisionType: "sanction", decisionId: sanctionId, body: "I was defending a friend in that thread." }, as(sToken));
        const reviewer = await h.onboarded("Tariq Appeals", { staffRoles: ["trust_reviewer"] });
        expect(json<unknown[]>(await t().opsAppeals({ open: true }, read(reviewer.token)))).toEqual([]);
        // Lifted by a moderator; identity lifts its half; the student is told.
        await t().liftSanction({ sanctionId, reason: "Lifted early" }, as(mod.token));
        expect(await sanctionMarksOf(w.sql, s.id)).toEqual([{ sanction_id: sanctionId, kind: "suspend", lifted: true }]);
        expect(json(await t().myRestriction({}, read(sToken)))).toBeNull();
        // A ban: super admins only, lifted by a super admin only.
        const ban = (await t().sanctionUser({ userId: other.id, kind: "ban", until: "", reason: "Spam ring", caseId: "" }, as(boss.token))).sanctionId;
        expect(await reason(t().liftSanction({ sanctionId: ban, reason: "Appeal by email" }, as(mod.token)))).toBe("lift_role");
        await t().liftSanction({ sanctionId: ban, reason: "Appeal by email" }, as(boss.token));
        await settle();
        expect((await noticesOf(w, s.id)).map((n) => n.type)).toEqual(expect.arrayContaining(["account_restricted", "restriction_lifted"]));
        const list = json<{ id: string }[]>(await t().opsSanctions({ active: false }, read(mod.token)));
        expect(list.map((x) => x.id)).toEqual(expect.arrayContaining([sanctionId, ban]));
      });

      it("an overturned removal restores the post, lifts the case's suspension and removes the penalty", async () => {
        const [author, reporter] = [await h.onboarded("Amna Appeal"), await h.onboarded("Bilal Appeal")];
        const [mod, mod2] = [await h.onboarded("Mona Appeal", { staffRoles: ["moderator"] }), await h.onboarded("Omar Appeal", { staffRoles: ["moderator"] })];
        const postId = await post(author.token, "A joke about the midterm price list.");
        await settle();
        const { caseId } = await t().submitReport({ targetType: "post", targetId: postId, reason: "spam", detail: "", messageIds: [] }, as(reporter.token));
        await t().claimCase({ caseId, claim: true }, as(mod.token));
        await t().resolveCase({ caseId, action: "remove", reason: "Selling answers", severity: "high" }, as(mod.token));
        const susp = (await t().sanctionUser({ userId: author.id, kind: "suspend", until: new Date(Date.now() + 2 * 86_400_000).toISOString(), reason: "Cool off", caseId }, as(mod.token))).sanctionId;
        await settle();
        const authorToken = await w.token(author.id, "aal1");
        expect(await reason(t().submitAppeal({ decisionType: "report_case", decisionId: caseId, body: "sorry" }, as(authorToken)))).toBe("appeal_body");
        const { appealId } = await t().submitAppeal({ decisionType: "report_case", decisionId: caseId, body: "It was a joke and I removed it straight away." }, as(authorToken));
        expect(await reason(t().submitAppeal({ decisionType: "report_case", decisionId: caseId, body: "It was a joke and I removed it straight away." }, as(authorToken)))).toBe("already_appealed");
        await t().claimAppeal({ appealId, claim: true }, as(mod2.token));
        await t().decideAppeal({ appealId, outcome: "overturned", reason: "Removed before anyone bought" }, as(mod2.token));
        await settle();
        expect((await postModerationOf(w, postId))!.removed).toBe(false);
        expect(await penaltiesOf(w, caseId)).toEqual([]);
        expect(await sanctionMarksOf(w.sql, author.id)).toEqual([{ sanction_id: susp, kind: "suspend", lifted: true }]);
        expect(json<{ outcome: Record<string, unknown> }>(await t().opsAppealCase({ appealId }, read(mod2.token))).outcome).toEqual({ post_restored: true, penalties_removed: 1 });
        expect(await reason(t().decideAppeal({ appealId, outcome: "upheld", reason: "Again" }, as(mod2.token)))).toBe("appeal_final");
        expect((await caseOn(w, postId))!.status).toBe("removed");
      });

      it.todo("W13 web: /ops/sanctions, /ops/appeals and /appeals, the restriction banner, axe in both themes");
    });
  },
  trustWorld((x) => (w = x), worlds),
);
