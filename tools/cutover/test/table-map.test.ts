import { describe, expect, it } from "vitest";
import { loadTableMap, mappedTargets, scanServiceTables, scanSupabaseMigrations } from "../src/table-map";

describe("cutover table-map.yaml", () => {
  const doc = loadTableMap();
  const supa = scanSupabaseMigrations();
  const serviceTables = scanServiceTables();

  it("maps every single table ever created in apps/web/supabase/migrations (263 tables)", () => {
    const mappedSources = new Set(doc.tables.map((t) => t.source));
    const unmapped = [...supa.allTables].filter((t) => !mappedSources.has(t)).sort();
    expect(unmapped, `Unmapped Supabase tables: ${unmapped.join(", ")}`).toEqual([]);
    expect(supa.allTables.size).toBe(263);
    expect(doc.summary.supabase_migration_tables).toBe(263);
  });

  it("has no duplicate source entries and consistent summary counts", () => {
    const seen = new Set<string>();
    const dupes: string[] = [];
    for (const t of doc.tables) {
      if (seen.has(t.source)) dupes.push(t.source);
      seen.add(t.source);
    }
    expect(dupes).toEqual([]);
    expect(doc.tables.filter((t) => t.status === "mapped").length).toBe(doc.summary.mapped);
    expect(doc.tables.filter((t) => t.status === "split").length).toBe(doc.summary.split);
    expect(doc.tables.filter((t) => t.status === "dropped").length).toBe(doc.summary.dropped);
  });

  it("maps every target, extra_target, and copy to a real service migration table", () => {
    const missing: string[] = [];
    for (const m of mappedTargets(doc)) {
      if (!serviceTables.has(m.target)) missing.push(`${m.source} -> ${m.target}`);
      for (const x of m.extra_targets) {
        if (!serviceTables.has(x)) missing.push(`${m.source} extra -> ${x}`);
      }
      for (const c of m.copies) {
        if (!serviceTables.has(c)) missing.push(`${m.source} copy -> ${c}`);
      }
      expect(m.target.startsWith(`${m.service}.`), `service mismatch on ${m.source} -> ${m.target}`).toBe(true);
    }
    expect(missing).toEqual([]);
  });

  it("marks every table dropped in a Supabase migration as dropped in table-map.yaml", () => {
    const bySource = new Map(doc.tables.map((t) => [t.source, t]));
    for (const [table] of supa.droppedInMigration) {
      expect(bySource.get(table)?.status, `${table} was dropped in a migration`).toBe("dropped");
    }
  });

  it("accounts for every pgmq queue and pg_cron job in apps/web/supabase/migrations", () => {
    const mappedQueues = new Set(doc.queue_map.map((q) => q.queue));
    const missingQueues = [...supa.pgmqQueues].filter((q) => !mappedQueues.has(q)).sort();
    expect(missingQueues).toEqual([]);

    const mappedCrons = new Set(doc.cron_map.map((c) => c.source));
    const missingCrons = [...supa.cronJobs].filter((c) => !mappedCrons.has(c)).sort();
    expect(missingCrons).toEqual([]);
  });
});
