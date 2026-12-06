import { faq, forOrgs, hero, story, tiers, trustGap } from "@/content/marketing";
import type { Portals } from "@/lib/auth/gate";

export type PortalFlags = Pick<Portals, "recruiter" | "university">;

const PORTALS_OFF: PortalFlags = { recruiter: false, university: false };

/**
 * Student-facing copy gated by `portals.enabled` (UX-046).
 * When the recruiter or university portal is off, student pages avoid promising
 * features from that portal and lead with campus projects, peer/faculty proof and
 * verifiable CVs.
 */
export function landingCopy(portals: PortalFlags = PORTALS_OFF) {
  const recruiter = portals.recruiter;
  const university = portals.university;

  return {
    heroSubline: recruiter
      ? hero.subline
      : "Build with classmates, prove your skills with real work, and carry a signed CV anyone can verify. No more rejected CVs.",
    trustGapClosing: recruiter
      ? trustGap.closing
      : "Skilient shows the work behind every skill, so anyone reading your CV can check it instead of taking it on trust.",
    climbBody: recruiter
      ? story.climb.body
      : "Rank, tiers and leaderboards never use payment. Ayesha is at Flare, with three tiers still ahead of her.",
    tiersLadder: tiers.ladder.map((tier) =>
      tier.id === "shine" && !recruiter
        ? { ...tier, meaning: "Consistent output across multiple projects" }
        : tier,
    ),
    signedBody: recruiter
      ? story.signed.body
      : "Every Skilient CV is signed. Anyone enters its code at skilient.com/verify and sees exactly what was verified, and when. It refreshes on the 1st of each month as she proves more.",
    forOrgsRows: forOrgs.rows.map((row) => {
      if (row.label === "Recruiters" && !recruiter) {
        return {
          ...row,
          text: "Recruiter accounts aren't open yet. Tell us what you hire for and we'll bring you in first.",
        };
      }
      if (row.label === "Universities" && !university) {
        return {
          ...row,
          text: "University portals aren't open yet. Talk to us about dashboards, fairs, hackathons and sponsored Pro.",
        };
      }
      return row;
    }),
    faqItems: faq.items.map((item) => {
      if (item.q === "Who can join?" && (recruiter || university)) {
        const closed = [!recruiter ? "Recruiters" : null, !university ? "university staff" : null].filter(Boolean);
        return {
          ...item,
          a: closed.length
            ? `Students, faculty${recruiter ? ", verified recruiters" : ""}${university ? " and authorised university staff" : ""} can join Skilient. ${closed.join(" and ")} can't sign up yet.`
            : "Students and faculty with a university email, verified recruiters with a company email, and authorised university staff.",
        };
      }
      if (item.q === "Can recruiters find me on Skilient?" && recruiter) {
        return {
          ...item,
          a: "Only if you turn recruiter visibility on in Settings. Verified recruiters can then find you by verified skills and send a contact request that you can accept or decline.",
        };
      }
      return item;
    }),
  };
}

/** Welcome screen description on `/onboarding/done` (UX-046). */
export function welcomeDescription(recruiterPortal = false): string {
  return recruiterPortal
    ? "This is where students prove what they can do. You build real projects with classmates, get your work verified, and get a CV that recruiters trust. Join the network made for your campus."
    : "This is where students prove what they can do. You build real projects with classmates, get your work verified, and carry a signed CV anyone can verify. Join the network made for your campus.";
}

/**
 * Plain-language note shown above the legal User Agreement while the recruiter or
 * university portal is off (UX-046). Keeps the published legal text intact while
 * telling students clearly which sections do not apply yet.
 */
export function agreementPortalNotice(portals: PortalFlags = PORTALS_OFF): string | null {
  if (!portals.recruiter && !portals.university) {
    return "Right now Skilient is open to students and faculty only. Sections below about recruiter accounts, recruiter visibility and university portals do not apply while those portals are off.";
  }
  if (!portals.recruiter) {
    return "Recruiter accounts aren't open on Skilient right now. Sections below about recruiter accounts and recruiter visibility do not apply while that portal is off.";
  }
  if (!portals.university) {
    return "University portals aren't open on Skilient right now. Sections below about university accounts and student records do not apply while that portal is off.";
  }
  return null;
}

/** Student billing page subtitle (UX-046). */
export function billingSubtitle(recruiterPortal = false): string {
  return recruiterPortal
    ? "Proof stays free for everyone: verification, levels, ranking and being found. Student Pro adds polish and convenience."
    : "Proof stays free for everyone: verification, levels, ranking and your signed CV. Student Pro adds polish and convenience.";
}

/** Whether a Student Pro entitlement key applies under the current portal flags. */
export function isStudentProKeyVisible(key: string, portals: PortalFlags = PORTALS_OFF): boolean {
  if (key === "cv.viewer_names") return portals.recruiter;
  if (key === "privacy.record_viewers") return portals.university;
  return true;
}

export function visibleStudentProKeys(keys: readonly string[], portals: PortalFlags = PORTALS_OFF): string[] {
  return keys.filter((key) => isStudentProKeyVisible(key, portals));
}
