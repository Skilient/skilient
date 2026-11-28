import type { Ports } from "../ports";

/**
 * Documents name people with `$name:<id>` and `$username:<id>` placeholders; one people call (ProfileCards) fills
 * them all. Someone people no longer knows becomes null, as a left join on a deleted profile did.
 */
const PLACEHOLDER = /^\$(name|username):([0-9a-f-]{36})$/;

function collect(v: unknown, ids: Set<string>): void {
  if (typeof v === "string") {
    const m = PLACEHOLDER.exec(v);
    if (m) ids.add(m[2]!);
  } else if (Array.isArray(v)) for (const x of v) collect(x, ids);
  else if (v && typeof v === "object" && !(v instanceof Date)) for (const x of Object.values(v)) collect(x, ids);
}

function replace<T>(v: T, cards: Map<string, { name: string; username: string }>): T {
  if (typeof v === "string") {
    const m = PLACEHOLDER.exec(v);
    if (!m) return v;
    const c = cards.get(m[2]!);
    return (c ? (m[1] === "name" ? c.name : c.username) || null : null) as T;
  }
  if (Array.isArray(v)) return v.map((x) => replace(x, cards)) as T;
  if (v && typeof v === "object" && !(v instanceof Date)) return Object.fromEntries(Object.entries(v).map(([k, x]) => [k, replace(x, cards)])) as T;
  return v;
}

export async function fillDoc<T>(doc: T, ports: Ports, call: unknown): Promise<T> {
  const ids = new Set<string>();
  collect(doc, ids);
  if (ids.size === 0) return doc;
  let cards = new Map<string, { name: string; username: string }>();
  try {
    cards = await ports.cards([...ids], call);
  } catch {
    // Names are a decoration: a document is still served without them.
  }
  return replace(doc, cards);
}
