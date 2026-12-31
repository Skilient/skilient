/**
 * Openings and sales leads, mirroring tests/e2e/community.spec.ts's Openings parts, portals.spec.ts's student pages
 * and marketing-pages.spec.ts's "Talk to us", on both transports: Openings' cards follow the portals flag (portal
 * cards only while their portal is on), a recruiter's job shows on the student's Jobs card, marking the overview seen
 * sends people's nav badge to zero; a lead from each page (recruiter, university), the same address refused while its
 * lead is open, the accounts queue claiming it on the first touch (audited). A society's event and its open round
 * show on their cards and lists by the title and society name community gives market.
 */
import { PeopleService } from "@skilient/contracts/people/v1/people_pb";
import { describeTransports } from "@skilient/testing";
import { afterAll, describe, expect, it } from "vitest";
import { helpers as communityHelpers } from "../../../community/test/contract/helpers";
import { helpers } from "../contract/helpers";
import { HOSTED, marketWorld, stopWorlds, type MarketWorld } from "../contract/world";
import { marketAudit } from "../world";

const worlds: MarketWorld[] = [];
let w: MarketWorld;
afterAll(() => stopWorlds(worlds));

describeTransports(
  HOSTED,
  (env) => {
    const h = helpers(env, () => w);
    const c = communityHelpers(env, () => w);
    type Card = { category: string; count: number; new: boolean; latest: { title: string } | null };

    describe("Openings", () => {
      it("portal cards follow the flag; a live job is on the Jobs card; marking the overview seen clears the badge", async () => {
        const boss = await h.staff("Sara Openings", ["super_admin", "accounts"]);
        const s = await h.student("Olivia Openings");
        await h.portals(boss, { recruiter: false, university: false });
        const closed = h.json<{ cards: Card[] }>(await h.m().openingsOverview({}, h.read(s.token))).cards.map((c) => c.category);
        expect(closed).toEqual(["venture_roles", "inductions", "events", "ideas", "this_week"]);
        expect(await h.m().openings({ category: "jobs", sort: "newest", matchedOnly: false, query: "", after: 0 }, h.read(s.token)).then(() => "ok", (e: Error) => e.message)).toMatch(/unknown_category/);

        await h.portals(boss, { recruiter: true, university: true });
        const { admin } = await h.organisation("Openings Co", `openings-${Date.now().toString(36)}.test`, boss);
        const deadline = new Date(Date.now() + 10 * 86_400_000).toISOString().slice(0, 10);
        const { jobId } = await h.m().saveJob(
          { jobId: "", json: JSON.stringify({ title: "Data intern", type: "internship", remote: true, salary_min: 30000, salary_max: 50000, deadline, description: "Help the analytics team clean, join and explain data for three months." }) },
          h.as(admin.token),
        );
        await h.m().publishJob({ jobId }, h.as(admin.token));
        const cards = h.json<{ cards: Card[] }>(await h.m().openingsOverview({}, h.read(s.token))).cards;
        expect(cards.find((c) => c.category === "jobs")).toMatchObject({ count: 1, new: true, latest: { title: "Data intern" } });
        const list = h.json<{ total: number; items: { title: string; host: string }[] }>(await h.m().openings({ category: "jobs", sort: "deadline", matchedOnly: false, query: "data", after: 0 }, h.read(s.token)));
        expect(list).toMatchObject({ total: 1, items: [{ title: "Data intern", host: "Openings Co" }] });

        await h.m().markOpeningsSeen({ category: "overview" }, h.as(s.token));
        await h.settle();
        expect((await env().client(PeopleService).getShell({}, h.read(s.token))).badges?.openings).toBe(0);
      });

      it("a society's event and its open round show with their title and society", async () => {
        const president = await h.student("Hira Openings");
        const s = await h.student("Omar Openings");
        const society = await c.society(president);
        const { eventId } = await c.event(president, society.id, { title: "Embedded systems build night" });
        const deadline = new Date(Date.now() + 5 * 86_400_000).toISOString();
        const { roundId } = await c.community().saveInductionRound(
          { societyId: society.id, title: "Spring project leads", deadline, roles: [{ title: "Hardware lead", seats: 1 }], questions: ["What have you built so far?"] },
          h.as(president.token),
        );
        await c.community().publishInductionRound({ roundId }, h.as(president.token));
        await h.settle();

        const cards = h.json<{ cards: Card[] }>(await h.m().openingsOverview({}, h.read(s.token))).cards;
        expect(cards.find((x) => x.category === "events")).toMatchObject({ count: 1, new: true, latest: { title: "Embedded systems build night" } });
        expect(cards.find((x) => x.category === "inductions")).toMatchObject({ count: 1, new: true, latest: { title: "Spring project leads" } });
        const list = async (category: string) =>
          h.json<{ total: number; items: { title: string; host: string; href: string }[] }>(await h.m().openings({ category, sort: "newest", matchedOnly: false, query: "", after: 0 }, h.read(s.token)));
        expect(await list("events")).toMatchObject({ total: 1, items: [{ title: "Embedded systems build night", host: society.name, href: `/events/${eventId}` }] });
        expect(await list("inductions")).toMatchObject({ total: 1, items: [{ title: "Spring project leads", host: society.name, href: `/societies/${society.slug}/inductions/${roundId}` }] });
      });
    });

    describe("sales leads", () => {
      it("a lead from each page; the same address waits; the first staff touch claims it, audited", async () => {
        const boss = await h.staff("Sara Leads", ["super_admin", "accounts"]);
        const email = `lead-${Date.now().toString(36)}@nu-contract.test`;
        const { leadId } = await h.m().submitSalesLead({ kind: "university", name: "Nida Lead", role: "Registrar", organisation: "FAST NUCES", email, message: "We would like the portal for our careers office." }, h.as(boss.token));
        expect(await h.m().submitSalesLead({ kind: "university", name: "Nida Lead", role: "Registrar", organisation: "FAST NUCES", email, message: "Asking again about the portal." }, h.as(boss.token)).then(() => "ok", (e: Error) => e.message)).toMatch(
          /we_already_have_your_message/,
        );
        await h.m().submitSalesLead({ kind: "recruiter", name: "Raza Lead", role: "HR", organisation: "Raza Co", email: `r-${email}`, message: "We hire interns every summer and want to search." }, h.as(boss.token));
        const queue = h.json<{ id: string; kind: string; university: string | null }[]>(await h.m().opsSalesLeads({}, h.read(boss.token)));
        expect(queue.find((l) => l.id === leadId)).toMatchObject({ kind: "university", university: "FAST NUCES" });
        expect(queue.map((l) => l.kind).sort()).toEqual(["recruiter", "university"]);
        await h.m().updateSalesLead({ leadId, status: "contacted", note: "Called" }, h.as(boss.token));
        expect(h.json<{ id: string; mine: boolean; status: string }[]>(await h.m().opsSalesLeads({}, h.read(boss.token))).find((l) => l.id === leadId)).toMatchObject({ mine: true, status: "contacted" });
        expect((await marketAudit(w)).filter((a) => a.action === "lead.update").length).toBe(1);
      });
    });
  },
  marketWorld((x) => (w = x), worlds),
);
