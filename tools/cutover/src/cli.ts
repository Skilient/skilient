import postgres from "postgres";
import { azureBlobTarget, supabaseStorageSource, syncStorageFiles } from "./file-sync";
import { freezeSupabase, unfreezeSupabase } from "./freeze";
import { runCutoverLoad } from "./load";
import { runReverseCopy } from "./rollback";
import { generateServiceSql, generateStagingInitSql } from "./sql-gen";
import { loadTableMap } from "./table-map";
import { verifyCutover } from "./verify";

/**
 * Cutover CLI (W14, docs/azure/prd.md §2–§6).
 *
 * Commands:
 *   gen-sql   [--staging-prefix=cutover_staging]  Print generated staging init + per-service SQL
 *   freeze    (uses SOURCE_DB_URL / PROD_DB_URL)  Revoke app-role writes & check pgmq depths
 *   unfreeze  (uses SOURCE_DB_URL / PROD_DB_URL)  Restore app-role writes on abort/rollback
 *   load      (uses SOURCE_DB_URL + TARGET_DB_URL + in-memory key env vars)
 *   sync-files (uses SOURCE_DB_URL + SUPABASE_URL + SUPABASE_SERVICE_KEY + MEDIA_BLOB_URL + AZURE_STORAGE_TOKEN + TARGET_MEDIA_DB_URL)
 *   verify    (uses SOURCE_DB_URL + TARGET_DB_URL; exits non-zero on ANY failure)
 *   rollback  --since=<ISO> (uses TARGET_DB_URL + SUPABASE_DB_URL; refuses past 24h)
 *
 * Security rule: PROD_DB_URL and sealing keys live ONLY in the shell environment, never written to disk.
 */
function sslFor(url: string): false | "require" {
  if (url.includes("sslmode=require")) return "require";
  return url.includes("127.0.0.1") || url.includes("localhost") ? false : "require";
}

function connect(url: string): postgres.Sql {
  return postgres(url, { max: 4, prepare: false, ssl: sslFor(url), onnotice: () => {} });
}

function requireEnv(name: string): string {
  const v = process.env[name];
  if (!v) {
    console.error(`Missing required environment variable: ${name}`);
    process.exit(2);
  }
  return v;
}

function targetConnections(doc = loadTableMap()): { map: Record<string, postgres.Sql>; close: () => Promise<void> } {
  const baseUrl = process.env.TARGET_DB_URL;
  const map: Record<string, postgres.Sql> = {};
  const unique = new Set<postgres.Sql>();
  let shared: postgres.Sql | undefined;

  for (const svc of doc.import_order) {
    const perSvc = process.env[`TARGET_${svc.toUpperCase()}_DB_URL`];
    if (perSvc) {
      const c = connect(perSvc);
      map[svc] = c;
      unique.add(c);
    } else if (baseUrl) {
      shared ??= connect(baseUrl);
      map[svc] = shared;
      unique.add(shared);
    }
  }
  if (Object.keys(map).length === 0) {
    console.error("Set TARGET_DB_URL or per-service TARGET_<SERVICE>_DB_URL variables");
    process.exit(2);
  }
  return {
    map,
    close: async () => {
      await Promise.all([...unique].map((c) => c.end()));
    },
  };
}

async function main(): Promise<void> {
  const [cmd, ...args] = process.argv.slice(2);
  const doc = loadTableMap();

  if (cmd === "gen-sql") {
    const prefixArg = args.find((a) => a.startsWith("--staging-prefix="))?.split("=")[1];
    console.log(generateStagingInitSql(prefixArg ?? "cutover_staging"));
    for (const svc of doc.import_order) {
      const stmts = generateServiceSql(doc, svc, { stagingPrefix: prefixArg });
      console.log(`\n-- service: ${svc} (${stmts.length} tables)`);
      for (const s of stmts) console.log(`-- ${s.source} -> ${s.target}\n${s.selectSql};`);
    }
    return;
  }

  if (cmd === "freeze") {
    const url = process.env.SOURCE_DB_URL ?? requireEnv("PROD_DB_URL");
    const sql = connect(url);
    try {
      const rep = await freezeSupabase(sql, { tableMap: doc, drainWaitMs: Number(process.env.DRAIN_WAIT_MS ?? 30_000) });
      console.log(JSON.stringify(rep, null, 2));
      if (!rep.queuesDrained) process.exit(1);
    } finally {
      await sql.end();
    }
    return;
  }

  if (cmd === "unfreeze") {
    const url = process.env.SOURCE_DB_URL ?? requireEnv("PROD_DB_URL");
    const sql = connect(url);
    try {
      const rep = await unfreezeSupabase(sql);
      console.log(JSON.stringify(rep, null, 2));
    } finally {
      await sql.end();
    }
    return;
  }

  if (cmd === "load") {
    const sourceUrl = process.env.SOURCE_DB_URL ?? requireEnv("PROD_DB_URL");
    const sourceSql = connect(sourceUrl);
    const targets = targetConnections(doc);
    try {
      const totpKey = Buffer.from(requireEnv("IDENTITY_TOTP_KEY"), "base64url");
      const communityTicketKey = Buffer.from(requireEnv("COMMUNITY_TICKET_KEY"), "base64url");
      const marketWebhookKey = Buffer.from(requireEnv("MARKET_WEBHOOK_KEY"), "base64url");
      const rep = await runCutoverLoad({
        sourceSql,
        targetSqls: targets.map,
        secrets: { totpKey, communityTicketKey, marketWebhookKey },
        stagingPrefix: process.env.STAGING_PREFIX,
        tableMap: doc,
      });
      console.log(JSON.stringify(rep, null, 2));
    } finally {
      await sourceSql.end();
      await targets.close();
    }
    return;
  }

  if (cmd === "sync-files") {
    const sourceUrl = process.env.SOURCE_DB_URL ?? requireEnv("PROD_DB_URL");
    const sourceSql = connect(sourceUrl);
    const mediaSql = connect(process.env.TARGET_MEDIA_DB_URL ?? requireEnv("TARGET_DB_URL"));
    try {
      const source = supabaseStorageSource({
        sourceSql,
        supabaseUrl: requireEnv("SUPABASE_URL"),
        serviceKey: requireEnv("SUPABASE_SERVICE_KEY"),
      });
      const token = requireEnv("AZURE_STORAGE_TOKEN");
      const target = azureBlobTarget({
        blobUrl: requireEnv("MEDIA_BLOB_URL"),
        getBearerToken: async () => token,
      });
      const concurrency = process.env.SYNC_CONCURRENCY ? Number(process.env.SYNC_CONCURRENCY) : 2;
      const rep = await syncStorageFiles({ source, target, mediaSql, concurrency });
      console.log(JSON.stringify({ ...rep, manifestCount: rep.manifest.length, manifest: undefined }, null, 2));
      if (rep.failed.length > 0) process.exit(1);
    } finally {
      await sourceSql.end();
      await mediaSql.end();
    }
    return;
  }

  if (cmd === "verify") {
    const sourceUrl = process.env.SOURCE_DB_URL ?? requireEnv("PROD_DB_URL");
    const sourceSql = connect(sourceUrl);
    const targets = targetConnections(doc);
    try {
      const rep = await verifyCutover({
        sourceSql,
        targetSqls: targets.map,
        stagingPrefix: process.env.STAGING_PREFIX,
        tableMap: doc,
      });
      console.log(JSON.stringify(rep, null, 2));
      if (!rep.ok) process.exit(1);
    } finally {
      await sourceSql.end();
      await targets.close();
    }
    return;
  }

  if (cmd === "rollback") {
    const since = args.find((a) => a.startsWith("--since="))?.split("=")[1];
    if (!since) {
      console.error("Usage: rollback --since=<ISO-8601-timestamp>");
      process.exit(2);
    }
    const supabaseSql = connect(process.env.SUPABASE_DB_URL ?? requireEnv("PROD_DB_URL"));
    const targets = targetConnections(doc);
    try {
      const rep = await runReverseCopy({
        azureSqls: targets.map,
        supabaseSql,
        since,
        tableMap: doc,
      });
      console.log(JSON.stringify(rep, null, 2));
    } finally {
      await supabaseSql.end();
      await targets.close();
    }
    return;
  }

  console.error("Usage: cli.ts <gen-sql|freeze|unfreeze|load|sync-files|verify|rollback>");
  process.exit(2);
}

main().catch((err) => {
  console.error(err instanceof Error ? err.message : String(err));
  process.exit(1);
});
