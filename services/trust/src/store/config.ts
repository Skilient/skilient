import { isCopiedKey, matches, portalsPayload, sameJson } from "../domain/config";
import { refused, refusedWith } from "../refusals";
import { audit, publish, type Db, type Doc, type Tx } from "./db";

/** Platform config (ported from 20261029000000_config_metrics.sql): versioned, append-only, one schema per key. */

interface KeyRow {
  key: string;
  area: string;
  description: string;
  applies: string;
  schema: Record<string, unknown>;
}

/** `ops_config_keys()`. */
export async function opsConfigKeys(db: Db): Promise<Doc[]> {
  const [r] = await db<{ v: Doc[] }[]>`
    select coalesce(jsonb_agg(jsonb_build_object(
             'key', k.key, 'area', k.area, 'description', k.description, 'applies', k.applies,
             'version', c.version, 'effective_at', c.effective_at, 'reason', c.reason,
             'staff_name', case when c.staff_id is not null then '$name:' || c.staff_id end,
             'versions', (select count(*) from trust.config x where x.key = k.key))
             order by k.area, k.key), '[]'::jsonb) as v
      from trust.config_keys k
      left join lateral (select * from trust.config c where c.key = k.key order by c.version desc limit 1) c on true`;
  return r!.v;
}

/** `ops_config_history(key)`. */
export async function opsConfigHistory(db: Db, key: string): Promise<Doc> {
  const [r] = await db<{ v: Doc | null }[]>`
    select jsonb_build_object(
      'key', k.key, 'area', k.area, 'description', k.description, 'applies', k.applies, 'schema', k.schema,
      'current', (select c.value from trust.config c where c.key = k.key order by c.version desc limit 1),
      'versions', coalesce((select jsonb_agg(jsonb_build_object('version', c.version, 'value', c.value, 'reason', c.reason,
                                                                'staff_name', case when c.staff_id is not null then '$name:' || c.staff_id end,
                                                                'effective_at', c.effective_at, 'created_at', c.created_at)
                                             order by c.version desc)
                              from trust.config c where c.key = k.key), '[]'::jsonb)) as v
      from trust.config_keys k where k.key = ${key}`;
  if (!r) throw refused("unknown_setting");
  return r.v!;
}

/** `ops_set_config(key, value, reason, expected)`: config.changed for copiers; config.portals_changed for identity. */
export async function setConfig(tx: Tx, p: { me: string; key: string; value: unknown; reason: string; expected: number }): Promise<number> {
  const reason = p.reason.trim();
  const n = Array.from(reason).length;
  if (n < 3 || n > 500) throw refused("config_reason");
  await tx`select pg_advisory_xact_lock(hashtext(${"trust.config:" + p.key}))`;
  const [k] = await tx<KeyRow[]>`select key, area, description, applies, schema from trust.config_keys where key = ${p.key}`;
  if (!k) throw refused("unknown_setting");
  const [cur] = await tx<{ version: number; value: unknown }[]>`select version, value from trust.config where key = ${p.key} order by version desc limit 1`;
  if ((cur?.version ?? null) !== p.expected) throw refusedWith("stale_version", cur?.version ?? 0);
  if (p.value === null || p.value === undefined || !matches(k.key, k.schema, p.value)) throw refused("bad_shape");
  if (cur && sameJson(cur.value, p.value)) throw refused("config_unchanged");
  const version = (cur?.version ?? 0) + 1;
  const [row] = await tx<{ effective_at: Date }[]>`
    insert into trust.config (key, version, value, reason, staff_id) values (${p.key}, ${version}, ${JSON.stringify(p.value)}::text::jsonb, ${reason}, ${p.me})
    returning effective_at`;
  await audit(tx, {
    staffId: p.me,
    action: "config.set",
    targetType: "config",
    targetId: p.key,
    reason,
    before: { version: cur?.version ?? null, value: cur?.value ?? null },
    after: { version, value: p.value, applies: k.applies },
  });
  const events = isCopiedKey(p.key) ? [{ type: "config.changed", subjects: [], payload: { key: p.key, version, value: p.value as never, effective_at: row!.effective_at.toISOString() } }] : [];
  const portals = p.key === "portals.enabled" ? portalsPayload(p.value) : null;
  if (portals) events.push({ type: "config.portals_changed", subjects: [], payload: portals as never });
  await publish(tx, events);
  return version;
}

/** Current values (all keys, or the asked ones). */
export async function configValues(db: Db, keys: string[]): Promise<{ key: string; version: number; value: unknown }[]> {
  return db<{ key: string; version: number; value: unknown }[]>`
    select distinct on (c.key) c.key, c.version, c.value from trust.config c
     where ${keys.length === 0} or c.key = any(${keys}::text[])
     order by c.key, c.version desc`.then((r) => [...r]);
}

/** One key's current value (trust's own reads: alerts.limits, alerts.recipients, analytics.muted_events). */
export async function configValue<T>(db: Db, key: string, fallback: T): Promise<T> {
  const [r] = await db<{ value: T }[]>`select value from trust.config where key = ${key} order by version desc limit 1`;
  return r ? r.value : fallback;
}
