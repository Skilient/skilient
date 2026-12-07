import { Rocket } from "@phosphor-icons/react/dist/ssr";
import type { Route } from "next";
import Link from "next/link";
import { VentureStatusBadge } from "@/components/ventures/status-badge";
import { Button, EmptyState } from "@/components/ui";
import { getProfile } from "@/lib/data/profiles";
import { getContributionSummary, getFormerVentures, getProfileVentures } from "@/lib/data/ventures";
import { TEAM_ROLE_LABELS, TYPE_LABELS } from "@/lib/ventures/labels";

function contributionText({ entries, verified }: { entries: number; verified: number }): string {
  return `${entries} ${entries === 1 ? "contribution" : "contributions"}, ${verified} peer-verified`;
}

/**
 * Ventures tab (PRD 5.28): the ventures this student is on, with their role and a contribution
 * summary (PRD 5.14), then ones they left where their work was peer-verified. Only ventures
 * the viewer may see.
 */
export default async function ProfileVenturesPage({ params, searchParams }: PageProps<"/profile/[username]/ventures">) {
  const { username } = await params;
  const sp = await searchParams;
  const showAbandoned = sp.abandoned === "1";
  const lookup = await getProfile(username);
  if (lookup.kind !== "full") return null;
  const p = lookup.profile;
  const [ventures, summary] = await Promise.all([getProfileVentures(p.userId), getContributionSummary(p.userId)]);
  const former = await getFormerVentures(
    p.userId,
    ventures.map((v) => v.id),
    summary,
  );

  const allRows = [
    ...ventures.map((v) => ({
      id: v.id,
      title: v.title,
      status: v.status,
      detail: `${TYPE_LABELS[v.type].one} · ${v.isOwner ? "Owner" : TEAM_ROLE_LABELS[v.teamRole]}${summary.get(v.id) ? ` · ${contributionText(summary.get(v.id)!)}` : ""}`,
    })),
    // Left the team, but their confirmed work stays on their record (decisions.md).
    ...former.map((v) => ({
      id: v.id,
      title: v.title,
      status: v.status,
      detail: `${TYPE_LABELS[v.type].one} · Former member · ${v.verified} peer-verified ${v.verified === 1 ? "contribution" : "contributions"}`,
    })),
  ];

  // UX-072: Hide abandoned ventures by default; reveal only when explicitly filtered.
  const abandonedCount = allRows.filter((v) => v.status === "abandoned").length;
  const rows = showAbandoned ? allRows : allRows.filter((v) => v.status !== "abandoned");
  const baseHref = `/profile/${encodeURIComponent(username)}/ventures` as Route;
  const toggleHref = (showAbandoned ? baseHref : `${baseHref}?abandoned=1`) as Route;

  if (!rows.length) {
    if (abandonedCount > 0 && !showAbandoned) {
      return (
        <EmptyState
          icon={<Rocket aria-hidden className="size-8" />}
          title="No active or completed ventures"
          description={`${abandonedCount} abandoned ${abandonedCount === 1 ? "venture is" : "ventures are"} hidden by default.`}
          action={
            <Button asChild variant="secondary">
              <Link href={toggleHref}>Show abandoned ({abandonedCount})</Link>
            </Button>
          }
        />
      );
    }
    return (
      <EmptyState
        icon={<Rocket aria-hidden className="size-8" />}
        title="No ventures yet"
        description={
          p.isOwner
            ? "Projects you build with others show here with your role. Finished ventures count most toward your rank."
            : `Ventures ${p.fullName} builds with others will show here.`
        }
        action={
          p.isOwner ? (
            <Button asChild variant="secondary">
              <Link href="/ventures">Find a venture</Link>
            </Button>
          ) : undefined
        }
      />
    );
  }

  return (
    <div className="flex flex-col gap-3">
      <ul className="flex flex-col divide-y divide-border-default rounded-lg border border-border-default">
        {rows.map((v) => (
          <li key={v.id} className="flex flex-wrap items-center justify-between gap-3 p-4">
            <div className="min-w-0">
              <Link href={`/ventures/${v.id}` as Route} className="text-body font-semibold underline-offset-4 hover:underline">
                {v.title}
              </Link>
              <p className="text-body-sm text-text-secondary">{v.detail}</p>
            </div>
            <VentureStatusBadge status={v.status} />
          </li>
        ))}
      </ul>
      {abandonedCount > 0 ? (
        <div className="self-start">
          <Link href={toggleHref} className="text-body-sm text-text-secondary underline underline-offset-4 hover:text-text-primary">
            {showAbandoned ? "Hide abandoned" : `Show abandoned (${abandonedCount})`}
          </Link>
        </div>
      ) : null}
    </div>
  );
}
