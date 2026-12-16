import { describe, expect, it } from "vitest";
import { build, emptyWants, want, type Facts } from "../../src/domain/notices";
import { emptyCommunity, emptyCredentials, emptyWork } from "../../src/ports";

const A = "99b00000-0000-4000-8000-000000000001";
const B = "99b00000-0000-4000-8000-000000000002";
const C = "99b00000-0000-4000-8000-000000000003";
const X = "99c00000-0000-4000-8000-000000000001";
const facts = (f: Partial<Facts> = {}): Facts => ({
  comments: new Map(),
  messages: new Map(),
  work: emptyWork(),
  community: emptyCommunity(),
  credentials: emptyCredentials(),
  names: new Map(),
  ...f,
});

describe("events into notices (the stack's triggers)", () => {
  it("friend requests: sent, accepted, a cancelled one takes its unread notice back, a declined one nothing", () => {
    const e = (status: string) => ({ type: "friend_request.changed", payload: { request_id: X, sender_id: A, receiver_id: B, status } });
    expect(build(e("pending"), facts())).toEqual([{ op: "notify", user: B, actor: A, type: "friend_request", entityType: "friend_request", entityId: X, data: {} }]);
    expect(build(e("accepted"), facts())[0]).toMatchObject({ user: A, actor: B, type: "friend_accepted" });
    expect(build(e("cancelled"), facts())).toEqual([{ op: "retract", entityType: "friend_request", entityId: X, type: "friend_request" }]);
    expect(build(e("declined"), facts())).toEqual([]);
  });

  it("a comment: the post's author, the parent's author once, at most five mentions excluding both", () => {
    const comment = { comment_id: X, post_id: X, author_id: C, post_author_id: A, parent_author_id: A, mentioned_ids: [A, B, C] };
    const w = emptyWants();
    want({ type: "comment.created", payload: comment }, w);
    expect([...w.comments]).toEqual([X]);
    const ops = build({ type: "comment.created", payload: comment }, facts({ comments: new Map([[X, "Count me in"]]) }));
    expect(ops.map((o) => (o.op === "notify" ? [o.user, o.type] : o.op))).toEqual([
      [A, "comment_received"],
      [B, "comment_mention"],
    ]);
    expect(ops[0]).toMatchObject({ data: { post_id: X, comment_id: X, excerpt: "Count me in" } });
  });

  it("a missing title falls back (a decoration never fails the notice)", () => {
    const ops = build({ type: "application.changed", payload: { application_id: X, venture_id: X, candidate_id: A, owner_id: B, status: "pending", previous_status: null } }, facts());
    expect(ops).toEqual([{ op: "notify", user: B, actor: A, type: "application_received", entityType: "application", entityId: X, data: { venture_id: X, venture_title: null } }]);
  });

  it("chat: individual chat messages stay off the bell (UX-081) and enqueue grouped direct pushes", () => {
    const w = emptyWants();
    want({ type: "message.sent", payload: { message_id: X, thread_id: X, sender_id: A, recipient_ids: [A, B] } }, w);
    expect([...w.messages]).toEqual([X]);
    expect([...w.cards]).toEqual([A]);
    const ops = build(
      { type: "message.sent", payload: { message_id: X, thread_id: X, sender_id: A, recipient_ids: [A, B] } },
      facts({ messages: new Map([[X, { threadId: X, excerpt: "hi", ventureId: null }]]), names: new Map([[A, { name: "Ali", username: "ali" }]]) }),
    );
    expect(ops).toEqual([
      {
        op: "push",
        user: B,
        actor: A,
        category: "messages",
        type: "chat_message",
        threadId: X,
        title: "Ali",
        body: "hi",
        url: `/chat/${X}`,
        tag: `thread:${X}`,
      },
    ]);
  });

  it("induction decisions notify the applicant on accept, decline, shortlist and expiry (UX-082)", () => {
    const community = {
      ...emptyCommunity(),
      societies: new Map([[X, { name: "Robotics Club", slug: "robotics", statusReason: null }]]),
      rounds: new Map([[X, { title: "Fall 2026", deadline: "2026-12-31T00:00:00Z" }]]),
      applications: new Map([[X, { team: "Design", note: "Welcome aboard!" }]]),
    };
    const f = facts({ community });

    const accepted = build(
      { type: "induction_application.changed", payload: { application_id: X, round_id: X, society_id: X, applicant_id: A, status: "accepted", expired: false, actor_id: B } },
      f,
    );
    expect(accepted).toEqual([
      { op: "notify", user: A, actor: B, type: "induction_decided", entityType: "induction_round", entityId: X, data: { society: "Robotics Club", slug: "robotics", round: "Fall 2026", accepted: true, team: "Design", note: "Welcome aboard!" } },
    ]);

    const declined = build(
      { type: "induction_application.changed", payload: { application_id: X, round_id: X, society_id: X, applicant_id: A, status: "declined", expired: false, actor_id: B } },
      f,
    );
    expect(declined[0]).toMatchObject({ op: "notify", user: A, type: "induction_decided", data: { accepted: false } });

    const shortlisted = build(
      { type: "induction_application.changed", payload: { application_id: X, round_id: X, society_id: X, applicant_id: A, status: "shortlisted", expired: false, actor_id: B } },
      f,
    );
    expect(shortlisted[0]).toMatchObject({ op: "notify", user: A, type: "induction_decided", data: { accepted: false, shortlisted: true } });

    // Self-actor does not drop the decision notice (actor becomes null).
    const selfDecided = build(
      { type: "induction_application.changed", payload: { application_id: X, round_id: X, society_id: X, applicant_id: A, status: "accepted", expired: false, actor_id: A } },
      f,
    );
    expect(selfDecided[0]).toMatchObject({ op: "notify", user: A, actor: null, type: "induction_decided", data: { accepted: true } });
  });

  it("society request decisions notify the requester for more_info, verified (approved) and rejected (UX-083)", () => {
    const community = {
      ...emptyCommunity(),
      societies: new Map([[X, { name: "Robotics Club", slug: "robotics", statusReason: "Add advisor letter" }]]),
    };
    const f = facts({ community });

    for (const status of ["more_info", "verified", "rejected"] as const) {
      const ops = build(
        { type: "society.status_changed", payload: { society_id: X, status, previous_status: "pending", requester_id: A, actor_id: B } },
        f,
      );
      expect(ops, status).toEqual([
        { op: "notify", user: A, actor: null, type: "society_decided", entityType: "society", entityId: X, data: { society: "Robotics Club", slug: "robotics", status, reason: "Add advisor letter" } },
      ]);
    }

    // Even when staff reviews their own test request, the requester still receives society_decided.
    const sameUser = build(
      { type: "society.status_changed", payload: { society_id: X, status: "more_info", previous_status: "pending", requester_id: A, actor_id: A } },
      f,
    );
    expect(sameUser).toHaveLength(1);
    expect(sameUser[0]).toMatchObject({ op: "notify", user: A, type: "society_decided", data: { status: "more_info" } });
  });

  it("the formula notice: a new ranking formula version starts the job; tiers make no notice", () => {
    expect(build({ type: "config.changed", payload: { key: "ranking.formula", version: 3, value: { version: 3 } } }, facts())).toEqual([
      { op: "job", kind: "formula-notice", payload: { version: 3, after: null }, dedupe: "formula:3" },
    ]);
    expect(build({ type: "tier.changed", payload: { user_id: A, tier: "spark", ranked: true, previous_tier: "raw" } }, facts())).toEqual([]);
  });

  it("guests (part 3.2): their status, reminders, messages and a cancellation are emails by registration, never notices", () => {
    const G = "01a27000-0000-7000-8000-0000000000aa";
    expect(build({ type: "event.registered", payload: { event_id: X, registration_id: G, user_id: null, guest: true, status: "waitlisted", reason: "registered", waitlist_position: 2 } }, facts())).toEqual([
      { op: "email", kind: "guest_event", payload: { registration_id: G, what: "status", status: "waitlisted", reason: "registered", position: 2 } },
    ]);
    expect(build({ type: "event.registered", payload: { event_id: X, registration_id: G, user_id: null, guest: true, status: "cancelled", reason: "cancelled" } }, facts())).toEqual([]);
    expect(build({ type: "event.reminder_due", payload: { event_id: X, user_ids: [], guest_registration_ids: [G], when: "1h" } }, facts())).toEqual([
      { op: "email", kind: "guest_event", payload: { registration_id: G, what: "reminder", when: "1h" } },
    ]);
    const community = { ...emptyCommunity(), registrants: new Map([[X, { userIds: [A], paid: new Set<string>(), guestRegistrationIds: [G] }]]), messages: new Map([[X, "Bring a laptop."]]) };
    const sent = build({ type: "event.message_sent", payload: { event_id: X, message_id: X, sender_id: A } }, facts({ community }));
    expect(sent.map((o) => o.op)).toEqual(["notify", "email"]);
    expect(sent[1]).toMatchObject({ payload: { registration_id: G, what: "message", body: "Bring a laptop." } });
    const cancelled = build({ type: "event.updated", payload: { event_id: X, change: "cancelled" } }, facts({ community }));
    expect(cancelled.filter((o) => o.op === "email")).toEqual([{ op: "email", kind: "guest_event", payload: { registration_id: G, what: "cancelled", reason: null } }]);
  });

  it("Record: revoked only when it was sealed; the claim is an email", () => {
    expect(build({ type: "record.revoked", payload: { entry_id: X, user_id: A, status: "revoked", was_sealed: false } }, facts())).toEqual([]);
    expect(build({ type: "record.revoked", payload: { entry_id: X, user_id: A, status: "revoked", was_sealed: true } }, facts())[0]).toMatchObject({ type: "record_revoked" });
    expect(build({ type: "record.claim_held", payload: { claim_id: X, event_id: X, attendee_id: X } }, facts())[0]).toMatchObject({ op: "email", kind: "record_claim" });
  });
});
