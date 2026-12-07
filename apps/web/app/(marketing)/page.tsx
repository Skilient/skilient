import type { Metadata, Route } from "next";
import { redirect } from "next/navigation";
import { Hero } from "@/components/marketing/hero";
import { LiveAt } from "@/components/marketing/live-at";
import { Faq } from "@/components/marketing/sections/faq";
import { ForOrgs } from "@/components/marketing/sections/for-orgs";
import { PricingTeaser } from "@/components/marketing/sections/pricing-teaser";
import { StoryChapters } from "@/components/marketing/story/chapters";
import { Climb } from "@/components/marketing/story/climb";
import { Finale } from "@/components/marketing/story/finale";
import { Prologue } from "@/components/marketing/story/prologue";
import { Rules } from "@/components/marketing/story/rules";
import { StorySignedFound } from "@/components/marketing/story/signed-found";
import { StoryRecord } from "@/components/marketing/story/the-record";
import type { InitialEmailState } from "@/components/marketing/uni-email-field";
import { getLandingStats, getViewer } from "@/lib/data/marketing";
import { getPortals } from "@/lib/data/portals";
import { landingCopy } from "@/lib/portals/copy";
import { turnstileSiteKey } from "@/lib/security/turnstile";

export async function generateMetadata(): Promise<Metadata> {
  const portals = await getPortals();
  return {
    title: { absolute: "Skilient: prove your skills with real work" },
    description: landingCopy(portals).heroSubline,
    alternates: { canonical: "/" },
  };
}

/**
 * The landing page (PRD 5.1, decisions 2026-10-31): one story told as you scroll. The hero's proof
 * objects, a prologue on the problem, Ayesha's eight chapters (the eighth, The Record, since phase 16) (the record pins and fills on large
 * screens), the rules, the invitation in the reader's voice, then a calm epilogue for
 * organisations, pricing and questions. `?email` and `?state` come back from /join when the field
 * was sent without JavaScript.
 */
export default async function LandingPage({ searchParams }: PageProps<"/">) {
  // UX-117: signed-in visitors opening `/` go straight to their current onboarding step or home (/feed).
  const viewer = await getViewer();
  if (viewer) redirect(viewer.home as Route);
  const [stats, portals, sp] = await Promise.all([getLandingStats(), getPortals(), searchParams]);
  const email = typeof sp.email === "string" ? sp.email.trim().slice(0, 254) : "";
  const state: InitialEmailState = sp.state === "personal" || sp.state === "invalid" ? sp.state : null;
  const home = null;
  const siteKey = turnstileSiteKey();
  return (
    <>
      <Hero home={home} siteKey={siteKey} defaultEmail={email} initialState={state} recruiterPortal={portals.recruiter} />
      <LiveAt stats={stats} />
      <Prologue recruiterPortal={portals.recruiter} />
      <StoryChapters />
      <Climb recruiterPortal={portals.recruiter} />
      <StorySignedFound recruiterPortal={portals.recruiter} />
      <StoryRecord />
      <Rules />
      <Finale home={home} siteKey={siteKey} />
      <ForOrgs portals={portals} />
      <PricingTeaser />
      <Faq portals={portals} />
    </>
  );
}
