/**
 * Journey (December 2026 rework, part 3.2; docs/scope-2026-12-rework.md sections 5.1 to 5.3): people without an
 * account see a public event's page and register as guests with their email and a 6-digit code from identity. A
 * public event takes any address; a campus event its university's; an all-students event any university's. The
 * guest's seat is taken under the ticket type's lock like a student's; their ticket opens by token and scans at the
 * door as "Guest"; close-out lists them as walk-ins (credentials holds their entries for a claim); finishing
 * onboarding with the same address moves their registrations onto the account; names and addresses are erased
 * `keep_days` after the event. Web's half is apps/web/tests/e2e/event-guests.spec.ts.
 */
import { ConnectError } from "@connectrpc/connect";
import { CommunityService } from "@skilient/contracts/community/v1/community_pb";
import { refusalReason } from "@skilient/platform";
import { describeTransports } from "@skilient/testing";
import { afterAll, describe, expect, it } from "vitest";
import { memoryOutbox } from "../../../identity/src/deps";
import { createUser, setConfirmedEmail } from "../../../identity/test/contract/world";
import { applyUserCreated } from "../../../people/src/store/lifecycle";
import { finishOnboarding, PASSWORD, unique as uniqueEmail } from "../../../people/test/contract/world";
import { helpers, unique } from "../contract/helpers";
import { communityWorld, drain, eventsOf, NUTECH, stopWorlds, tick, type CommunityWorld } from "../contract/world";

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

/** The latest code identity emailed to `email`. */
function codeFor(email: string): string {
  const mail = memoryOutbox.filter((m) => m.to === email && m.kind === "address_code").at(-1);
  if (!mail) throw new Error(`no code mailed to ${email}`);
  return /Your code is (\d{6})/.exec(mail.text)![1]!;
}

describeTransports(
  ["identity", "people", "content", "messaging", "realtime", "work", "ranking", "community"],
  (env) => {
    const h = helpers(env, () => w);
    const community = () => env().client(CommunityService);
    /** A visitor: web's call with no user. */
    const visitor = () => ({ ...env().call(), headers: { "idempotency-key": crypto.randomUUID() } });

    /** Name, email, the form and the code: the guest's whole registration. */
    async function registerGuest(eventId: string, ticketTypeId: string, name: string, email: string, answers: string[] = []) {
      const { pendingId } = await community().startGuestRegistration(
        { eventId, name, email, ticketTypeId, answersJson: JSON.stringify(answers), captchaToken: "", ipHash: "" },
        visitor(),
      );
      return community().confirmGuestRegistration({ pendingId, code: codeFor(email.toLowerCase()) }, visitor());
    }
    /** A published event of the society; content allows one post per 30 seconds, so the limit is cleared first. */
    async function event(officerId: string, ...args: Parameters<typeof h.event>) {
      await w.content`delete from platform.rate_limit_events where key = ${`post:${officerId}`}`;
      return h.event(...args);
    }
    const gmail = () => `${unique("guest").replace(/\W+/g, ".")}@gmail.com`.toLowerCase();

    describe("guests: register by email without an account", () => {
      it("a public event shows its whole page to visitors; a campus event a teaser; a guest registers with a code", async () => {
        const president = await h.onboarded(unique("Rida President"));
        const s = await h.society(president);
        const open = await event(president.id, president, s.id, { scope: "public", seats: 1, question: "Your university or company" });
        const campus = await event(president.id, president, s.id, { scope: "university" });

        const page = h.json<{ public: boolean; description: unknown; location: string; guests: string; ticket_types: { id: string; left: number }[] }>(
          await community().publicEvent({ eventId: open.eventId }, env().call()),
        );
        expect([page.public, page.location, page.guests]).toEqual([true, "Lab 2, Block C", "any"]);
        expect(page.ticket_types.map((t) => [t.id, t.left])).toEqual([[open.ticketId, 1]]);
        const teaser = h.json<{ public: boolean; location?: unknown; guests: string; guest_universities: string[] }>(
          await community().publicEvent({ eventId: campus.eventId }, env().call()),
        );
        expect([teaser.public, teaser.location, teaser.guests]).toEqual([false, null, "universities"]);

        // The form is checked before any code is sent; a wrong code counts a try.
        const email = gmail();
        expect(await reason(community().startGuestRegistration({ eventId: open.eventId, name: "Hamza Guest", email, ticketTypeId: open.ticketId, answersJson: "[]", captchaToken: "", ipHash: "" }, visitor()))).toBe("answer_question");
        const { pendingId } = await community().startGuestRegistration(
          { eventId: open.eventId, name: "Hamza Guest", email: email.toUpperCase(), ticketTypeId: open.ticketId, answersJson: JSON.stringify(["Freelancer"]), captchaToken: "", ipHash: "" },
          visitor(),
        );
        const code = codeFor(email);
        expect(await reason(community().confirmGuestRegistration({ pendingId, code: code === "000000" ? "111111" : "000000" }, visitor()))).toBe("guest_code_wrong");
        const done = await community().confirmGuestRegistration({ pendingId, code }, visitor());
        expect([done.status, done.eventId]).toEqual(["confirmed", open.eventId]);
        expect(done.token).toMatch(/^SKG1\.[0-9a-f-]{36}\.[0-9a-f]{32}$/);
        // The code works once.
        expect(await reason(community().confirmGuestRegistration({ pendingId, code }, visitor()))).toBe("guest_code_expired");

        // The ticket page by token: the signed QR for a guest holder, and the host sees name and email.
        const ticket = h.json<{ status: string; name: string; email: string; payload: string; code: string; can_cancel: boolean }>(await community().guestTicket({ token: done.token }, env().call()));
        expect([ticket.status, ticket.name, ticket.email, ticket.can_cancel]).toEqual(["confirmed", "Hamza Guest", email, true]);
        expect(ticket.payload).toMatch(/^SKT1\.[0-9a-f-]{36}\.[0-9a-f]{24}$/);
        expect(await reason(community().guestTicket({ token: `${done.token.slice(0, -4)}0000` }, env().call()))).toBe("guest_ticket_not_found");
        const manage = h.json<{ registrations: { guest?: boolean; name: string; email?: string; answers: unknown }[] }>(await community().eventManage({ eventId: open.eventId }, h.read(president.token)));
        expect(manage.registrations).toEqual([expect.objectContaining({ guest: true, name: "Hamza Guest", email })]);

        // The event log carries no address: the registration is marked guest, with no user.
        const reg = (await eventsOf(w, "event.registered")).filter((e) => e.payload["event_id"] === open.eventId).at(-1)!;
        expect([reg.payload["user_id"], reg.payload["guest"], reg.payload["status"]]).toEqual([null, true, "confirmed"]);
        expect(JSON.stringify(reg.payload)).not.toContain("@");

        // The same address can't take a second seat; the full event puts the next guest on the waitlist.
        expect(await reason(community().startGuestRegistration({ eventId: open.eventId, name: "Hamza Again", email, ticketTypeId: open.ticketId, answersJson: JSON.stringify(["x"]), captchaToken: "", ipHash: "" }, visitor()))).toBe("already_registered");
        const second = gmail();
        const waiting = await registerGuest(open.eventId, open.ticketId, "Mahnoor Guest", second, ["NUST"]);
        expect([waiting.status, waiting.waitlistPosition]).toEqual(["waitlisted", 1]);

        // Cancelling by the link frees the seat for the waitlist; emails can be turned off.
        await community().updateGuestRegistration({ token: done.token, action: "cancel" }, visitor());
        expect(h.json<{ status: string }>(await community().guestTicket({ token: waiting.token }, env().call())).status).toBe("confirmed");
        await community().updateGuestRegistration({ token: waiting.token, action: "emails_off" }, visitor());
        expect(h.json<{ emails_off: boolean }>(await community().guestTicket({ token: waiting.token }, env().call())).emails_off).toBe(true);
      });

      it("who may register as a guest follows the audience; an address with an account signs in instead", async () => {
        const president = await h.onboarded(unique("Usman President"));
        const s = await h.society(president);
        const campus = await event(president.id, president, s.id, { scope: "university", seats: 5 });
        const all = await event(president.id, president, s.id, { scope: "all", seats: 5 });

        const start = (eventId: string, ticketTypeId: string, email: string) =>
          community().startGuestRegistration({ eventId, name: "Visitor", email, ticketTypeId, answersJson: "[]", captchaToken: "", ipHash: "" }, visitor());
        expect(await reason(start(campus.eventId, campus.ticketId, gmail()))).toBe("guest_email_of");
        expect(await reason(start(all.eventId, all.ticketId, gmail()))).toBe("guest_university_email");
        await start(campus.eventId, campus.ticketId, `${unique("walkin").replace(/\W+/g, ".")}@${NUTECH.domain}`.toLowerCase());
        const member = await h.onboarded(unique("Kiran Member"));
        expect(await reason(start(campus.eventId, campus.ticketId, member.email))).toBe("guest_has_account");
      });

      it("the guest's ticket scans as Guest; close-out lists them as a walk-in; their data goes after keep_days", async () => {
        const president = await h.onboarded(unique("Sara President"));
        const s = await h.society(president);
        const ev = await event(president.id, president, s.id, { scope: "public", seats: 3, startsIn: 3600_000 });
        const email = gmail();
        const done = await registerGuest(ev.eventId, ev.ticketId, "Bilal Visitor", email);
        const ticket = h.json<{ payload: string; code: string }>(await community().guestTicket({ token: done.token }, env().call()));

        await w.community`update community.event_sessions set starts_at = now() - interval '10 minutes' where event_id = ${ev.eventId}`;
        await w.community`update community.events set starts_at = now() - interval '10 minutes' where id = ${ev.eventId}`;
        const green = h.json<{ result: string; name: string }>(await community().checkInScan({ eventId: ev.eventId, payload: ticket.payload }, h.as(president.token)));
        expect([green.result, green.name]).toEqual(["green", "Guest · Bilal Visitor"]);
        expect(h.json<{ result: string }>(await community().checkInScan({ eventId: ev.eventId, payload: ticket.code }, h.as(president.token))).result).toBe("amber");
        const found = h.json<{ guest?: boolean; name: string; checked_in: boolean }[]>(await community().checkInSearch({ eventId: ev.eventId, query: "bilal" }, h.read(president.token)));
        expect(found).toEqual([expect.objectContaining({ guest: true, name: "Bilal Visitor", checked_in: true })]);
        // Checked in: the link can't cancel any more.
        expect(await reason(community().updateGuestRegistration({ token: done.token, action: "cancel" }, visitor()))).toBe("already_checked_in");

        await w.community`update community.event_sessions set starts_at = now() - interval '3 hours', ends_at = now() - interval '1 hour' where event_id = ${ev.eventId}`;
        await w.community`update community.events set starts_at = now() - interval '3 hours', ends_at = now() - interval '1 hour' where id = ${ev.eventId}`;
        await tick(w, "event-tick");
        await community().issueEventEntries({ eventId: ev.eventId }, h.as(president.token));
        const closed = (await eventsOf(w, "event.closed")).find((e) => e.payload["event_id"] === ev.eventId)!;
        expect(closed.payload["walk_ins"]).toEqual([expect.objectContaining({ email_hash: expect.stringMatching(/^[0-9a-f]{64}$/) })]);
        expect(JSON.stringify(closed.payload)).not.toContain("@");

        // 180 days after the event the name and address go; the link stops working.
        await w.community`update community.event_sessions set starts_at = now() - interval '182 days', ends_at = now() - interval '181 days' where event_id = ${ev.eventId}`;
        await w.community`update community.events set starts_at = now() - interval '182 days', ends_at = now() - interval '181 days' where id = ${ev.eventId}`;
        await tick(w, "event-closeout");
        const [a] = await w.community<{ email: string | null; name: string | null }[]>`
          select email, name from community.event_email_attendees where event_id = ${ev.eventId}`;
        expect(a).toEqual({ email: null, name: null });
        expect(await reason(community().guestTicket({ token: done.token }, env().call()))).toBe("guest_ticket_not_found");
      });

      it("a guest who signs up with the same address finds the ticket in their account", async () => {
        const president = await h.onboarded(unique("Ayesha President"));
        const s = await h.society(president);
        const ev = await event(president.id, president, s.id, { scope: "public", seats: 3 });
        // An account that hasn't confirmed its address yet is no account for this check.
        const laterEmail = uniqueEmail(NUTECH.domain);
        const laterId = await createUser(w.sql, laterEmail, PASSWORD, { confirmed: false });
        await w.people.begin((tx) =>
          applyUserCreated(
            tx,
            laterId,
            { role: "student", university_id: NUTECH.id, visibility: "university", onboarding_complete: false, onboarding_step: 1, onboarding_completed_at: null, status: "active" },
            new Map([[laterId, { fullName: unique("Hassan Later"), emailDomain: NUTECH.domain }]]),
          ),
        );
        const later = { id: laterId, email: laterEmail, token: await w.token(laterId, "aal1") };
        const done = await registerGuest(ev.eventId, ev.ticketId, "Hassan Guest", later.email);
        expect(done.status).toBe("confirmed");

        await setConfirmedEmail(w.sql, later.id, later.email);
        await finishOnboarding(w, later.id);
        await drain(w);
        const [r] = await w.community<{ user_id: string | null }[]>`
          select r.user_id::text from community.event_registrations r join community.event_email_attendees a on a.id = r.email_attendee_id
           where r.event_id = ${ev.eventId} and a.email = ${later.email.toLowerCase()}`;
        expect(r!.user_id).toBe(later.id);
        const mine = h.json<{ upcoming: { id: string }[] }>(await community().myTickets({}, h.read(later.token)));
        expect(mine.upcoming.map((x) => x.id)).toContain(ev.eventId);
        // The emailed ticket keeps working.
        expect(h.json<{ linked: boolean }>(await community().guestTicket({ token: done.token }, env().call())).linked).toBe(true);
      });

      it("notify reads guests' addresses by registration, never through the event log", async () => {
        const president = await h.onboarded(unique("Hira President"));
        const s = await h.society(president);
        const ev = await event(president.id, president, s.id, { scope: "public", seats: 3 });
        const email = gmail();
        const done = await registerGuest(ev.eventId, ev.ticketId, "Zainab Guest", email);
        const reg = (await eventsOf(w, "event.registered")).filter((e) => e.payload["event_id"] === ev.eventId).at(-1)!;
        const read = await env().client(CommunityService, "notify").guestContacts({ registrationIds: [String(reg.payload["registration_id"])] }, env().call());
        expect(read.guests.map((g) => [g.email, g.name, g.status, g.token])).toEqual([[email, "Zainab Guest", "confirmed", done.token]]);
        expect(await reason(community().guestContacts({ registrationIds: [] }, h.read(president.token)))).not.toBeNull();
      });
    });
  },
  communityWorld((x) => (w = x), worlds),
);
