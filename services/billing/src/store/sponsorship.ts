import { day, finalYear, sponsorshipEnd } from "../domain/dates";
import type { UniFacts, UniSeatFacts } from "../ports";
import { lifecycle, now, type Tx } from "./db";
import { syncPublished, value } from "./entitlements";
import { notice } from "./notices";

/**
 * Sponsorship (PRD 4b.7), nightly: each claimed university whose licence includes `uni.sponsored_pro` sponsors Student
 * Pro for its final-year students (Growth; the platform rule's final year unless the university has an exception) or
 * all its active students (Campus). A student who stops qualifying keeps Pro to the end of the first month at least
 * 30 days away and is told now. Students' facts are billing's copy of profile.updated; whether a university is
 * claimed is market's (BillingSubjects); its final-year exception people's (UniversityFacts).
 */
export async function eligible(tx: Tx, universityId: string, claimed: boolean, exception: number | null, at: Date): Promise<string[]> {
  if (!claimed) return [];
  const plan = (await value(tx, "university", universityId, "uni.plan")) as string | null;
  if (!plan || plan === "free") return [];
  const level = (await value(tx, "university", universityId, "uni.sponsored_pro")) as string | null;
  if (level !== "all" && level !== "final_year") return [];
  const year = finalYear(at, exception);
  const rows = await tx<{ user_id: string }[]>`
    select user_id::text from billing.members
     where university_id = ${universityId} and role = 'student' and status = 'active' and (${level} = 'all' or graduation_year = ${year})
     order by user_id`;
  return rows.map((r) => r.user_id);
}

/** The universities sponsorship has to look at: any with a sponsoring grant, or with sponsored students. */
export async function sponsoringUniversities(tx: Tx): Promise<string[]> {
  return (
    await tx<{ id: string }[]>`
      select distinct subject_id::text as id from billing.entitlement_grants where subject_type = 'university' and key = 'uni.sponsored_pro' and revoked_at is null
      union select distinct source_id::text from billing.entitlement_grants where source = 'sponsorship' and revoked_at is null and source_id is not null
      order by 1`
  ).map((r) => r.id);
}

export async function sync(tx: Tx, facts: { claimed: Record<string, UniSeatFacts>; unis: Map<string, UniFacts> }): Promise<{ started: number; ending: number; restored: number }> {
  const at = await now(tx);
  const end = sponsorshipEnd(at, (await lifecycle(tx)).sponsorship_notice_days ?? 30);
  const [t] = await tx<{ grants: Record<string, unknown> }[]>`select grants from billing.plans where id = 'student_pro_monthly'`;
  let started = 0;
  let ending = 0;
  let restored = 0;
  const touched = new Set<string>();
  for (const uni of await sponsoringUniversities(tx)) {
    const f = facts.unis.get(uni);
    const elig = new Set(await eligible(tx, uni, facts.claimed[uni]?.claimed ?? false, f?.finalYearBatch ?? null, at));
    const name = f?.name ?? "your university";
    const current = await tx<{ subject_id: string; open: boolean }[]>`
      select subject_id::text, bool_or(ends_at is null) as open from billing.entitlement_grants
       where source = 'sponsorship' and source_id = ${uni} and key = 'student.plan' and revoked_at is null and (ends_at is null or ends_at > now())
       group by subject_id`;
    const held = new Map(current.map((r) => [r.subject_id, r.open]));
    for (const user of elig) {
      if (held.has(user)) continue;
      for (const [k, v] of Object.entries(t!.grants))
        await tx`
          insert into billing.entitlement_grants (subject_type, subject_id, key, value, source, source_id, reason)
          values ('user', ${user}, ${k}, ${JSON.stringify(v)}::text::jsonb, 'sponsorship', ${uni}, ${`sponsored by ${name}`.slice(0, 500)})`;
      const [paying] = await tx`select 1 from billing.subscriptions where subject_type = 'user' and subject_id = ${user} and status in ('active', 'past_due') and gateway not in ('comp', 'none')`;
      await notice(tx, "user", user, "billing_sponsorship_started", uni, { university_id: uni, paying: Boolean(paying) });
      touched.add(user);
      started++;
    }
    for (const [user, open] of held) {
      if (elig.has(user) && !open) {
        await tx`update billing.entitlement_grants set ends_at = null, notice_sent_at = null where source = 'sponsorship' and source_id = ${uni} and subject_id = ${user} and revoked_at is null`;
        touched.add(user);
        restored++;
      } else if (!elig.has(user) && open) {
        await tx`update billing.entitlement_grants set ends_at = ${end}, notice_sent_at = now() where source = 'sponsorship' and source_id = ${uni} and subject_id = ${user} and revoked_at is null and ends_at is null`;
        await notice(tx, "user", user, "billing_sponsorship_ending", uni, { university_id: uni, ends: day(end) });
        touched.add(user);
        ending++;
      }
    }
  }
  await syncPublished(tx, [...touched].map((id) => ({ type: "user" as const, id })));
  return { started, ending, restored };
}
