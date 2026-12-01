import { blockedWith, type Db } from "./db";
import { pathSteps } from "./paths";

/**
 * OpeningItems (market, W11): the Openings items work owns for one student, as `openings_items(user, category)`
 * built them on the stack (20261114000001_openings.sql). Names are `$name:` placeholders market fills from people.
 * `matched`: the item asks for one of the student's L2+ skills.
 */
export interface OpeningItem {
  category: string;
  id: string;
  kind: string;
  title: string;
  host: string;
  detail: string;
  href: string;
  deadline: string;
  created_at: string;
  matched: boolean;
}
const iso = (d: Date | null) => (d ? d.toISOString() : "");

export async function openingItems(db: Db, user: string, categories: readonly string[]): Promise<OpeningItem[]> {
  const [m] = await db<{ university_id: string | null }[]>`select university_id::text from work.members where user_id = ${user}`;
  const uni = m?.university_id ?? null;
  const l2 = (await db<{ skill_id: string }[]>`select skill_id from work.user_skills where user_id = ${user} and level >= 2`).map((r) => r.skill_id);
  const out: OpeningItem[] = [];
  if (categories.includes("venture_roles")) {
    const rows = await db<{ id: string; title: string; venture_id: string; venture: string; open: string; skills: string | null; created_at: Date; matched: boolean }[]>`
      select r.id::text, r.title, v.id::text as venture_id, v.title as venture, (r.slots - r.filled)::text || ' of ' || r.slots::text || ' open' as open,
             (select string_agg(k.name, ', ' order by k.name) from work.skills k where k.id = any(r.skill_ids)) as skills, r.created_at, r.skill_ids && ${l2}::text[] as matched
        from work.venture_roles r join work.ventures v on v.id = r.venture_id
       where v.status in ('recruiting', 'in_progress') and r.filled < r.slots and v.owner_id <> ${user}
         and not exists (select 1 from work.venture_members vm where vm.venture_id = v.id and vm.user_id = ${user})
         and not ${blockedWith(db, user, "v.owner_id")}
         and (v.visibility = 'public' or (v.visibility = 'university' and v.university_id = ${uni}::uuid))
       order by r.created_at desc limit 300`;
    for (const r of rows)
      out.push({ category: "venture_roles", id: r.id, kind: "venture_role", title: r.title, host: r.venture, detail: r.open + (r.skills ? ` · ${r.skills}` : ""), href: `/ventures/${r.venture_id}#roles`, deadline: "", created_at: iso(r.created_at), matched: r.matched });
  }
  if (categories.includes("paths")) {
    const follows = await db<{ role: string; name: string; created_at: Date }[]>`
      select f.role, p.name, f.created_at from work.path_follows f join work.paths p on p.role = f.role where f.user_id = ${user} order by f.created_at desc`;
    for (const f of follows) {
      const next = (await pathSteps(db, user, f.role)).filter((s) => s.state === "next").sort((a, b) => a.pos - b.pos)[0];
      if (next)
        out.push({ category: "paths", id: "", kind: "path_square", title: next.name, host: f.name, detail: "Next on your path", href: `/me/paths?role=${f.role}&skill=${next.skill_id}`, deadline: "", created_at: iso(f.created_at), matched: true });
    }
  }
  if (categories.includes("swaps")) {
    const rows = await db<{ teacher: string; skill_id: string; name: string; level: number; created_at: Date }[]>`
      select o.user_id::text as teacher, k.id as skill_id, k.name, us.level, o.created_at
        from work.swap_wants w
        join work.swap_offers o on o.skill_id = w.skill_id and o.user_id <> ${user}
        join work.user_skills us on us.user_id = o.user_id and us.skill_id = o.skill_id and us.level >= 2
        join work.members tp on tp.user_id = o.user_id and tp.university_id = ${uni}::uuid and tp.role = 'student' and tp.status <> 'deleting'
        join work.skills k on k.id = w.skill_id
       where w.user_id = ${user} and not ${blockedWith(db, user, "o.user_id")}
       order by o.created_at desc limit 300`;
    for (const r of rows)
      out.push({ category: "swaps", id: "", kind: "swap_teacher", title: r.name, host: `$name:${r.teacher}`, detail: `L${r.level}`, href: `/swaps?skill=${r.skill_id}`, deadline: "", created_at: iso(r.created_at), matched: true });
  }
  if (categories.includes("new_ventures") && uni) {
    const rows = await db<{ id: string; title: string; created_at: Date }[]>`
      select id::text, title, created_at from work.ventures
       where university_id = ${uni} and created_at >= now() - interval '7 days' and visibility <> 'unlisted' and status in ('recruiting', 'in_progress')
       order by created_at desc limit 10`;
    for (const r of rows) out.push({ category: "new_ventures", id: r.id, kind: "venture", title: r.title, host: "", detail: "", href: `/ventures/${r.id}`, deadline: "", created_at: iso(r.created_at), matched: false });
  }
  return out;
}

/** Passed code checks per student and skill (market's talent index, W11). */
export async function passedChecks(db: Db, userIds: readonly string[]): Promise<Set<string>> {
  const rows = await db<{ k: string }[]>`select distinct user_id::text || ':' || skill_id as k from work.code_checks where user_id = any(${[...userIds]}::uuid[]) and status = 'passed'`;
  return new Set(rows.map((r) => r.k));
}
