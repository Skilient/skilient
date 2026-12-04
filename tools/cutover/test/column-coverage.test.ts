import { describe, expect, it } from "vitest";
import {
  loadTableMap,
  mappedTargets,
  scanServiceTableColumns,
  scanSupabaseTableColumns,
  validateTableColumns,
  type MappedTarget,
  type ParsedColumn,
} from "../src/table-map";

describe("cutover static column coverage (2a)", () => {
  const doc = loadTableMap();
  const supaCols = scanSupabaseTableColumns();
  const svcCols = scanServiceTableColumns();
  const targets = mappedTargets(doc);

  it("covers every source column, required target column, rename, and checksum skip across all mapped/split tables", () => {
    const errors: string[] = [];
    for (const m of targets) {
      const isMigrationSource = m.source.startsWith("public.") || m.source.startsWith("private.");
      const src = isMigrationSource ? supaCols.get(m.source) : undefined;
      if (isMigrationSource && !src) {
        errors.push(`${m.source} -> ${m.target}: source table not found in Supabase migrations`);
        continue;
      }
      const tgt = svcCols.get(m.target);
      errors.push(...validateTableColumns(m, src, tgt));
    }
    expect(errors, errors.join("\n")).toEqual([]);
  });

  it("rejects an unmapped source column, missing required target column, or invalid rename", () => {
    const src = new Map<string, ParsedColumn>([
      ["id", { name: "id", notNull: true, hasDefault: false, isGenerated: false, isIdentity: false }],
      ["legacy_col", { name: "legacy_col", notNull: false, hasDefault: false, isGenerated: false, isIdentity: false }],
    ]);
    const tgt = new Map<string, ParsedColumn>([
      ["id", { name: "id", notNull: true, hasDefault: false, isGenerated: false, isIdentity: false }],
      ["required_new", { name: "required_new", notNull: true, hasDefault: false, isGenerated: false, isIdentity: false }],
    ]);
    const base: MappedTarget = {
      source: "public.example",
      service: "demo",
      target: "demo.example",
      key_columns: ["id"],
      column_renames: { nonexistent_src: "nonexistent_tgt" },
      dropped_columns: {},
      fill_columns: {},
      checksum_skip_columns: ["bad_skip"],
      transforms: [],
      extra_targets: [],
      copies: [],
      reversible: true,
    };
    const errs = validateTableColumns(base, src, tgt);
    expect(errs.some((e) => e.includes("source column 'legacy_col'"))).toBe(true);
    expect(errs.some((e) => e.includes("target NOT NULL column 'required_new'"))).toBe(true);
    expect(errs.some((e) => e.includes("non-existent source column 'nonexistent_src'"))).toBe(true);
    expect(errs.some((e) => e.includes("non-existent target column 'nonexistent_tgt'"))).toBe(true);
    expect(errs.some((e) => e.includes("checksum_skip_columns references non-existent target column 'bad_skip'"))).toBe(true);
  });
});
