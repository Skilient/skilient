/**
 * The W10 hand-off from record-cv.journey.test.ts (its world can't host trust): a revoked entry's appeal through
 * trust's appeals (record_revocation), on both transports. The student appeals within 30 days; the officer who
 * revoked it can't decide; a trust reviewer overturns, and credentials issues the entry again under a new code (a
 * signed revocation stands), sealed by its signing job.
 */
import { ConnectError } from "@connectrpc/connect";
import { CredentialsService } from "@skilient/contracts/credentials/v1/credentials_pb";
import { TrustService } from "@skilient/contracts/trust/v1/trust_pb";
import { refusalReason } from "@skilient/platform";
import { describeTransports } from "@skilient/testing";
import { afterAll, describe, expect, it } from "vitest";
import { helpers } from "../../../community/test/contract/helpers";
import { endEvent, tick } from "../../../community/test/contract/world";
import { drain, HOSTED, stopWorlds, trustWorld, type TrustWorld } from "../../../trust/test/contract/world";
import { jobs } from "../contract/world";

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
    const cr = () => env().client(CredentialsService);
    const t = () => env().client(TrustService);
    const settle = () => drain(w, env().host);
    const run = () => jobs(w, env().host);
    const json = <T>(r: { json: string }) => JSON.parse(r.json) as T;

    describe("record.spec (W10)", () => {
      it("a revoked entry is appealed and overturned by a trust reviewer: the entry is issued again under a new code", async () => {
        const student = await h.onboarded("Appeal Student");
        const president = await h.onboarded("Appeal President");
        const s = await h.society(president, []);
        const { eventId, ticketId } = await h.event(president, s.id, { seats: 5, startsIn: 3600_000 });
        await h.community().registerEvent({ eventId, ticketTypeId: ticketId, answersJson: "[]" }, h.as(student.token));
        await h.community().checkInPerson({ eventId, userId: student.id }, h.as(president.token));
        await endEvent(w, eventId);
        await tick(w, "event-tick");
        await h.community().issueEventEntries({ eventId }, h.as(president.token));
        await settle();
        await run();
        await settle();
        const before = json<{ entries: { id: string; code: string; status: string }[] }>(await cr().myRecord({}, h.read(student.token))).entries;
        expect(before.map((e) => e.status)).toEqual(["sealed"]);
        await cr().revokeRecordEntry({ entryId: before[0]!.id, category: "issued_in_error", reason: "Scanned the wrong ticket" }, h.as(president.token));
        await settle();
        const appealable = json<{ type: string; id: string; summary: { code: string; category: string } }[]>(await t().myAppealable({}, h.read(student.token)));
        expect(appealable.map((a) => [a.type, a.id, a.summary.code, a.summary.category])).toEqual([["record_revocation", before[0]!.id, before[0]!.code, "issued_in_error"]]);
        const { appealId } = await t().submitAppeal({ decisionType: "record_revocation", decisionId: before[0]!.id, body: "I was there; the officer scanned my ticket by mistake." }, h.as(student.token));
        // Decided by a trust reviewer; a moderator has no say, and the officer who revoked it is not staff at all.
        const mod = await h.onboarded("Appeal Moderator", { staffRoles: ["moderator"] });
        expect(await reason(t().claimAppeal({ appealId, claim: true }, h.as(mod.token)))).toBe("decider_role");
        const reviewer = await h.onboarded("Appeal Reviewer", { staffRoles: ["trust_reviewer"] });
        await t().claimAppeal({ appealId, claim: true }, h.as(reviewer.token));
        await t().decideAppeal({ appealId, outcome: "overturned", reason: "Attendance confirmed by the society" }, h.as(reviewer.token));
        await settle();
        await run();
        await settle();
        const after = json<{ entries: { id: string; code: string; status: string }[] }>(await cr().myRecord({}, h.read(student.token))).entries;
        const fresh = after.filter((e) => e.status === "sealed");
        expect(fresh).toHaveLength(1);
        expect(fresh[0]!.code).not.toBe(before[0]!.code);
        expect(json<{ status: string }>(await cr().verifyRecordEntry({ code: before[0]!.code }, env().call())).status).toBe("revoked");
        // One appeal per decision.
        expect(await reason(t().submitAppeal({ decisionType: "record_revocation", decisionId: before[0]!.id, body: "Appealing a second time, again." }, h.as(student.token)))).not.toBeNull();
      });
    });
  },
  trustWorld((x) => (w = x), worlds),
);
