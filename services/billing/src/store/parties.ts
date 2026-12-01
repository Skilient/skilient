import type { Subject } from "../domain/entitlements";
import { emptySubjects, type Card, type Ports, type SubjectFacts, type UniFacts } from "../ports";
import type { Db, Doc } from "./db";

/**
 * What billing knows about the people, organisations and universities it bills, gathered before a transaction with
 * one batch call per owner (people's ProfileCards and UniversityFacts, identity's EmailsOf, market's BillingSubjects)
 * and billing's own details. A decoration that fails leaves the answer empty: a document is still issued, without
 * the name.
 */
export interface Parties {
  subjects: SubjectFacts;
  cards: Map<string, Card>;
  emails: Map<string, string>;
  unis: Map<string, UniFacts>;
}

export const noParties = (): Parties => ({ subjects: emptySubjects(), cards: new Map(), emails: new Map(), unis: new Map() });
const settle = <T>(p: Promise<T>, fallback: T) => p.catch(() => fallback);

export interface Wanted {
  users?: readonly string[];
  orgs?: readonly string[];
  universities?: readonly string[];
  /** The caller, whose organisation and university seat market reports. */
  caller?: string | null;
  /** A staff search over organisations' names and domains. */
  query?: string;
  /** Also the users' addresses (invoices for students print them). */
  emails?: boolean;
}

export async function gather(ports: Ports, call: unknown, w: Wanted): Promise<Parties> {
  const users = [...new Set(w.users ?? [])];
  const unis = [...new Set(w.universities ?? [])];
  const needMarket = (w.orgs?.length ?? 0) > 0 || unis.length > 0 || Boolean(w.caller) || Boolean(w.query);
  const [subjects, cards, emails, facts] = await Promise.all([
    needMarket ? settle(ports.subjects({ orgIds: w.orgs ?? [], universityIds: unis, userId: w.caller ?? null, query: w.query ?? "" }, call), emptySubjects()) : Promise.resolve(emptySubjects()),
    users.length ? settle(ports.cards(users, call), new Map<string, Card>()) : Promise.resolve(new Map<string, Card>()),
    users.length && w.emails ? settle(ports.emails(users, call), new Map<string, string>()) : Promise.resolve(new Map<string, string>()),
    unis.length ? settle(ports.universityFacts(unis, call), new Map<string, UniFacts>()) : Promise.resolve(new Map<string, UniFacts>()),
  ]);
  return { subjects, cards, emails, unis: facts };
}

/** What to gather for a list of subjects (their names and, for students, their addresses). */
export function wantedFor(subjects: readonly { type: Subject; id: string | null }[], caller?: string | null): Wanted {
  const of = (t: Subject) => subjects.filter((s) => s.type === t && s.id).map((s) => s.id!);
  return { users: of("user"), orgs: of("org"), universities: of("university"), caller: caller ?? null, emails: true };
}

/** `billing_subject_name(type, id)`: the student's name, the organisation's or the university's; null when unknown. */
export function subjectName(p: Parties, type: Subject, id: string): string | null {
  if (type === "user") {
    const c = p.cards.get(id);
    return c ? c.name || c.username || "Student" : null;
  }
  if (type === "org") return p.subjects.orgs[id]?.name ?? null;
  return p.unis.get(id)?.name ?? null;
}

export interface Details {
  province: string | null;
  ntn: string | null;
  address: string | null;
}
export async function detailsOf(db: Db, id: string): Promise<Details> {
  const [d] = await db<Details[]>`select province, ntn, address from billing.details where subject_id = ${id}`;
  return d ?? { province: null, ntn: null, address: null };
}

/** `bill_to(type, id)`: who an invoice is made out to, fixed at issue. */
export async function billTo(db: Db, p: Parties, type: Subject, id: string): Promise<Doc> {
  if (type === "user") {
    const c = p.cards.get(id);
    return { name: c ? c.name || c.username : null, email: p.emails.get(id) ?? null };
  }
  const d = await detailsOf(db, id);
  if (type === "org") {
    const o = p.subjects.orgs[id];
    return { name: o?.name ?? null, address: d.address ?? o?.city ?? null, province: d.province, ntn: d.ntn, domain: o?.domain ?? null };
  }
  const u = p.unis.get(id);
  return { name: u?.name ?? null, address: d.address ?? u?.city ?? null, province: d.province, ntn: d.ntn };
}
