import { blockedWith, type Db } from "./db";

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
  if (categories.includes("new_ventures") && uni) {
    const rows = await db<{ id: string; title: string; created_at: Date }[]>`
      select id::text, title, created_at from work.ventures
       where university_id = ${uni} and created_at >= now() - interval '7 days' and visibility <> 'unlisted' and status in ('recruiting', 'in_progress')
       order by created_at desc limit 10`;
    for (const r of rows) out.push({ category: "new_ventures", id: r.id, kind: "venture", title: r.title, host: "", detail: "", href: `/ventures/${r.id}`, deadline: "", created_at: iso(r.created_at), matched: false });
  }
  if (categories.includes("ideas")) {
    // Openings never orders by votes (scope §6 & §11): newest open non-removed ideas across all universities.
    const rows = await db<{ id: string; title: string; author_id: string; team_size: number; skills: string | null; created_at: Date; matched: boolean }[]>`
      select i.id::text, i.title, i.author_id::text, i.team_size,
             (select string_agg(k.name, ', ' order by k.name) from work.skills k where k.id = any(i.skill_ids)) as skills,
             i.created_at, i.skill_ids && ${l2}::text[] as matched
        from work.ideas i
       where i.status = 'open' and i.removed_at is null and not ${blockedWith(db, user, "i.author_id")}
       order by i.created_at desc limit 300`;
    for (const r of rows)
      out.push({
        category: "ideas",
        id: r.id,
        kind: "idea",
        title: r.title,
        host: `$name:${r.author_id}`,
        detail: `Team of ${r.team_size}${r.skills ? ` · ${r.skills}` : ""}`,
        href: `/ideas/${r.id}`,
        deadline: "",
        created_at: iso(r.created_at),
        matched: r.matched,
      });
  }
  return out;
}
