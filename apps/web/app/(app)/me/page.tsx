import { CaretRight } from "@phosphor-icons/react/dist/ssr";
import type { Metadata, Route } from "next";
import Link from "next/link";
import { redirect } from "next/navigation";
import { SignOutButton } from "@/components/auth/sign-out-button";
import { Avatar, StatTile, TierBadge, tierLabel } from "@/components/ui";
import { getCurrentUser } from "@/lib/auth/current-user";
import { getMyScore } from "@/lib/data/ranking";
import { meHubLinks } from "@/lib/nav";
import { points } from "@/lib/ranking/labels";

export const metadata: Metadata = { title: "Me" };

/**
 * /me (PRD 5.25, phase 14, UX-123): the Me area's home, and on a phone the menu for everything
 * that isn't a tab. Tiles come from the shared nav config (`meHubLinks` in `lib/nav.ts`) so
 * Record, Paths, Tickets, Privacy and Feedback stay in sync with the sidebar.
 */
export default async function MePage() {
  const user = await getCurrentUser();
  if (!user) redirect("/signin?next=/me");
  const score = await getMyScore().catch(() => null);
  const links = meHubLinks(user.username);
  return (
    <main className="mx-auto flex w-full max-w-3xl flex-col gap-6 px-[var(--page-gutter)] py-8">
      <section aria-labelledby="me-name" className="neu-card flex flex-col gap-5 p-5 sm:p-6">
        <div className="flex items-center gap-4">
          <Avatar name={user.fullName} src={user.avatarUrl} size="xl" tier={score?.tier ?? null} />
          <div className="flex min-w-0 flex-col gap-1.5">
            <h1 id="me-name" className="text-h1 break-words">
              {user.fullName}
            </h1>
            <p className="text-body-sm text-text-secondary">{[user.username ? `@${user.username}` : null, user.universityName].filter(Boolean).join(" · ")}</p>
            {score?.tier ? <TierBadge tier={score.tier} size="md" className="self-start" /> : null}
          </div>
        </div>
        {score?.scored ? (
          <div className="grid grid-cols-2 gap-4">
            <StatTile
              label="Score"
              value={points(score.total)}
              hint={
                score.heldTotal !== null
                  ? `under review · ${points(score.heldTotal)} pending`
                  : score.updatedLabel
                    ? `updated ${score.updatedLabel}`
                    : undefined
              }
            />
            <StatTile label="Next tier" value={score.next.tier ? tierLabel[score.next.tier] : "Top"} hint={score.next.tier ? `${score.next.needs.length} to go` : "nothing left to climb"} />
          </div>
        ) : null}
      </section>
      <ul className="neu-list grid gap-3 sm:grid-cols-2">
        {links.map(({ href, title, description, icon: Icon }) => (
          <li key={href}>
            <Link href={href as Route} className="neu-tile flex h-full items-center gap-4 px-5 py-4 transition-shadow duration-[140ms] ease-out active:shadow-[var(--pressed)]">
              <span aria-hidden className="neu-well-s inline-flex size-[44px] shrink-0 items-center justify-center rounded-full text-[var(--signal-ink)]">
                <Icon weight="bold" className="size-5" />
              </span>
              <span className="min-w-0 flex-1">
                <span className="block text-h4">{title}</span>
                <span className="block text-body-sm text-text-secondary">{description}</span>
              </span>
              <CaretRight aria-hidden weight="bold" className="size-4 shrink-0 text-text-secondary" />
            </Link>
          </li>
        ))}
      </ul>
      <div className="md:hidden">
        <SignOutButton variant="secondary" className="w-full" />
      </div>
    </main>
  );
}
