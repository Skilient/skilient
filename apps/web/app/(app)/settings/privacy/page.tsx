import type { Metadata, Route } from "next";
import Link from "next/link";
import { redirect } from "next/navigation";
import type { ReactNode } from "react";
import { FirstVisitTip } from "@/components/learn/first-visit-tip";
import { LeaderboardToggle } from "@/components/ranking/leaderboard-toggle";
import { RecruiterPrefsForm } from "@/components/recruit/student-controls";
import { ConfirmAction } from "@/components/ventures/confirm-action";
import { unblockCompany } from "@/lib/features/privacy/actions";
import { unblockUser } from "@/lib/actions/friends";
import { getCurrentUser } from "@/lib/auth/current-user";
import { getBillingOverview } from "@/lib/data/billing";
import { readMyCvDoc } from "@/lib/data/cv";
import { getBlocks } from "@/lib/data/friends";
import { ageLabel } from "@/lib/format/time";
import { getMyRecordViewers } from "@/lib/data/uni";
import { ADMIN_ROLE_LABELS } from "@/lib/uni/constants";
import { getBlockedCompanies, getProfileViewers, getRecruiterPrefs } from "@/lib/features/privacy/data";
import { getPortals } from "@/lib/data/portals";
import { VISIBILITY } from "@/lib/profile/options";
import { people } from "@/lib/services/people";

export const metadata: Metadata = { title: "Privacy" };

function Section({ id, title, children }: { id: string; title: string; children: ReactNode }) {
  return (
    <section aria-labelledby={id} className="flex flex-col gap-2 rounded-lg border border-border-default bg-bg-surface">
      <h2 id={id} className="px-5 pt-4 text-h3">
        {title}
      </h2>
      {children}
    </section>
  );
}

const CV_VISIBILITY = { private: "Only you", link: "Anyone with one of your share links", recruiters: "Recruiters and anyone with a share link" } as const;

/**
 * The privacy centre (PRD 5.25, screen spec "Privacy centre"): everything that decides who
 * sees you, in one place. Controls that already have a home (profile, CV) show their current
 * value and link there instead of a second copy; the leaderboard switch and blocked people
 * are here. Viewer names are a Pro feature (cv.viewer_names) and university
 * viewers need a Growth or Campus plan (phase 9), so those show what they will be.
 */
export default async function PrivacyCentrePage() {
  const user = await getCurrentUser();
  if (!user) redirect("/signin?next=/settings/privacy");
  // Recruiter and university parts wait for their portals (phase 14); nothing of theirs is read meanwhile.
  const portals = await getPortals();
  const [mine, cvDoc, blocks, companies, viewers, prefs, recordViewers, billingOverview] = await Promise.all([
    (await people()).getMyProfile({}).catch(() => null),
    readMyCvDoc().catch(() => null),
    getBlocks(),
    portals.recruiter ? getBlockedCompanies() : [],
    portals.recruiter ? getProfileViewers() : null,
    portals.recruiter ? getRecruiterPrefs() : null,
    portals.university ? getMyRecordViewers().catch(() => ({ locked: true as const })) : null,
    user.role === "student" ? getBillingOverview("user").catch(() => null) : null,
  ]);
  const hasCvViewerNames =
    Boolean(billingOverview?.entitlements?.values?.["cv.viewer_names"]) || Boolean(billingOverview?.beta?.free_pro);
  const cv = cvDoc?.settings ?? null;
  const links = cvDoc?.links.length ?? 0;
  const views = cvDoc?.views.last_30_days ?? 0;
  const profile = mine ? { leaderboard_opt_out: mine.leaderboardOptOut, visibility: mine.visibility, recruiter_visible: mine.recruiterVisible, looking_for: mine.lookingFor } : null;
  const visibility = VISIBILITY.find((o) => o.value === profile?.visibility) ?? VISIBILITY[0];
  const looking = (profile?.looking_for ?? []) as string[];

  return (
    <main id="main-content" tabIndex={-1} className="mx-auto flex w-full max-w-2xl min-w-0 flex-col gap-6 px-[var(--page-gutter)] py-6 sm:py-8">
      <h1 className="font-display text-h1">Privacy</h1>

      <Section id="profile-h" title="Profile visibility">
        <p className="px-5 text-body-sm text-text-secondary" data-testid="profile-visibility">
          <strong className="text-text-primary">{visibility.label}.</strong> {visibility.description}
        </p>
        <p className="px-5 pb-4 text-body-sm">
          <Link href="/settings/profile" className="inline-flex min-h-7 items-center font-semibold underline underline-offset-4">
            Change who sees your profile
          </Link>
        </p>
      </Section>

      <FirstVisitTip id="privacy" />

      {portals.recruiter && prefs && viewers ? (
        <>
      <Section id="recruiter-h" title="Recruiter visibility">
        <p className="px-5 text-body-sm text-text-secondary" data-testid="recruiter-visibility">
          <strong className="text-text-primary">{profile?.recruiter_visible ? "On." : "Off."}</strong>{" "}
          {profile?.recruiter_visible
            ? "Recruiters can find you by verified skills and see your looking-for line."
            : "Recruiters can't find you in search. You can still apply to jobs."}
          {looking.length ? ` You're looking for: ${looking.join(", ")}.` : ""}
        </p>
        <p className="px-5 text-body-sm text-text-secondary">
          Turning it off removes you from every recruiter search within a day. Recruiters never see your gender, age, religion, ethnicity or photo, and you can hide from a single company below.
        </p>
        <p className="px-5 text-body-sm">
          <Link href="/settings/profile" className="inline-flex min-h-7 items-center font-semibold underline underline-offset-4">
            Change recruiter visibility and your looking-for line
          </Link>
        </p>
        <div className="px-5 pb-4">
          <RecruiterPrefsForm availability={prefs.availability} city={prefs.city ?? ""} remote={prefs.remote_ok} visible={prefs.recruiter_visible} />
        </div>
      </Section>

      <Section id="company-views-h" title="Which companies viewed my profile">
        <p className="px-5 text-body-sm text-text-secondary" data-testid="company-views">
          {viewers.companies_30d} {viewers.companies_30d === 1 ? "company" : "companies"} looked at your profile in the last 30 days ({viewers.views_30d} {viewers.views_30d === 1 ? "view" : "views"}).
          {viewers.names_visible ? "" : " Their names are a Pro feature."}
        </p>
        {viewers.companies && viewers.companies.length > 0 ? (
          <ul className="px-5 pb-4 text-body-sm">
            {viewers.companies.map((c) => (
              <li key={c.id}><Link href={`/companies/${c.slug}` as Route} className="inline-flex min-h-7 items-center font-semibold underline underline-offset-4">{c.name}</Link></li>
            ))}
          </ul>
        ) : (
          <p className="pb-4" />
        )}
      </Section>

      <Section id="company-blocks-h" title="Blocked companies">
        {companies.length ? (
          <ul className="divide-y divide-border-muted" data-testid="blocked-companies">
            {companies.map((c) => (
              <li key={c.id} className="flex items-center justify-between gap-3 px-5 py-3">
                <Link href={`/companies/${c.slug}` as Route} className="inline-flex min-h-7 min-w-0 items-center truncate text-body font-semibold underline-offset-4 hover:underline">{c.name}</Link>
                <ConfirmAction action={unblockCompany.bind(null, c.id)} label="Unblock" ariaLabel={`Unblock ${c.name}`} variant="secondary" />
              </li>
            ))}
          </ul>
        ) : (
          <p className="px-5 pb-4 text-body-sm text-text-secondary">You haven&apos;t blocked a company. Open a company page and choose Block to hide yourself from everyone who works there.</p>
        )}
      </Section>
        </>
      ) : null}

      <Section id="leaderboard-h" title="Leaderboards">
        <LeaderboardToggle initialOptOut={profile?.leaderboard_opt_out ?? false} />
      </Section>

      <Section id="cv-h" title="CV visibility and share links">
        <p className="px-5 text-body-sm text-text-secondary" data-testid="cv-visibility">
          <strong className="text-text-primary">{CV_VISIBILITY[cv?.visibility ?? "link"]}.</strong> {links ?? 0} active share{" "}
          {links === 1 ? "link" : "links"}.
        </p>
        <p className="px-5 pb-4 text-body-sm">
          <Link href="/me/cv" className="inline-flex min-h-7 items-center font-semibold underline underline-offset-4">
            Manage your CV settings and links
          </Link>
        </p>
      </Section>

      <Section id="viewers-h" title="Who viewed my CV">
        <p className="px-5 pb-4 text-body-sm text-text-secondary" data-testid="cv-views">
          {views ?? 0} {views === 1 ? "view" : "views"} in the last 30 days.{" "}
          {hasCvViewerNames
            ? "Student Pro is active — named viewer tracking is enabled for your account."
            : "Names of the people who viewed it are a Pro feature."}
        </p>
      </Section>

      {recordViewers ? (
      <Section id="record-h" title="Who at my university viewed my record">
        <p className="px-5 pb-2 text-body-sm text-text-secondary">
          Universities on a Growth or Campus licence can open individual student records (covered by the user agreement), and every
          view is logged. They never see your chats, private L0 skills, recruiter notes, which recruiters contacted you or who viewed your CV.
        </p>
        {recordViewers.locked ? (
          <p className="px-5 pb-4 text-body-sm text-text-secondary" data-testid="record-viewers-locked">
            Student Pro shows who at your university viewed your record, and when.
          </p>
        ) : (recordViewers.items ?? []).length === 0 ? (
          <p className="px-5 pb-4 text-body-sm text-text-secondary" data-testid="record-viewers">Nobody has viewed your record in the last 12 months.</p>
        ) : (
          <ul className="divide-y divide-border-muted" data-testid="record-viewers">
            {(recordViewers.items ?? []).map((v, i) => (
              <li key={i} className="flex justify-between gap-3 px-5 py-2 text-body-sm">
                <span><span className="font-semibold">{v.name}</span> · {ADMIN_ROLE_LABELS[v.role]}</span>
                <span className="text-text-secondary">{ageLabel(v.at)}</span>
              </li>
            ))}
          </ul>
        )}
      </Section>
      ) : null}

      <Section id="blocked-h" title="Blocked people">
        {blocks.length ? (
          <ul className="divide-y divide-border-muted" data-testid="blocked-list">
            {blocks.map((b) => (
              <li key={b.username} className="flex items-center justify-between gap-3 px-5 py-3">
                <Link href={`/profile/${b.username}` as Route} className="inline-flex min-h-7 min-w-0 items-center truncate text-body font-semibold underline-offset-4 hover:underline">
                  {b.fullName}
                </Link>
                <ConfirmAction action={unblockUser.bind(null, b.username)} label="Unblock" ariaLabel={`Unblock ${b.fullName}`} variant="secondary" />
              </li>
            ))}
          </ul>
        ) : (
          <p className="px-5 pb-4 text-body-sm text-text-secondary">You haven&apos;t blocked anyone. Blocking someone hides you from each other everywhere.</p>
        )}
      </Section>

      <Section id="appeals-h" title="Account standing and appeals">
        <p className="px-5 text-body-sm text-text-secondary">
          Review any moderation decisions or restrictions on your account, or submit an appeal.
        </p>
        <p className="px-5 pb-4 text-body-sm">
          <Link href="/appeals" className="inline-flex min-h-7 items-center font-semibold underline underline-offset-4" data-testid="privacy-appeals-link">
            Open Appeals
          </Link>
        </p>
      </Section>
    </main>
  );
}
