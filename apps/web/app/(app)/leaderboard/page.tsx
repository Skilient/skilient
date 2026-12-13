import type { Metadata, Route } from "next";
import Link from "next/link";
import { LeaderboardInteractiveBoard } from "@/components/ranking/leaderboard-modal";
import { LeaderboardPlace, MIN_RANKED_FOR_BOARD } from "@/components/ranking/leaderboard-place";
import { Button, EmptyState } from "@/components/ui";
import { controlBase } from "@/components/ui/field";
import { getCurrentUser } from "@/lib/auth/current-user";
import { cn } from "@/lib/cn";
import { BOARD_PAGE, getLeaderboard, getLeaderboardFilters, getLeaderboardMe, type BoardFilters } from "@/lib/data/ranking";
import { SCOPE_LABELS, type Scope } from "@/lib/ranking/labels";

export const metadata: Metadata = { title: "Leaderboard" };

function parse(sp: Record<string, string | string[] | undefined>): BoardFilters {
  const one = (k: string) => (typeof sp[k] === "string" ? (sp[k] as string) : null);
  const scope: Scope = one("scope") === "global" ? "global" : "university";
  const batch = Number(one("batch"));
  const after = Number(one("after"));
  return {
    scope,
    department: scope === "university" ? one("department")?.slice(0, 80) || null : null,
    batch: scope === "university" && Number.isInteger(batch) && batch > 1980 && batch < 2100 ? batch : null,
    after: Number.isInteger(after) && after > 0 ? after : 0,
  };
}

function href(f: BoardFilters, patch: Partial<BoardFilters>): Route {
  const n = { ...f, ...patch };
  const q = new URLSearchParams();
  if (n.scope === "global") q.set("scope", "global");
  if (n.scope === "university" && n.department) q.set("department", n.department);
  if (n.scope === "university" && n.batch) q.set("batch", String(n.batch));
  if (n.after) q.set("after", String(n.after));
  const s = q.toString();
  return (s ? `/leaderboard?${s}` : "/leaderboard") as Route;
}

/**
 * /leaderboard (PRD 5.17, screen spec "Leaderboard"): university by default, with department and
 * batch filters, or global. Rank, tier and weekly change only; ties share a rank. The board
 * comes from the nightly run, so it doesn't reorder between visits.
 */
export default async function LeaderboardPage({ searchParams }: PageProps<"/leaderboard">) {
  const f = parse(await searchParams);
  const [rows, me, filters, user] = await Promise.all([getLeaderboard(f), getLeaderboardMe(f), getLeaderboardFilters(), getCurrentUser()]);
  const last = rows.at(-1);
  const smallBoard = me.size < MIN_RANKED_FOR_BOARD;
  const hasFilters = Boolean(f.department || f.batch);
  return (
    <main className="mx-auto flex w-full max-w-[760px] min-w-0 flex-col gap-5 px-[var(--page-gutter)] py-8">
      <div>
        <h1 className="font-display text-h1">Leaderboard</h1>
        <p className="mt-1 text-body text-text-secondary">
          Ranked by verified work and recent activity, updated every night. Points stay private: only you see yours, on{" "}
          <Link href="/me/score" className="underline underline-offset-4">
            your score
          </Link>
          .
        </p>
      </div>

      <LeaderboardPlace me={me} scope={f.scope} universityName={user?.universityName ?? null} hasFilters={hasFilters} />

      <nav aria-label="Leaderboard scope" className="max-w-full">
        <ul className="flex flex-wrap gap-2">
          {(Object.keys(SCOPE_LABELS) as Scope[]).map((s) => (
            <li key={s}>
              <Link
                href={href({ scope: s, department: null, batch: null, after: 0 }, {})}
                aria-current={f.scope === s ? "page" : undefined}
                className={cn(
                  "inline-flex min-h-10 items-center rounded-full px-4 py-1.5 text-body-sm font-semibold whitespace-nowrap transition-all duration-150",
                  f.scope === s ? "glass-pill-selected" : "glass-pill-unselected",
                )}
              >
                {SCOPE_LABELS[s]}
              </Link>
            </li>
          ))}
        </ul>
      </nav>

      {f.scope === "university" ? (
        <form
          method="get"
          action="/leaderboard"
          className="glass-panel flex flex-wrap items-end gap-3 p-4"
          aria-label="Filter the university board"
        >
          <div className="flex min-w-0 flex-1 basis-44 flex-col gap-1">
            <label htmlFor="lb-department" className="text-body-sm font-semibold">
              Department
            </label>
            <select id="lb-department" name="department" defaultValue={f.department ?? ""} className={cn(controlBase, "min-h-10 py-1.5")}>
              <option value="">All departments</option>
              {filters.departments.map((d) => (
                <option key={d} value={d}>
                  {d}
                </option>
              ))}
            </select>
          </div>
          <div className="flex min-w-0 basis-32 flex-col gap-1">
            <label htmlFor="lb-batch" className="text-body-sm font-semibold">
              Batch
            </label>
            <select id="lb-batch" name="batch" defaultValue={f.batch ? String(f.batch) : ""} className={cn(controlBase, "min-h-10 py-1.5")}>
              <option value="">All batches</option>
              {filters.batches.map((b) => (
                <option key={b} value={b}>
                  {b}
                </option>
              ))}
            </select>
          </div>
          <Button type="submit" variant="secondary">
            Apply
          </Button>
          {f.department || f.batch ? (
            <Link href={href(f, { department: null, batch: null, after: 0 })} className="self-center text-body-sm underline underline-offset-4">
              Clear filters
            </Link>
          ) : null}
        </form>
      ) : null}

      {smallBoard ? null : rows.length ? (
        <LeaderboardInteractiveBoard
          rows={rows}
          me={me}
          scopeLabel={SCOPE_LABELS[f.scope]}
          universityName={user?.universityName ?? null}
          caption={`${SCOPE_LABELS[f.scope]} leaderboard${f.department ? `, ${f.department}` : ""}${f.batch ? `, batch ${f.batch}` : ""}`}
        />
      ) : (
        <EmptyState
          title={f.after ? "That's everyone" : "No one on this board yet"}
          description={
            f.after
              ? "You've reached the end of the board."
              : "Students appear once a teammate confirms one of their contributions and the nightly run has scored them."
          }
        />
      )}
      {smallBoard ? null : (
        <div className="flex flex-wrap justify-between gap-3">
          {f.after ? (
            <Link href={href(f, { after: Math.max(0, f.after - BOARD_PAGE) })} className="text-body-sm font-semibold underline underline-offset-4">
              Previous {BOARD_PAGE}
            </Link>
          ) : (
            <span />
          )}
          {rows.length === BOARD_PAGE && last ? (
            <Link href={href(f, { after: last.position })} className="text-body-sm font-semibold underline underline-offset-4">
              Next {BOARD_PAGE}
            </Link>
          ) : null}
        </div>
      )}
    </main>
  );
}
