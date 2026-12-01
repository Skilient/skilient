import { startCall, type JobHandler, type Logger, type Schedule } from "@skilient/platform";
import type postgres from "postgres";
import type { Outside } from "./api/util";
import type { Ports } from "./ports";
import { deliverWebhooks, purgeDeliveries } from "./store/api";
import { competitionsTick, freezeRepos } from "./store/competitions";
import { publish, type Tx } from "./store/db";
import { closeExpiredJobs, askOutcomes } from "./store/hiring";
import * as OP from "./store/openings";
import { checkOrgSpam, fileReleased } from "./store/orgs";
import * as R from "./store/records";
import { remindEvents } from "./store/comms";
import * as T from "./store/talent";

/**
 * Market's schedules (pg_cron today; UTC as there) and their handlers. Jobs that need other services make one batch
 * call per owner per page, as root calls; a failing decoration skips the item and the next run picks it up.
 */
export function marketSchedules(): Schedule[] {
  return [
    { name: "talent-index-refresh", cron: "*/15 * * * *" },
    { name: "saved-searches", cron: "23 * * * *" },
    { name: "close-expired-jobs", cron: "17 19 * * *" },
    { name: "competitions-tick", cron: "*/10 * * * *" },
    { name: "competition-freeze", cron: "*/5 * * * *" },
    { name: "webhook-deliver", cron: "* * * * *" },
    { name: "webhook-purge", cron: "37 3 * * *" },
    { name: "org-spam-check", cron: "29 4 * * *" },
    { name: "uni-daily", cron: "23 19 * * *" },
    { name: "uni-events-hourly", cron: "17 * * * *" },
    { name: "uni-stats", cron: "37 22 * * *" },
    { name: "openings-this-week", cron: "17 21 * * *" },
  ];
}

export interface JobDeps {
  sql: postgres.Sql;
  logger: Logger;
  ports: Ports;
  outside: Outside;
  webhookKey: Buffer | null;
}

/** talent_rows and refresh_talent_index: every eligible student, 500 at a time, from people's copy and the owners' reads. */
export async function refreshTalentIndex(tx: Tx, ports: Ports): Promise<number> {
  const call = startCall();
  await T.saveSkills(tx, await ports.catalogue(call));
  const kept: string[] = [];
  for (let after = "00000000-0000-0000-0000-000000000000"; ; ) {
    const ids = await T.candidates(tx, after, 500);
    if (ids.length === 0) break;
    const [cards, accounts, skills, tiers, lastActive] = await Promise.all([ports.cards(ids, call), ports.accounts(ids, call), ports.skills(ids, call), ports.tiers(ids, call), ports.lastActive(ids, call)]);
    kept.push(
      ...(await T.writeIndex(tx, ids, {
        cards: new Map([...cards].filter(([, c]) => c.onboardingComplete && c.role === "student").map(([k, c]) => [k, { department: c.department, username: c.username }])),
        banned: new Set([...accounts].filter(([, a]) => a.banned).map(([k]) => k)),
        skills,
        tiers: new Map([...tiers].filter(([, t]) => t.ranked).map(([k, t]) => [k, t.tier])),
        lastActive,
      })),
    );
    after = ids[ids.length - 1]!;
  }
  await T.pruneIndex(tx, kept);
  return kept.length;
}

/** uni-stats: each university's areas from people's, work's, ranking's and notify's batch reads, then the benchmark. */
async function uniStats(tx: Tx, ports: Ports): Promise<number> {
  const call = startCall();
  const bench: { universityId: string; students: number; active: number; l2: number }[] = [];
  for (const u of await R.statsUniversities(tx)) {
    const students = await R.activeStudents(tx, u);
    const ids = students.map((s) => s.id);
    const [cards, lastActive, skills, tiers] = await Promise.all([ports.cards(ids.slice(0, 500), call), ports.lastActive(ids, call), ports.skills(ids, call), ports.tiers(ids.slice(0, 500), call)]);
    await R.computeStats(tx, u, students, { departments: new Map([...cards].map(([k, c]) => [k, c.department || null])), lastActive, skills, tiers });
    const monthAgo = Date.now() - 30 * 86_400_000;
    bench.push({ universityId: u, students: ids.length, active: ids.filter((i) => (lastActive.get(i)?.getTime() ?? 0) > monthAgo).length, l2: ids.filter((i) => (skills.get(i) ?? []).some((s) => s.level >= 2)).length });
  }
  await R.writeBenchmark(tx, bench);
  return bench.length;
}

/** build_openings_weekly: events and inductions from community's copies, the week's new ventures from work. */
async function openingsWeek(tx: Tx, ports: Ports): Promise<number> {
  const [d] = await tx<{ week_start: string }[]>`select ((now() at time zone 'Asia/Karachi')::date - 7)::text as week_start`;
  const unis = await OP.weekUniversities(tx);
  for (const u of unis) {
    const [someone] = await tx<{ id: string }[]>`select user_id::text as id from market.members where university_id = ${u} and role = 'student' limit 1`;
    const ventures = someone ? ((await ports.openingItems(someone.id, ["new_ventures"], startCall()).catch(() => new Map())).get("new_ventures") ?? []).map((i: OP.Item) => i.id!).filter(Boolean).slice(0, 10) : [];
    await OP.writeWeek(tx, u, d!.week_start, [], ventures);
  }
  return unis.length;
}

export function marketJobs(deps: JobDeps): Record<string, JobHandler> {
  const run =
    (name: string, job: (tx: Tx) => Promise<number>): JobHandler =>
    async (tx) => {
      const n = await job(tx);
      deps.logger.info("jobs.done", { action: `job.${name}`, outcome: "ok", count: n });
    };
  return {
    "talent-index-refresh": run("talent-index-refresh", (tx) => refreshTalentIndex(tx, deps.ports)),
    "saved-searches": run("saved-searches", T.runSavedSearches),
    "close-expired-jobs": run("close-expired-jobs", async (tx) => (await closeExpiredJobs(tx)) + (await T.expireContacts(tx)) + (await askOutcomes(tx))),
    "competitions-tick": run("competitions-tick", competitionsTick),
    "competition-freeze": run("competition-freeze", async (tx) => (await freezeRepos(tx, { fetch: deps.outside.fetch })).recorded),
    "webhook-deliver": run("webhook-deliver", async () => (deps.webhookKey ? (await deliverWebhooks(deps.sql as never, deps.webhookKey, deps.outside)).delivered : 0)),
    "webhook-purge": run("webhook-purge", purgeDeliveries),
    "org-spam-check": run("org-spam-check", checkOrgSpam),
    "uni-daily": run("uni-daily", async (tx) => {
      const letters = await R.expireLetters(tx);
      await publish(tx, letters.map((l) => fileReleased("university-claims", l.path, l.owner)));
      await tx`delete from market.university_slug_history where released_at < now() - interval '90 days'`;
      return letters.length;
    }),
    "uni-events-hourly": run("uni-events-hourly", remindEvents),
    "uni-stats": run("uni-stats", (tx) => uniStats(tx, deps.ports)),
    "openings-this-week": run("openings-this-week", (tx) => openingsWeek(tx, deps.ports)),
  };
}
