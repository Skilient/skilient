/**
 * Which analytics events each service event becomes (the stack's analytics triggers: private.track and track_once,
 * docs/azure/trust-function-bins.md). Pure: one event in, captures out. Payloads carry ids, enums and flags only,
 * and the PostHog module checks every property again before it leaves. Where today's trigger read a column no event
 * carries (onboarding's role, a chat's thread type), the property is left out (decisions.md, W10).
 */
export interface Capture {
  user: string;
  event: string;
  props: Record<string, unknown>;
  set?: Record<string, unknown>;
  /** Sent once per user and name (track_once). */
  once?: string;
}

/** The producer each forwarded event must come from. */
export const ANALYTICS_EVENTS = {
  "profile.updated": "svc_people",
  "onboarding.advanced": "svc_people",
  "onboarding.completed": "svc_people",
  "tour.ended": "svc_people",
  "group.member_changed": "svc_work|svc_community",
  "post.created": "svc_content",
  "comment.created": "svc_content",
  "survey.answered": "svc_content",
  "message.sent": "svc_messaging",
  "venture.updated": "svc_work",
  "application.changed": "svc_work",
  "task.completed": "svc_work",
  "tier.changed": "svc_ranking",
  "society.status_changed": "svc_community",
  "society.verified": "svc_community",
  "event.updated": "svc_community",
  "event.registered": "svc_community",
  "ticket.checked_in": "svc_community",
  "application.moved": "svc_market",
  "contact.changed": "svc_market",
  "hire.recorded": "svc_market",
  "subscription.changed": "svc_billing",
} as const;
export type AnalyticsEvent = keyof typeof ANALYTICS_EVENTS;

const s = (v: unknown): string | null => (typeof v === "string" && v !== "" ? v : null);

export function captures(type: string, p: Record<string, unknown>): Capture[] {
  switch (type) {
    case "profile.updated": {
      const u = s(p["user_id"]);
      return u ? [{ user: u, event: "$set", props: {}, set: Object.fromEntries(Object.entries({ role: s(p["role"]), university_id: s(p["university_id"]) }).filter(([, v]) => v !== null)) }] : [];
    }
    case "onboarding.advanced": {
      const u = s(p["user_id"]);
      const step = typeof p["step"] === "number" ? p["step"] : null;
      return u && step !== null ? [{ user: u, event: "onboarding_step", props: { step }, once: `onboarding_step_${step}` }] : [];
    }
    case "onboarding.completed": {
      const u = s(p["user_id"]);
      return u ? [{ user: u, event: "onboarding_completed", props: {}, once: "onboarding_completed" }] : [];
    }
    case "tour.ended": {
      const u = s(p["user_id"]);
      if (!u) return [];
      const how = s(p["how"]);
      if (how === "completed") return [{ user: u, event: "tour_completed", props: { tour: s(p["tour"]) } }];
      if (how === "skipped") return [{ user: u, event: "tour_skipped", props: { tour: s(p["tour"]), step: typeof p["step"] === "number" ? p["step"] : null } }];
      return [];
    }
    case "group.member_changed": {
      const u = s(p["user_id"]);
      if (!u || p["kind"] !== "venture" || p["member"] !== true || p["role"] === "owner") return [];
      return [{ user: u, event: "venture_joined", props: {} }];
    }
    case "post.created": {
      const u = s(p["author_id"]);
      return u ? [{ user: u, event: "post_created", props: { type: s(p["type"]), audience: s(p["audience"]) } }] : [];
    }
    case "comment.created": {
      const u = s(p["author_id"]);
      return u ? [{ user: u, event: "comment_added", props: { reply: s(p["parent_author_id"]) !== null } }] : [];
    }
    case "survey.answered": {
      const u = s(p["user_id"]);
      return u ? [{ user: u, event: "survey_answered", props: { dimension: s(p["dimension"]) } }] : [];
    }
    case "message.sent": {
      const u = s(p["sender_id"]);
      return u ? [{ user: u, event: "chat_message_sent", props: {} }] : [];
    }
    case "venture.updated": {
      const u = s(p["owner_id"]);
      if (!u) return [];
      if (p["previous_status"] === undefined || p["previous_status"] === null) return [{ user: u, event: "venture_created", props: { visibility: s(p["visibility"]) } }];
      if (p["status"] === "completed" && p["previous_status"] !== "completed") return [{ user: u, event: "venture_completed", props: { owner: true } }];
      return [];
    }
    case "task.completed": {
      const u = s(p["user_id"]);
      return u ? [{ user: u, event: "proof_task_done", props: { skill: s(p["skill_id"]), verified_by: s(p["verified_by"]) } }] : [];
    }
    case "tier.changed": {
      const u = s(p["user_id"]);
      return u ? [{ user: u, event: "$set", props: {}, set: { tier: s(p["tier"]) } }] : [];
    }
    case "society.status_changed": {
      const u = s(p["requester_id"]);
      return u && p["status"] === "pending" && (p["previous_status"] === null || p["previous_status"] === undefined)
        ? [{ user: u, event: "society_requested", props: { category: s(p["category"]) } }]
        : [];
    }
    case "society.verified": {
      const u = s(p["requester_id"]);
      return u ? [{ user: u, event: "society_verified", props: { category: s(p["category"]) } }] : [];
    }
    case "event.updated": {
      const u = s(p["actor_id"]);
      return u && p["change"] === "published" && p["society_id"] ? [{ user: u, event: "event_published", props: {} }] : [];
    }
    case "event.registered": {
      const u = s(p["user_id"]);
      return u && p["reason"] === "registered" ? [{ user: u, event: "event_registered", props: { status: s(p["status"]) } }] : [];
    }
    case "ticket.checked_in": {
      const u = s(p["user_id"]);
      return u ? [{ user: u, event: "event_checked_in", props: { method: s(p["method"]) } }] : [];
    }
    // application.changed: the stack tracked job applications (market, W11, below), not venture applications.
    case "application.moved": {
      // analytics_application: the student when applying, otherwise whoever moved it (a recruiter, or the student withdrawing).
      const u = s(p["actor_id"]);
      if (!u) return [];
      return p["from"] == null ? [{ user: u, event: "application_stage_changed", props: { to: s(p["stage"]) } }] : [{ user: u, event: "application_stage_changed", props: { from: s(p["from"]), to: s(p["stage"]) } }];
    }
    case "contact.changed": {
      if (p["status"] === "pending") {
        const u = s(p["recruiter_id"]);
        return u ? [{ user: u, event: "contact_request_sent", props: {} }] : [];
      }
      const u = s(p["student_id"]);
      return u && p["status"] === "accepted" ? [{ user: u, event: "contact_request_accepted", props: {} }] : [];
    }
    case "hire.recorded": {
      const u = s(p["hired_by"]);
      return u ? [{ user: u, event: "hire_confirmed", props: { kind: s(p["kind"]), job_type: s(p["job_type"]) } }] : [];
    }
    case "subscription.changed": {
      // analytics_subscription: who started or cancelled it; a student's plan is a person property on start.
      const u = s(p["actor_id"]);
      if (!u) return [];
      const props = { subject_type: s(p["subject_type"]), plan_id: s(p["plan_id"]), status: s(p["status"]), gateway: s(p["gateway"]), live: p["live"] === true };
      if (p["change"] === "started") return [{ user: u, event: "subscription_started", props, ...(p["subject_type"] === "user" ? { set: { plan: s(p["plan_id"]) } } : {}) }];
      return p["change"] === "cancelled" ? [{ user: u, event: "subscription_cancelled", props }] : [];
    }
    default:
      return [];
  }
}
