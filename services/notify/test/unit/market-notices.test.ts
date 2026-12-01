import { describe, expect, it } from "vitest";
import { build, emptyWants, want, type Facts } from "../../src/domain/notices";
import { emptyCommunity, emptyCredentials, emptyWork } from "../../src/ports";

const A = "99b00000-0000-4000-8000-000000000001";
const B = "99b00000-0000-4000-8000-000000000002";
const X = "99c00000-0000-4000-8000-000000000001";
const Q = "99c00000-0000-4000-8000-000000000002";
const facts = (market: Facts["market"]): Facts => ({ comments: new Map(), messages: new Map(), work: emptyWork(), community: emptyCommunity(), credentials: emptyCredentials(), names: new Map(), market });
const ev = (notice_type: string, entity_type: string, data: Record<string, unknown> = {}) => ({
  type: "market.notice",
  payload: { user_id: A, actor_id: null, notice_type, entity_type, entity_id: X, data },
});

describe("market's notices (W11): ids in the event, what they quote from market's NoticeFacts", () => {
  it("asks market for each notice's kinds, once per batch", () => {
    const w = emptyWants();
    want(ev("contact_request", "contact_request"), w);
    want(ev("fair_called", "job_fair", { queue_id: Q, thread_id: B }), w);
    expect(Object.fromEntries([...w.market].map(([k, v]) => [k, [...v]]))).toEqual({ contact_requests: [X], fairs: [X], queue: [Q] });
  });

  it("a contact request names the company and the role, never the recruiter", () => {
    const ops = build(ev("contact_request", "contact_request"), facts({ contact_requests: { [X]: { role_title: "Backend intern", org_name: "Kestrel Labs" } } }));
    expect(ops).toEqual([{ op: "notify", user: A, actor: null, type: "contact_request", entityType: "contact_request", entityId: X, data: { role_title: "Backend intern", org_name: "Kestrel Labs" } }]);
  });

  it("a rejection carries the stack's label, not the reason code", () => {
    const ops = build(ev("application_stage", "job_application", { stage: "rejected", reason: "skills_gap" }), facts({ applications: { [X]: { job_title: "Intern", org_name: "Kestrel Labs" } } }));
    expect(ops[0]).toMatchObject({ data: { stage: "rejected", reason: "The skills didn't match this role closely enough.", job_title: "Intern" } });
  });

  it("a missing fact leaves the notice without it (a decoration never fails a notice)", () => {
    expect(build(ev("org_decided", "organization", { status: "verified" }), facts(undefined))[0]).toMatchObject({ type: "org_decided", data: { status: "verified" } });
  });

  it("an announcement reaches every listed member", () => {
    const ops = build(
      { type: "market.notice_batch", payload: { user_ids: [A, B], actor_id: null, notice_type: "uni_announcement", entity_type: "post", entity_id: X, data: { university_id: Q } } },
      facts({ universities: { [Q]: "Kestrel University" as never } }),
    );
    expect(ops.map((o) => (o.op === "notify" ? [o.user, o.data["university"]] : null))).toEqual([
      [A, "Kestrel University"],
      [B, "Kestrel University"],
    ]);
  });
});
