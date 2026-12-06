import { CaretRight } from "@phosphor-icons/react/dist/ssr";
import type { Route } from "next";
import Link from "next/link";
import { ActionButton } from "@/components/societies/action-button";
import { Badge, Button, buttonClass } from "@/components/ui";
import { followPath } from "@/lib/actions/growth";
import { cn } from "@/lib/cn";
import type { PathCard } from "@/lib/data/growth";
import { Pictogram } from "./pictogram";

/**
 * The role cards on /me/paths: pictogram, source ("Based on 48 seniors' records" or Starter path),
 * progress, an explicit Open link and follow. The open card sits pressed in (neu-well, the app's
 * "selected" depth) with a "Viewing" label, never a focus-ring outline (UX-133). At the follow limit
 * the Follow button stays, disabled, with the reason beside it (UX-131).
 */
export function PathCards({ roles, current, maxFollows }: { roles: PathCard[]; current: string | null; maxFollows: number }) {
  const following = roles.filter((r) => r.following).length;
  const atLimit = following >= maxFollows;
  return (
    <ul className="grid gap-3 sm:grid-cols-2 lg:grid-cols-4" data-testid="path-cards">
      {roles.map((r) => {
        const selected = r.role === current;
        const hintId = `follow-limit-${r.role}`;
        return (
          <li
            key={r.role}
            className={cn("flex flex-col gap-3 p-4", selected ? "neu-well border border-[var(--signal-tint)]" : "neu-card")}
            data-testid="path-card"
            data-role={r.role}
            data-selected={selected ? "" : undefined}
          >
            <div className="flex items-start gap-3">
              <span className="neu-icon-btn size-11 shrink-0 text-text-primary">
                <Pictogram name={r.pictogram} className="size-6" />
              </span>
              <div className="min-w-0">
                <h3 className="text-h4">{r.name}</h3>
                <p className="text-caption text-text-secondary">{r.source === "data" ? `Based on ${r.seniors} seniors' records` : "Starter path"}</p>
              </div>
            </div>
            <p className="neu-mono text-text-secondary">
              {r.proved} of {r.total} proved{r.nextName ? ` · next: ${r.nextName}` : ""}
            </p>
            <div className="mt-auto flex flex-wrap items-center gap-2">
              {selected ? (
                <span className="inline-flex min-h-8 items-center text-body-sm font-semibold text-signal-ink" aria-current="page" data-testid={`viewing-${r.role}`}>
                  Viewing
                </span>
              ) : (
                <Link
                  href={`/me/paths?role=${r.role}` as Route}
                  className={buttonClass("secondary", "sm", "gap-1")}
                  aria-label={`Open the ${r.name} path`}
                  data-testid={`open-${r.role}`}
                >
                  Open
                  <CaretRight aria-hidden weight="bold" className="size-3.5" />
                </Link>
              )}
              {r.following ? <Badge tone="verified">Following</Badge> : null}
              {r.following ? (
                <ActionButton
                  action={followPath}
                  args={{ role: r.role, follow: false }}
                  variant="ghost"
                  testId={`unfollow-${r.role}`}
                  undo={{
                    toastTitle: `Unfollowed ${r.name}`,
                    action: followPath,
                    args: { role: r.role, follow: true },
                  }}
                >
                  Unfollow
                </ActionButton>
              ) : atLimit ? (
                <>
                  <Button variant="secondary" size="sm" disabled aria-describedby={hintId} data-testid={`follow-${r.role}`}>
                    Follow
                  </Button>
                  <span id={hintId} className="text-caption text-text-secondary">
                    Unfollow one first ({maxFollows} max)
                  </span>
                </>
              ) : (
                <ActionButton action={followPath} args={{ role: r.role, follow: true }} testId={`follow-${r.role}`}>
                  Follow
                </ActionButton>
              )}
            </div>
          </li>
        );
      })}
    </ul>
  );
}
