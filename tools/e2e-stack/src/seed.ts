import { readFileSync } from "node:fs";
import { join } from "node:path";
import postgres from "postgres";
import { importPersonalDomains } from "@skilient/identity/store/import";
import { publishDomains, syncHecUniversities } from "@skilient/people/store/universities";

/**
 * Reference data the E2E stack needs that no service migration carries (W14's cutover imports it for real):
 * the HEC universities and their domains, every one open for signup (as the old seed.sql did locally), published
 * to identity's gate copy by people's own event; identity's personal email domains and published agreement
 * versions, read from the old migrations that hold them (apps/web/supabase, kept until W16). Each write runs as
 * the owning service's role, so consumers accept the events as that service's.
 */
const AGREEMENT_FILES = ["20260927210238_identity.sql", "20261106000000_agreement_v2.sql", "20261108000000_agreement_v3.sql"];

function statements(sql: string, table: string): string[] {
  const out: string[] = [];
  // Statements end at a semicolon outside dollar quotes; the agreement bodies are dollar-quoted.
  let at = 0;
  while (at < sql.length) {
    const start = sql.indexOf(`insert into public.${table}`, at);
    if (start < 0) break;
    let i = start;
    let quote: string | null = null;
    for (; i < sql.length; i++) {
      if (sql[i] === "$") {
        const m = /^\$[a-z_]*\$/.exec(sql.slice(i));
        if (m) {
          if (quote === null) quote = m[0];
          else if (quote === m[0]) quote = null;
          i += m[0].length - 1;
          continue;
        }
      }
      if (quote === null && sql[i] === ";") break;
    }
    out.push(sql.slice(start, i + 1).replace(`insert into public.${table}`, `insert into identity.${table}`));
    at = i + 1;
  }
  return out;
}

function parseCsvLine(line: string): string[] {
  const cells: string[] = [];
  let cur = "";
  let quoted = false;
  for (let i = 0; i < line.length; i++) {
    const c = line[i]!;
    if (quoted) {
      if (c === '"' && line[i + 1] === '"') {
        cur += '"';
        i++;
      } else if (c === '"') quoted = false;
      else cur += c;
    } else if (c === '"') quoted = true;
    else if (c === ",") {
      cells.push(cur);
      cur = "";
    }
    else cur += c;
  }
  cells.push(cur);
  return cells;
}

const slugify = (name: string) =>
  name
    .normalize("NFKD")
    .replace(/[̀-ͯ]/g, "")
    .toLowerCase()
    .replace(/&/g, " and ")
    .replace(/[^a-z0-9]+/g, "-")
    .replace(/^-+|-+$/g, "");

export async function seed(admin: postgres.Sql, root: string): Promise<void> {
  const env = process.env;
  const people = postgres(env["DB_URL_PEOPLE"]!, { max: 1, onnotice: () => {} });
  const identity = postgres(env["DB_URL_IDENTITY"]!, { max: 1, onnotice: () => {} });
  try {
    await seedReference({ people, identity }, root);
  } finally {
    await people.end({ timeout: 2 });
    await identity.end({ timeout: 2 });
  }
  void admin;
}

/**
 * The reference data on the owners' own connections (people's and identity's roles), so their consumers accept
 * the events. `root` holds apps/web/supabase/{migrations,seed} (the repo, or the preview seed image's copy).
 * Safe to run again (a seed that stopped half way): every write skips or updates what is there.
 */
export async function seedReference(conns: { people: postgres.Sql; identity: postgres.Sql }, root: string): Promise<void> {
  const { people, identity } = conns;
  {
    const web = join(root, "apps", "web", "supabase");
    const identitySql = readFileSync(join(web, "migrations", AGREEMENT_FILES[0]!), "utf8");
    const personal = [...(statements(identitySql, "personal_email_domains")[0] ?? "").matchAll(/\('([a-z0-9.-]+)'\)/g)].map((m) => m[1]!);
    await importPersonalDomains(identity, personal);
    for (const file of AGREEMENT_FILES) {
      for (const stmt of statements(readFileSync(join(web, "migrations", file), "utf8"), "agreement_versions")) {
        await identity.unsafe(stmt.replace(/;\s*$/, " on conflict do nothing;"));
      }
    }

    const [header, ...lines] = readFileSync(join(web, "seed", "hec_universities.csv"), "utf8").split(/\r?\n/).filter(Boolean);
    const cols = parseCsvLine(header!);
    const at = (row: string[], name: string) => row[cols.indexOf(name)] ?? "";
    const rows = lines.map(parseCsvLine).map((r) => ({
      name: at(r, "name").trim(),
      slug: slugify(at(r, "name")),
      city: at(r, "city") || null,
      province: at(r, "province") || null,
      domains: at(r, "domains").split(";").map((d) => d.trim().toLowerCase()).filter(Boolean),
    }));
    const personalSet = new Set(personal);
    await people.begin(async (tx) => {
      await syncHecUniversities(tx, rows, { personal: async (ds) => new Set(ds.filter((d) => personalSet.has(d))) });
      await tx`update people.universities set live_at = now() - interval '1 day' where live_at is null`;
      const ids = await tx<{ id: string }[]>`select id::text from people.universities`;
      // Publish again with the opening date (identity's copy carries live_at).
      await publishDomains(tx, ids.map((r) => r.id));
    });
  }
}
