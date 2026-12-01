/**
 * The university portal end to end, mirroring tests/e2e/uni.spec.ts and ops-wrapup.spec.ts's university parts (portal
 * pass: the flag on), on both transports: an owner assigned by accounts staff (no claim letter), an admin invited and
 * joining, a department through people after the seat check, a domain request approved into people's domains, an
 * announcement posted through content and told to the students it reaches, a university event with RSVPs and
 * rotating HMAC check-in codes, a post hidden by the university (a trust case; dismissed, the post comes back and its
 * author is told), and a job fair whose queue keeps every position unique under concurrent joins
 * (tests/worker/fair-queue.test.ts). Web's screens are W13's.
 */
import { createHmac } from "node:crypto";
import { ContentService } from "@skilient/contracts/content/v1/content_pb";
import { NotifyService } from "@skilient/contracts/notify/v1/notify_pb";
import { PeopleService } from "@skilient/contracts/people/v1/people_pb";
import { TrustService } from "@skilient/contracts/trust/v1/trust_pb";
import { describeTransports } from "@skilient/testing";
import { afterAll, describe, expect, it } from "vitest";
import { caseOn } from "../../../trust/test/world";
import { helpers } from "../contract/helpers";
import { HOSTED, marketWorld, NU, stopWorlds, type MarketWorld } from "../contract/world";
import { uniAuditOf, universityPlan } from "../world";

const worlds: MarketWorld[] = [];
let w: MarketWorld;
afterAll(() => stopWorlds(worlds));

describeTransports(
  HOSTED,
  (env) => {
    const h = helpers(env, () => w);
    const notices = async (token: string) =>
      (await env().client(NotifyService).myNotifications({ before: "", limit: 50 }, h.read(token))).notifications.map((n) => ({ type: n.type, data: JSON.parse(n.dataJson) as Record<string, unknown> }));

    describe("university portal (flag on)", () => {
      it("an owner, an admin, a department, a domain, an announcement, an event with check-in, a hide restored", async () => {
        const boss = await h.staff("Sara Campus", ["super_admin", "accounts", "moderator"]);
        await h.portals(boss, { recruiter: true, university: true, faculty: true });
        await universityPlan(w, NU.id);
        await h.settle();
        const owner = await h.official("Omar Owner");
        await h.m().opsAssignUniOwner({ universityId: NU.id, email: owner.email, reason: "Signed MoU" }, h.as(boss.token));
        await h.settle();
        expect(h.json(await h.m().myUni({}, h.read(owner.token)))).toMatchObject({ university_id: NU.id, name: "FAST NUCES", role: "owner", is_owner: true });

        // An admin invited and joining.
        const admin = await h.official("Ayesha Admin");
        const tokenHash = createHmac("sha256", "t").update(crypto.randomUUID()).digest("hex");
        const { inviteId } = await h.m().inviteUniAdmin({ email: admin.email, role: "admin", departmentId: "", tokenHash }, h.as(owner.token));
        await h.m().acceptUniInvite({ inviteId }, h.as(admin.token));
        await h.settle();
        expect(h.json<{ admins: { name: string; role: string }[] }>(await h.m().uniAdminsList({}, h.read(owner.token))).admins.map((a) => [a.name, a.role])).toEqual([
          ["Omar Owner", "owner"],
          ["Ayesha Admin", "admin"],
        ]);

        // A department through people, after the seat check; the university's audit has both halves' lines.
        const { departmentId } = await h.m().saveDepartment({ departmentId: "", name: "Data Science" }, h.as(admin.token));
        expect(h.json<{ departments: { id: string; name: string }[] }>(await h.m().uniStructure({}, h.read(admin.token))).departments.map((d) => d.name)).toContain("Data Science");
        expect((await uniAuditOf(w, NU.id)).map((a) => a.action)).toEqual(expect.arrayContaining(["admin.invite", "admin.join", "structure.department"]));

        // A domain request approved: people's domains gain it.
        const { requestId } = await h.m().requestUniDomain({ domain: "staff.nu-contract.test", kind: "faculty", reason: "Staff mail" }, h.as(admin.token));
        await h.m().decideUniDomain({ requestId, approve: true, reason: "Checked with IT" }, h.as(boss.token));
        await h.settle();
        expect((await env().client(PeopleService, "market").universityFacts({ universityIds: [NU.id] }, env().call())).universities[0]!.domains.map((d) => d.domain)).toContain("staff.nu-contract.test");
        expect((await notices(admin.token)).find((n) => n.type === "uni_domain_decided")?.data).toMatchObject({ approved: true, domain: "staff.nu-contract.test" });

        // An announcement to the Data Science department reaches its students only.
        const ds = await h.student("Dania Data", { department: "Data Science" });
        const cs = await h.student("Chen Code", { department: "Computer Science" });
        const { postId } = await h.m().uniPostAnnouncement({ json: JSON.stringify({ body: "Labs open late this week.", departments: [departmentId], pin_days: 1 }) }, h.as(admin.token));
        await h.settle();
        expect((await notices(ds.token)).find((n) => n.type === "uni_announcement")?.data).toMatchObject({ university: "FAST NUCES" });
        expect((await notices(cs.token)).map((n) => n.type)).not.toContain("uni_announcement");
        expect(h.json<{ items: { id: string; departments: string[] }[] }>(await h.m().uniAnnouncements({}, h.read(admin.token))).items).toEqual([expect.objectContaining({ id: postId, departments: ["Data Science"] })]);

        // A university event: RSVP, then check-in with the code on the organiser's screen.
        const starts = new Date(Date.now() + 30 * 60_000).toISOString();
        const ends = new Date(Date.now() + 3 * 3600_000).toISOString();
        const { eventId } = await h.m().saveEvent({ eventId: "", json: JSON.stringify({ type: "talk", title: "Careers talk", starts_at: starts, ends_at: ends, location: "Hall A", capacity: 2 }) }, h.as(admin.token));
        await h.m().rsvpEvent({ eventId }, h.as(ds.token));
        const code = h.json<{ token: string; going: number }>(await h.m().eventCheckinCode({ eventId }, h.read(admin.token)));
        expect(code.going).toBe(1);
        expect(await h.m().checkInEvent({ eventId, token: "0".repeat(24) }, h.as(ds.token)).then(() => "ok", (e: Error) => e.message)).toMatch(/that_code_has_changed/);
        expect((await h.m().checkInEvent({ eventId, token: code.token }, h.as(ds.token))).result).toBe("checked_in");
        expect((await h.m().checkInEvent({ eventId, token: code.token }, h.as(ds.token))).result).toBe("already");

        // A post in the University Feed hidden by the university; dismissed by a moderator, it comes back.
        const { postId: p2 } = await env().client(ContentService).createPost({ type: "general", audience: "university", body: "Selling notes, DM me" }, h.as(cs.token));
        await h.settle();
        await h.m().uniHide({ targetType: "post", targetId: p2, reason: "Selling notes" }, h.as(admin.token));
        await h.settle();
        const c = await caseOn(w, p2);
        expect(c).toMatchObject({ status: "open", snapshot: expect.objectContaining({ hidden_by_university: "FAST NUCES" }) });
        expect((await notices(cs.token)).find((n) => n.type === "content_hidden_by_university")?.data).toMatchObject({ reason: "Selling notes", university: "FAST NUCES" });
        const t = env().client(TrustService);
        await t.claimCase({ caseId: c!.id, claim: true }, h.as(boss.token));
        await t.resolveCase({ caseId: c!.id, action: "dismiss", reason: "Allowed by the rules", severity: "" }, h.as(boss.token));
        await h.settle();
        expect(h.json<{ hides: { status: string }[] }>(await h.m().uniModeration({}, h.read(admin.token))).hides.map((x) => x.status)).toEqual(["restored"]);
        expect((await notices(cs.token)).map((n) => n.type)).toContain("content_restored");
      });

      it.todo("W13: /uni (home, people, settings, ecosphere editor with the live contrast check, announcements, events, fairs, moderation), /u/[slug], /events/[id]/check-in's rotating QR, /fairs/[id], CSV and PDF exports, axe in both themes");

      it("a fair's queue: concurrent joins get unique positions; a call opens a DM labelled with the company", async () => {
        const boss = await h.staff("Sara Fair", ["super_admin", "accounts"]);
        await h.portals(boss, { recruiter: true, university: true, faculty: true });
        await universityPlan(w, NU.id);
        await h.settle();
        const domain = `fairco-${Date.now().toString(36)}.test`;
        const { orgId, admin } = await h.organisation("Fair Co", domain, boss);
        // The fair is live now (dates set by the seat holder; published).
        const [f] = await w.market<{ id: string }[]>`
          insert into market.job_fairs (university_id, title, starts_at, ends_at, status) values (${NU.id}, 'Spring fair', now() - interval '1 hour', now() + interval '5 hours', 'published') returning id::text`;
        const [b] = await w.market<{ id: string }[]>`insert into market.job_fair_booths (fair_id, org_id) values (${f!.id}, ${orgId}) returning id::text`;
        const students = await Promise.all(Array.from({ length: 6 }, (_, i) => h.student(`Queue Student ${i}`)));
        const positions = await Promise.all(students.map((s) => h.m().joinFairQueue({ boothId: b!.id }, h.as(s.token)).then((r) => r.position)));
        expect([...positions].sort((x, y) => x - y)).toEqual([1, 2, 3, 4, 5, 6]);
        const { threadId } = await h.m().fairCallNext({ boothId: b!.id }, h.as(admin.token));
        expect(threadId).toMatch(/^[0-9a-f-]{36}$/);
        await h.settle();
        const first = students[positions.indexOf(1)]!;
        expect((await notices(first.token)).find((n) => n.type === "fair_called")?.data).toMatchObject({ company: "Fair Co", fair: "Spring fair", thread_id: threadId });
      });
    });
  },
  marketWorld((x) => (w = x), worlds),
);
