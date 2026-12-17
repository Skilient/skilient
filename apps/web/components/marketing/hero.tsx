import type { Route } from "next";
import Link from "next/link";
import { emailField, hero } from "@/content/marketing";
import { landingCopy } from "@/lib/portals/copy";
import { Orbit, type OrbitItem } from "./story/orbit";
import { UniEmailField, type InitialEmailState } from "./uni-email-field";

/** The headline with its italic turn (app/(marketing)/CLAUDE.md: serif for belief, one italic turn). */
function Headline() {
  const { headline, headlineTurn } = hero;
  const at = headline.endsWith(headlineTurn) ? headline.length - headlineTurn.length : -1;
  if (at < 0) return <>{headline}</>;
  return (
    <>
      {headline.slice(0, at)}
      <em>{headlineTurn}</em>
    </>
  );
}

/**
 * The proof objects in orbit: where each sits (percent of the orbit box), how wide it is, how
 * near it is (depth drives the pointer parallax) and its tilt. Front objects are larger.
 */
const ORBIT: OrbitItem[] = [
  { name: "rosette", x: 4, y: 6, w: 27, d: 0.35, r: 9 },
  { name: "medallion-flare", x: 58, y: 2, w: 33, d: 0.6, r: -7 },
  { name: "seal", x: 16, y: 34, w: 46, d: 1, r: -5, eager: true },
  { name: "commit", x: 66, y: 42, w: 30, d: 0.7, r: 11 },
  { name: "envelope", x: 38, y: 72, w: 37, d: 0.5, r: -9 },
];

/**
 * Landing section 1 (PRD 5.1): headline, subline and the university email field, with the proof
 * objects of a verified record in orbit beside them. On scroll the orbit gathers toward the
 * story; each object comes back in its own chapter. The field and Join fit 1280×720 and 390×844.
 */
export function Hero({
  home,
  siteKey,
  defaultEmail,
  initialState,
  recruiterPortal = false,
}: {
  home: string | null;
  siteKey: string | null;
  defaultEmail: string;
  initialState: InitialEmailState;
  recruiterPortal?: boolean;
}) {
  const copy = landingCopy({ recruiter: recruiterPortal, university: false });
  return (
    <section aria-labelledby="hero-title" className="hero hero-home relative">
      <div className="relative mx-auto grid max-w-page gap-6 px-[var(--page-gutter)] pt-6 pb-4 sm:pt-10 lg:grid-cols-12 lg:gap-6 lg:pt-10 lg:pb-6">
        <div aria-hidden className="hero-weave-backdrop" />
        <div
          id="join"
          className="hero-copy hero-join flex flex-col gap-4 p-5 sm:p-7 lg:col-span-8 lg:self-center lg:px-7 lg:py-7"
        >
          <h1 id="hero-title" className="text-hero text-text-primary">
            <Headline />
          </h1>
          <p className="max-w-[54ch] text-body-lg text-text-secondary">{copy.heroSubline}</p>
          <div className="mt-1 sm:mt-2">
            {home ? (
              <Link href={home as Route} className="neu-btn text-body-lg" data-testid="hero-open">
                {emailField.signedIn}
              </Link>
            ) : (
              <UniEmailField idPrefix="hero" siteKey={siteKey} defaultEmail={defaultEmail} initialState={initialState} />
            )}
          </div>
        </div>
        <div className="relative z-[1] lg:col-span-4">
          <Orbit id="orbit" items={ORBIT} alt={hero.orbitAlt} testId="hero-orbit" />
        </div>
      </div>
    </section>
  );
}
