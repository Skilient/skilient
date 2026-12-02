import { refused } from "../refusals";
import { audit } from "./audit";
import type { ContributionRow } from "./contributions";
import { canViewProfile, type Db, type Tx } from "./db";

/**
 * Reads and staff writes web's pages need that no earlier method served (W13): another person's GitHub login
 * where the reader may see their profile, the student's own L0 skills, entries and given endorsements across
 * ventures, and the proof-task bank (`ops_proof_tasks`, `ops_save_proof_task`).
 */

/** The login shown on a profile, wherever the reader may see the full profile. */
export async function githubLoginOf(db: Db, me: string, userId: string): Promise<string | null> {
  const [r] = await db<{ login: string }[]>`
    select a.login from work.github_accounts a where a.user_id = ${userId} and a.revoked_at is null and ${canViewProfile(db, me, "a.user_id")}`;
  return r?.login ?? null;
}

/** L0: skills the student named themselves (no points; only the owner sees them). */
export async function claimedSkills(db: Db, me: string): Promise<string[]> {
  const rows = await db<{ skill_id: string }[]>`select skill_id from work.user_skills where user_id = ${me} and level = 0`;
  return rows.map((r) => r.skill_id);
}

/** The student's own entries across their ventures (newest 50), each with its current text and status. */
export async function myContributions(db: Db, me: string): Promise<{ rows: ContributionRow[]; titles: Record<string, string> }> {
  const rows = await db<ContributionRow[]>`
    select o.id::text, o.venture_id::text, o.user_id::text, e.id::text as current_id, e.kind, e.description, e.evidence_url, e.hours::text,
           o.source, o.commit_sha, o.created_at, case when e.id <> o.id then e.created_at end as corrected_at,
           (select count(*)::int from work.contribution_confirmations k where k.contribution_id = e.id) as confirmations,
           ((o.source = 'github' and not o.before_venture) or exists (select 1 from work.contribution_confirmations k where k.contribution_id = e.id)) as verified,
           o.before_venture, e.skill_ids, o.ai_agent,
           exists (select 1 from work.contribution_confirmations k where k.contribution_id = e.id and k.confirmer_id = ${me}::uuid) as confirmed_by_me,
           exists (select 1 from work.venture_members m where m.venture_id = o.venture_id and m.user_id = o.user_id) as by_member
      from work.contributions o
      cross join lateral (select c.* from work.contributions c where c.id = o.id or c.corrects_id = o.id order by c.created_at desc, (c.id = o.id) limit 1) e
     where o.user_id = ${me} and o.corrects_id is null
     order by o.created_at desc, o.id
     limit 50`;
  const ids = [...new Set(rows.map((r) => r.venture_id))];
  const titles = ids.length ? await db<{ id: string; title: string }[]>`select id::text, title from work.ventures where id = any(${ids}::uuid[])` : [];
  return { rows, titles: Object.fromEntries(titles.map((t) => [t.id, t.title])) };
}

/** The endorsements the student gave (newest 50). */
export async function endorsementsGiven(db: Db, me: string) {
  return db<{ id: string; endorsee_id: string; skill_id: string; venture_id: string; created_at: Date }[]>`
    select id::text, endorsee_id::text, skill_id, venture_id::text, created_at from work.endorsements where endorser_id = ${me} order by created_at desc limit 50`;
}

/** `ops_proof_tasks()`: the bank with how many started and finished each. */
export async function proofTaskBank(db: Db) {
  return db`
    select t.id::text, t.skill_id, k.name as skill, t.title, t.difficulty, t.brief, t.checklist, t.active, t.updated_at,
           (select count(*)::int from work.task_attempts a where a.task_id = t.id) as started,
           (select count(*)::int from work.task_attempts a where a.task_id = t.id and a.status = 'done') as done
      from work.proof_tasks t join work.skills k on k.id = t.skill_id
     order by k.name, array_position(array['starter', 'core', 'stretch'], t.difficulty), t.title`;
}

export interface ProofTaskInput {
  id: string | null;
  skillId: string;
  title: string;
  difficulty: string;
  brief: string;
  checklist: string[];
  active: boolean;
  reason: string;
}

/** `ops_save_proof_task`: add or edit one task, audited with its state before and after. */
export async function saveProofTask(tx: Tx, staff: string, p: ProofTaskInput): Promise<string> {
  const reason = p.reason.trim();
  if (reason.length < 3 || reason.length > 500) throw refused("give_reason");
  const [skill] = await tx`select 1 from work.skills where id = ${p.skillId} and retired_at is null`;
  if (!skill) throw refused("choose_skill");
  const items = p.checklist.map((c) => c.trim());
  if (items.length < 3 || items.length > 6 || items.some((c) => c.length < 3 || c.length > 200)) throw refused("checklist_range");
  if (p.id === null) {
    const [r] = await tx<{ id: string }[]>`
      insert into work.proof_tasks (skill_id, title, difficulty, brief, checklist, active, author_id)
      values (${p.skillId}, ${p.title.trim()}, ${p.difficulty}, ${p.brief.trim()}, ${JSON.stringify(items)}::text::jsonb, ${p.active}, ${staff})
      returning id::text`;
    await audit(tx, { staffId: staff, action: "proof_task.create", targetType: "proof_task", targetId: r!.id, reason, before: {}, after: { ...p, checklist: items } });
    return r!.id;
  }
  const [old] = await tx<{ skill_id: string; title: string; difficulty: string; brief: string; checklist: unknown; active: boolean }[]>`
    select skill_id, title, difficulty, brief, checklist, active from work.proof_tasks where id = ${p.id} for update`;
  if (!old) throw refused("task_not_found");
  await tx`
    update work.proof_tasks set skill_id = ${p.skillId}, title = ${p.title.trim()}, difficulty = ${p.difficulty}, brief = ${p.brief.trim()},
           checklist = ${JSON.stringify(items)}::text::jsonb, active = ${p.active}, updated_at = now() where id = ${p.id}`;
  await audit(tx, { staffId: staff, action: "proof_task.update", targetType: "proof_task", targetId: p.id, reason, before: old, after: { ...p, checklist: items } });
  return p.id;
}
