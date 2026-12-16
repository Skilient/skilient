import { createHash } from "node:crypto";
import type { NewEvent } from "@skilient/platform";
import { refused, refusedWith } from "../refusals";
import { audit, config, entitled, limit, limitOf, publish, recruitLimits, type Db, type Row, type Tx } from "./db";
import { notice } from "./notices";

/**
 * Recruiter organisations: setup, members and invites, the company's verification by accounts staff, spam review,
 * registration documents, the throttle. Ported from 20261013000000_recruiter_orgs.sql, ..16_recruiter_api.sql (spam)
 * and 20261030000000_ops_wrapup.sql (documents), each at its latest definition.
 */

export type OrgRole = "admin" | "recruiter" | "billing";
export interface OrgSeat {
  orgId: string;
  role: OrgRole;
  status: string;
  orgStatus: string;
  domain: string;
}

/** The caller's active seat (one organisation per account), or undefined. */
export async function seatOf(db: Db, me: string): Promise<OrgSeat | undefined> {
  const [r] = await db<{ org_id: string; role: OrgRole; status: string; org_status: string; domain: string }[]>`
    select m.org_id::text, m.role::text as role, m.status, o.status::text as org_status, o.domain
      from market.org_members m join market.organizations o on o.id = m.org_id
     where m.user_id = ${me}`;
  return r && { orgId: r.org_id, role: r.role, status: r.status, orgStatus: r.org_status, domain: r.domain };
}

/**
 * `private.require_org(roles, need_verified)`: signed in with two-factor, a recruiter account (people's copy), an
 * active seat in one of the roles, and a verified organisation unless the area works before verification.
 */
export async function requireOrg(db: Db, me: string | null, aal: string | null, roles: readonly OrgRole[] = ["admin", "recruiter"], needVerified = true): Promise<string> {
  if (!me) throw refused("not_signed_in");
  if (aal !== "aal2") throw refused("turn_on_two_factor_sign_in_to_use_the");
  const [r] = await db<{ org_id: string; status: string }[]>`
    select m.org_id::text, o.status::text as status
      from market.org_members m
      join market.organizations o on o.id = m.org_id
      join market.members p on p.user_id = m.user_id and p.role = 'recruiter'
     where m.user_id = ${me} and m.status = 'active' and m.role::text = any(${[...roles]}::text[])`;
  if (!r) throw refused("you_don_t_have_access_to_this");
  if (needVerified && r.status !== "verified") throw refused("your_organisation_isn_t_verified_yet");
  return r.org_id;
}

export const slugify = (name: string | null) =>
  (name ?? "")
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, "-")
    .replace(/^-+|-+$/g, "")
    .slice(0, 50);
export const hostOf = (url: string) => {
  const m = /^https:\/\/([^/:?#]+)/.exec(url);
  return m ? m[1]!.toLowerCase().replace(/^www\./, "") : null;
};
export const emailDomain = (email: string | null) => {
  const m = /@([^@]+)$/.exec((email ?? "").trim());
  return m ? m[1]!.toLowerCase() || null : null;
};
const md5 = (s: string) => createHash("md5").update(s).digest("hex");

/** org.member_changed for identity's recruiter gate and community's org_members copy. */
export const memberChanged = (userId: string, domain: string | null, orgId?: string | null, active?: boolean): NewEvent => ({
  type: "org.member_changed",
  subjects: [userId],
  payload: {
    user_id: userId,
    org_domain: domain,
    org_id: orgId ?? null,
    active: active ?? domain !== null,
  },
});

/** org.status_changed for community, credentials, and ranking copies of outside organisations (scope 4.6). */
export const orgStatusChanged = (o: {
  id: string;
  name: string;
  slug: string;
  logo_path?: string | null;
  status: string;
  verified_at?: Date | string | null;
}): NewEvent => ({
  type: "org.status_changed",
  subjects: [o.id],
  payload: {
    org_id: o.id,
    title: o.name,
    slug: o.slug,
    logo_path: o.logo_path ?? null,
    status: o.status,
    verified_at: o.verified_at ? new Date(o.verified_at).toISOString() : null,
  },
});

/** `private.org_seat_count(org)`: active non-billing seats and open non-billing invites. */
export async function seatCount(db: Db, orgId: string): Promise<number> {
  const [r] = await db<{ n: number }[]>`
    select ((select count(*) from market.org_members m where m.org_id = ${orgId} and m.status = 'active' and m.role <> 'billing')
          + (select count(*) from market.org_invites i
              where i.org_id = ${orgId} and i.used_at is null and i.revoked_at is null and i.expires_at > now() and i.role <> 'billing'))::int as n`;
  return r!.n;
}

// ---------------------------------------------------------------------------
// Setup and the caller's organisation
// ---------------------------------------------------------------------------
export interface OrgInput {
  name?: string;
  website?: string;
  size?: string;
  industry?: string;
  city?: string;
  signer_role?: string;
  linkedin_url?: string;
  registration_number?: string;
}

/**
 * `create_organization(p)`. `email` is the caller's confirmed address (identity), `universityDomain` whether its
 * domain belongs to a university (people) and `personal` whether it is a public provider's (identity).
 */
export async function createOrganization(
  tx: Tx,
  p: { me: string; aal: string | null; email: string; personal: boolean; universityDomain: boolean; input: OrgInput },
): Promise<string> {
  if (p.aal !== "aal2") throw refused("turn_on_two_factor_sign_in_before_you_3");
  const [m] = await tx<{ role: string }[]>`select role from market.members where user_id = ${p.me}`;
  if (m?.role !== "recruiter") throw refused("only_recruiter_accounts_set_up");
  const [seat] = await tx`select 1 from market.org_members where user_id = ${p.me}`;
  if (seat) throw refused("you_already_belong_to_an_organisation");
  await limit(tx, `org_create:${p.me}`, 5, 86_400);
  const domain = emailDomain(p.email.toLowerCase());
  if (!domain || p.personal || p.universityDomain) throw refused("use_your_company_email_address");
  const [dup] = await tx`select 1 from market.organizations where domain = ${domain}`;
  if (dup) throw refused("this_company_domain_already_has_an");
  const t = (s: string | undefined) => (s ?? "").trim();
  const name = t(p.input.name);
  const website = t(p.input.website);
  if (Array.from(name).length < 2 || Array.from(name).length > 80) throw refused("enter_the_company_name");
  if (!/^https:\/\/\S+$/.test(website) || Array.from(website).length > 200) throw refused("enter_the_company_website_starting_with");
  const host = hostOf(website);
  if (!host || !(host === domain || host.endsWith(`.${domain}`) || domain.endsWith(`.${host}`))) throw refusedWith("the_website_must_match_your_work_email", domain);
  if (!["1-10", "11-50", "51-200", "201-1000", "1000+"].includes(p.input.size ?? "")) throw refused("pick_the_company_size");
  const len = (s: string) => Array.from(t(s)).length;
  if ([p.input.industry, p.input.city, p.input.signer_role].some((x) => len(x ?? "") < 2 || len(x ?? "") > 60)) throw refused("enter_the_industry_city_and_your_role_at");
  let base = slugify(name) || null;
  if (!base || base.length < 3) base = `company-${md5(domain).slice(0, 6)}`;
  let slug = base;
  for (let n = 2; ; n++) {
    const [taken] = await tx`select 1 from market.organizations where slug = ${slug}`;
    if (!taken) break;
    slug = `${base.slice(0, 50)}-${n}`;
  }
  const opt = (s: string | undefined) => t(s) || null;
  const [o] = await tx<{ id: string }[]>`
    insert into market.organizations (slug, name, domain, website, industry, size, city, locations, linkedin_url, registration_number, signer_role, created_by)
    values (${slug}, ${name}, ${domain}, ${website}, ${t(p.input.industry)}, ${p.input.size!}, ${t(p.input.city)}, ${[t(p.input.city)]}::text[],
            ${opt(p.input.linkedin_url)}, ${opt(p.input.registration_number)}, ${t(p.input.signer_role)}, ${p.me})
    returning id::text`;
  await tx`insert into market.org_members (org_id, user_id, role) values (${o!.id}, ${p.me}, 'admin')`;
  await publish(tx, [
    memberChanged(p.me, domain, o!.id, true),
    orgStatusChanged({ id: o!.id, name, slug, logo_path: null, status: "pending", verified_at: null }),
  ]);
  return o!.id;
}

/** `my_org()`: the caller's organisation and seat, or null. */
export async function myOrg(db: Db, me: string | null): Promise<Row | null> {
  if (!me) return null;
  const [r] = await db<{ v: Row }[]>`
    select jsonb_build_object(
             'id', o.id, 'slug', o.slug, 'name', o.name, 'domain', o.domain, 'status', o.status,
             'status_reason', o.status_reason, 'role', m.role, 'member_status', m.status,
             'website', o.website, 'industry', o.industry, 'size', o.size, 'city', o.city,
             'about', o.about, 'locations', to_jsonb(o.locations), 'linkedin_url', o.linkedin_url) as v
      from market.org_members m join market.organizations o on o.id = m.org_id
     where m.user_id = ${me}`;
  return r?.v ?? null;
}

// ---------------------------------------------------------------------------
// Members and invites
// ---------------------------------------------------------------------------

/**
 * `invite_org_member(email, role, token_hash)`. `personal` (identity) says whether the address is a public
 * provider's; `teamEmails` are the addresses of the organisation's active members (identity, one call).
 */
export async function inviteMember(
  tx: Tx,
  p: { me: string; orgId: string; email: string; role: OrgRole; tokenHash: string; personal: boolean; teamEmails: readonly string[] },
): Promise<string> {
  const email = p.email.trim().toLowerCase();
  if (!/^[^@\s]+@[^@\s]+$/.test(email) || email.length > 254) throw refused("enter_a_valid_email_address");
  if (!/^[0-9a-f]{64}$/.test(p.tokenHash)) throw refused("invalid_invite");
  if (!["admin", "recruiter", "billing"].includes(p.role)) throw refused("invalid_input");
  const [o] = await tx<{ domain: string }[]>`select domain from market.organizations where id = ${p.orgId}`;
  const domain = emailDomain(email);
  if (p.personal) throw refused("invite_a_work_email_address_not_a");
  if (domain !== o!.domain) throw refusedWith("teammates_must_use_an_email_address", o!.domain);
  await limit(tx, `org_invite:${p.me}`, 30, 86_400);
  await tx`select pg_advisory_xact_lock(hashtextextended(${`org-seats:${p.orgId}`}, 0))`;
  if (p.teamEmails.map((e) => e.toLowerCase()).includes(email)) throw refused("that_person_is_already_on_your_team");
  const seats = await limitOf(tx, p.orgId, "seats");
  if (seats === null || (await seatCount(tx, p.orgId)) >= seats) throw refused("your_plan_has_no_free_seats");
  await tx`update market.org_invites set revoked_at = now() where org_id = ${p.orgId} and email = ${email} and used_at is null and revoked_at is null`;
  const days = (await recruitLimits(tx)).invite_days;
  const [i] = await tx<{ id: string }[]>`
    insert into market.org_invites (org_id, email, role, token_hash, invited_by, expires_at)
    values (${p.orgId}, ${email}, ${p.role}, ${p.tokenHash}, ${p.me}, now() + make_interval(days => ${days}))
    returning id::text`;
  return i!.id;
}

/** `accept_org_invite(id)`. `email` is the caller's address (identity). */
export async function acceptInvite(tx: Tx, p: { me: string; aal: string | null; email: string; inviteId: string }): Promise<string> {
  if (p.aal !== "aal2") throw refused("turn_on_two_factor_sign_in_before_you");
  const [m] = await tx<{ role: string }[]>`select role from market.members where user_id = ${p.me}`;
  if (m?.role !== "recruiter") throw refused("only_recruiter_accounts_join");
  const email = p.email.toLowerCase();
  const [i] = await tx<{ id: string; org_id: string; email: string; role: OrgRole; invited_by: string | null; used_at: Date | null; revoked_at: Date | null; expired: boolean }[]>`
    select id::text, org_id::text, email, role::text as role, invited_by::text, used_at, revoked_at, expires_at <= now() as expired
      from market.org_invites where id = ${p.inviteId} for update`;
  if (!i || i.email !== email) throw refused("invite_not_found");
  if (i.used_at || i.revoked_at || i.expired) throw refused("this_invite_has_expired_or_was_already");
  const [o] = await tx<{ domain: string }[]>`select domain from market.organizations where id = ${i.org_id} and status <> 'rejected'`;
  if (o?.domain !== emailDomain(email)) throw refused("invite_not_found");
  const [seat] = await tx`select 1 from market.org_members where user_id = ${p.me}`;
  if (seat) throw refused("you_already_belong_to_an_organisation");
  await tx`update market.org_invites set used_at = now() where id = ${i.id}`;
  await tx`insert into market.org_members (org_id, user_id, role, invited_by) values (${i.org_id}, ${p.me}, ${i.role}, ${i.invited_by})`;
  const events: NewEvent[] = [memberChanged(p.me, o.domain, i.org_id, true)];
  if (i.invited_by) events.push(notice({ user: i.invited_by, actor: null, type: "org_member_joined", entityType: "organization", entityId: i.org_id }));
  await publish(tx, events);
  return i.org_id;
}

/** `my_org_invites()`: open invites to the caller's address (recruiters only). */
export async function myInvites(db: Db, me: string, email: string): Promise<Row[]> {
  const [r] = await db<{ v: Row[] }[]>`
    select coalesce(jsonb_agg(jsonb_build_object('id', i.id, 'org_name', o.name, 'role', i.role, 'expires_at', i.expires_at) order by i.created_at desc), '[]'::jsonb) as v
      from market.org_invites i join market.organizations o on o.id = i.org_id
     where i.email = ${email.toLowerCase()} and i.used_at is null and i.revoked_at is null and i.expires_at > now()
       and exists (select 1 from market.members p where p.user_id = ${me} and p.role = 'recruiter')`;
  return r!.v;
}

/** `org_invite_preview(token_hash)`: what an invite link shows before sign-in (anyone with the link). */
export async function invitePreview(db: Db, tokenHash: string): Promise<Row | null> {
  const [r] = await db<{ v: Row }[]>`
    select jsonb_build_object('org_name', o.name, 'email', i.email, 'role', i.role) as v
      from market.org_invites i join market.organizations o on o.id = i.org_id
     where i.token_hash = ${tokenHash} and i.used_at is null and i.revoked_at is null and i.expires_at > now()`;
  return r?.v ?? null;
}

/** `org_members_list()`: seats, members (names and addresses as placeholders) and the last 50 invites. */
export async function membersList(db: Db, orgId: string): Promise<Row> {
  const [r] = await db<{ v: Row }[]>`
    select jsonb_build_object(
      'members', coalesce((
        select jsonb_agg(jsonb_build_object('user_id', m.user_id, 'name', '$name:' || m.user_id, 'email', '$email:' || m.user_id, 'role', m.role,
                                            'status', m.status, 'joined_at', m.created_at) order by m.created_at)
          from market.org_members m where m.org_id = ${orgId}), '[]'::jsonb),
      'invites', coalesce((
        select jsonb_agg(jsonb_build_object('id', i.id, 'email', i.email, 'role', i.role, 'expires_at', i.expires_at,
                                            'state', case when i.used_at is not null then 'accepted' when i.revoked_at is not null then 'revoked'
                                                          when i.expires_at <= now() then 'expired' else 'pending' end) order by i.created_at desc)
          from (select * from market.org_invites where org_id = ${orgId} order by created_at desc limit 50) i), '[]'::jsonb)) as v`;
  return { seats_limit: await limitOf(db, orgId, "seats"), seats_used: await seatCount(db, orgId), ...r!.v };
}

async function needsAnotherAdmin(tx: Tx, orgId: string, userId: string): Promise<void> {
  await tx`select pg_advisory_xact_lock(hashtextextended(${`org-admins:${orgId}`}, 0))`;
  const [other] = await tx`select 1 from market.org_members m where m.org_id = ${orgId} and m.role = 'admin' and m.status = 'active' and m.user_id <> ${userId}`;
  if (!other) throw refused("an_organisation_needs_at_least_one_admin");
}

/** `remove_org_member(user)`: the row stays inactive (shortlists, notes and hires keep their author). */
export async function removeMember(tx: Tx, orgId: string, userId: string): Promise<void> {
  await needsAnotherAdmin(tx, orgId, userId);
  const r = await tx`update market.org_members set status = 'inactive' where org_id = ${orgId} and user_id = ${userId} and status = 'active'`;
  if (r.count === 0) throw refused("member_not_found");
  await publish(tx, [memberChanged(userId, null, orgId, false)]);
}

export async function revokeInvite(tx: Tx, orgId: string, inviteId: string): Promise<void> {
  const r = await tx`update market.org_invites set revoked_at = now() where id = ${inviteId} and org_id = ${orgId} and used_at is null and revoked_at is null`;
  if (r.count === 0) throw refused("invite_not_found");
}

export async function setMemberRole(tx: Tx, orgId: string, userId: string, role: OrgRole): Promise<void> {
  if (!["admin", "recruiter", "billing"].includes(role)) throw refused("invalid_input");
  if (role !== "admin") await needsAnotherAdmin(tx, orgId, userId);
  else await tx`select pg_advisory_xact_lock(hashtextextended(${`org-admins:${orgId}`}, 0))`;
  const r = await tx`update market.org_members set role = ${role} where org_id = ${orgId} and user_id = ${userId} and status = 'active'`;
  if (r.count === 0) throw refused("member_not_found");
}

// ---------------------------------------------------------------------------
// Staff: verification (accounts or super admin with two-factor; audited before and after)
// ---------------------------------------------------------------------------
const NEXT: Record<string, { from: string; to: string }> = {
  verify: { from: "pending", to: "verified" },
  reject: { from: "pending", to: "rejected" },
  suspend: { from: "verified", to: "suspended" },
  reinstate: { from: "suspended", to: "verified" },
};

/** `decide_org(org, action, reason)`; each active member is told (org_decided). */
export async function decideOrg(tx: Tx, p: { me: string; orgId: string; action: string; reason: string | null }): Promise<void> {
  const [o] = await tx<{ status: string; domain: string }[]>`select status::text as status, domain from market.organizations where id = ${p.orgId} for update`;
  if (!o) throw refused("organisation_not_found");
  const step = NEXT[p.action];
  if (!step) throw refused("unknown_action");
  if (o.status !== step.from) throw refusedWith("this_organisation_is_and_can_t_do_that", o.status);
  const reason = (p.reason ?? "").trim();
  if ((p.action === "reject" || p.action === "suspend") && Array.from(reason).length < 3) throw refused("give_a_reason_the_organisation_can_read");
  const [updated] = await tx<{ id: string; name: string; slug: string; status: string; verified_at: Date | null }[]>`
    update market.organizations
       set status = ${step.to}, status_reason = ${reason || null}, updated_at = now(),
           verified_by = case when ${step.to} = 'verified' then ${p.me}::uuid else verified_by end,
           verified_at = case when ${step.to} = 'verified' then now() else verified_at end
     where id = ${p.orgId}
    returning id::text, name, slug, status::text as status, verified_at`;
  await audit(tx, {
    staffId: p.me,
    action: `org.${p.action}`,
    targetType: "organization",
    targetId: p.orgId,
    reason: reason || `${p.action} organisation`,
    before: { status: o.status },
    after: { status: step.to },
  });
  const members = await tx<{ user_id: string }[]>`select user_id::text from market.org_members where org_id = ${p.orgId} and status = 'active'`;
  await publish(tx, [
    orgStatusChanged(updated!),
    ...members.map((m) => notice({ user: m.user_id, actor: null, type: "org_decided", entityType: "organization", entityId: p.orgId, data: { status: step.to } })),
  ]);
}

/** `ops_orgs(status)`: the queue, the first admin as a placeholder. */
export async function opsOrgs(db: Db, status: string): Promise<Row[]> {
  if (!["pending", "verified", "suspended", "rejected"].includes(status)) throw refused("unknown_status");
  const [r] = await db<{ v: Row[] }[]>`
    select coalesce(jsonb_agg(jsonb_build_object(
             'id', o.id, 'name', o.name, 'domain', o.domain, 'website', o.website, 'industry', o.industry,
             'size', o.size, 'city', o.city, 'status', o.status, 'created_at', o.created_at,
             'admin_name', (select '$name:' || m.user_id from market.org_members m where m.org_id = o.id and m.role = 'admin' order by m.created_at limit 1))
             order by o.created_at), '[]'::jsonb) as v
      from market.organizations o where o.status::text = ${status}`;
  return r!.v;
}

/** `ops_org_case(org)`: the organisation, its members (names and addresses as placeholders) and its decisions. */
export async function opsOrgCase(db: Db, orgId: string): Promise<Row> {
  const [r] = await db<{ v: Row }[]>`
    select jsonb_build_object(
      'id', o.id, 'name', o.name, 'slug', o.slug, 'domain', o.domain, 'website', o.website,
      'linkedin_url', o.linkedin_url, 'registration_number', o.registration_number, 'signer_role', o.signer_role,
      'industry', o.industry, 'size', o.size, 'city', o.city, 'status', o.status, 'status_reason', o.status_reason,
      'created_at', o.created_at, 'verified_at', o.verified_at,
      'members', coalesce((select jsonb_agg(jsonb_build_object('name', '$name:' || m.user_id, 'email', '$email:' || m.user_id, 'role', m.role, 'status', m.status))
                             from market.org_members m where m.org_id = o.id), '[]'::jsonb),
      'history', coalesce((select jsonb_agg(jsonb_build_object('action', a.action, 'reason', a.reason, 'at', a.created_at) order by a.created_at desc)
                             from market.audit_log a where a.target_type = 'organization' and a.target_id = o.id::text), '[]'::jsonb)) as v
      from market.organizations o where o.id = ${orgId}`;
  if (!r) throw refused("organisation_not_found");
  return r.v;
}

/** `org_response_stats(org)` (staff only): the last 30 days of contact requests. */
export async function responseStats(db: Db, orgId: string): Promise<Row> {
  const [r] = await db<{ v: Row }[]>`
    select jsonb_build_object(
      'requests_30d', count(*),
      'answered_30d', count(*) filter (where c.status in ('accepted', 'declined')),
      'response_rate', case when count(*) > 0 then round(count(*) filter (where c.status in ('accepted', 'declined'))::numeric / count(*), 3) end,
      'decline_rate', case when count(*) filter (where c.status <> 'pending') > 0
                           then round(count(*) filter (where c.status = 'declined')::numeric / count(*) filter (where c.status <> 'pending'), 3) end,
      'median_response_hours', (select round((percentile_cont(0.5) within group (order by extract(epoch from (x.decided_at - x.created_at)) / 3600))::numeric, 1)
                                  from market.contact_requests x
                                 where x.org_id = ${orgId} and x.created_at > now() - interval '30 days' and x.status in ('accepted', 'declined'))) as v
      from market.contact_requests c where c.org_id = ${orgId} and c.created_at > now() - interval '30 days'`;
  return r!.v;
}

/** `ops_org_reputation(org)` (any staff): response stats, the last 20 searches and the spam reviews. */
export async function opsOrgReputation(db: Db, orgId: string): Promise<Row> {
  const [r] = await db<{ v: Row }[]>`
    select jsonb_build_object(
      'searches', coalesce((select jsonb_agg(jsonb_build_object('mode', a.mode, 'filters', a.filters, 'results', a.result_count, 'at', a.at,
                                                                'by', case when a.user_id is not null then '$name:' || a.user_id end) order by a.at desc)
                              from (select * from market.search_audit where org_id = ${orgId} order by at desc limit 20) a), '[]'::jsonb),
      'reviews', coalesce((select jsonb_agg(jsonb_build_object('id', r.id, 'status', r.status, 'rate', r.rate, 'requests', r.requests,
                                                               'declined', r.declined, 'opened_at', r.opened_at, 'note', r.note) order by r.opened_at desc)
                             from market.org_spam_reviews r where r.org_id = ${orgId}), '[]'::jsonb)) as v`;
  return { stats: await responseStats(db, orgId), ...r!.v };
}

/** `org_activity(limit)`: the organisation's recent activity; a student only while the organisation may see them. */
export async function orgActivity(db: Db, orgId: string, n: number): Promise<Row[]> {
  const lim = Math.min(Math.max(n || 50, 1), 100);
  const full = await entitled(db, orgId, "talent.full_profile");
  const [r] = await db<{ v: Row[] }[]>`
    select coalesce(jsonb_agg(jsonb_build_object(
             'kind', e.kind, 'at', e.at,
             'actor', case when e.actor_id is not null then '$name:' || e.actor_id end,
             'student_id', case when a.ok then e.student_id end,
             'student_name', case when a.ok then '$name:' || e.student_id end) order by e.at desc), '[]'::jsonb) as v
      from (select * from market.org_events where org_id = ${orgId} and kind <> 'viewed' order by at desc limit ${lim}) e
      cross join lateral (select ${sqlAccess(db, orgId, full)} is not null as ok) a`;
  return r!.v;
}

/**
 * `private.candidate_access(org, student)` as a SQL expression over `e.student_id`: how an organisation may see a
 * student (search with the full-profile grant, an open accepted contact, or an application), or null. `full` is
 * the organisation's talent.full_profile grant.
 */
export function sqlAccess(db: Db, orgId: string, full: boolean, student = db`e.student_id`) {
  return db`(case
    when ${student} is null then null
    when not exists (select 1 from market.organizations o where o.id = ${orgId} and o.status = 'verified') then null
    when exists (select 1 from market.company_blocks b where b.student_id = ${student} and b.org_id = ${orgId}) then null
    when ${full} and exists (select 1 from market.talent_index t where t.student_id = ${student}) then 'search'
    when exists (select 1 from market.contact_requests c where c.org_id = ${orgId} and c.student_id = ${student} and c.status = 'accepted' and c.closed_at is null) then 'contact'
    when exists (select 1 from market.job_applications a join market.job_posts j on j.id = a.job_id
                  where j.org_id = ${orgId} and a.student_id = ${student} and a.stage <> 'withdrawn') then 'application'
    else null end)`;
}

// ---------------------------------------------------------------------------
// Spam review (job org-spam-check; accounts staff resolve, audited)
// ---------------------------------------------------------------------------

/** `check_org_spam()`: verified organisations whose 30-day decline rate is over the line get an open review. */
export async function checkOrgSpam(tx: Tx): Promise<number> {
  const l = await recruitLimits(tx);
  const rows = await tx`
    insert into market.org_spam_reviews (org_id, requests, declined, rate)
    select c.org_id, count(*), count(*) filter (where c.status = 'declined'), round(count(*) filter (where c.status = 'declined')::numeric / count(*), 3)
      from market.contact_requests c join market.organizations g on g.id = c.org_id and g.status = 'verified'
     where c.created_at > now() - interval '30 days' and c.status <> 'pending'
     group by c.org_id
    having count(*) >= ${l.spam_min_requests} and count(*) filter (where c.status = 'declined')::numeric / count(*) > ${l.spam_decline_rate}
    on conflict do nothing
    returning 1`;
  return rows.length;
}

export async function opsSpamReviews(db: Db, status: string): Promise<Row[]> {
  const [r] = await db<{ v: Row[] }[]>`
    select coalesce(jsonb_agg(jsonb_build_object('id', r.id, 'org_id', o.id, 'org', o.name, 'domain', o.domain, 'rate', r.rate,
             'requests', r.requests, 'declined', r.declined, 'status', r.status, 'opened_at', r.opened_at, 'note', r.note) order by r.opened_at), '[]'::jsonb) as v
      from market.org_spam_reviews r join market.organizations o on o.id = r.org_id where r.status = ${status}`;
  return r!.v;
}

export async function resolveSpamReview(tx: Tx, p: { me: string; id: string; action: string; reason: string }): Promise<void> {
  const [r] = await tx<{ org_id: string; status: string }[]>`select org_id::text, status from market.org_spam_reviews where id = ${p.id} and status = 'open' for update`;
  if (!r) throw refused("review_not_found");
  const reason = p.reason.trim();
  if (!["clear", "suspend"].includes(p.action) || Array.from(reason).length < 3) throw refused("pick_clear_or_suspend_and_give_a_reason");
  const to = p.action === "clear" ? "cleared" : "suspended";
  await tx`update market.org_spam_reviews set status = ${to}, resolved_by = ${p.me}, resolved_at = now(), note = ${reason} where id = ${p.id}`;
  await audit(tx, { staffId: p.me, action: `org.spam_${p.action}`, targetType: "organization", targetId: r.org_id, reason, before: { review: p.id, status: r.status }, after: { review: p.id, status: to } });
  if (p.action === "suspend") await decideOrg(tx, { me: p.me, orgId: r.org_id, action: "suspend", reason });
}

// ---------------------------------------------------------------------------
// Registration documents (media's org-documents bucket)
// ---------------------------------------------------------------------------

/** The admin's organisation for document work, or the stack's refusal. */
export async function documentOrg(db: Db, me: string | null): Promise<string> {
  const [r] = me ? await db<{ org_id: string }[]>`select org_id::text from market.org_members where user_id = ${me} and role = 'admin' and status = 'active'` : [];
  if (!r) throw refused("only_an_admin_of_the_organisation_can");
  return r.org_id;
}

/** `submit_org_document(path)`. `file` is media's answer for the path (stored, uploader, size). */
export async function submitDocument(tx: Tx, p: { orgId: string; path: string; file: { stored: boolean; bytes: number } | undefined }): Promise<void> {
  if (!new RegExp(`^${p.orgId}/[0-9a-f-]{36}\\.(pdf|webp)$`).test(p.path)) throw refused("upload_the_document_again");
  if (!p.file?.stored) throw refused("upload_the_document_again_2");
  const [o] = await tx<{ old: string | null }[]>`select registration_doc_path as old from market.organizations where id = ${p.orgId} for update`;
  await tx`
    update market.organizations
       set registration_doc_path = ${p.path}, registration_doc_bytes = ${Math.max(1, Math.min(5_242_880, p.file.bytes || 1))}, registration_doc_at = now()
     where id = ${p.orgId}`;
  if (o?.old && o.old !== p.path) await publish(tx, [fileReleased("org-documents", o.old, null)]);
}

export async function myDocument(db: Db, me: string): Promise<Row | null> {
  const [r] = await db<{ v: Row }[]>`
    select jsonb_build_object('path', o.registration_doc_path, 'at', o.registration_doc_at, 'status', o.status) as v
      from market.organizations o join market.org_members m on m.org_id = o.id
     where m.user_id = ${me} and m.role = 'admin' and m.status = 'active'`;
  return r?.v ?? null;
}

export async function opsDocument(db: Db, orgId: string): Promise<Row | null> {
  const [r] = await db<{ v: Row }[]>`
    select jsonb_build_object('path', o.registration_doc_path, 'bytes', o.registration_doc_bytes, 'at', o.registration_doc_at,
                              'type', case when o.registration_doc_path like '%.pdf' then 'pdf' when o.registration_doc_path is not null then 'image' end) as v
      from market.organizations o where o.id = ${orgId}`;
  return r?.v ?? null;
}

/** market_file.released for media: a replaced or deleted file in one of market's buckets. */
export const fileReleased = (bucket: "org-documents" | "university-claims" | "university-media", path: string, ownerId: string | null): NewEvent => ({
  type: "market_file.released",
  subjects: ownerId ? [ownerId] : [],
  payload: { bucket, path, owner_id: ownerId },
});

// ---------------------------------------------------------------------------
// Sanctions' effect (trust's sanction.changed copy)
// ---------------------------------------------------------------------------

/** `org_throttle_check` (trigger on contact_requests): a throttled organisation's daily cap. */
export async function throttleCheck(tx: Tx, orgId: string): Promise<void> {
  const [t] = await tx<{ per_day: number | null }[]>`
    select min(per_day)::int as per_day from market.sanctions
     where org_id = ${orgId} and kind = 'throttle' and not lifted and until > now()`;
  if (t?.per_day == null) return;
  const [n] = await tx<{ n: number }[]>`select count(*)::int as n from market.contact_requests where org_id = ${orgId} and created_at > now() - interval '24 hours'`;
  if (n!.n >= t.per_day) throw refusedWith("org_throttled", t.per_day);
}

/** An organisation suspended by trust (sanction.changed) refuses recruiting writes as a suspended organisation. */
export async function suspendedByStaff(db: Db, orgId: string): Promise<boolean> {
  const [r] = await db`select 1 from market.sanctions where org_id = ${orgId} and kind in ('suspend', 'ban') and not lifted and (until is null or until > now())`;
  return Boolean(r);
}

export { config };
