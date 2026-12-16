import { rateLimit, uuidv7 } from "@skilient/platform";
import { refused } from "../refusals";
import type { ContextMessage } from "../ports";
import { audit, excerptOf, publish, type Db, type Doc, type Tx } from "./db";

/**
 * Reports and cases (ported from 20260929070000_reports.sql at its latest definitions). A case is one per target;
 * a report one per reporter and target. The snapshot of what was reported comes from its owner (ReportTargets) and
 * is kept as the stack kept it. Names in documents are `$name:<id>` placeholders the API fills from people.
 */

export interface CaseRow {
  id: string;
  target_type: string;
  target_id: string;
  owner_id: string | null;
  snapshot: Doc;
  reports: number;
  status: string;
  claimed_by: string | null;
  resolved_by: string | null;
}

/** `private.open_case`: opens the target's case or joins it (a closed case reopens). */
export async function openCase(tx: Tx, p: { type: string; targetId: string; ownerId: string | null; snapshot: Doc; report: boolean; soft?: boolean }): Promise<string> {
  const [r] = await tx<{ id: string }[]>`
    insert into trust.report_cases as c (id, target_type, target_id, owner_id, snapshot, reports, soft_signal)
    values (${uuidv7()}, ${p.type}, ${p.targetId}, ${p.ownerId}, ${JSON.stringify(p.snapshot)}::text::jsonb, ${p.report ? 1 : 0}, ${p.soft ?? false})
    on conflict (target_type, target_id) do update
       set reports = c.reports + ${p.report ? 1 : 0},
           soft_signal = c.soft_signal or excluded.soft_signal,
           snapshot = case when excluded.snapshot = '{}'::jsonb then c.snapshot else excluded.snapshot end,
           last_reported_at = now(),
           status = 'open', resolved_at = null, resolved_by = null, resolution_reason = null,
           claimed_by = case when c.status = 'open' then c.claimed_by end,
           claimed_at = case when c.status = 'open' then c.claimed_at end,
           opened_at = case when c.status = 'open' then c.opened_at else now() end
    returning id::text`;
  return r!.id;
}

/** The checks submit_report makes before it reads the owner (cheap, and in the stack's order). */
export function checkReportInput(p: { detail: string; messageIds: string[]; type: string }): void {
  if (Array.from(p.detail).length > 500) throw refused("detail_too_long");
}

/** `submit_report` after the owner's facts: refusals in the stack's order, then the case, the report and the context. */
export async function submitReport(
  tx: Tx,
  p: { me: string; type: string; targetId: string; reason: string; detail: string; messageIds: string[]; ownerId: string | null; snapshot: Doc; context: ContextMessage[] },
): Promise<string> {
  if (p.ownerId === p.me) throw refused("own_content");
  if (p.messageIds.length > 10) throw refused("too_many_messages");
  if (p.messageIds.length > 0 && p.type !== "message") throw refused("messages_with_message");
  if (p.type === "message") {
    const valid = new Set(p.context.filter((m) => !m.isReported).map((m) => m.messageId));
    if (!p.messageIds.every((id) => valid.has(id)) || new Set(p.messageIds).size !== p.messageIds.length) throw refused("bad_context");
  }
  const [dup] = await tx`select 1 from trust.reports where reporter_id = ${p.me} and target_type = ${p.type} and target_id = ${p.targetId}`;
  if (dup) throw refused("already_reported");
  if (!(await rateLimit(tx, `report:${p.me}`, 1, 60))) throw refused("report_rate");
  const caseId = await openCase(tx, { type: p.type, targetId: p.targetId, ownerId: p.ownerId, snapshot: p.snapshot, report: true });
  const reportId = uuidv7();
  const detail = p.detail.trim() === "" ? null : p.detail.trim();
  await tx`
    insert into trust.reports (id, case_id, reporter_id, target_type, target_id, reason, detail)
    values (${reportId}, ${caseId}, ${p.me}, ${p.type}, ${p.targetId}, ${p.reason}, ${detail})`;
  const keep = new Set([p.targetId, ...p.messageIds]);
  for (const m of p.context.filter((x) => keep.has(x.messageId)))
    await tx`
      insert into trust.report_messages (report_id, message_id, sender_id, body, had_image, sent_at, is_reported)
      values (${reportId}, ${m.messageId}, ${m.senderId || null}, ${m.body}, ${m.hadImage}, ${m.sentAt}, ${m.messageId === p.targetId})`;
  if (p.type === "post") await publishReports(tx, p.targetId);
  return caseId;
}

/** post.reports_changed: distinct reporters with the case open (content's held stage); 0 once it is closed. */
export async function publishReports(tx: Tx, postId: string): Promise<void> {
  const [r] = await tx<{ n: number }[]>`
    select coalesce((select c.reports from trust.report_cases c where c.target_type = 'post' and c.target_id = ${postId} and c.status = 'open'), 0)::int as n`;
  await publish(tx, [{ type: "post.reports_changed", subjects: [postId], payload: { post_id: postId, reports: r!.n } }]);
}

/** `ops_queue(status)`. */
export async function opsQueue(db: Db, me: string, status: string): Promise<Doc[]> {
  const [r] = await db<{ v: Doc[] }[]>`
    select coalesce(jsonb_agg(jsonb_build_object(
             'id', c.id, 'target_type', c.target_type, 'reports', c.reports, 'soft_signal', c.soft_signal,
             -- In report_reason's order (the stack's enum), not alphabetically.
             'reasons', (select coalesce(jsonb_agg(x.reason order by x.n), '[]'::jsonb) from (select distinct r.reason, array_position(array['spam', 'harassment', 'inappropriate', 'misinformation', 'impersonation', 'other'], r.reason) as n from trust.reports r where r.case_id = c.id) x),
             'excerpt', left(coalesce(c.snapshot->>'body', c.snapshot->>'bio', c.snapshot->>'title', ''), 160),
             'owner_name', case when c.owner_id is not null then '$name:' || c.owner_id end, 'status', c.status,
             'claimed_by_name', case when c.claimed_by is not null then '$name:' || c.claimed_by end,
             'claimed_by_me', c.claimed_by = ${me}::uuid, 'opened_at', c.opened_at, 'last_reported_at', c.last_reported_at)
             order by case when c.status = 'open' then c.opened_at end asc nulls last, c.resolved_at desc nulls last), '[]'::jsonb) as v
      from (select * from trust.report_cases c
             where (${status} = 'open' and c.status = 'open') or (${status} = 'resolved' and c.status <> 'open')
             order by case when c.status = 'open' then c.opened_at end asc nulls last, c.resolved_at desc nulls last
             limit 200) c`;
  return r!.v;
}

/** `ops_case(case)`: null when there is no such case. */
export async function opsCase(db: Db, me: string, caseId: string): Promise<Doc | null> {
  const [r] = await db<{ v: Doc }[]>`
    select jsonb_build_object(
      'id', c.id, 'target_type', c.target_type, 'target_id', c.target_id, 'snapshot', c.snapshot,
      'reports_count', c.reports, 'soft_signal', c.soft_signal, 'status', c.status,
      'opened_at', c.opened_at, 'resolved_at', c.resolved_at, 'resolution_reason', c.resolution_reason,
      'resolved_by', case when c.resolved_by is not null then '$name:' || c.resolved_by end,
      'claimed_by', case when c.claimed_by is not null then '$name:' || c.claimed_by end,
      'claimed_by_me', c.claimed_by = ${me}::uuid,
      'owner', case when c.owner_id is not null then jsonb_build_object('name', '$name:' || c.owner_id, 'username', '$username:' || c.owner_id,
                'cases', (select count(*) from trust.report_cases x where x.owner_id = c.owner_id and x.id <> c.id),
                'actioned', (select count(*) from trust.report_cases x where x.owner_id = c.owner_id and x.status in ('removed', 'warned')),
                'warnings', (select count(*) from trust.sanctions s where s.user_id = c.owner_id and s.kind = 'warn')) end,
      'reports', coalesce((select jsonb_agg(jsonb_build_object(
                    'reason', r.reason, 'detail', r.detail, 'created_at', r.created_at, 'reporter', '$name:' || r.reporter_id,
                    'reporter_reports', (select count(*) from trust.reports y where y.reporter_id = r.reporter_id),
                    'reporter_upheld', (select count(*) from trust.reports y join trust.report_cases yc on yc.id = y.case_id
                                         where y.reporter_id = r.reporter_id and yc.status in ('removed', 'warned')))
                    order by r.created_at)
                    from trust.reports r where r.case_id = c.id), '[]'::jsonb),
      'messages', coalesce((select jsonb_agg(jsonb_build_object(
                    'message_id', m.message_id, 'body', m.body, 'had_image', m.had_image, 'sent_at', m.sent_at,
                    'is_reported', m.is_reported, 'sender', case when m.sender_id is not null then '$name:' || m.sender_id end)
                    order by m.sent_at)
                    from (select distinct on (rm.message_id) rm.* from trust.report_messages rm
                            join trust.reports r on r.id = rm.report_id where r.case_id = c.id
                           order by rm.message_id) m), '[]'::jsonb)) as v
      from trust.report_cases c where c.id = ${caseId}`;
  return r?.v ?? null;
}

export async function caseOwner(db: Db, caseId: string): Promise<string | null> {
  const [r] = await db<{ owner_id: string | null }[]>`select owner_id::text from trust.report_cases where id = ${caseId}`;
  return r?.owner_id ?? null;
}

/** `claim_case(case, claim)`, audited. */
export async function claimCase(tx: Tx, me: string, caseId: string, claim: boolean): Promise<void> {
  const [c] = await tx<CaseRow[]>`select id::text, status, claimed_by::text from trust.report_cases where id = ${caseId} for update`;
  if (!c || c.status !== "open") throw refused("case_closed");
  if (claim) {
    if (c.claimed_by !== null && c.claimed_by !== me) throw refused("case_taken");
    await tx`update trust.report_cases set claimed_by = ${me}, claimed_at = now() where id = ${caseId}`;
  } else {
    if (c.claimed_by !== me) throw refused("case_not_claimed");
    await tx`update trust.report_cases set claimed_by = null, claimed_at = null where id = ${caseId}`;
  }
  await audit(tx, {
    staffId: me,
    action: claim ? "report.claim" : "report.release",
    targetType: "report_case",
    targetId: caseId,
    reason: claim ? "claimed to review" : "released",
    before: { claimed_by: c.claimed_by },
    after: { claimed_by: claim ? me : null },
  });
}

export interface Resolution {
  status: string;
  /** What the owner's content_removed notice says (removed | cleared | unlisted), or null. */
  notice: string | null;
  warned: boolean;
  severity: string | null;
  removal: { targetType: string; targetId: string } | null;
}

/** `resolve_case(case, action, reason, severity)`: the case's half; the owners apply the removal from events. */
export async function resolveCase(tx: Tx, me: string, caseId: string, action: string, reasonIn: string, severityIn: string): Promise<{ c: CaseRow; r: Resolution }> {
  const reason = reasonIn.trim();
  const severity = action === "dismiss" ? null : severityIn === "" ? null : severityIn;
  if (Array.from(reason).length < 3) throw refused("case_reason");
  const [c] = await tx<CaseRow[]>`
    select id::text, target_type, target_id::text, owner_id::text, snapshot, reports, status, claimed_by::text, resolved_by::text
      from trust.report_cases where id = ${caseId} for update`;
  if (!c || c.status !== "open") throw refused("case_already_closed");
  if (c.claimed_by !== me) throw refused("claim_case_first");
  const valid = (s: string | null) => s !== null && ["low", "medium", "high"].includes(s);
  if ((action === "remove" || action === "warn") && !valid(severity)) throw refused("choose_severity");
  if (severity !== null && !valid(severity)) throw refused("choose_severity");
  let before: Doc = { status: c.status, target_type: c.target_type, target_id: c.target_id };
  let after: Doc = {};
  const r: Resolution = { status: "", notice: null, warned: false, severity, removal: null };
  if (action === "dismiss") {
    r.status = "dismissed";
  } else if (action === "remove") {
    if (!["post", "comment", "message", "idea"].includes(c.target_type)) throw refused("remove_profile_venture");
    r.status = "removed";
    r.notice = "removed";
    r.removal = { targetType: c.target_type, targetId: c.target_id };
    after = { removed: true };
  } else if (action === "clear_profile") {
    if (c.target_type !== "profile") throw refused("clear_profile_only");
    r.status = "removed";
    r.notice = "cleared";
    r.removal = { targetType: "profile", targetId: c.target_id };
    before = { ...before, had_bio: c.snapshot["bio"] != null, had_avatar: c.snapshot["had_avatar"] === true };
    after = { bio: null, avatar_path: null };
  } else if (action === "unlist") {
    if (c.target_type !== "venture") throw refused("unlist_venture_only");
    r.status = "removed";
    r.notice = "unlisted";
    r.removal = { targetType: "venture", targetId: c.target_id };
    after = { visibility: "unlisted" };
  } else if (action === "warn") {
    r.status = "warned";
    if (!c.owner_id) throw refused("nobody_to_warn");
    r.warned = true;
  } else {
    throw refused("unknown_action");
  }
  if ((action === "clear_profile" || action === "unlist") && severity !== null && c.owner_id) r.warned = true;
  if (r.warned)
    await tx`
      insert into trust.sanctions (id, user_id, kind, reason, staff_id, case_id) values (${uuidv7()}, ${c.owner_id}, 'warn', ${reason}, ${me}, ${c.id})`;
  if (severity !== null && c.owner_id) after = { ...after, severity };
  await tx`
    update trust.report_cases set status = ${r.status}, resolved_by = ${me}, resolved_at = now(), resolution_reason = ${reason} where id = ${caseId}`;
  await audit(tx, { staffId: me, action: `report.${action}`, targetType: "report_case", targetId: caseId, reason, before, after: { ...after, status: r.status } });
  const [at] = await tx<{ now: Date }[]>`select now()`;
  const events = [
    {
      type: "case.resolved",
      subjects: c.owner_id ? [caseId, c.owner_id] : [caseId],
      payload: {
        case_id: caseId,
        owner_id: c.owner_id,
        severity: c.owner_id ? severity : null,
        staff_id: me,
        resolved_at: at!.now.toISOString(),
        target_type: c.target_type,
        action,
        warned: r.warned,
      },
    },
  ];
  if (r.removal)
    events.push({ type: "moderation.removed", subjects: [r.removal.targetId], payload: { target_type: r.removal.targetType, target_id: r.removal.targetId, staff_id: me, case_id: caseId } as never });
  await publish(tx, events);
  if (c.target_type === "post") await publishReports(tx, c.target_id);
  return { c, r };
}

/** `my_moderation_notice(case)`. */
export async function myModerationNotice(db: Db, me: string, caseId: string): Promise<Doc | null> {
  const [r] = await db<Doc[]>`
    select c.target_type, left(coalesce(c.snapshot->>'body', c.snapshot->>'bio', c.snapshot->>'title', ''), 200) as excerpt, c.status,
           c.resolution_reason as reason,
           (select substr(a.action, 8) from trust.audit_log a
             where a.service = 'trust' and a.target_type = 'report_case' and a.target_id = c.id::text and a.action like 'report.%'
               and a.action not in ('report.claim', 'report.release')
             order by a.created_at desc limit 1) as action
      from trust.report_cases c
     where c.id = ${caseId} and c.owner_id = ${me} and c.status in ('removed', 'warned')`;
  return r ?? null;
}

/** What notify's notices quote about cases (excerpt of 120 characters). */
export async function caseFacts(db: Db, ids: string[]): Promise<{ case_id: string; target_type: string; snapshot: Doc }[]> {
  if (ids.length === 0) return [];
  return db<{ case_id: string; target_type: string; snapshot: Doc }[]>`
    select id::text as case_id, target_type, snapshot from trust.report_cases where id = any(${ids}::uuid[])`.then((r) => [...r]);
}

export { excerptOf };
