/**
 * Journey (December 2026 rework, part 3.1; docs/scope-2026-12-rework.md section 4): any student hosts an event as
 * themself. A draft is free; publishing needs an account 14 days old and room under 3 upcoming events
 * (`events.limits`). Student hosts run free events, may open them beyond their university (chosen universities, all
 * students), invite other students to co-host by username, and issue no certificates. The event's post is the
 * student's own, through content. Web's stepper and pages are part 3.1's web half (apps/web/tests/e2e/events-for-everyone.spec.ts).
 */
import { ConnectError } from "@connectrpc/connect";
import { CommunityService } from "@skilient/contracts/community/v1/community_pb";
import { ContentService } from "@skilient/contracts/content/v1/content_pb";
import { refusalReason } from "@skilient/platform";
import { describeTransports } from "@skilient/testing";
import { afterAll, describe, expect, it } from "vitest";
import { usernameOf } from "../../../people/test/contract/world";
import { helpers, unique, type Person } from "../contract/helpers";
import { communityWorld, drain, eventsOf, NU, stopWorlds, student, type CommunityWorld } from "../contract/world";

const worlds: CommunityWorld[] = [];
let w: CommunityWorld;
afterAll(() => stopWorlds(worlds));

async function reason(p: Promise<unknown>): Promise<string | null> {
  try {
    await p;
    return null;
  } catch (e) {
    if (e instanceof ConnectError) return refusalReason(e);
    throw e;
  }
}

describeTransports(
  ["identity", "people", "content", "messaging", "realtime", "work", "ranking", "community"],
  (env) => {
    const h = helpers(env, () => w);
    const community = () => env().client(CommunityService);
    const content = () => env().client(ContentService);

    /** A student's own event, saved as a draft (and published unless `publish` is false). */
    async function ownEvent(host: Person, opts: { title?: string; scope?: string; universities?: string[]; price?: number; cohosts?: string[]; societies?: string[]; publish?: boolean } = {}) {
      const starts = new Date(Date.now() + 3 * 86_400_000);
      const { eventId } = await community().saveSocietyEvent(
        {
          asMe: true,
          type: "social",
          title: opts.title ?? unique("Chai and code"),
          location: "Cafeteria terrace",
          sessions: [{ startsAt: starts.toISOString(), endsAt: new Date(starts.getTime() + 2 * 3600_000).toISOString() }],
          ticketTypes: [{ name: "Spot", capacity: 20, pricePkr: opts.price ?? 0 }],
          eligibility: { scope: opts.scope ?? "university", universities: opts.universities ?? [] },
          approvalMode: "automatic",
          recordKinds: ["attended", "completed"],
          volunteerHours: true,
          cohostUsernames: opts.cohosts ?? [],
          cohosts: opts.societies ?? [],
        },
        h.as(host.token),
      );
      if (opts.publish) await publish(host, eventId);
      return eventId;
    }
    /** Publishes, past content's one-post-per-30-seconds limit (each publish is the host's own event post). */
    async function publish(host: Person, eventId: string) {
      await w.content`delete from platform.rate_limit_events where key = ${`post:${host.id}`}`;
      await community().publishEvent({ eventId }, h.as(host.token));
    }
    /** Community first saw the account `days` ago. */
    const age = (p: Person, days: number) => w.community`update community.members set joined_at = now() - make_interval(days => ${days}) where user_id = ${p.id}`;

    describe("events for everyone: a student hosts", () => {
      it("a draft is free; publishing waits for a 14-day-old account, then posts as the student", async () => {
        const host = await h.onboarded(unique("Hira Host"));
        const eventId = await ownEvent(host);
        const [row] = await w.community<{ host_type: string; society_id: string | null; record_kinds: string[]; volunteer_hours: boolean }[]>`
          select host_type, society_id::text, record_kinds, volunteer_hours from community.events where id = ${eventId}`;
        // Certificates come only from verified hosts: a student's event records attendance and nothing else.
        expect(row).toEqual({ host_type: "user", society_id: null, record_kinds: ["attended"], volunteer_hours: false });

        expect(await reason(community().publishEvent({ eventId }, h.as(host.token)))).toBe("host_account_too_new");
        await age(host, 15);
        await community().publishEvent({ eventId }, h.as(host.token));
        const [ev] = await w.community<{ status: string; post_id: string | null }[]>`select status, post_id::text from community.events where id = ${eventId}`;
        expect(ev!.status).toBe("published");
        const post = await content().postCards({ postIds: [ev!.post_id!] }, h.read(host.token));
        expect([post.cards[0]!.type, post.cards[0]!.societyId, post.cards[0]!.authorId]).toEqual(["event", "", host.id]);
        const updated = (await eventsOf(w, "event.updated")).find((e) => e.payload["event_id"] === eventId)!;
        expect([updated.payload["society_id"], updated.payload["host_user_id"]]).toEqual([null, host.id]);

        // The card and the page name the student as host.
        const page = h.json<{ host: { type: string; id: string }; officer: boolean }>(await community().eventPage({ eventId }, h.read(host.token)));
        expect([page.host.type, page.host.id, page.officer]).toEqual(["user", host.id, true]);
      });

      it("free tickets only, chosen universities from 1 to 20, and at most 3 upcoming events", async () => {
        const host = await h.onboarded(unique("Saad Host"));
        await age(host, 30);
        expect(await reason(ownEvent(host, { price: 500 }))).toBe("paid_for_societies");
        expect(await reason(ownEvent(host, { scope: "universities", universities: [] }))).toBe("pick_universities");

        for (let i = 0; i < 3; i++) await ownEvent(host, { publish: true });
        const fourth = await ownEvent(host);
        expect(await reason(publish(host, fourth))).toBe("host_upcoming_limit");
        // A cancelled event frees its place.
        const [first] = await w.community<{ id: string }[]>`select id::text from community.events where host_user_id = ${host.id} and status = 'published' limit 1`;
        await community().cancelSocietyEvent({ eventId: first!.id, reason: "Rain" }, h.as(host.token));
        await publish(host, fourth);
      });

      it("the audience decides who sees it: my university, chosen universities, all students", async () => {
        const host = await h.onboarded(unique("Zara Host"));
        await age(host, 30);
        const elsewhere = await student(w, { uni: NU, fullName: unique("Noor Elsewhere") });
        await drain(w);

        const campus = await ownEvent(host, { publish: true });
        expect(await reason(community().eventPage({ eventId: campus }, h.read(elsewhere.token)))).toBe("event_not_found");
        const chosen = await ownEvent(host, { scope: "universities", universities: [NU.id], publish: true });
        const page = h.json<{ block_reason: string | null }>(await community().eventPage({ eventId: chosen }, h.read(elsewhere.token)));
        expect(page.block_reason).toBeNull();
        const listed = h.json<{ id: string }[]>(await community().societyEvents({ when: "upcoming" }, h.read(elsewhere.token))).map((c) => c.id);
        expect(listed).toContain(chosen);
        expect(listed).not.toContain(campus);
        // An event open beyond the host's university goes to the Global feed.
        const [ev] = await w.community<{ post_id: string }[]>`select post_id::text from community.events where id = ${chosen}`;
        const post = await content().postCards({ postIds: [ev!.post_id] }, h.read(host.token));
        expect(post.cards[0]!.audience).toBe("global");
      });

      it("a student co-host by username accepts and manages; close-out issues no certificates", async () => {
        const host = await h.onboarded(unique("Ali Host"));
        const friend = await h.onboarded(unique("Sana Cohost"));
        await age(host, 30);
        const eventId = await ownEvent(host, { cohosts: [await usernameOf(w, friend.id)], publish: true });
        const invited = (await eventsOf(w, "event.cohost_changed")).find((e) => e.payload["event_id"] === eventId)!;
        expect([invited.payload["user_id"], invited.payload["host_user_id"], invited.payload["status"]]).toEqual([friend.id, host.id, "pending"]);
        expect(h.json<{ my_cohost_invite: boolean }>(await community().eventPage({ eventId }, h.read(friend.token))).my_cohost_invite).toBe(true);

        await community().answerCohost({ eventId, societyId: "", accept: true }, h.as(friend.token));
        // The co-host manages the event (the manage page) but only the host publishes and edits.
        await community().eventManage({ eventId }, h.read(friend.token));
        expect(await reason(community().answerCohost({ eventId, societyId: "", accept: true }, h.as(friend.token)))).toBe("invitation_not_found");

        await w.community`update community.events set status = 'ended', starts_at = now() - interval '3 hours', ends_at = now() - interval '1 hour' where id = ${eventId}`;
        expect(await reason(community().issueEventEntries({ eventId }, h.as(host.token)))).toBe("verified_hosts_issue");

        // Someone invited from another university opens the draft to answer, then declines; after that it's hidden again.
        const far = await student(w, { uni: NU, fullName: unique("Hina Far") });
        await drain(w);
        const draft = await ownEvent(host, { cohosts: [await usernameOf(w, far.id)] });
        expect(h.json<{ my_cohost_invite: boolean }>(await community().eventPage({ eventId: draft }, h.read(far.token))).my_cohost_invite).toBe(true);
        await community().answerCohost({ eventId: draft, societyId: "", accept: false }, h.as(far.token));
        expect(await reason(community().eventPage({ eventId: draft }, h.read(far.token)))).toBe("event_not_found");

        // A society invited by its slug: its officers see the invitation on the page and answer for the society.
        const president = await student(w, { uni: NU, fullName: unique("Rafay President") });
        await drain(w);
        const club = await h.society(president);
        const withClub = await ownEvent(host, { cohosts: [], societies: [club.slug] });
        const asked = h.json<{ cohost_invites: { society_id: string; name: string }[] }>(await community().eventPage({ eventId: withClub }, h.read(president.token)));
        expect(asked.cohost_invites).toEqual([{ society_id: club.id, name: club.name }]);
        await community().answerCohost({ eventId: withClub, societyId: club.id, accept: true }, h.as(president.token));
        const after = h.json<{ cohost_invites: unknown[]; officer: boolean }>(await community().eventPage({ eventId: withClub }, h.read(president.token)));
        expect([after.cohost_invites, after.officer]).toEqual([[], true]);
      });

      it("only students host as themselves, and only the host edits", async () => {
        const host = await h.onboarded(unique("Maha Host"));
        const other = await h.onboarded(unique("Omar Other"));
        const eventId = await ownEvent(host);
        const edit = { asMe: true, eventId, type: "social", title: "Taken", location: "Hall", sessions: [], ticketTypes: [] };
        expect(await reason(community().saveSocietyEvent({ ...edit, sessions: [{ startsAt: new Date(Date.now() + 86_400_000).toISOString(), endsAt: new Date(Date.now() + 90_000_000).toISOString() }], ticketTypes: [{ name: "Spot", capacity: 5 }] }, h.as(other.token)))).toBe("event_not_found");
        // A host society and as_me at once is not a request.
        const s = await h.society(host);
        expect(await reason(community().saveSocietyEvent({ ...edit, societyId: s.id }, h.as(host.token)))).toBe("invalid_input");
      });
    });
  },
  communityWorld((x) => (w = x), worlds),
);
