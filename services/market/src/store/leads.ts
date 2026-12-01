import { refused } from "../refusals";
import { audit, type Db, type Row, type Tx } from "./db";
import { emailDomain } from "./orgs";

/**
 * Sales leads: "Talk to us" on /recruiters and /universities (anyone, signed out) and the accounts staff queue
 * (claim, audited). Ported from 20261101000000_marketing_leads.sql and 20261110000000_portals_flag.sql.
 */

/** `submit_sales_lead(name, role, organisation, email, message, kind)`. `universityId` is people's owner of the domain. */
export async function submitLead(
  tx: Tx,
  p: { kind: string; name: string; role: string; organisation: string; email: string; message: string; universityId: string | null },
): Promise<string> {
  const len = (s: string) => Array.from(s.trim()).length;
  if (p.kind !== "university" && p.kind !== "recruiter") throw refused("unknown_kind");
  const email = p.email.trim().toLowerCase();
  if (!emailDomain(p.email) || email.length > 254) throw refused("enter_a_valid_email_address_2");
  if (len(p.name) < 2 || len(p.name) > 80) throw refused("enter_your_name");
  if (len(p.role) < 2 || len(p.role) > 80) throw refused("enter_your_role");
  if (len(p.organisation) < 2 || len(p.organisation) > 200) throw refused(p.kind === "recruiter" ? "enter_your_company" : "enter_your_university");
  if (len(p.message) < 10 || len(p.message) > 2000) throw refused("tell_us_a_little_about_what_you_need_10");
  const [open] = await tx`select 1 from market.sales_leads where email = ${email} and status in ('new', 'contacted')`;
  if (open) throw refused("we_already_have_your_message_and_will");
  const [l] = await tx<{ id: string }[]>`
    insert into market.sales_leads (kind, name, role, organisation, university_id, email, message)
    values (${p.kind}, ${p.name.trim()}, ${p.role.trim()}, ${p.organisation.trim()}, ${p.kind === "university" ? p.universityId : null}, ${email}, ${p.message.trim()})
    returning id::text`;
  return l!.id;
}

/** `ops_sales_leads()`: open first, newest first, at most 200; names as placeholders. */
export async function opsLeads(db: Db, me: string): Promise<Row[]> {
  const [r] = await db<{ v: Row[] }[]>`
    select coalesce(jsonb_agg(jsonb_build_object(
             'id', l.id, 'kind', l.kind, 'name', l.name, 'role', l.role, 'organisation', l.organisation, 'email', l.email,
             'university_id', l.university_id, 'university', case when l.university_id is not null then '$university:' || l.university_id end,
             'message', l.message, 'status', l.status,
             'claimed_by', case when l.claimed_by is not null then '$name:' || l.claimed_by end, 'mine', l.claimed_by = ${me},
             'staff_note', l.staff_note, 'created_at', l.created_at)
             order by l.status in ('won', 'lost'), l.created_at desc), '[]'::jsonb) as v
      from (select * from market.sales_leads order by status in ('won', 'lost'), created_at desc limit 200) l`;
  return r!.v;
}

/** `ops_update_sales_lead(id, status, note)`: the first staff member to touch a lead claims it. */
export async function updateLead(tx: Tx, p: { me: string; id: string; status: string; note: string }): Promise<void> {
  if (!["new", "contacted", "won", "lost"].includes(p.status)) throw refused("invalid_input");
  const [l] = await tx<{ status: string; claimed_by: string | null }[]>`select status::text, claimed_by::text from market.sales_leads where id = ${p.id} for update`;
  if (!l) throw refused("lead_not_found");
  if (l.claimed_by && l.claimed_by !== p.me && p.status !== l.status) throw refused("another_staff_member_is_working_on_this");
  const note = p.note.trim() || null;
  if (note && Array.from(note).length > 2000) throw refused("keep_the_note_under_2_000_characters");
  await tx`
    update market.sales_leads set status = ${p.status}, claimed_by = coalesce(claimed_by, ${p.me}), staff_note = coalesce(${note}, staff_note), updated_at = now()
     where id = ${p.id}`;
  await audit(tx, {
    staffId: p.me,
    action: "lead.update",
    targetType: "sales_lead",
    targetId: p.id,
    reason: note ?? `status ${p.status}`,
    before: { status: l.status, claimed_by: l.claimed_by },
    after: { status: p.status, claimed_by: l.claimed_by ?? p.me },
  });
}
