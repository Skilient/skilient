import type postgres from "postgres";
import type { Card, Ports, UniFacts } from "../ports";

/**
 * Documents name people and universities with placeholders, filled with one batch call per owner for the whole
 * document (never one per item):
 *
 * | Placeholder                                   | From                       | Becomes                                     |
 * | --------------------------------------------- | -------------------------- | ------------------------------------------- |
 * | `$name:`, `$username:`, `$avatar:`, `$department:` <user> | people's ProfileCards | the card's field, or null                |
 * | `$email:<user>`, `$two_factor:<user>`         | identity's EmailsOf        | the address; whether two-factor is set up    |
 * | `$university:`, `$university_slug:` <uni>     | people's ListUniversities  | the name; the slug                           |
 * | `$university_city:`, `$final_year:`, `$domains:` <uni> | people's UniversityFacts | the city; the final-year batch; domains |
 * | `$dept:<department>`                          | people's UniversityFacts   | the department's name (the document's universities) |
 * | `$tier:<user>`                                | ranking's TiersOf          | the published tier, or null                  |
 * | `$skills:<user>`, `$skills2:<user>`           | work's SkillsOf            | top five at L1+; all at L2+ ({name, level})  |
 *
 * A decoration that fails leaves nulls: a document is still served without its names.
 */
const KINDS = ["name", "first", "username", "avatar", "department", "email", "two_factor", "university", "university_slug", "university_city", "final_year", "domains", "dept", "tier", "skills", "skills2"] as const;
type Kind = (typeof KINDS)[number];
const PLACEHOLDER = new RegExp(`^\\$(${KINDS.join("|")}):([0-9a-f-]{36})$`);

function collect(v: unknown, ids: Map<Kind, Set<string>>): void {
  if (typeof v === "string") {
    const m = PLACEHOLDER.exec(v);
    if (m) {
      const k = m[1] as Kind;
      if (!ids.has(k)) ids.set(k, new Set());
      ids.get(k)!.add(m[2]!);
    }
  } else if (Array.isArray(v)) for (const x of v) collect(x, ids);
  else if (v && typeof v === "object" && !(v instanceof Date)) for (const x of Object.values(v)) collect(x, ids);
}

function replace<T>(v: T, look: (kind: Kind, id: string) => unknown): T {
  if (typeof v === "string") {
    const m = PLACEHOLDER.exec(v);
    return (m ? look(m[1] as Kind, m[2]!) : v) as T;
  }
  if (Array.isArray(v)) return v.map((x) => replace(x, look)) as T;
  if (v && typeof v === "object" && !(v instanceof Date)) return Object.fromEntries(Object.entries(v).map(([k, x]) => [k, replace(x, look)])) as T;
  return v;
}

const settle = <T>(p: Promise<T>, fallback: T) => p.catch(() => fallback);
const none = <K, V>() => Promise.resolve(new Map<K, V>());

/** Fills a document. `universityIds` names the universities whose departments `$dept:` may name (a seat's own). */
export async function fillDoc<T>(doc: T, ports: Ports, call: unknown, sql?: postgres.Sql, universityIds: readonly string[] = []): Promise<T> {
  const ids = new Map<Kind, Set<string>>();
  collect(doc, ids);
  if (ids.size === 0) return doc;
  const of = (...ks: Kind[]) => [...new Set(ks.flatMap((k) => [...(ids.get(k) ?? [])]))];
  const users = of("name", "first", "username", "avatar", "department");
  const factsFor = [...new Set([...of("university_city", "final_year", "domains"), ...(ids.has("dept") ? [...universityIds, ...of("university")] : [])])];
  const skillUsers = of("skills", "skills2");
  const [cards, accounts, unis, facts, tiers, skills, names] = await Promise.all([
    users.length ? settle(ports.cards(users, call), new Map<string, Card>()) : none<string, Card>(),
    ids.has("email") || ids.has("two_factor") ? settle(ports.accounts(of("email", "two_factor"), call), new Map()) : none(),
    ids.has("university") || ids.has("university_slug") ? settle(ports.universities(call), new Map()) : none(),
    factsFor.length ? settle(ports.universityFacts(factsFor, call), new Map<string, UniFacts>()) : none<string, UniFacts>(),
    ids.has("tier") ? settle(ports.tiers(of("tier"), call), new Map()) : none(),
    skillUsers.length ? settle(ports.skills(skillUsers, call), new Map()) : none(),
    skillUsers.length && sql ? sql<{ id: string; name: string }[]>`select id, name from market.skills`.then((r) => new Map(r.map((s) => [s.id, s.name]))) : none<string, string>(),
  ]);
  const depts = new Map<string, string>();
  for (const f of facts.values()) for (const d of f.departments) depts.set(d.id, d.name);
  const skillList = (id: string, min: number, n: number) =>
    ((skills.get(id) ?? []) as { skill: string; level: number }[])
      .filter((s) => s.level >= min)
      .map((s) => ({ name: names.get(s.skill) ?? s.skill, level: s.level }))
      .sort((a, b) => b.level - a.level || (a.name < b.name ? -1 : a.name > b.name ? 1 : 0))
      .slice(0, n);
  return replace(doc, (kind, id) => {
    switch (kind) {
      case "name":
        return cards.get(id)?.name || null;
      case "first":
        return (cards.get(id)?.name ?? "").split(" ")[0] || null;
      case "username":
        return cards.get(id)?.username || null;
      case "avatar":
        return cards.get(id)?.avatarPath || null;
      case "department":
        return cards.get(id)?.department || null;
      case "email":
        return accounts.get(id)?.email ?? null;
      case "two_factor":
        return accounts.get(id)?.twoFactor ?? false;
      case "university":
        return unis.get(id)?.name ?? null;
      case "university_slug":
        return unis.get(id)?.slug ?? null;
      case "university_city":
        return facts.get(id)?.city ?? null;
      case "final_year":
        return facts.get(id)?.finalYearBatch ?? null;
      case "domains":
        return facts.get(id)?.domains.map((d) => d.domain).sort() ?? null;
      case "dept":
        return depts.get(id) ?? null;
      case "tier":
        return tiers.get(id)?.tier ?? null;
      case "skills":
        return skillList(id, 1, 5);
      case "skills2":
        return skillList(id, 2, 1000);
    }
  });
}
