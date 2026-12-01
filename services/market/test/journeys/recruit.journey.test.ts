/**
 * The recruiter portal end to end, mirroring tests/e2e/recruiter.spec.ts (portal pass: the flag on), on both
 * transports: an organisation set up on a work address and verified by accounts staff (identity's recruiter gate
 * learns the domain), a teammate invited and joining, a findable student indexed by the talent job, anonymised Explore
 * and the full search, the candidate page (a view the student can count), a contact request accepted into a DM that
 * opens with the recruiter's message, notes and a shortlist, a job from draft to a hire (each stage a notice; the hire
 * for billing and trust), the webhook worker's signed deliveries (a fake receiver checks the HMAC), and the
 * competition freeze reading GitHub's latest commit (a fake GitHub). Web's screens are W13's.
 */
import { createHmac } from "node:crypto";
import { MessagingService } from "@skilient/contracts/messaging/v1/messaging_pb";
import { NotifyService } from "@skilient/contracts/notify/v1/notify_pb";
import { describeTransports } from "@skilient/testing";
import { afterAll, describe, expect, it } from "vitest";
import { giveSkill } from "../../../work/test/contract/world";
import { helpers } from "../contract/helpers";
import { HOSTED, marketWorld, stopWorlds, type MarketWorld } from "../contract/world";
import { runMarketJob } from "../world";

const worlds: MarketWorld[] = [];
let w: MarketWorld;
afterAll(() => stopWorlds(worlds));

describeTransports(
  HOSTED,
  (env) => {
    const h = helpers(env, () => w);
    const notices = async (token: string) =>
      (await env().client(NotifyService).myNotifications({ before: "", limit: 50 }, h.read(token))).notifications.map((n) => ({ type: n.type, data: JSON.parse(n.dataJson) as Record<string, unknown> }));

    describe("recruiter portal (flag on)", () => {
      it("an organisation, a teammate, search, a contact request into a DM, a job to a hire, signed webhooks", async () => {
        const boss = await h.staff("Sara Recruit", ["super_admin", "accounts"]);
        await h.portals(boss, { recruiter: true, university: true, faculty: true });
        const domain = `kestrel-${Date.now().toString(36)}.test`;
        const { orgId, admin } = await h.organisation("Kestrel Labs", domain, boss);
        expect(h.json(await h.m().myOrg({}, h.read(admin.token)))).toMatchObject({ id: orgId, status: "verified", role: "admin" });
        expect((await notices(admin.token)).map((n) => n.type)).toContain("org_decided");

        // A teammate on the same domain.
        const mate = await h.recruiter("Rehan Mate", domain);
        const tokenHash = createHmac("sha256", "t").update(crypto.randomUUID()).digest("hex");
        const { inviteId } = await h.m().inviteOrgMember({ email: mate.email, role: "recruiter", tokenHash }, h.as(admin.token));
        expect(h.json(await h.m().orgInvitePreview({ tokenHash }, env().call()))).toMatchObject({ org_name: "Kestrel Labs", role: "recruiter" });
        await h.m().acceptOrgInvite({ inviteId }, h.as(mate.token));
        await h.settle();
        expect((await notices(admin.token)).map((n) => n.type)).toContain("org_member_joined");
        expect(h.json<{ members: { name: string }[] }>(await h.m().orgMembersList({}, h.read(admin.token))).members.map((x) => x.name)).toEqual(["Kestrel Labs Admin", "Rehan Mate"]);

        // A findable student with Python at L2, indexed by the talent job.
        const s = await h.student("Amna Findable", { findable: true });
        await giveSkill(w, s.id, "python", 2);
        await h.settle();
        await runMarketJob(w, env().host, "talent-index-refresh", { fetch, resolve: async () => [] });
        const filters = JSON.stringify({ skills: [{ skill: "python", min_level: 2 }] });
        const explore = h.json<{ total: number; results: Record<string, unknown>[]; full_access: boolean }>(await h.m().talentExplore({ filtersJson: filters, offset: 0 }, h.as(mate.token)));
        expect(explore.total).toBe(1);
        expect(explore.results[0]).not.toHaveProperty("name");
        expect(explore.results[0]).toMatchObject({ why: expect.stringContaining("L2 Python") });
        const search = h.json<{ results: { id: string; name: string }[] }>(await h.m().searchTalent({ filtersJson: filters, offset: 0 }, h.as(mate.token)));
        expect(search.results.map((x) => [x.id, x.name])).toEqual([[s.id, "Amna Findable"]]);
        const page = h.json<{ access: string; person: { name: string } }>(await h.m().recruitCandidate({ studentId: s.id }, h.as(mate.token)));
        expect(page).toMatchObject({ access: "search", person: { name: "Amna Findable" } });
        expect(h.json(await h.m().myProfileViewers({}, h.read(s.token)))).toMatchObject({ companies_30d: 1, views_30d: 1, names_visible: false });

        // A contact request accepted: the DM opens with the recruiter's message.
        const message = "We are building a payments product and your Python work fits our backend internship.";
        const { contactRequestId } = await h.m().sendContactRequest({ studentId: s.id, roleTitle: "Backend intern", message }, h.as(mate.token));
        await h.settle();
        expect((await notices(s.token)).find((n) => n.type === "contact_request")?.data).toMatchObject({ org_name: "Kestrel Labs", role_title: "Backend intern" });
        const { threadId } = await h.m().respondContactRequest({ contactRequestId, accept: true, reason: "" }, h.as(s.token));
        const msgs = await env().client(MessagingService).threadMessages({ threadId, before: "", limit: 10 }, h.read(s.token));
        expect(msgs.messages.map((x) => x.body)).toEqual([message]);
        await h.settle();
        expect((await notices(mate.token)).map((n) => n.type)).toContain("contact_accepted");

        // Notes and a shortlist.
        await h.m().addNote({ studentId: s.id, body: "Strong Python." }, h.as(mate.token));
        const { shortlistId } = await h.m().createShortlist({ name: "Backend" }, h.as(mate.token));
        await h.m().addToShortlist({ shortlistId, studentId: s.id }, h.as(mate.token));
        expect(h.json<{ items: { name: string }[] }>(await h.m().shortlistGet({ shortlistId }, h.read(mate.token))).items.map((i) => i.name)).toEqual(["Amna Findable"]);

        // Webhooks for applications.
        const { secret } = await h.m().createWebhook({ url: "https://hooks.kestrel.test/skilient", events: ["application.created"] }, h.as(admin.token));

        // A job from draft to a hire.
        const deadline = new Date(Date.now() + 10 * 86_400_000).toISOString().slice(0, 10);
        const { jobId } = await h.m().saveJob(
          { jobId: "", json: JSON.stringify({ title: "Backend intern", type: "internship", location: "Lahore", salary_min: 40000, salary_max: 60000, deadline, description: "Build and run our payment APIs with the team, in Python, for three months.", min_skill_levels: [{ skill: "python", min_level: 2 }] }) },
          h.as(mate.token),
        );
        await h.m().publishJob({ jobId }, h.as(mate.token));
        expect(h.json(await h.m().jobPublic({ jobId }, h.read(s.token)))).toMatchObject({ status: "live", unmet: [] });
        const { applicationId } = await h.m().applyToJob({ jobId, note: "Keen" }, h.as(s.token));
        for (const stage of ["screening", "interview", "offer", "hired"]) await h.m().moveApplication({ applicationId, stage, reason: "" }, h.as(mate.token));
        await h.settle();
        expect(h.json<{ history: { stage: string }[] }>(await h.m().applicationGet({ applicationId }, h.read(s.token))).history.map((x) => x.stage)).toEqual(["applied", "screening", "interview", "offer", "hired"]);
        expect(h.json<{ kind: string }[]>(await h.m().hiresList({}, h.read(mate.token))).map((x) => x.kind)).toEqual(["intern"]);
        expect((await notices(s.token)).filter((n) => n.type === "application_stage").length).toBe(4);

        // The webhook worker: a public address, HMAC over t.body.
        const received: { headers: Headers; body: string }[] = [];
        const fake = (async (_u: string | URL | Request, init?: RequestInit) => {
          received.push({ headers: new Headers(init?.headers), body: String(init?.body) });
          return new Response("ok", { status: 200 });
        }) as typeof fetch;
        await runMarketJob(w, env().host, "webhook-deliver", { fetch: fake, resolve: async () => ["93.184.216.34"] });
        expect(received).toHaveLength(1);
        const sig = received[0]!.headers.get("x-skilient-signature")!;
        const t = /^t=(\d+),v1=([0-9a-f]{64})$/.exec(sig)!;
        expect(createHmac("sha256", secret).update(`${t[1]}.${received[0]!.body}`).digest("hex")).toBe(t[2]);
        expect(JSON.parse(received[0]!.body)).toMatchObject({ event: "application.created", data: { application_id: applicationId, candidate_id: s.id } });
      });

      it("a competition's repositories are frozen at their latest commit; a private one is recorded unreadable", async () => {
        const boss = await h.staff("Sara Freeze", ["super_admin", "accounts"]);
        await h.portals(boss, { recruiter: true, university: true, faculty: true });
        const { orgId } = await h.organisation("Freeze Co", `freeze-${Date.now().toString(36)}.test`, boss);
        const s1 = await h.student("Team One");
        const s2 = await h.student("Team Two");
        const [c] = await w.market<{ id: string }[]>`
          insert into market.competitions (org_id, title, role, brief, starts_at, ends_at, prize, rubric, status, skills)
          values (${orgId}, 'Freeze Cup', 'Intern', ${"x".repeat(120)}, now() - interval '9 days', now() - interval '1 hour', 'PKR 1', '[{"criterion":"A","weight":50},{"criterion":"B","weight":50}]', 'frozen', '[{"skill":"python","min_level":2}]')
          returning id::text`;
        await w.market`insert into market.competition_teams (competition_id, name, lead_id, repo_url, submitted_at) values
          (${c!.id}, 'Open', ${s1.id}, 'https://github.com/team/open', now() - interval '2 hours'),
          (${c!.id}, 'Closed', ${s2.id}, 'https://github.com/team/closed', now() - interval '2 hours')`;
        const github = (async (u: string | URL | Request) => {
          const url = String(u);
          if (url.includes("/team/open/")) return new Response(JSON.stringify([{ sha: "a".repeat(40) }]), { status: 200 });
          return new Response("not found", { status: 404 });
        }) as typeof fetch;
        await runMarketJob(w, env().host, "competition-freeze", { fetch: github, resolve: async () => [] });
        const teams = await w.market<{ name: string; frozen_sha: string | null; frozen_note: string }[]>`select name, frozen_sha, frozen_note from market.competition_teams where competition_id = ${c!.id} order by name`;
        expect(teams).toEqual([
          { name: "Closed", frozen_sha: null, frozen_note: "repository not readable (private or missing)" },
          { name: "Open", frozen_sha: "a".repeat(40), frozen_note: "ok" },
        ]);
      });
    });

    describe("web's half (W13)", () => {
      it.todo("W13: /recruit (search filters, the candidate drawer, the contact sheet), /org (members, plan, company page, API keys shown once), /companies/[slug], Settings -> Privacy's recruiter parts, axe in both themes");
      it.todo("W13: /api/v1 (bearer token hashed before market sees it, 60 a minute) and the reference in docs/recruiter-api.md");
    });

    describe("students' recruiter settings follow the portal (people's portal journey, W11's part)", () => {
      it("who viewed my profile and blocked companies: refused while the portal is off, there when it is on", async () => {
        const boss = await h.staff("Sara Settings", ["super_admin", "accounts"]);
        const s = await h.student("Sana Settings");
        await h.portals(boss, { recruiter: false, university: false, faculty: true });
        expect(await h.m().myProfileViewers({}, h.read(s.token)).then(() => "ok", (e: Error) => e.message)).toMatch(/portal_closed/);
        expect(await h.m().myBlockedCompanies({}, h.read(s.token)).then(() => "ok", (e: Error) => e.message)).toMatch(/portal_closed/);
        await h.portals(boss, { recruiter: true, university: true, faculty: true });
        const { orgId } = await h.organisation("Blocked Co", `blocked-${Date.now().toString(36)}.test`, boss);
        await h.m().blockCompany({ orgId }, h.as(s.token));
        expect(h.json<{ name: string }[]>(await h.m().myBlockedCompanies({}, h.read(s.token))).map((x) => x.name)).toEqual(["Blocked Co"]);
        expect(h.json(await h.m().myProfileViewers({}, h.read(s.token)))).toMatchObject({ companies_30d: 0, names_visible: false });
      });
    });
  },
  marketWorld((x) => (w = x), worlds),
);
