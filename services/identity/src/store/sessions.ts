import { createHmac, randomBytes } from "node:crypto";
import { appendEvents, refuse, TOKENS_REVOKED, uuidv7 } from "@skilient/platform";
import type postgres from "postgres";
import { decryptTotpSecret, encryptTotpSecret } from "../domain/totp";
import { ACCESS_TOKEN_SECONDS, type SigningKeys } from "../keys";

/**
 * Sessions (prd.md, "Sign-in and sessions"): a rotating refresh token, stored only as an HMAC with
 * `identity-refresh-pepper`; reuse of an old token after the 10-second multi-replica rotation grace ends
 * the whole session. Within 10 seconds of rotation, a reused token returns the same sealed next session
 * so concurrent requests across replicas do not log the user out (W13 Q1). The access token lives
 * 10 minutes and carries the user's token version (`tv`), the session id (`sid`) and the gate flags.
 * Revocation (decision Q11): a local sign-out ends one session; signing out elsewhere or everywhere,
 * "not me", sanctions and role changes bump the token version.
 */
type Tx = postgres.TransactionSql;

export const REFRESH_GRACE_SECONDS = 10;

export interface SessionTokens {
  accessToken: string;
  refreshToken: string;
  expiresInSeconds: number;
  sessionId: string;
  aal: "aal1" | "aal2";
}

export interface SessionContext {
  keys: SigningKeys;
  refreshPepper: string;
  /** 32-byte AES-256-GCM key (`identity-totp-key`) used to seal the next session during the 10s reuse grace. */
  totpKey?: Buffer;
  gateFlags: (tx: Tx, userId: string) => Promise<Record<string, unknown>>;
}

const hashRefresh = (pepper: string, token: string) => createHmac("sha256", pepper).update(token).digest("hex");
const newRefresh = () => randomBytes(32).toString("base64url");
const sealGrace = (key: Buffer, session: SessionTokens, tokenHash: string): Buffer =>
  encryptTotpSecret(key, Buffer.from(JSON.stringify(session), "utf8"), `refresh-grace:${tokenHash}`);
const unsealGrace = (key: Buffer, blob: Uint8Array, tokenHash: string): SessionTokens | null => {
  try {
    return JSON.parse(decryptTotpSecret(key, blob, `refresh-grace:${tokenHash}`).toString("utf8")) as SessionTokens;
  } catch {
    return null;
  }
};

async function accessToken(tx: Tx, ctx: SessionContext, userId: string, sessionId: string, aal: "aal1" | "aal2"): Promise<string> {
  const [user] = await tx<{ token_version: number }[]>`select token_version from identity.users where id = ${userId}`;
  if (!user) throw refuse("not_found", "account not found");
  const rst = await activeRestriction(tx, userId);
  return ctx.keys.sign({ sub: userId, aal, tv: user.token_version, sid: sessionId, gate: await ctx.gateFlags(tx, userId), ...(rst ? { rst } : {}) });
}

/**
 * The restriction in force, for the access token's `rst` claim (decision 2026-11-25, advisor, W2 Q10; prd.md
 * "Restriction and role flags: in the session token"): a ban before a suspension, the longest first. Every
 * service refuses a restricted user's writes from the claim (platform `refuseIfRestricted`), as today's
 * `refuse_if_restricted` trigger did. Sanctions and lifts bump the token version, so the claim is current at
 * the next token.
 */
export async function activeRestriction(tx: Tx, userId: string): Promise<{ kind: "suspend" | "ban"; until: string | null } | null> {
  const [row] = await tx<{ kind: "suspend" | "ban"; until: Date | null }[]>`
    select kind, until from identity.sanction_marks
     where user_id = ${userId} and kind in ('suspend', 'ban') and lifted_at is null and (until is null or until > now())
     order by kind = 'ban' desc, until desc nulls first limit 1`;
  return row ? { kind: row.kind, until: row.until ? row.until.toISOString() : null } : null;
}

/** Opens a session for a user who has just proved who they are. */
export async function issueSession(
  tx: Tx,
  ctx: SessionContext,
  input: { userId: string; aal: "aal1" | "aal2"; userAgent?: string | null; ipHash?: string | null },
): Promise<SessionTokens> {
  const sessionId = uuidv7();
  await tx`
    insert into identity.sessions (id, user_id, aal, user_agent, ip_hash)
    values (${sessionId}, ${input.userId}, ${input.aal}, ${input.userAgent?.slice(0, 512) ?? null}, ${input.ipHash ?? null})`;
  const refreshToken = newRefresh();
  await tx`insert into identity.refresh_tokens (token_hash, session_id, family) values (${hashRefresh(ctx.refreshPepper, refreshToken)}, ${sessionId}, ${sessionId})`;
  await tx`update identity.users set last_sign_in_at = now(), updated_at = now() where id = ${input.userId}`;
  return { accessToken: await accessToken(tx, ctx, input.userId, sessionId, input.aal), refreshToken, expiresInSeconds: ACCESS_TOKEN_SECONDS, sessionId, aal: input.aal };
}

/** Raises an existing session to aal2 after a second factor, and returns fresh tokens for it. */
export async function stepUpSession(tx: Tx, ctx: SessionContext, userId: string, sessionId: string): Promise<SessionTokens> {
  const done = await tx`update identity.sessions set aal = 'aal2', last_seen_at = now() where id = ${sessionId} and user_id = ${userId} and revoked_at is null`;
  if (done.count !== 1) throw refuse("not_signed_in", "session_ended");
  await tx`update identity.refresh_tokens set used_at = now() where session_id = ${sessionId} and used_at is null`;
  const refreshToken = newRefresh();
  await tx`insert into identity.refresh_tokens (token_hash, session_id, family) values (${hashRefresh(ctx.refreshPepper, refreshToken)}, ${sessionId}, ${sessionId})`;
  return { accessToken: await accessToken(tx, ctx, userId, sessionId, "aal2"), refreshToken, expiresInSeconds: ACCESS_TOKEN_SECONDS, sessionId, aal: "aal2" };
}

/**
 * Rotates a refresh token. A token reused within 10 seconds of its rotation returns the same sealed next
 * session (W13 Q1: concurrent refreshes across web replicas). Reuse after the grace window means the token
 * was stolen or replayed: the whole session ends (returned as `{ reused: true }` so the caller commits that
 * before refusing). A revoked session, a banned account or an unknown token is refused.
 */
export async function refreshSession(tx: Tx, ctx: SessionContext, refreshToken: string): Promise<SessionTokens | { reused: true }> {
  if (!/^[A-Za-z0-9_-]{20,100}$/.test(refreshToken)) throw refuse("not_signed_in", "refresh_token_invalid");
  const tokenHash = hashRefresh(ctx.refreshPepper, refreshToken);
  const [row] = await tx<{
    session_id: string;
    family: string;
    used_at: Date | null;
    in_grace: boolean;
    grace_session: Uint8Array | null;
    user_id: string;
    aal: "aal1" | "aal2";
    revoked_at: Date | null;
    banned: boolean;
  }[]>`
    select r.session_id, r.family, r.used_at,
           (r.used_at is not null and r.used_at >= now() - make_interval(secs => ${REFRESH_GRACE_SECONDS})) as in_grace,
           r.grace_session,
           s.user_id, s.aal, s.revoked_at,
           coalesce(u.banned_until > now(), false) as banned
      from identity.refresh_tokens r
      join identity.sessions s on s.id = r.session_id
      join identity.users u on u.id = s.user_id
     where r.token_hash = ${tokenHash}
     for update of r, s`;
  if (!row || row.revoked_at) throw refuse("not_signed_in", "refresh_token_invalid");
  if (row.used_at) {
    if (row.in_grace && !row.banned && row.grace_session && ctx.totpKey) {
      const same = unsealGrace(ctx.totpKey, row.grace_session, tokenHash);
      if (same) return same;
    }
    // The caller commits this revocation and only then refuses: a rollback would keep the stolen session alive.
    await revokeSession(tx, row.user_id, row.session_id, "refresh_reused");
    return { reused: true };
  }
  if (row.banned) throw refuse("not_allowed", "account_banned");
  const next = newRefresh();
  const nextHash = hashRefresh(ctx.refreshPepper, next);
  const issued: SessionTokens = {
    accessToken: await accessToken(tx, ctx, row.user_id, row.session_id, row.aal),
    refreshToken: next,
    expiresInSeconds: ACCESS_TOKEN_SECONDS,
    sessionId: row.session_id,
    aal: row.aal,
  };
  const sealed = ctx.totpKey ? sealGrace(ctx.totpKey, issued, tokenHash) : null;
  await tx`update identity.refresh_tokens set used_at = now(), replaced_by = ${nextHash}, grace_session = ${sealed} where token_hash = ${tokenHash}`;
  await tx`insert into identity.refresh_tokens (token_hash, session_id, family) values (${nextHash}, ${row.session_id}, ${row.family})`;
  await tx`update identity.sessions set last_seen_at = now() where id = ${row.session_id}`;
  return issued;
}

/** Ends one session (a local sign-out): its refresh tokens stop working at once. */
export async function revokeSession(tx: Tx, userId: string, sessionId: string, reason: string): Promise<number> {
  const done = await tx`update identity.sessions set revoked_at = now() where id = ${sessionId} and user_id = ${userId} and revoked_at is null`;
  if (done.count) await appendEvents(tx, [{ type: "session.revoked", subjects: [userId], payload: { session_id: sessionId, reason } }]);
  return done.count;
}

/**
 * Ends every session of a user except `keep`, and bumps the token version so every service refuses the
 * user's older access tokens within a second (also the kept session's: its next refresh mints a new one).
 */
export async function revokeAllSessions(tx: Tx, userId: string, reason: string, keep: string | null = null): Promise<number> {
  await tx`update identity.sessions set revoked_at = now() where user_id = ${userId} and revoked_at is null and (${keep}::uuid is null or id <> ${keep}::uuid)`;
  return bumpTokenVersion(tx, userId, reason);
}

/** Bumps the token version and tells every service (event `user.tokens_revoked`). Returns the new version. */
export async function bumpTokenVersion(tx: Tx, userId: string, reason: string): Promise<number> {
  const [row] = await tx<{ token_version: number }[]>`
    update identity.users set token_version = token_version + 1, updated_at = now() where id = ${userId} returning token_version`;
  if (!row) throw refuse("not_found", "account not found");
  await appendEvents(tx, [{ type: TOKENS_REVOKED, subjects: [userId], payload: { tv: row.token_version, reason } }]);
  return row.token_version;
}
