import { readdirSync, readFileSync, statSync } from "node:fs";
import { join } from "node:path";
import { describe, expect, it } from "vitest";
import { ENTITLEMENT_CHECKED_BUT_FREE, PAID_ACTIONS } from "@/lib/billing/registry";

/**
 * PRD 4b.13: the build fails if a server action that reaches an entitlement-checked service write isn't declared in
 * lib/billing/registry.ts with its key (W13: methods on the owning services replace the SQL function names).
 */
const root = process.cwd();
const migrations = readdirSync(join(root, "supabase", "migrations")).sort().map((f) => readFileSync(join(root, "supabase", "migrations", f), "utf8"));

const toCamel = (snake: string) => snake.replace(/_([a-z0-9])/g, (_, c: string) => c.toUpperCase());

/** The newest definition of every private function, with its volatility. */
function privateFunctions(): Map<string, { body: string; volatile: boolean }> {
  const out = new Map<string, { body: string; volatile: boolean }>();
  const re = /create (?:or replace )?function private\.([a-z_0-9]+)\(([\s\S]*?)\$\$;/g;
  for (const sql of migrations) {
    for (const m of sql.matchAll(re)) {
      const text = m[0];
      const header = text.slice(0, text.indexOf("$$"));
      out.set(m[1]!, { body: text, volatile: /\bvolatile\b/.test(header) });
    }
  }
  return out;
}

/** Functions whose bodies were rewritten by pg_temp.patch to check an entitlement (20261023_billing_core.sql). */
function patchedToCheck(): Set<string> {
  const out = new Set<string>();
  for (const sql of migrations) {
    for (const stmt of sql.split(/;\n/)) {
      if (!stmt.includes("pg_temp.patch(") || !CHECKS.test(stmt)) continue;
      for (const n of stmt.matchAll(/'private\.([a-z_]+)\(/g)) out.add(n[1]!);
    }
  }
  return out;
}

const CHECKS = /private\.(has_entitlement|org_entitled|uni_entitled|uni_limit|org_limit|consume_quota|require_org_entitled|require_entitlement)\(/;

function paidServiceWrites(): Set<string> {
  const fns = privateFunctions();
  const paid = new Set<string>();
  const guards = [...fns].filter(([n, f]) => n.startsWith("require_") && CHECKS.test(f.body)).map(([n]) => n);
  const callsGuard = (body: string) => guards.some((g) => body.includes(`private.${g}(`));
  for (const [name, f] of fns) {
    if (f.volatile && (CHECKS.test(f.body) || callsGuard(f.body)) && !name.startsWith("ops_") && !["consume_quota", "require_org_entitled", "on_hire_recorded"].includes(name)) {
      paid.add(toCamel(name));
    }
  }
  for (const n of patchedToCheck()) paid.add(toCamel(n));
  return paid;
}

function walk(dir: string): string[] {
  return readdirSync(dir).flatMap((f) => {
    const p = join(dir, f);
    return statSync(p).isDirectory() ? walk(p) : p.endsWith(".ts") ? [p] : [];
  });
}

/** Every rpcAction call in the action modules and feature modules. */
function actionCalls(): { file: string; name: string; method: string; entitlement: string | null }[] {
  const out: { file: string; name: string; method: string; entitlement: string | null }[] = [];
  for (const file of [...walk(join(root, "lib", "actions")), ...walk(join(root, "lib", "features"))]) {
    const src = readFileSync(file, "utf8");
    for (const m of src.matchAll(/\brpcAction\b/g)) {
      let i = m.index!;
      // Skip optional generic `<...>` before `({`.
      while (i < src.length && src[i] !== "(" && src[i] !== "<" && src[i] !== ";") i++;
      if (src[i] === "<") {
        let angle = 0;
        for (; i < src.length; i++) {
          if (src[i] === "<") angle++;
          else if (src[i] === ">") {
            angle--;
            if (angle === 0) {
              i++;
              break;
            }
          }
        }
      }
      if (src[i] !== "(") continue;
      let depth = 0;
      const start = i;
      for (; i < src.length; i++) {
        if (src[i] === "(") depth++;
        else if (src[i] === ")") {
          depth--;
          if (depth === 0) break;
        }
      }
      const block = src.slice(start, i + 1);
      const name = /name:\s*"([^"]+)"/.exec(block)?.[1];
      const method = /\(await (?:market|billing|credentials|trust|work|community|people|identity)\(\)\)\.([a-zA-Z0-9]+)\(/.exec(block)?.[1];
      if (!name || !method) continue;
      out.push({ file, name, method, entitlement: /entitlement:\s*"([^"]+)"/.exec(block)?.[1] ?? null });
    }
  }
  return out;
}

const KEYS = new Set(
  [...migrations.join("\n").matchAll(/\('([a-z][a-z_]*(?:\.[a-z_]+)+)', '(?:user|org|university)', '(?:bool|int|limit|enum)'/g)].map((m) => m[1]!),
);

describe("paid action registry", () => {
  const paid = paidServiceWrites();
  const calls = actionCalls();

  it("finds the entitlement-checked writes", () => {
    for (const method of ["sendContactRequest", "createShortlist", "addNote", "saveSearch", "saveJobFair", "saveHackathon", "createApiToken"]) {
      expect(paid.has(method), method).toBe(true);
    }
  });

  it("every action that reaches a paid write is registered and marks its entitlement", () => {
    const missing = calls
      .filter((c) => paid.has(c.method) && !(c.method in ENTITLEMENT_CHECKED_BUT_FREE))
      .filter((c) => !c.entitlement || !PAID_ACTIONS.some((a) => a.name === c.name && a.key === c.entitlement))
      .map((c) => `${c.name} → ${c.method}`);
    expect(missing).toEqual([]);
  });

  it("every registered action exists, calls its service method and names a real key", () => {
    for (const a of PAID_ACTIONS) {
      expect(KEYS.has(a.key), a.key).toBe(true);
      if (!a.method) continue;
      const call = calls.find((c) => c.name === a.name);
      expect(call, a.name).toBeDefined();
      expect(call!.method).toBe(a.method);
      expect(call!.entitlement).toBe(a.key);
    }
    const cv = readFileSync(join(root, "lib", "actions", "cv.ts"), "utf8");
    // The Pro refresh is refused by credentials itself (refresh_pro, the cv.refresh_on_demand entitlement); web only asks (W13).
    expect(cv).toContain("issueCv({ action })");
  });

  it("exemptions are real service writes", () => {
    const fns = new Set([...privateFunctions().keys()].map(toCamel));
    for (const name of Object.keys(ENTITLEMENT_CHECKED_BUT_FREE)) expect(fns.has(name), name).toBe(true);
  });
});
