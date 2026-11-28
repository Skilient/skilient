import type { Db } from "./db";

/**
 * trust's SubmitReport and payment disputes (W10): can_report and report_snapshot for societies, events and event
 * registrations, one query. Names are `$name:` placeholders trust fills from people. A pending society is
 * reportable by its requester and officers (staff report nothing; they act).
 */
export async function reportTargets(db: Db, viewer: string, targets: { type: string; id: string }[]) {
  const ids = (t: string) => targets.filter((x) => x.type === t).map((x) => x.id);
  return db<{ type: string; id: string; reportable: boolean; owner_id: string | null; snapshot: Record<string, unknown> }[]>`
    with me as (select (select university_id from community.members where user_id = ${viewer}) as university_id,
                       exists (select 1 from community.members where user_id = ${viewer} and status is distinct from 'deleting') as member)
    select 'society' as type, s.id::text,
           (s.status = 'verified' and (select member from me)) or s.created_by = ${viewer}::uuid
             or exists (select 1 from community.society_members m where m.society_id = s.id and m.user_id = ${viewer}::uuid and m.role in ('president', 'officer')) as reportable,
           (select m.user_id::text from community.society_members m where m.society_id = s.id and m.role = 'president') as owner_id,
           jsonb_build_object('title', s.name, 'body', s.about, 'society_slug', s.slug, 'status', s.status, 'created_at', s.created_at) as snapshot
      from community.societies s where s.id = any(${ids("society")}::uuid[])
    union all
    select 'event', e.id::text,
           e.society_id is not null and e.status <> 'draft' and (e.university_id = (select university_id from me) or e.eligibility ->> 'scope' = 'all'),
           e.created_by::text,
           jsonb_build_object('title', e.title, 'body', e.description, 'event_type', e.type, 'starts_at', e.starts_at,
                              'society', (select s.name from community.societies s where s.id = e.society_id), 'created_at', e.created_at)
      from community.events e where e.id = any(${ids("event")}::uuid[])
    union all
    select 'event_registration', r.id::text, r.user_id = ${viewer}::uuid,
           (select m.user_id::text from community.society_members m where m.society_id = e.society_id and m.role = 'president'),
           jsonb_build_object('title', e.title, 'student', '$name:' || r.user_id, 'student_username', '$username:' || r.user_id, 'status', r.status,
                              'payment', (select jsonb_build_object('amount_pkr', x.amount_pkr, 'reference_code', x.reference_code, 'status', x.status,
                                                                    'refund_status', x.refund_status, 'transaction_id', x.transaction_id,
                                                                    'receipt_path', x.receipt_path, 'uploaded_at', x.uploaded_at)
                                            from community.event_payments x where x.registration_id = r.id),
                              'society', (select s.name from community.societies s where s.id = e.society_id), 'created_at', r.registered_at)
      from community.event_registrations r join community.events e on e.id = r.event_id
     where r.id = any(${ids("event_registration")}::uuid[]) and r.user_id is not null`;
}
