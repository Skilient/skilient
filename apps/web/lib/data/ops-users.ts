import "server-only";

import { dayLabel, eventTime } from "@/lib/format/time";
import { doc, isRefusal } from "@/lib/services/doc";
import { identity } from "@/lib/services/identity";
import { people } from "@/lib/services/people";
import { trust } from "@/lib/services/trust";

/**
 * /ops/users reads (PRD 5.26): search, the read-only record and view-as pages. Every read is one
 * SQL function that checks a staff role on a two-factor session; view-as pages also need a view
 * session the same staff member started, with a reason, in the last hour. None reads a chat.
 */

export interface UserHit {
  userId: string;
  name: string;
  username: string | null;
  email: string;
  role: string;
  university: string | null;
  status: string;
  githubLogin: string | null;
  restriction: string | null;
  joined: string;
}

export async function searchUsers(query: string): Promise<UserHit[]> {
  const raw = doc<
    { user_id: string; name: string; username: string | null; email: string; role: string; university: string | null; status: string; github_login?: string | null; restriction: string | null; created_at?: string }[]
  >((await (await trust()).opsUserSearch({ query })).json);
  return raw.map((u) => ({
    userId: u.user_id,
    name: u.name,
    username: u.username,
    email: u.email,
    role: u.role,
    university: u.university,
    status: u.status,
    githubLogin: u.github_login ?? null,
    restriction: u.restriction,
    joined: u.created_at ? dayLabel(u.created_at) : "",
  }));
}

export interface UserRecord {
  userId: string;
  isMe: boolean;
  account: {
    email: string;
    name: string;
    username: string | null;
    role: string;
    status: string;
    university: string | null;
    department: string | null;
    graduationYear: number | null;
    visibility: string;
    joined: string;
    lastSignIn: string | null;
    emailConfirmed: boolean;
    bannedUntil: string | null;
    deleteAfter: string | null;
    twoFactor: boolean;
    backupCodes: number;
    staffRoles: string[];
  };
  github: { login: string; githubId: number; connected: string; revoked: boolean; lastSync: { status: string; trigger: string; at: string; error: string | null } | null } | null;
  score: { total: number; tier: string | null; ranked: boolean; percentile: number | null; held: boolean; proof: number; momentum: number; adjustments: number; computed: string; formulaVersion: number } | null;
  skills: { skill: string; level: number; repos: number }[];
  credentials: Record<string, number>;
  codeChecks: { id: string; skill: string; status: string; requested: string }[];
  cvs: { id: string; code: string; version: number; issued: string; revoked: string | null; revokedReason: string | null }[];
  sanctions: { id: string; kind: string; until: string | null; reason: string; created: string; lifted: boolean; staffName: string | null }[];
  restriction: { id: string; kind: string } | null;
  appeals: { id: string; type: string; status: string; created: string }[];
  hints: { userId: string; name: string | null; why: string; restriction: string | null }[];
}

type Raw = Record<string, unknown>;
const str = (v: unknown) => (typeof v === "string" ? v : null);

/**
 * Trust's half of the record (sanctions, cases, appeals, views, the restriction in force) beside the account line
 * trust finds through people and identity, and identity's own facts (OpsAccountFacts: two-factor, backup codes,
 * last sign-in, staff roles). The rest (GitHub, score, skills, credentials, CVs) is each owner's and has no staff
 * read yet (docs/azure/trust-status.md Q3; web-status "Left for later"), so those sections stay empty.
 */
export async function getUserRecord(id: string): Promise<UserRecord | null> {
  let t: Raw;
  let found: Raw[];
  let facts: Awaited<ReturnType<Awaited<ReturnType<typeof identity>>["opsAccountFacts"]>> | null = null;
  try {
    const service = await trust();
    const [rec, hit, idf] = await Promise.all([
      service.opsUserRecord({ userId: id }),
      service.opsUserSearch({ query: id }),
      (await identity()).opsAccountFacts({ userId: id }).catch(() => null),
    ]);
    t = doc<Raw>(rec.json);
    found = doc<Raw[]>(hit.json) ?? [];
    facts = idf;
  } catch (err) {
    if (isRefusal(err, "P0002", "22P02", "22023")) return null;
    throw err;
  }
  const h = found[0];
  if (!h) return null;
  const r: Raw = {
    user_id: id,
    is_me: false,
    account: {
      email: h.email ?? "",
      name: h.name ?? t.name ?? "",
      username: h.username ?? t.username ?? null,
      role: h.role ?? "",
      status: h.status ?? "active",
      university: h.university ?? null,
      created_at: t.created_at ?? new Date(0).toISOString(),
      email_confirmed: facts?.emailConfirmed ?? true,
      two_factor: facts?.twoFactor ?? false,
      backup_codes: facts?.backupCodes ?? 0,
      last_sign_in_at: facts?.lastSignInAt || null,
      staff_roles: facts?.staffRoles ?? [],
      visibility: "",
    },
    github: null,
    score: null,
    skills: [],
    credentials: {},
    code_checks: [],
    cvs: [],
    sanctions: t.sanctions ?? [],
    restriction: t.restriction ?? null,
    appeals: t.appeals ?? [],
    hints: [],
  };

  const a = r.account as Raw;
  const g = r.github as Raw | null;
  const s = r.score as Raw | null;
  const last = g?.last_sync as Raw | null | undefined;
  return {
    userId: String(r.user_id),
    isMe: r.is_me === true,
    account: {
      email: String(a.email),
      name: String(a.name),
      username: str(a.username),
      role: String(a.role),
      status: String(a.status),
      university: str(a.university),
      department: str(a.department),
      graduationYear: typeof a.graduation_year === "number" ? a.graduation_year : null,
      visibility: String(a.visibility),
      joined: dayLabel(String(a.created_at)),
      lastSignIn: str(a.last_sign_in_at) ? eventTime(String(a.last_sign_in_at)) : null,
      emailConfirmed: a.email_confirmed === true,
      bannedUntil: str(a.banned_until) ? dayLabel(String(a.banned_until)) : null,
      deleteAfter: str(a.delete_after) ? dayLabel(String(a.delete_after)) : null,
      twoFactor: a.two_factor === true,
      backupCodes: Number(a.backup_codes ?? 0),
      staffRoles: (a.staff_roles as string[]) ?? [],
    },
    github: g
      ? {
          login: String(g.login),
          githubId: Number(g.github_id),
          connected: dayLabel(String(g.connected_at)),
          revoked: g.revoked_at != null,
          lastSync: last ? { status: String(last.status), trigger: String(last.trigger), at: eventTime(String(last.created_at)), error: str(last.error) } : null,
        }
      : null,
    score: s
      ? {
          total: Number(s.total),
          tier: str(s.tier),
          ranked: s.ranked === true,
          percentile: typeof s.percentile === "number" ? s.percentile : null,
          held: s.held === true,
          proof: Number(s.proof),
          momentum: Number(s.momentum),
          adjustments: Number(s.adjustments),
          computed: eventTime(String(s.computed_at)),
          formulaVersion: Number(s.formula_version),
        }
      : null,
    skills: ((r.skills as Raw[]) ?? []).map((k) => ({ skill: String(k.skill), level: Number(k.level), repos: Number(k.repos) })),
    credentials: (r.credentials as Record<string, number>) ?? {},
    codeChecks: ((r.code_checks as Raw[]) ?? []).map((c) => ({ id: String(c.id), skill: String(c.skill), status: String(c.status), requested: dayLabel(String(c.requested_at)) })),
    cvs: ((r.cvs as Raw[]) ?? []).map((c) => ({
      id: String(c.id),
      code: String(c.code),
      version: Number(c.version),
      issued: dayLabel(String(c.issued_at)),
      revoked: str(c.revoked_at) ? dayLabel(String(c.revoked_at)) : null,
      revokedReason: str(c.revoked_reason),
    })),
    sanctions: ((r.sanctions as Raw[]) ?? []).map((x) => ({
      id: String(x.id),
      kind: String(x.kind),
      until: str(x.until) ? eventTime(String(x.until)) : null,
      reason: String(x.reason),
      created: dayLabel(String(x.created_at)),
      lifted: x.lifted_at != null,
      staffName: str(x.staff_name),
    })),
    restriction: r.restriction ? { id: String((r.restriction as Raw).id), kind: String((r.restriction as Raw).kind) } : null,
    appeals: ((r.appeals as Raw[]) ?? []).map((x) => ({ id: String(x.id), type: String(x.type), status: String(x.status), created: dayLabel(String(x.created_at)) })),
    hints: ((r.hints as Raw[]) ?? []).map((h) => ({ userId: String(h.user_id), name: str(h.name), why: String(h.why), restriction: str(h.restriction) })),
  };
}

export const VIEW_PAGES = ["profile", "me", "cv", "opportunities", "privacy", "notifications"] as const;
export type ViewPage = (typeof VIEW_PAGES)[number];

/** One view-as page, or null when there is no view session (start one first). */
export async function getViewAsPage(userId: string, page: ViewPage): Promise<{ name: string; doc: Raw } | null> {
  try {
    const service = await trust();
    await service.opsViewAsPage({ userId, page });
    const [found, cards, rec] = await Promise.all([
      service.opsUserSearch({ query: userId }),
      (await people()).profileCards({ userIds: [userId] }).catch(() => null),
      page === "notifications" ? service.opsUserRecord({ userId }).catch(() => null) : Promise.resolve(null),
    ]);
    const card = doc<Raw[]>(found.json)?.[0] ?? {};
    const p = cards?.users[0];
    const name = String(p?.fullName || card.name || "");
    if (page === "notifications") {
      const views = (rec ? (doc<Raw>(rec.json)?.views as Raw[] | undefined) : undefined) ?? [];
      return {
        name,
        doc: {
          items: views.map((v) => ({
            type: "account_viewed",
            entity_type: "view_session",
            entity_id: v.id ?? "",
            data: { viewed_at: v.started_at ?? "", reason: v.reason ?? "" },
            created_at: v.started_at ?? "",
          })),
        },
      };
    }
    return {
      name,
      doc: {
        ...card,
        name: name || null,
        username: p?.username || card.username || null,
        university: p?.universityName || card.university || null,
        department: p?.department || null,
        graduation_year: p?.graduationYear || null,
      },
    };
  } catch (err) {
    if (isRefusal(err, "42501")) return null;
    throw err;
  }
}
