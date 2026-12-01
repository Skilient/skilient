import type { NewEvent } from "@skilient/platform";
import { refused, refusedWith } from "../refusals";
import { audit, entitled, limit, limitOf, publish, uniAudit, type Db, type Row, type Tx } from "./db";
import { notice } from "./notices";
import { emailDomain, fileReleased } from "./orgs";

/**
 * The university portal's core: seats (owner | admin | career | coordinator | comms) with two-factor, claims
 * (media's university-claims bucket), admin invites, domain and final-year requests (people applies the approved
 * ones), the university's own audit log, and the staff university list. Ported from 20261017000000_uni_core.sql and
 * 20261030000000_ops_wrapup.sql. Universities, domains, departments and programmes are people's: market checks the
 * seat, then calls people.
 */

export type UniRole = "owner" | "admin" | "career" | "coordinator" | "comms";
export const ALL: readonly UniRole[] = ["owner", "admin", "career", "coordinator", "comms"];
export interface Seat {
  user_id: string;
  university_id: string;
  role: UniRole;
  department_id: string | null;
}

/** university_seat.changed for content (announcement reach, university hides): the role, or null when it ends. */
export const seatChanged = (userId: string, universityId: string, role: UniRole | null): NewEvent => ({
  type: "university_seat.changed",
  subjects: [userId],
  payload: { user_id: userId, university_id: universityId, role },
});

/**
 * `private.require_uni(roles)`: signed in with two-factor, an official or faculty account at the seat's university
 * that isn't being deleted (people's copy), and a seat in one of the roles.
 */
export async function requireUni(db: Db, me: string | null, aal: string | null, roles: readonly UniRole[] = ["owner", "admin"]): Promise<Seat> {
  if (!me) throw refused("not_signed_in");
  if (aal !== "aal2") throw refused("turn_on_two_factor_sign_in_to_use_the_2");
  const [a] = await db<Seat[]>`
    select ua.user_id::text, ua.university_id::text, ua.role::text as role, ua.department_id::text
      from market.university_admins ua
      join market.members p on p.user_id = ua.user_id and p.role in ('university_admin', 'faculty') and p.university_id = ua.university_id and p.status <> 'deleting'
     where ua.user_id = ${me}`;
  if (!a || !roles.includes(a.role)) throw refused("you_don_t_have_access_to_this_part_of");
  return a;
}

/** The caller's seat at a university with one of the roles (is_uni_role_of), without refusing. */
export async function isRoleOf(db: Db, me: string | null, aal: string | null, universityId: string, roles: readonly UniRole[]): Promise<boolean> {
  if (!me || aal !== "aal2") return false;
  const [r] = await db`select 1 from market.university_admins where user_id = ${me} and university_id = ${universityId} and role::text = any(${[...roles]}::text[])`;
  return Boolean(r);
}

export async function seatCount(db: Db, universityId: string): Promise<number> {
  const [r] = await db<{ n: number }[]>`
    select ((select count(*) from market.university_admins a where a.university_id = ${universityId})
          + (select count(*) from market.university_admin_invites i where i.university_id = ${universityId} and i.used_at is null and i.revoked_at is null and i.expires_at > now()))::int as n`;
  return r!.n;
}

/** Plan facts the portal shows (`uni_entitlements`): billing's copied grants for the university. */
export async function uniEntitlements(db: Db, universityId: string): Promise<Row> {
  const rows = await db<{ key: string; value: unknown }[]>`select key, value from market.entitlements where subject_id = ${universityId}`;
  return { entitlements: Object.fromEntries(rows.map((r) => [r.key, r.value])) };
}

/** `my_uni()`: the caller's seat and university (name, slug and city as placeholders or from people). */
export async function myUni(db: Db, me: string | null, aal: string | null): Promise<Row | null> {
  if (!me || aal !== "aal2") return null;
  const [a] = await db<Seat[]>`select user_id::text, university_id::text, role::text as role, department_id::text from market.university_admins where user_id = ${me}`;
  if (!a) return null;
  const [o] = await db<{ claimed_at: Date | null }[]>`select claimed_at from market.university_owners where university_id = ${a.university_id}`;
  return {
    university_id: a.university_id,
    name: `$university:${a.university_id}`,
    slug: `$university_slug:${a.university_id}`,
    city: `$university_city:${a.university_id}`,
    role: a.role,
    department_id: a.department_id,
    department: a.department_id ? `$dept:${a.department_id}` : null,
    claimed_at: o?.claimed_at ?? null,
    is_owner: a.role === "owner",
    ...(await uniEntitlements(db, a.university_id)),
  };
}

// ---------------------------------------------------------------------------
// Claims (accounts staff decide; audited)
// ---------------------------------------------------------------------------

/**
 * `submit_uni_claim(p)`. `officialDomain` is whether the caller's email domain admits faculty at their university
 * (people), `file` media's answer for the letter.
 */
export async function submitClaim(
  tx: Tx,
  p: { me: string; aal: string | null; title: string; note: string; path: string; officialDomain: boolean; file: { stored: boolean; ownerId: string; bytes: number; mime: string } | undefined },
): Promise<string> {
  if (p.aal !== "aal2") throw refused("turn_on_two_factor_sign_in_before_you_4");
  const [m] = await tx<{ university_id: string | null }[]>`select university_id::text from market.members where user_id = ${p.me} and role = 'university_admin'`;
  const uni = m?.university_id ?? null;
  if (!uni) throw refused("only_university_official_accounts_claim");
  if (!p.officialDomain) throw refused("use_an_official_email_at_this_university");
  await tx`select pg_advisory_xact_lock(hashtextextended(${`uni-claim:${uni}`}, 0))`;
  const [owned] = await tx`select 1 from market.university_owners where university_id = ${uni}`;
  if (owned) throw refused("this_university_already_has_an_owner_ask");
  const [open] = await tx`select 1 from market.university_claims where university_id = ${uni} and status = 'pending'`;
  if (open) throw refused("a_claim_for_this_university_is_already");
  const title = p.title.trim();
  if (Array.from(title).length < 2 || Array.from(title).length > 80) throw refused("enter_your_job_title");
  if (Array.from(p.note).length > 1000) throw refused("keep_the_note_under_1_000_characters");
  if (!/^[0-9a-f-]{36}\/[0-9a-f-]{36}\.(pdf|webp)$/.test(p.path) || p.path.split("/")[0] !== p.me) throw refused("upload_the_letter_first");
  if (!p.file?.stored || p.file.ownerId !== p.me) throw refused("upload_the_letter_first");
  if (!((p.path.endsWith(".pdf") && p.file.mime === "application/pdf") || (p.path.endsWith(".webp") && p.file.mime === "image/webp"))) throw refused("upload_a_pdf_or_an_image");
  if (p.file.bytes <= 0 || p.file.bytes > 5_242_880) throw refused("letters_can_be_up_to_5_mb");
  await limit(tx, `uni_claim:${p.me}`, 5, 86_400);
  const [c] = await tx<{ id: string }[]>`
    insert into market.university_claims (university_id, requester_id, title, note, letter_path, letter_bytes)
    values (${uni}, ${p.me}, ${title}, ${p.note.trim() || null}, ${p.path}, ${p.file.bytes}) returning id::text`;
  return c!.id;
}

export async function myClaim(db: Db, me: string): Promise<Row> {
  const [m] = await db<{ university_id: string | null }[]>`select university_id::text from market.members where user_id = ${me} and role = 'university_admin'`;
  if (!m?.university_id) throw refused("only_university_official_accounts_claim");
  const [r] = await db<{ v: Row }[]>`
    select jsonb_build_object(
      'university_id', ${m.university_id}::uuid, 'university', '$university:' || ${m.university_id}::text,
      'claimed', exists (select 1 from market.university_owners o where o.university_id = ${m.university_id}),
      'is_admin', exists (select 1 from market.university_admins ua where ua.user_id = ${me}),
      'open_claim_by_other', exists (select 1 from market.university_claims c where c.university_id = ${m.university_id} and c.status = 'pending' and c.requester_id <> ${me}),
      'claims', coalesce((select jsonb_agg(jsonb_build_object('id', c.id, 'status', c.status, 'title', c.title, 'review_reason', c.review_reason,
                                                              'created_at', c.created_at, 'reviewed_at', c.reviewed_at) order by c.created_at desc)
                            from market.university_claims c where c.requester_id = ${me}), '[]'::jsonb)) as v`;
  return r!.v;
}

/** Makes someone the owner of a university's portal (a claim approved or staff's assignment). */
async function makeOwner(tx: Tx, universityId: string, userId: string, invitedBy: string | null): Promise<void> {
  await tx`insert into market.university_admins (user_id, university_id, role, invited_by) values (${userId}, ${universityId}, 'owner', ${invitedBy})`;
  await tx`insert into market.university_owners (university_id, owner_id) values (${universityId}, ${userId})`;
  await publish(tx, [seatChanged(userId, universityId, "owner")]);
}

export async function decideClaim(tx: Tx, p: { me: string; id: string; approve: boolean; reason: string }): Promise<void> {
  const [c] = await tx<{ university_id: string; requester_id: string; status: string }[]>`
    select university_id::text, requester_id::text, status::text from market.university_claims where id = ${p.id} for update`;
  if (!c) throw refused("claim_not_found");
  if (c.status !== "pending") throw refused("this_claim_was_already_decided");
  const reason = p.reason.trim();
  if (Array.from(reason).length < 3) throw refused("give_a_reason_the_requester_can_read");
  await tx`select pg_advisory_xact_lock(hashtextextended(${`uni-claim:${c.university_id}`}, 0))`;
  if (p.approve) {
    const [owned] = await tx`select 1 from market.university_owners where university_id = ${c.university_id}`;
    if (owned) throw refused("this_university_already_has_an_owner_see");
    const [seat] = await tx`select 1 from market.university_admins where user_id = ${c.requester_id}`;
    if (seat) throw refused("the_requester_already_has_a_portal_seat");
    await makeOwner(tx, c.university_id, c.requester_id, null);
  }
  const to = p.approve ? "approved" : "rejected";
  await tx`update market.university_claims set status = ${to}, review_reason = ${reason}, reviewed_by = ${p.me}, reviewed_at = now() where id = ${p.id}`;
  await audit(tx, {
    staffId: p.me,
    action: p.approve ? "uni.claim_approve" : "uni.claim_reject",
    targetType: "university",
    targetId: c.university_id,
    reason,
    before: { claim: p.id, status: "pending" },
    after: { claim: p.id, status: to },
  });
  await publish(tx, [notice({ user: c.requester_id, actor: null, type: "uni_claim_decided", entityType: "university", entityId: c.university_id, data: { approved: p.approve, claim_id: p.id } })]);
}

/** `ops_uni_queue(q)`: claims, domain and final-year requests, and claimed universities (names filled by people). */
export async function opsQueue(db: Db, q: string | null, claimedIds: string[] | null): Promise<Row> {
  const [r] = await db<{ v: Row }[]>`
    select jsonb_build_object(
      'claims', coalesce((select jsonb_agg(jsonb_build_object('id', c.id, 'university', '$university:' || c.university_id, 'requester', '$name:' || c.requester_id,
                                                              'email', '$email:' || c.requester_id, 'title', c.title, 'created_at', c.created_at) order by c.created_at)
                            from market.university_claims c where c.status = 'pending'), '[]'::jsonb),
      'domains', coalesce((select jsonb_agg(jsonb_build_object('id', r.id, 'university', '$university:' || r.university_id, 'domain', r.domain, 'kind', r.kind,
                                                               'reason', r.reason, 'created_at', r.created_at) order by r.created_at)
                             from market.university_domain_requests r where r.status = 'pending'), '[]'::jsonb),
      'batches', coalesce((select jsonb_agg(jsonb_build_object('id', r.id, 'university', '$university:' || r.university_id, 'batch_year', r.batch_year,
                                                               'current', '$final_year:' || r.university_id, 'reason', r.reason, 'created_at', r.created_at) order by r.created_at)
                             from market.final_year_batch_requests r where r.status = 'pending'), '[]'::jsonb),
      'claimed', coalesce((select jsonb_agg(jsonb_build_object('id', o.university_id, 'name', '$university:' || o.university_id, 'owner', '$name:' || o.owner_id,
                                                               'claimed_at', o.claimed_at, 'plan', null) order by o.claimed_at)
                             from market.university_owners o where ${q === null} or o.university_id = any(${claimedIds ?? []}::uuid[])), '[]'::jsonb)) as v`;
  return r!.v;
}

export async function opsClaim(db: Db, id: string): Promise<Row> {
  const [r] = await db<{ v: Row }[]>`
    select jsonb_build_object(
      'id', c.id, 'university_id', c.university_id, 'university', '$university:' || c.university_id,
      'claimed', exists (select 1 from market.university_owners o where o.university_id = c.university_id),
      'domains', '$domains:' || c.university_id, 'requester', '$name:' || c.requester_id, 'email', '$email:' || c.requester_id,
      'title', c.title, 'note', c.note, 'letter_path', case when c.letter_deleted_at is null then c.letter_path end,
      'letter_type', case when c.letter_path like '%.pdf' then 'pdf' else 'image' end, 'status', c.status, 'review_reason', c.review_reason,
      'created_at', c.created_at, 'reviewed_at', c.reviewed_at, 'has_two_factor', '$two_factor:' || c.requester_id) as v
      from market.university_claims c where c.id = ${id}`;
  if (!r) throw refused("claim_not_found");
  return r.v;
}

// ---------------------------------------------------------------------------
// Seats and invites
// ---------------------------------------------------------------------------

/**
 * `invite_uni_admin(email, role, department, token_hash)`. `officialDomain` (people) and `hasSeat` (whether the
 * address's account already has a seat: identity resolves it, market checks) are read by the handler;
 * `departmentOk` whether the department is one of the university's (people).
 */
export async function inviteAdmin(
  tx: Tx,
  p: { seat: Seat; email: string; role: UniRole; departmentId: string | null; tokenHash: string; officialDomain: boolean; departmentOk: boolean; inviteeId: string | null },
): Promise<string> {
  if (!p.role || p.role === "owner" || !ALL.includes(p.role)) throw refused("pick_a_role_admin_career_office");
  const email = p.email.trim().toLowerCase();
  if (!/^[^@\s]+@[^@\s]+$/.test(email) || email.length > 254) throw refused("enter_a_valid_email_address");
  if (!/^[0-9a-f]{64}$/.test(p.tokenHash)) throw refused("invalid_invite");
  if (!p.officialDomain) throw refused("invite_an_official_email_at_your");
  if ((p.role === "coordinator") !== (p.departmentId !== null) || (p.departmentId && !p.departmentOk)) throw refused("a_department_coordinator_needs_one_of");
  await limit(tx, `uni_invite:${p.seat.user_id}`, 30, 86_400);
  await tx`select pg_advisory_xact_lock(hashtextextended(${`uni-seats:${p.seat.university_id}`}, 0))`;
  if (p.inviteeId) {
    const [seat] = await tx`select 1 from market.university_admins where user_id = ${p.inviteeId}`;
    if (seat) throw refused("that_person_already_has_a_university");
  }
  await tx`
    update market.university_admin_invites set revoked_at = now()
     where university_id = ${p.seat.university_id} and email = ${email} and used_at is null and revoked_at is null`;
  const cap = await limitOf(tx, p.seat.university_id, "uni.admin_seats");
  if (cap === null || (await seatCount(tx, p.seat.university_id)) >= cap) throw refused("your_university_s_plan_has_no_free_admin");
  const [i] = await tx<{ id: string }[]>`
    insert into market.university_admin_invites (university_id, email, role, department_id, token_hash, invited_by, expires_at)
    values (${p.seat.university_id}, ${email}, ${p.role}, ${p.departmentId}, ${p.tokenHash}, ${p.seat.user_id}, now() + interval '7 days') returning id::text`;
  await uniAudit(tx, { universityId: p.seat.university_id, actorId: p.seat.user_id, action: "admin.invite", targetType: "invite", targetId: i!.id, detail: { email, role: p.role } });
  return i!.id;
}

/** `accept_uni_invite(id)`. `email` is the caller's address (identity). */
export async function acceptInvite(tx: Tx, p: { me: string; aal: string | null; email: string; id: string }): Promise<string> {
  if (p.aal !== "aal2") throw refused("turn_on_two_factor_sign_in_before_you_2");
  const [i] = await tx<{ id: string; university_id: string; email: string; role: UniRole; department_id: string | null; invited_by: string | null; dead: boolean }[]>`
    select id::text, university_id::text, email, role::text as role, department_id::text, invited_by::text,
           (used_at is not null or revoked_at is not null or expires_at <= now()) as dead
      from market.university_admin_invites where id = ${p.id} for update`;
  if (!i || i.email !== p.email.toLowerCase()) throw refused("invite_not_found");
  if (i.dead) throw refused("this_invite_has_expired_or_was_already");
  const [ok] = await tx`
    select 1 from market.members where user_id = ${p.me} and role in ('university_admin', 'faculty') and university_id = ${i.university_id} and status <> 'deleting'`;
  if (!ok) throw refused("only_staff_or_faculty_accounts_at_this");
  const [seat] = await tx`select 1 from market.university_admins where user_id = ${p.me}`;
  if (seat) throw refused("you_already_have_a_university_portal");
  await tx`update market.university_admin_invites set used_at = now() where id = ${i.id}`;
  await tx`
    insert into market.university_admins (user_id, university_id, role, department_id, invited_by)
    values (${p.me}, ${i.university_id}, ${i.role}, ${i.department_id}, ${i.invited_by})`;
  await uniAudit(tx, { universityId: i.university_id, actorId: p.me, action: "admin.join", targetType: "admin", targetId: p.me, detail: { role: i.role } });
  const events: NewEvent[] = [seatChanged(p.me, i.university_id, i.role)];
  if (i.invited_by) events.push(notice({ user: i.invited_by, actor: p.me, type: "uni_admin_joined", entityType: "university", entityId: i.university_id }));
  await publish(tx, events);
  return i.university_id;
}

export async function invitePreview(db: Db, tokenHash: string): Promise<Row | null> {
  const [r] = await db<{ v: Row }[]>`
    select jsonb_build_object('university', '$university:' || i.university_id, 'university_id', i.university_id, 'email', i.email, 'role', i.role) as v
      from market.university_admin_invites i where i.token_hash = ${tokenHash} and i.used_at is null and i.revoked_at is null and i.expires_at > now()`;
  return r?.v ?? null;
}

export async function myInvites(db: Db, me: string, email: string): Promise<Row[]> {
  const [r] = await db<{ v: Row[] }[]>`
    select coalesce(jsonb_agg(jsonb_build_object('id', i.id, 'university', '$university:' || i.university_id, 'role', i.role,
             'department', case when i.department_id is not null then '$dept:' || i.department_id end, 'expires_at', i.expires_at) order by i.created_at desc), '[]'::jsonb) as v
      from market.university_admin_invites i join market.members pr on pr.user_id = ${me} and pr.role in ('university_admin', 'faculty') and pr.university_id = i.university_id
     where i.email = ${email.toLowerCase()} and i.used_at is null and i.revoked_at is null and i.expires_at > now()`;
  return r!.v;
}

export async function revokeInvite(tx: Tx, seat: Seat, id: string): Promise<void> {
  const r = await tx`
    update market.university_admin_invites set revoked_at = now() where id = ${id} and university_id = ${seat.university_id} and used_at is null and revoked_at is null`;
  if (r.count === 0) throw refused("invite_not_found");
  await uniAudit(tx, { universityId: seat.university_id, actorId: seat.user_id, action: "admin.invite_revoke", targetType: "invite", targetId: id });
}

/** `remove_uni_admin(user)`: owners and admins remove others; anyone but the owner may leave. */
export async function removeAdmin(tx: Tx, seat: Seat, userId: string): Promise<void> {
  const [x] = await tx<{ role: UniRole }[]>`select role::text as role from market.university_admins where user_id = ${userId} and university_id = ${seat.university_id} for update`;
  if (!x) throw refused("admin_not_found");
  if (x.role === "owner") throw refused("transfer_ownership_before_the_owner");
  await tx`delete from market.university_admins where user_id = ${userId}`;
  await uniAudit(tx, { universityId: seat.university_id, actorId: seat.user_id, action: "admin.remove", targetType: "admin", targetId: userId, detail: { role: x.role } });
  await publish(tx, [seatChanged(userId, seat.university_id, null)]);
}

export async function setAdminRole(tx: Tx, p: { seat: Seat; userId: string; role: UniRole; departmentId: string | null; departmentOk: boolean }): Promise<void> {
  const [x] = await tx<{ role: UniRole }[]>`select role::text as role from market.university_admins where user_id = ${p.userId} and university_id = ${p.seat.university_id} for update`;
  if (!x) throw refused("admin_not_found");
  if (x.role === "owner" || p.role === "owner") throw refused("the_owner_changes_only_through_a");
  if (!ALL.includes(p.role)) throw refused("invalid_input");
  if ((p.role === "coordinator") !== (p.departmentId !== null) || (p.departmentId && !p.departmentOk)) throw refused("a_department_coordinator_needs_one_of");
  await tx`update market.university_admins set role = ${p.role}, department_id = ${p.departmentId} where user_id = ${p.userId}`;
  await uniAudit(tx, { universityId: p.seat.university_id, actorId: p.seat.user_id, action: "admin.role", targetType: "admin", targetId: p.userId, detail: { from: x.role, to: p.role } });
  await publish(tx, [seatChanged(p.userId, p.seat.university_id, p.role)]);
}

export async function transferOwnership(tx: Tx, seat: Seat, userId: string): Promise<void> {
  if (userId === seat.user_id) throw refused("you_already_own_this_university_s_portal");
  await tx`select pg_advisory_xact_lock(hashtextextended(${`uni-seats:${seat.university_id}`}, 0))`;
  const [x] = await tx`select 1 from market.university_admins where user_id = ${userId} and university_id = ${seat.university_id} and role = 'admin'`;
  if (!x) throw refused("make_them_an_admin_first");
  await tx`update market.university_admins set role = 'admin' where user_id = ${seat.user_id}`;
  await tx`update market.university_admins set role = 'owner', department_id = null where user_id = ${userId}`;
  await tx`
    insert into market.university_owners (university_id, owner_id) values (${seat.university_id}, ${userId})
    on conflict (university_id) do update set owner_id = excluded.owner_id`;
  await uniAudit(tx, { universityId: seat.university_id, actorId: seat.user_id, action: "admin.transfer_ownership", targetType: "admin", targetId: userId, detail: { from: seat.user_id } });
  await publish(tx, [seatChanged(seat.user_id, seat.university_id, "admin"), seatChanged(userId, seat.university_id, "owner")]);
}

export async function adminsList(db: Db, universityId: string): Promise<Row> {
  const [r] = await db<{ v: Row }[]>`
    select jsonb_build_object(
      'admins', coalesce((select jsonb_agg(jsonb_build_object('user_id', x.user_id, 'name', '$name:' || x.user_id, 'email', '$email:' || x.user_id, 'role', x.role,
                                                              'department_id', x.department_id, 'department', case when x.department_id is not null then '$dept:' || x.department_id end,
                                                              'since', x.created_at) order by (x.role = 'owner') desc, x.created_at)
                            from market.university_admins x where x.university_id = ${universityId}), '[]'::jsonb),
      'invites', coalesce((select jsonb_agg(jsonb_build_object('id', i.id, 'email', i.email, 'role', i.role, 'department', case when i.department_id is not null then '$dept:' || i.department_id end,
                                                               'expires_at', i.expires_at,
                                                               'state', case when i.used_at is not null then 'accepted' when i.revoked_at is not null then 'revoked'
                                                                             when i.expires_at <= now() then 'expired' else 'pending' end) order by i.created_at desc)
                             from (select * from market.university_admin_invites where university_id = ${universityId} order by created_at desc limit 50) i), '[]'::jsonb)) as v`;
  return { seats_limit: await limitOf(db, universityId, "uni.admin_seats"), seats_used: await seatCount(db, universityId), ...r!.v };
}

// ---------------------------------------------------------------------------
// Domain and final-year requests (accounts staff decide; people applies the approved change)
// ---------------------------------------------------------------------------
export async function requestDomain(tx: Tx, p: { seat: Seat; domain: string; kind: string; reason: string; personal: boolean; ownDomains: string[] }): Promise<string> {
  const domain = p.domain.trim().toLowerCase();
  if (!/^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?(\.[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?)+$/.test(domain) || domain.length > 253) throw refused("enter_a_domain_like_students_example_edu");
  if (p.personal) throw refused("a_public_email_domain_can_t_be_a");
  if (p.ownDomains.includes(domain)) throw refused("your_university_already_uses_this_domain");
  const [open] = await tx`select 1 from market.university_domain_requests where domain = ${domain} and status = 'pending'`;
  if (open) throw refused("this_domain_is_already_waiting_for");
  const reason = p.reason.trim();
  if (Array.from(reason).length < 3 || Array.from(reason).length > 500) throw refused("say_who_uses_this_domain_3_to_500");
  const kind = ["student", "faculty", "both"].includes(p.kind) ? p.kind : "both";
  await limit(tx, `uni_domain:${p.seat.university_id}`, 10, 86_400);
  const [r] = await tx<{ id: string }[]>`
    insert into market.university_domain_requests (university_id, domain, kind, reason, requested_by)
    values (${p.seat.university_id}, ${domain}, ${kind}, ${reason}, ${p.seat.user_id}) returning id::text`;
  await uniAudit(tx, { universityId: p.seat.university_id, actorId: p.seat.user_id, action: "domain.request", targetType: "domain", targetId: domain, detail: { kind: p.kind || null } });
  return r!.id;
}

export interface DomainRequest {
  university_id: string;
  domain: string;
  kind: string;
  requested_by: string | null;
}
/** The pending request a decision is about (locked), or the stack's refusals. */
export async function pendingDomain(tx: Tx, id: string, reason: string): Promise<DomainRequest> {
  const [r] = await tx<(DomainRequest & { status: string })[]>`
    select university_id::text, domain, kind::text, requested_by::text, status::text from market.university_domain_requests where id = ${id} for update`;
  if (!r) throw refused("request_not_found");
  if (r.status !== "pending") throw refused("this_request_was_already_decided");
  if (Array.from(reason.trim()).length < 3) throw refused("give_a_reason_the_university_can_read");
  return r;
}

/** `decide_uni_domain(id, approve, reason)`: people has already added an approved domain (OpsAddUniDomain). */
export async function decideDomain(tx: Tx, p: { me: string; id: string; approve: boolean; reason: string; r: DomainRequest }): Promise<void> {
  const reason = p.reason.trim();
  await tx`
    update market.university_domain_requests set status = ${p.approve ? "approved" : "rejected"}, review_reason = ${reason}, reviewed_by = ${p.me}, reviewed_at = now()
     where id = ${p.id}`;
  await audit(tx, {
    staffId: p.me,
    action: p.approve ? "uni.domain_approve" : "uni.domain_reject",
    targetType: "university",
    targetId: p.r.university_id,
    reason,
    before: null,
    after: { domain: p.r.domain, kind: p.r.kind },
  });
  if (p.r.requested_by)
    await publish(tx, [notice({ user: p.r.requested_by, actor: null, type: "uni_domain_decided", entityType: "university", entityId: p.r.university_id, data: { approved: p.approve, request_id: p.id } })]);
}

/** `uni_domains()`: people's domains and market's requests. */
export async function domainRequests(db: Db, universityId: string): Promise<Row[]> {
  const [r] = await db<{ v: Row[] }[]>`
    select coalesce(jsonb_agg(jsonb_build_object('id', r.id, 'domain', r.domain, 'kind', r.kind, 'status', r.status, 'review_reason', r.review_reason, 'created_at', r.created_at)
                              order by r.created_at desc), '[]'::jsonb) as v
      from market.university_domain_requests r where r.university_id = ${universityId}`;
  return r!.v;
}

export async function requestFinalYear(tx: Tx, seat: Seat, year: number | null, reason: string): Promise<string> {
  if (year !== null && (year < 2000 || year > 2100)) throw refused("enter_a_graduating_year");
  const why = reason.trim();
  if (Array.from(why).length < 3 || Array.from(why).length > 500) throw refused("give_a_reason_3_to_500_characters");
  const [open] = await tx`select 1 from market.final_year_batch_requests where university_id = ${seat.university_id} and status = 'pending'`;
  if (open) throw refused("a_request_is_already_waiting_for");
  const [r] = await tx<{ id: string }[]>`
    insert into market.final_year_batch_requests (university_id, batch_year, reason, requested_by) values (${seat.university_id}, ${year}, ${why}, ${seat.user_id}) returning id::text`;
  await uniAudit(tx, { universityId: seat.university_id, actorId: seat.user_id, action: "final_year.request", targetType: "university", targetId: seat.university_id, detail: { year } });
  return r!.id;
}

export interface BatchRequest {
  university_id: string;
  batch_year: number | null;
  requested_by: string | null;
}
export async function pendingBatch(tx: Tx, id: string, reason: string): Promise<BatchRequest> {
  const [r] = await tx<(BatchRequest & { status: string })[]>`
    select university_id::text, batch_year, requested_by::text, status::text from market.final_year_batch_requests where id = ${id} for update`;
  if (!r) throw refused("request_not_found");
  if (r.status !== "pending") throw refused("this_request_was_already_decided");
  if (Array.from(reason.trim()).length < 3) throw refused("give_a_reason_the_university_can_read");
  return r;
}

/** `decide_final_year_batch(id, approve, reason)`: people has set an approved year (OpsSetFinalYearBatch); `before` is its old value. */
export async function decideBatch(tx: Tx, p: { me: string; id: string; approve: boolean; reason: string; r: BatchRequest; before: number | null }): Promise<void> {
  const reason = p.reason.trim();
  await tx`
    update market.final_year_batch_requests set status = ${p.approve ? "approved" : "rejected"}, review_reason = ${reason}, reviewed_by = ${p.me}, reviewed_at = now()
     where id = ${p.id}`;
  await audit(tx, {
    staffId: p.me,
    action: p.approve ? "uni.final_year_approve" : "uni.final_year_reject",
    targetType: "university",
    targetId: p.r.university_id,
    reason,
    before: { final_year_batch: p.before },
    after: { final_year_batch: p.approve ? p.r.batch_year : p.before },
  });
  if (p.r.requested_by)
    await publish(tx, [notice({ user: p.r.requested_by, actor: null, type: "uni_batch_decided", entityType: "university", entityId: p.r.university_id, data: { approved: p.approve, request_id: p.id } })]);
}

/** `uni_audit_list()`: the last 100 entries. */
export async function auditList(db: Db, universityId: string): Promise<Row[]> {
  const [r] = await db<{ v: Row[] }[]>`
    select coalesce(jsonb_agg(jsonb_build_object('action', l.action, 'target_type', l.target_type, 'actor', case when l.actor_id is not null then '$name:' || l.actor_id end,
                                                 'detail', l.detail, 'at', l.created_at) order by l.created_at desc), '[]'::jsonb) as v
      from (select * from market.university_audit_log where university_id = ${universityId} order by created_at desc limit 100) l`;
  return r!.v;
}

// ---------------------------------------------------------------------------
// Staff: the university list and record, owner assignment (accounts; audited)
// ---------------------------------------------------------------------------
export async function seatsByUniversity(db: Db, ids: readonly string[]): Promise<Map<string, { owner: string | null; admins: number; claimed_at: Date | null }>> {
  const rows = await db<{ id: string; owner: string | null; admins: number; claimed_at: Date | null }[]>`
    select u.id::text, o.owner_id::text as owner, o.claimed_at, (select count(*)::int from market.university_admins a where a.university_id = u.id) as admins
      from unnest(${[...ids]}::uuid[]) as u(id) left join market.university_owners o on o.university_id = u.id`;
  return new Map(rows.map((r) => [r.id, r]));
}

export async function opsRecordPart(db: Db, id: string): Promise<Row> {
  const [r] = await db<{ v: Row }[]>`
    select jsonb_build_object(
      'claimed_at', (select claimed_at from market.university_owners where university_id = ${id}),
      'owner', (select jsonb_build_object('user_id', o.owner_id, 'name', '$name:' || o.owner_id) from market.university_owners o where o.university_id = ${id}),
      'admins', coalesce((select jsonb_agg(jsonb_build_object('user_id', a.user_id, 'name', '$name:' || a.user_id, 'email', '$email:' || a.user_id, 'role', a.role,
                                                              'department', case when a.department_id is not null then '$dept:' || a.department_id end, 'since', a.created_at) order by a.role, a.created_at)
                            from market.university_admins a where a.university_id = ${id}), '[]'::jsonb),
      'invites', (select count(*) from market.university_admin_invites i where i.university_id = ${id} and i.used_at is null and i.revoked_at is null and i.expires_at > now()),
      'ecosphere', (select jsonb_build_object('modules', e.modules, 'branding', e.branding, 'welcome', e.welcome, 'updated_at', e.updated_at) from market.ecosphere_config e where e.university_id = ${id}),
      'claims', coalesce((select jsonb_agg(jsonb_build_object('id', c.id, 'status', c.status, 'created_at', c.created_at) order by c.created_at desc)
                            from market.university_claims c where c.university_id = ${id}), '[]'::jsonb)) as v`;
  return r!.v;
}

/**
 * `ops_assign_uni_owner(university, email, reason)`. `account` is identity's answer for the address (id and
 * two-factor), checked against people's copy.
 */
export async function assignOwner(tx: Tx, p: { me: string; universityId: string; exists: boolean; account: { id: string; twoFactor: boolean } | null; reason: string }): Promise<string> {
  const reason = p.reason.trim();
  if (Array.from(reason).length < 3) throw refused("give_a_reason_the_mou_or_agreement_it");
  await tx`select pg_advisory_xact_lock(hashtextextended(${`uni-claim:${p.universityId}`}, 0))`;
  if (!p.exists) throw refused("university_not_found");
  const [owned] = await tx`select 1 from market.university_owners where university_id = ${p.universityId}`;
  if (owned) throw refused("this_university_already_has_an_owner_see");
  const [ok] = p.account
    ? await tx`select 1 from market.members where user_id = ${p.account.id} and role = 'university_admin' and university_id = ${p.universityId} and status = 'active'`
    : [];
  if (!p.account || !ok) throw refused("that_email_isn_t_a_university_staff");
  if (!p.account.twoFactor) throw refused("that_account_has_no_two_factor_set_up");
  const [seat] = await tx`select 1 from market.university_admins where user_id = ${p.account.id}`;
  if (seat) throw refused("that_account_already_has_a_portal_seat");
  await makeOwner(tx, p.universityId, p.account.id, p.me);
  await audit(tx, { staffId: p.me, action: "uni.owner_assign", targetType: "university", targetId: p.universityId, reason, before: { owner_id: null }, after: { owner_id: p.account.id } });
  await publish(tx, [notice({ user: p.account.id, actor: null, type: "uni_claim_decided", entityType: "university", entityId: p.universityId, data: { approved: true } })]);
  return p.account.id;
}

/** A claim's letter is released when its account goes (user.deleted) or staff delete it. */
export const letterReleased = (path: string, owner: string) => fileReleased("university-claims", path, owner);

export { emailDomain, entitled, refusedWith };

/** A seat's audit line for a change another service made after market's check (people's departments, ranking's exam periods). */
export async function uniAuditRow(tx: Tx, seat: Seat, action: string, targetType: string, targetId: string, detail: Row): Promise<void> {
  await uniAudit(tx, { universityId: seat.university_id, actorId: seat.user_id, action, targetType, targetId, detail });
}
