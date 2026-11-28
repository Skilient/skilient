/**
 * The W10 hand-off from ranking.journey.test.ts (its world can't host trust), on both transports: ranking's open
 * flags appear in trust's /ops inbox through RankingFlagQueue (trust's caller, the reviewer's own token carried on),
 * and trust's case decisions reach ranking as case.resolved (a penalty by severity) and case.overturned (gone).
 */
import { ContentService } from "@skilient/contracts/content/v1/content_pb";
import { TrustService } from "@skilient/contracts/trust/v1/trust_pb";
import { describeTransports } from "@skilient/testing";
import { afterAll, describe, expect, it } from "vitest";
import { helpers } from "../../../community/test/contract/helpers";
import { drain, HOSTED, stopWorlds, trustWorld, type TrustWorld } from "../../../trust/test/contract/world";
import { penaltiesOf } from "../contract/world";

const worlds: TrustWorld[] = [];
let w: TrustWorld;
afterAll(() => stopWorlds(worlds));

describeTransports(
  HOSTED,
  (env) => {
    const h = helpers(env, () => w);
    const t = () => env().client(TrustService);
    const json = <T>(r: { json: string }) => JSON.parse(r.json) as T;
    const settle = () => drain(w, env().host);

    describe("ranking-ops.spec (W10)", () => {
      it("an open ranking flag is in the reviewer's inbox; a moderator's penalty reaches ranking and an overturned appeal removes it", async () => {
        const [a, b] = [await h.onboarded("Fast Gainer Trust"), await h.onboarded("Reporter Trust")];
        const reviewer = await h.onboarded("Tariq Ranking", { staffRoles: ["trust_reviewer"] });
        const [mod, mod2] = [await h.onboarded("Mona Ranking", { staffRoles: ["moderator"] }), await h.onboarded("Omar Ranking", { staffRoles: ["moderator"] })];
        // A flag as the nightly run raises it (ranking's own row).
        const flagId = crypto.randomUUID();
        await w.ranking`insert into ranking.anti_gaming_flags (id, kind, user_id, members, detail) values (${flagId}, 'rapid_gain', ${a.id}, ${[a.id]}::uuid[], '{"gain": 200}'::jsonb)`;
        const box = json<{ queues: { queue: string; total: number }[]; items: { queue: string; id: string; href: string }[] }>(await t().opsInbox({ queue: "" }, h.read(reviewer.token)));
        expect(box.queues.find((q) => q.queue === "ranking_flags")).toMatchObject({ total: 1 });
        expect(box.items.find((i) => i.queue === "ranking_flags")).toMatchObject({ id: flagId, href: `/ops/evidence/ranking/${flagId}` });
        // A moderator removes a post with a high severity: ranking takes the penalty; the appeal overturns it.
        const { postId } = await env().client(ContentService).createPost({ type: "general", audience: "university", body: "Copied answers, ask me" }, h.as(a.token));
        await settle();
        const { caseId } = await t().submitReport({ targetType: "post", targetId: postId, reason: "spam", detail: "", messageIds: [] }, h.as(b.token));
        await t().claimCase({ caseId, claim: true }, h.as(mod.token));
        await t().resolveCase({ caseId, action: "remove", reason: "Selling answers", severity: "high" }, h.as(mod.token));
        await settle();
        expect(await penaltiesOf(w, caseId)).toEqual([{ user_id: a.id, severity: "high" }]);
        const { appealId } = await t().submitAppeal({ decisionType: "report_case", decisionId: caseId, body: "It was a study group invite, not a sale." }, h.as(a.token));
        await t().claimAppeal({ appealId, claim: true }, h.as(mod2.token));
        await t().decideAppeal({ appealId, outcome: "overturned", reason: "A study group" }, h.as(mod2.token));
        await settle();
        expect(await penaltiesOf(w, caseId)).toEqual([]);
      });
    });
  },
  trustWorld((x) => (w = x), worlds),
);
