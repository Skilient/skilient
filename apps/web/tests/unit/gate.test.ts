import { describe, expect, it } from "vitest";
import { DEFAULT_PORTALS, closedPortalDecision, decideRoute, homeFor, isPortalPath, isPublicEventPath, isPublicPath, isPublicPostPath, onboardingPath, requiresTwoFactor, safeNext, type GateInput, type GateState } from "@/lib/auth/gate";

const done: GateState = {
  has_profile: true,
  role: "student",
  university_id: "u1",
  username: "aisha",
  onboarding_complete: true,
  onboarding_step: 6,
  agreement_version: 1,
  agreement_accepted: true,
  email_allowed: true,
};

const at = (path: string, over: Partial<GateInput> = {}): GateInput => {
  const [pathname] = path.split("?");
  return { pathname, path, signedIn: true, aal: "aal1", hasVerifiedFactor: false, state: done, ...over };
};

describe("safeNext", () => {
  it("keeps same-origin paths with their query", () => {
    expect(safeNext("/profile/aisha?tab=skills")).toBe("/profile/aisha?tab=skills");
  });
  it.each(["https://evil.com", "//evil.com", "/\\evil.com", "javascript:alert(1)", "feed", "/auth/callback", "/signin", "/signup/verify", "/x\u0000"])(
    "refuses %s",
    (value) => expect(safeNext(value)).toBeNull(),
  );
});

describe("a deleting account", () => {
  const deleting: GateState = { ...done, status: "deleting" };
  it("can only reach the cancel page", () => {
    expect(decideRoute(at("/feed", { state: deleting }))).toEqual({ type: "redirect", to: "/settings/account/delete" });
    expect(decideRoute(at("/settings", { state: deleting }))).toEqual({ type: "redirect", to: "/settings/account/delete" });
    expect(decideRoute(at("/settings/account/delete", { state: deleting }))).toEqual({ type: "next" });
  });
  it("lands there after signing in", () => {
    expect(homeFor(deleting)).toBe("/settings/account/delete");
    expect(decideRoute(at("/signin", { state: deleting }))).toEqual({ type: "redirect", to: "/settings/account/delete" });
  });
  it("graduates are not restricted", () => {
    expect(decideRoute(at("/feed", { state: { ...done, status: "graduate" } }))).toEqual({ type: "next" });
  });
});

describe("homeFor", () => {
  it("sends people to the agreement, then onboarding, then the feed", () => {
    expect(homeFor({ ...done, agreement_accepted: false, onboarding_complete: false })).toBe("/agreement");
    expect(homeFor({ ...done, onboarding_complete: false, onboarding_step: 3 })).toBe("/onboarding/github");
    expect(homeFor(done)).toBe("/feed");
  });
  it("clamps odd step numbers", () => {
    expect(onboardingPath(0)).toBe("/onboarding/university");
    expect(onboardingPath(99)).toBe("/onboarding/people");
  });
});

describe("decideRoute", () => {
  it("lets anyone through public paths", () => {
    for (const p of ["/", "/auth/confirmed", "/api/health", "/ui"]) {
      expect(decideRoute(at(p, { signedIn: false, state: null }))).toEqual({ type: "next" });
    }
  });

  it("sends signed-out visitors to sign in, keeping where they were going", () => {
    expect(decideRoute(at("/settings/security", { signedIn: false, state: null }))).toEqual({
      type: "redirect",
      to: "/signin?next=%2Fsettings%2Fsecurity",
    });
    expect(decideRoute(at("/profile/aisha", { signedIn: false, state: null }))).toMatchObject({ to: "/signin?next=%2Fprofile%2Faisha" });
  });

  it("lets signed-out visitors use the auth pages", () => {
    for (const p of ["/signin", "/signup", "/signup/verify", "/forgot-password", "/reset-password"]) {
      expect(decideRoute(at(p, { signedIn: false, state: null }))).toEqual({ type: "next" });
    }
  });

  it("redirects signed-in users away from sign in and sign up (PRD 5.2)", () => {
    expect(decideRoute(at("/signin"))).toEqual({ type: "redirect", to: "/feed" });
    expect(decideRoute(at("/signup", { state: { ...done, onboarding_complete: false, onboarding_step: 2 } }))).toEqual({
      type: "redirect",
      to: "/onboarding/profile",
    });
  });

  it("holds an enrolled account at the two-factor step until the session is aal2", () => {
    expect(decideRoute(at("/feed", { hasVerifiedFactor: true }))).toEqual({ type: "redirect", to: "/signin/mfa?next=%2Ffeed" });
    expect(decideRoute(at("/signin/mfa", { hasVerifiedFactor: true }))).toEqual({ type: "next" });
    expect(decideRoute(at("/feed", { hasVerifiedFactor: true, aal: "aal2" }))).toEqual({ type: "next" });
    expect(decideRoute(at("/signin/mfa", { aal: "aal2", hasVerifiedFactor: true }))).toEqual({ type: "redirect", to: "/feed" });
  });

  it("requires two-factor for recruiter and university portals, while /ops checks staff role before 2FA (UX-022)", () => {
    expect(requiresTwoFactor("/ops/queues")).toBe(false);
    expect(requiresTwoFactor("/opsx")).toBe(false);
    expect(decideRoute(at("/ops"))).toEqual({ type: "next" });
    const official = { ...done, role: "university_admin" };
    expect(decideRoute(at("/uni/students", { aal: "aal2", state: official }))).toEqual({ type: "next" });
    expect(decideRoute(at("/uni/students", { state: official }))).toEqual({ type: "redirect", to: "/settings/security?required=1" });
  });

  it("keeps university officials in their areas and students out of /uni (phase 9)", () => {
    const official = { ...done, role: "university_admin" };
    expect(homeFor(official)).toBe("/uni");
    expect(decideRoute(at("/feed", { aal: "aal2", state: official }))).toEqual({ type: "redirect", to: "/uni" });
    expect(decideRoute(at("/events", { aal: "aal2", state: official }))).toEqual({ type: "next" });
    expect(decideRoute(at("/uni", { aal: "aal2" }))).toEqual({ type: "redirect", to: "/feed" });
    expect(decideRoute(at("/fairs/x", { aal: "aal2", state: { ...done, role: "recruiter" } }))).toEqual({ type: "next" });
  });

  it("blocks everything behind a new agreement version except account deletion (UX-091)", () => {
    const state = { ...done, agreement_accepted: false };
    expect(decideRoute(at("/feed", { state }))).toEqual({ type: "redirect", to: "/agreement?next=%2Ffeed" });
    expect(decideRoute(at("/agreement", { state }))).toEqual({ type: "next" });
    expect(decideRoute(at("/settings/account/delete", { state }))).toEqual({ type: "next" });
    expect(decideRoute(at("/agreement"))).toEqual({ type: "redirect", to: "/feed" });
  });

  it("redirects signed-in visitors away from / to onboarding or /feed while keeping / public when signed out (UX-117)", () => {
    expect(decideRoute(at("/", { signedIn: false, state: null }))).toEqual({ type: "next" });
    expect(decideRoute(at("/"))).toEqual({ type: "redirect", to: "/feed" });
    expect(decideRoute(at("/", { state: { ...done, onboarding_complete: false, onboarding_step: 2 } }))).toEqual({
      type: "redirect",
      to: "/onboarding/profile",
    });
    expect(decideRoute(at("/", { state: { ...done, agreement_accepted: false } }))).toEqual({
      type: "redirect",
      to: "/agreement",
    });
  });

  it("routes incomplete onboarding to the saved step; Back works, skipping ahead doesn't", () => {
    const state = { ...done, onboarding_complete: false, onboarding_step: 3 };
    expect(decideRoute(at("/feed", { state }))).toEqual({ type: "redirect", to: "/onboarding/github" });
    expect(decideRoute(at("/onboarding/profile", { state }))).toEqual({ type: "next" });
    expect(decideRoute(at("/onboarding/github", { state }))).toEqual({ type: "next" });
    expect(decideRoute(at("/onboarding/people", { state }))).toEqual({ type: "redirect", to: "/onboarding/github" });
    expect(decideRoute(at("/onboarding", { state }))).toEqual({ type: "redirect", to: "/onboarding/github" });
  });

  it("sends onboarded users from the wizard to the feed, except the done screen", () => {
    expect(decideRoute(at("/onboarding/university"))).toEqual({ type: "redirect", to: "/feed" });
    expect(decideRoute(at("/onboarding/done"))).toEqual({ type: "next" });
  });

  it("signs out an account whose email domain is no longer allowed", () => {
    expect(decideRoute(at("/feed", { state: { ...done, email_allowed: false } }))).toEqual({
      type: "sign-out",
      to: "/signin?error=domain",
    });
  });

  it("lets a recovery session reach /reset-password whatever else is pending", () => {
    expect(decideRoute(at("/reset-password", { state: { ...done, agreement_accepted: false } }))).toEqual({ type: "next" });
  });
});

describe("faculty accounts (removed December 2026)", () => {
  const faculty: GateState = { ...done, role: "faculty", username: null };
  it("signs them out wherever they go", () => {
    for (const path of ["/feed", "/teach", "/chat", "/settings/security"]) {
      expect(decideRoute(at(path, { state: faculty }))).toEqual({ type: "sign-out", to: "/signin?error=portal_closed" });
    }
  });
});

describe("recruiters & organisers (PRD 5.20 + December 2026 rework part 3.4)", () => {
  const recruiter: GateState = { ...done, role: "recruiter", username: null, portals: { recruiter: true, university: false } };
  const organiser: GateState = { ...done, role: "recruiter", username: null, portals: DEFAULT_PORTALS };
  it("sends recruiters to /recruit when recruiting is open and organisers to /org/events when closed", () => {
    expect(homeFor(recruiter)).toBe("/recruit");
    expect(decideRoute(at("/signin", { state: recruiter }))).toEqual({ type: "redirect", to: "/recruit" });
    expect(homeFor(organiser)).toBe("/org/events");
    expect(decideRoute(at("/signin", { state: organiser }))).toEqual({ type: "redirect", to: "/org/events" });
  });
  it("keeps recruiters and organisers out of the student areas", () => {
    expect(decideRoute(at("/feed", { state: recruiter }))).toEqual({ type: "redirect", to: "/recruit" });
    expect(decideRoute(at("/leaderboard", { state: recruiter }))).toEqual({ type: "redirect", to: "/recruit" });
    expect(decideRoute(at("/explore", { state: recruiter }))).toEqual({ type: "redirect", to: "/recruit" });
    expect(decideRoute(at("/feed", { state: organiser }))).toEqual({ type: "redirect", to: "/org/events" });
  });
  it("lets recruiters and organisers use their workspace, events, chat, notifications and settings", () => {
    for (const path of ["/recruit/search", "/org/join", "/org/events", "/companies/acme", "/events/123", "/chat", "/notifications", "/settings/security"]) {
      expect(decideRoute(at(path, { state: recruiter, aal: "aal2" }))).toEqual({ type: "next" });
    }
    for (const path of ["/org/join", "/org/events", "/org/settings", "/companies/acme", "/events/123", "/chat", "/notifications", "/settings/security"]) {
      expect(decideRoute(at(path, { state: organiser, aal: "aal2" }))).toEqual({ type: "next" });
    }
  });
  it("requires two-factor for the recruiter portal", () => {
    expect(decideRoute(at("/recruit", { state: recruiter, aal: "aal1" }))).toEqual({ type: "redirect", to: "/settings/security?required=1" });
    expect(decideRoute(at("/org/join", { state: recruiter, aal: "aal1" }))).toEqual({ type: "redirect", to: "/settings/security?required=1" });
  });
  it("keeps students out of the recruiter portal", () => {
    expect(decideRoute(at("/recruit/search", { state: done, aal: "aal2" }))).toEqual({ type: "redirect", to: "/feed" });
  });
});

describe("the marketing site (PRD 5.1)", () => {
  it("is public, signed in or not", () => {
    for (const p of ["/", "/recruiters", "/universities", "/about", "/pricing", "/request-university", "/request-university/confirm", "/join", "/terms", "/privacy", "/robots.txt", "/sitemap.xml", "/opengraph-image-pwu6ef", "/pricing/opengraph-image", "/demo"]) {
      expect(isPublicPath(p)).toBe(true);
    }
  });
  it("doesn't open app routes that merely share a prefix", () => {
    for (const p of ["/uni", "/universitiesx", "/feed", "/pricing-admin", "/faculty"]) expect(isPublicPath(p)).toBe(false);
  });
});

describe("closed portals (phase 14, decisions 2026-11-02)", () => {
  const student: GateState = { ...done, portals: DEFAULT_PORTALS };
  const open = { recruiter: true, university: true };

  it("404s every recruiter and university route while their portals are off (organiser /org and /companies stay open)", () => {
    for (const p of ["/recruit", "/recruit/search", "/uni", "/uni/people", "/fairs/f1", "/fairs/invite", "/openings/jobs", "/openings/jobs/j1", "/openings/applications/a1", "/openings/contact-requests/c1", "/openings/job-fairs"]) {
      expect(decideRoute(at(p, { state: student, aal: "aal2" }))).toEqual({ type: "not-found" });
    }
    expect(isPublicPath("/host")).toBe(true);
  });
  it("404s them for signed-out visitors too, from the flag the proxy reads", () => {
    expect(decideRoute(at("/recruit", { signedIn: false, state: null, portals: DEFAULT_PORTALS }))).toEqual({ type: "not-found" });
    expect(decideRoute(at("/uni", { signedIn: false, state: null, portals: DEFAULT_PORTALS }))).toEqual({ type: "not-found" });
  });
  it("sends closed-portal sign-up and claim routes to Talk to us", () => {
    expect(decideRoute(at("/signup/recruiter", { signedIn: false, state: null, portals: DEFAULT_PORTALS }))).toEqual({ type: "redirect", to: "/recruiters#talk" });
    expect(decideRoute(at("/uni/claim", { state: student }))).toEqual({ type: "redirect", to: "/universities#talk" });
    expect(decideRoute(at("/uni/join", { signedIn: false, state: null, portals: DEFAULT_PORTALS }))).toEqual({ type: "redirect", to: "/universities#talk" });
  });
  it("signs out an account whose own portal is closed (university_admin; organiser/recruiter stays open for hosting)", () => {
    expect(decideRoute(at("/chat", { state: { ...done, role: "university_admin", portals: DEFAULT_PORTALS }, aal: "aal2" }))).toEqual({
      type: "sign-out",
      to: "/signin?error=portal_closed",
    });
  });
  it("leaves student routes alone", () => {
    for (const p of ["/feed", "/events", "/u/nutech", "/competitions/c1", "/openings", "/openings/venture-roles", "/universities-x"]) {
      expect(closedPortalDecision(p, DEFAULT_PORTALS)).toBeNull();
    }
    expect(isPortalPath("/feed")).toBe(false);
    expect(isPortalPath("/recruit")).toBe(true);
  });
  it("restores everything when the flag is switched back on", () => {
    expect(decideRoute(at("/recruit/search", { state: { ...done, role: "recruiter", portals: open }, aal: "aal2" }))).toEqual({ type: "next" });
    expect(decideRoute(at("/uni/claim", { state: { ...done, role: "university_admin", portals: open }, aal: "aal2" }))).toEqual({ type: "next" });
    expect(decideRoute(at("/signup/recruiter", { signedIn: false, state: null, portals: open }))).toEqual({ type: "next" });
  });
  it("lists /features with the marketing pages", () => {
    expect(isPublicPath("/features")).toBe(true);
  });
});

describe("public event pages and guests' tickets (/events/<uuid>, part 3.2)", () => {
  const id = "019a0000-0000-7000-8000-000000000002";

  it("lets signed-out visitors open the event, its card, and a guest's ticket and calendar", () => {
    for (const p of [`/events/${id}`, `/events/${id}/guest`, `/events/${id}/guest/calendar`, `/events/${id}/opengraph-image`, `/events/${id}/opengraph-image-9f8e7d`]) {
      expect(isPublicEventPath(p)).toBe(true);
      expect(decideRoute(at(p, { signedIn: false, state: null }))).toEqual({ type: "next" });
    }
  });

  it("keeps managing, check-in, tickets and new events behind sign-in", () => {
    for (const p of ["/events", "/events/new", `/events/${id}/manage`, `/events/${id}/check-in`, `/events/${id}/ticket`, `/events/${id}/attend`, "/events/not-a-uuid", `/events/${id}/guest/x`]) {
      expect(isPublicEventPath(p)).toBe(false);
      expect(decideRoute(at(p, { signedIn: false, state: null }))).toEqual({ type: "redirect", to: `/signin?next=${encodeURIComponent(p)}` });
    }
  });
});

describe("shareable post previews (/post/<uuid>)", () => {
  const id = "019a0000-0000-7000-8000-000000000001";

  it("allows signed-out visitors only on canonical /post/<uuid> paths", () => {
    expect(isPublicPostPath(`/post/${id}`)).toBe(true);
    expect(isPublicPostPath(`/post/${id.toUpperCase()}`)).toBe(true);
    expect(decideRoute(at(`/post/${id}`, { signedIn: false, state: null }))).toEqual({ type: "next" });
    expect(decideRoute(at(`/post/${id}?utm=share`, { signedIn: false, state: null }))).toEqual({ type: "next" });
  });

  it("refuses non-UUID and sub-paths under /post when signed out", () => {
    expect(isPublicPostPath(`/post/${id}/photo/1`)).toBe(true);
    expect(isPublicPostPath(`/post/${id}/photo/4`)).toBe(true);
    expect(isPublicPostPath(`/post/${id}/opengraph-image`)).toBe(true);
    expect(isPublicPostPath(`/post/${id}/opengraph-image-1a2b3c`)).toBe(true);
    expect(decideRoute(at(`/post/${id}/photo/2`, { signedIn: false, state: null }))).toEqual({ type: "next" });
    for (const p of ["/post", "/post/not-a-uuid", `/post/${id}/edit`, `/post/${id}-extra`, "/posts", `/post/${id}/photo/5`, `/post/${id}/photo/0`, `/post/${id}/photo/1/x`, `/post/${id}/opengraph-image/x`]) {
      expect(isPublicPostPath(p)).toBe(false);
      expect(decideRoute(at(p, { signedIn: false, state: null }))).toEqual({
        type: "redirect",
        to: `/signin?next=${encodeURIComponent(p)}`,
      });
    }
  });

  it("still applies signed-in gates on /post/<uuid>", () => {
    expect(decideRoute(at(`/post/${id}`))).toEqual({ type: "next" });
    expect(decideRoute(at(`/post/${id}`, { hasVerifiedFactor: true, aal: "aal1" }))).toEqual({
      type: "redirect",
      to: `/signin/mfa?next=${encodeURIComponent(`/post/${id}`)}`,
    });
    expect(decideRoute(at(`/post/${id}`, { state: { ...done, agreement_accepted: false } }))).toEqual({
      type: "redirect",
      to: `/agreement?next=${encodeURIComponent(`/post/${id}`)}`,
    });
    expect(decideRoute(at(`/post/${id}`, { state: { ...done, onboarding_complete: false, onboarding_step: 2 } }))).toEqual({
      type: "redirect",
      to: "/onboarding/profile",
    });
    expect(decideRoute(at(`/post/${id}`, { state: { ...done, status: "deleting" } }))).toEqual({
      type: "redirect",
      to: "/settings/account/delete",
    });
  });
});
