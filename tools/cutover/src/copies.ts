import { createHash } from "node:crypto";
import type { ImportRow } from "@skilient/platform/import";

/**
 * Pure builders for every service's event-fed copy tables and split/derived owner tables during W14 cutover.
 * Every service's `src/store/import.ts` receives only its own rows and writes only its own schema.
 */
export interface CutoverDataset {
  users: ImportRow[];
  universities: ImportRow[];
  university_domains: ImportRow[];
  profiles: ImportRow[];
  onboarding_state: ImportRow[];
  friend_requests: ImportRow[];
  friendships: ImportRow[];
  blocks: ImportRow[];
  user_mutes: ImportRow[];
  platform_config: ImportRow[];
  sanctions: ImportRow[];
  ventures: ImportRow[];
  venture_members: ImportRow[];
  venture_follows: ImportRow[];
  venture_completions: ImportRow[];
  venture_completion_members: ImportRow[];
  contributions: ImportRow[];
  contribution_confirmations: ImportRow[];
  github_pull_requests: ImportRow[];
  application_threads: ImportRow[];
  swaps: ImportRow[];
  skills: ImportRow[];
  user_skills: ImportRow[];
  endorsements: ImportRow[];
  credentials: ImportRow[];
  recognised_issuers: ImportRow[];
  posts: ImportRow[];
  micro_survey_responses: ImportRow[];
  societies: ImportRow[];
  society_members: ImportRow[];
  record_entries: ImportRow[];
  ranking_scores: ImportRow[];
  anti_gaming_flags: ImportRow[];
  organizations: ImportRow[];
  org_members: ImportRow[];
  competition_awards: ImportRow[];
  university_admins: ImportRow[];
  notifications: ImportRow[];
}

export function departmentHash(department: unknown): string | null {
  if (typeof department !== "string" || department.trim() === "") return null;
  return createHash("sha256").update(department, "utf8").digest("hex");
}

/** Return the latest version row per key from `platform_config`. */
export function latestConfigByKey(rows: readonly ImportRow[]): Map<string, ImportRow> {
  const latest = new Map<string, ImportRow>();
  for (const r of rows) {
    const key = String(r.key ?? "");
    if (!key) continue;
    const prev = latest.get(key);
    if (!prev || Number(r.version ?? 0) >= Number(prev.version ?? 0)) {
      latest.set(key, r);
    }
  }
  return latest;
}

const TWO_PART_CONFIG_KEY = /^[a-z_]+\.[a-z_]+$/;

function configSubset(latest: Map<string, ImportRow>, prefixes: readonly string[], withVersion: boolean): ImportRow[] {
  const out: ImportRow[] = [];
  for (const [key, r] of latest) {
    if (!prefixes.some((p) => key === p || key.startsWith(p))) continue;
    if (!TWO_PART_CONFIG_KEY.test(key) && !withVersion) continue;
    const row: ImportRow = { key, value: r.value, updated_at: r.created_at ?? new Date().toISOString() };
    if (withVersion) row.version = Number(r.version ?? 1);
    out.push(row);
  }
  return out;
}

function orderedPair(a: string, b: string): [string, string] | null {
  if (!a || !b || a === b) return null;
  return a < b ? [a, b] : [b, a];
}

export interface DerivedTables {
  /** Extra owner tables derived from columns split off from legacy tables. */
  extra: {
    market_recruiter_prefs: ImportRow[];
    market_university_owners: ImportRow[];
    billing_details: ImportRow[];
  };
  /** Event-fed copy tables keyed by service name, then table name. */
  copies: Record<string, Record<string, ImportRow[]>>;
}

export function buildDerivedAndCopies(d: Partial<CutoverDataset>): DerivedTables {
  const universities = d.universities ?? [];
  const domains = d.university_domains ?? [];
  const profiles = d.profiles ?? [];
  const onboarding = d.onboarding_state ?? [];
  const friendRequests = d.friend_requests ?? [];
  const friendships = d.friendships ?? [];
  const blocks = d.blocks ?? [];
  const mutes = d.user_mutes ?? [];
  const configRows = d.platform_config ?? [];
  const sanctions = d.sanctions ?? [];
  const ventures = d.ventures ?? [];
  const ventureMembers = d.venture_members ?? [];
  const ventureFollows = d.venture_follows ?? [];
  const ventureCompletions = d.venture_completions ?? [];
  const ventureCompletionMembers = d.venture_completion_members ?? [];
  const contributions = d.contributions ?? [];
  const confirmations = d.contribution_confirmations ?? [];
  const prs = d.github_pull_requests ?? [];
  const apps = d.application_threads ?? [];
  const swaps = d.swaps ?? [];
  const skills = d.skills ?? [];
  const userSkills = d.user_skills ?? [];
  const endorsements = d.endorsements ?? [];
  const credentials = d.credentials ?? [];
  const issuers = d.recognised_issuers ?? [];
  const posts = d.posts ?? [];
  const surveyResponses = d.micro_survey_responses ?? [];
  const societies = d.societies ?? [];
  const societyMembers = d.society_members ?? [];
  const recordEntries = d.record_entries ?? [];
  const rankingScores = d.ranking_scores ?? [];
  const antiGamingFlags = d.anti_gaming_flags ?? [];
  const orgs = d.organizations ?? [];
  const orgMembers = d.org_members ?? [];
  const competitionAwards = d.competition_awards ?? [];
  const uniAdmins = d.university_admins ?? [];
  const notifications = d.notifications ?? [];

  const uniById = new Map(universities.map((u) => [String(u.id), u]));
  const orgById = new Map(orgs.map((o) => [String(o.id), o]));
  const skillById = new Map(skills.map((s) => [String(s.id), s]));
  const issuerNames = new Set(issuers.map((i) => String(i.name ?? "").toLowerCase()));
  const onboardingByUser = new Map(onboarding.map((o) => [String(o.user_id), o]));
  const latestCfg = latestConfigByKey(configRows);
  const now = new Date().toISOString();

  // 1. Extra owner tables from split legacy columns
  const market_recruiter_prefs: ImportRow[] = profiles.map((p) => ({
    user_id: p.user_id,
    availability: p.availability ?? [],
    city: p.city ?? null,
    remote_ok: Boolean(p.remote_ok ?? false),
    updated_at: p.updated_at ?? now,
  }));

  const market_university_owners: ImportRow[] = universities
    .filter((u) => u.owner_id != null)
    .map((u) => ({
      university_id: u.id,
      owner_id: u.owner_id,
      claimed_at: u.claimed_at ?? u.updated_at ?? now,
    }));

  const billing_details: ImportRow[] = [
    ...orgs
      .filter((o) => o.province != null || o.billing_ntn != null || o.billing_address != null)
      .map((o) => ({
        subject_type: "org",
        subject_id: o.id,
        province: o.province ?? null,
        ntn: o.billing_ntn ?? null,
        address: o.billing_address ?? null,
        updated_at: o.updated_at ?? now,
      })),
    ...universities
      .filter((u) => u.province != null || u.billing_ntn != null || u.billing_address != null)
      .map((u) => ({
        subject_type: "university",
        subject_id: u.id,
        province: u.province ?? null,
        ntn: u.billing_ntn ?? null,
        address: u.billing_address ?? null,
        updated_at: u.updated_at ?? now,
      })),
  ];

  // 2. Identity copies
  const identity_allowed_domains: ImportRow[] = domains.map((dom) => {
    const uni = uniById.get(String(dom.university_id));
    return {
      domain: dom.domain,
      university_id: dom.university_id,
      kind: dom.kind ?? "student",
      university_live_at: uni?.live_at ?? null,
      updated_at: now,
    };
  });

  const identity_profile_facts: ImportRow[] = profiles.map((p) => {
    const ob = onboardingByUser.get(String(p.user_id));
    return {
      user_id: p.user_id,
      has_profile: true,
      role: p.role ?? "student",
      university_id: p.university_id ?? null,
      onboarding_complete: Boolean(p.onboarding_complete ?? false),
      onboarding_step: ob?.step ?? null,
      status: p.status ?? "active",
      updated_at: p.updated_at ?? now,
    };
  });

  const identity_recruiter_org_domains: ImportRow[] = [];
  for (const m of orgMembers) {
    const org = orgById.get(String(m.org_id));
    if (!org?.domain) continue;
    identity_recruiter_org_domains.push({ user_id: m.user_id, org_domain: org.domain, updated_at: now });
  }

  const identity_gate_config = configSubset(latestCfg, ["portals.", "signup.", "auth."], false);

  // 3. People copies
  const people_group_members: ImportRow[] = [
    ...ventureMembers.map((vm) => ({
      kind: "venture",
      group_id: vm.venture_id,
      user_id: vm.user_id,
      updated_at: vm.joined_at ?? now,
    })),
    ...societyMembers.map((sm) => ({
      kind: "society",
      group_id: sm.society_id,
      user_id: sm.user_id,
      updated_at: sm.joined_at ?? now,
    })),
  ];

  const people_skill_levels: ImportRow[] = userSkills.map((us) => {
    const sk = skillById.get(String(us.skill_id));
    return {
      user_id: us.user_id,
      skill_id: us.skill_id,
      skill_label: sk?.name ?? String(us.skill_id),
      level: us.level ?? 0,
      updated_at: us.updated_at ?? now,
    };
  });

  const unreadNotifByUser = new Map<string, number>();
  for (const n of notifications) {
    if (n.read_at == null && n.user_id) {
      const uid = String(n.user_id);
      unreadNotifByUser.set(uid, (unreadNotifByUser.get(uid) ?? 0) + 1);
    }
  }
  const pendingReqByUser = new Map<string, number>();
  for (const fr of friendRequests) {
    if (fr.status === "pending" && fr.recipient_id) {
      const uid = String(fr.recipient_id);
      pendingReqByUser.set(uid, (pendingReqByUser.get(uid) ?? 0) + 1);
    }
  }
  const people_shell_counts: ImportRow[] = [
    ...[...unreadNotifByUser.entries()].map(([user_id, count]) => ({ user_id, key: "notifications.unread", count, updated_at: now })),
    ...[...pendingReqByUser.entries()].map(([user_id, count]) => ({ user_id, key: "friends.pending", count, updated_at: now })),
  ];

  // 4. Content copies
  const content_members: ImportRow[] = profiles.map((p) => ({
    user_id: p.user_id,
    role: p.role ?? "student",
    university_id: p.university_id ?? null,
    department_id: p.department_id ?? null,
    department_hash: departmentHash(p.department),
    graduation_year: p.graduation_year ?? null,
    visibility: p.visibility ?? "global",
    status: p.status ?? "active",
    onboarding_complete: Boolean(p.onboarding_complete ?? false),
    account_created_at: p.created_at ?? now,
    updated_at: p.updated_at ?? now,
  }));

  const content_group_members: ImportRow[] = [
    ...ventureMembers.map((vm) => ({
      kind: "venture",
      group_id: vm.venture_id,
      user_id: vm.user_id,
      role: "member",
    })),
    ...societyMembers.map((sm) => ({
      kind: "society",
      group_id: sm.society_id,
      user_id: sm.user_id,
      role: sm.role === "president" ? "president" : sm.role === "officer" ? "officer" : "member",
    })),
  ];

  const content_ventures: ImportRow[] = ventures.map((v) => ({
    venture_id: v.id,
    owner_id: v.owner_id,
    university_id: v.university_id ?? null,
    status: v.status ?? "in_progress",
    visibility: v.visibility ?? "public",
    updated_at: v.updated_at ?? now,
  }));

  const content_societies: ImportRow[] = societies.map((s) => ({
    society_id: s.id,
    university_id: s.university_id,
    status: s.status ?? "verified",
    updated_at: s.updated_at ?? now,
  }));

  const content_uni_seats: ImportRow[] = uniAdmins.map((ua) => ({
    user_id: ua.user_id,
    university_id: ua.university_id,
    role: ua.role,
  }));

  // 5. Messaging copies
  const messaging_profiles: ImportRow[] = profiles.map((p) => ({
    user_id: p.user_id,
    university_id: p.university_id ?? null,
    visibility: p.visibility ?? "global",
    read_receipts: p.chat_read_receipts ?? true,
    status: p.status ?? "active",
    updated_at: p.updated_at ?? now,
  }));

  const messaging_ventures: ImportRow[] = ventures.map((v) => ({
    venture_id: v.id,
    owner_id: v.owner_id,
    updated_at: v.updated_at ?? now,
  }));

  const dmAllowMap = new Map<string, ImportRow>();
  for (const a of apps) {
    if (a.status === "accepted" && a.candidate_id && a.owner_id) {
      const pair = orderedPair(String(a.candidate_id), String(a.owner_id));
      if (pair) dmAllowMap.set(`${pair[0]}:${pair[1]}:application`, { user_id_a: pair[0], user_id_b: pair[1], reason: "application" });
    }
  }
  for (const sw of swaps) {
    const a = sw.teacher_id ?? sw.initiator_id;
    const b = sw.learner_id ?? sw.partner_id;
    if (sw.status && sw.status !== "declined" && sw.status !== "cancelled" && a && b) {
      const pair = orderedPair(String(a), String(b));
      if (pair) dmAllowMap.set(`${pair[0]}:${pair[1]}:swap`, { user_id_a: pair[0], user_id_b: pair[1], reason: "swap" });
    }
  }

  // 6. Work copies
  const work_members: ImportRow[] = profiles.map((p) => ({
    user_id: p.user_id,
    role: p.role ?? "student",
    university_id: p.university_id ?? null,
    department_id: p.department_id ?? null,
    department_hash: departmentHash(p.department),
    graduation_year: p.graduation_year ?? null,
    visibility: p.visibility ?? "global",
    status: p.status ?? "active",
    onboarding_complete: Boolean(p.onboarding_complete ?? false),
    updated_at: p.updated_at ?? now,
  }));

  const work_ranking_tiers: ImportRow[] = rankingScores
    .filter((rs) => rs.tier != null)
    .map((rs) => ({
      user_id: rs.user_id,
      tier: rs.tier,
      ranked: Boolean(rs.ranked ?? false),
      updated_at: rs.computed_at ?? now,
    }));

  const work_ranking_flags: ImportRow[] = antiGamingFlags
    .filter(
      (f) =>
        (f.kind === "ring" || f.kind === "swap_ring" || f.kind === "swap_repeat") &&
        (f.status === "open" || f.status === "upheld"),
    )
    .map((f) => ({
      flag_id: f.id,
      kind: f.kind,
      members: f.members ?? [],
      status: f.status ?? "open",
      updated_at: f.reviewed_at ?? f.created_at ?? now,
    }));

  // 7. Community copies
  const community_members: ImportRow[] = profiles.map((p) => ({
    user_id: p.user_id,
    role: p.role ?? "student",
    university_id: p.university_id ?? null,
    department_hash: departmentHash(p.department),
    graduation_year: p.graduation_year ?? null,
    status: p.status ?? "active",
    onboarding_complete: Boolean(p.onboarding_complete ?? false),
    updated_at: p.updated_at ?? now,
  }));

  // 8. Credentials copies
  const credentials_society_officers: ImportRow[] = societyMembers
    .filter((m) => m.role && m.role !== "member")
    .map((m) => ({
      society_id: m.society_id,
      user_id: m.user_id,
      role: m.role === "president" ? "president" : "officer",
    }));

  // 9. Ranking copies
  const ranking_members: ImportRow[] = profiles.map((p) => ({
    user_id: p.user_id,
    role: p.role ?? "student",
    university_id: p.university_id ?? null,
    department_hash: departmentHash(p.department),
    graduation_year: p.graduation_year ?? null,
    status: p.status ?? "active",
    graduated_at: p.graduated_at ?? null,
    onboarding_complete: Boolean(p.onboarding_complete ?? false),
    leaderboard_opt_out: Boolean(p.leaderboard_opt_out ?? false),
    updated_at: p.updated_at ?? now,
  }));

  const ranking_ventures: ImportRow[] = ventures.map((v) => ({
    venture_id: v.id,
    owner_id: v.owner_id,
    status: v.status ?? "in_progress",
    updated_at: v.updated_at ?? now,
  }));

  const ranking_pull_requests: ImportRow[] = prs
    .filter((pr) => pr.merged_at != null)
    .map((pr) => ({
      user_id: pr.user_id,
      repo_id: pr.repo_github_id,
      number: pr.number,
      repo: pr.repo_full_name ?? pr.repo ?? "",
      merged_at: pr.merged_at,
      counted: Boolean(pr.counted ?? true),
    }));

  const ranking_user_skills: ImportRow[] = userSkills.map((us) => {
    const sk = skillById.get(String(us.skill_id));
    return {
      user_id: us.user_id,
      skill_id: us.skill_id,
      level: us.level ?? 0,
      category: sk?.category ?? null,
      label: sk?.name ?? null,
    };
  });

  const ranking_credentials: ImportRow[] = credentials.map((c) => ({
    id: c.id,
    user_id: c.user_id,
    status: c.status,
    expires_on: c.expires_on ?? null,
    recognised: issuerNames.has(String(c.issuer ?? "").toLowerCase()),
    created_at: c.created_at ?? now,
  }));

  const ranking_posts: ImportRow[] = posts.map((p) => ({
    id: p.id,
    author_id: p.author_id,
    created_at: p.created_at ?? now,
    removed: p.removed_at != null,
  }));

  const ranking_societies: ImportRow[] = societies.map((s) => ({
    society_id: s.id,
    status: s.status ?? "verified",
    verified_at: s.verified_at ?? null,
  }));

  const ranking_formulas: ImportRow[] = configRows
    .filter((r) => r.key === "ranking.formula")
    .map((r) => ({
      version: Number(r.version ?? 1),
      value: r.value,
      effective_at: r.effective_at ?? r.created_at ?? now,
      reason: r.reason ?? "imported",
    }));

  const copy_friendships: ImportRow[] = friendships.map((f) => ({
    user_id_a: f.user_id_a,
    user_id_b: f.user_id_b,
  }));
  const copy_blocks: ImportRow[] = blocks.map((b) => ({
    blocker_id: b.blocker_id,
    blocked_id: b.blocked_id,
  }));
  const copy_mutes: ImportRow[] = mutes.map((m) => ({
    user_id: m.user_id ?? m.muter_id,
    muted_id: m.muted_id,
  }));
  const copy_venture_follows: ImportRow[] = ventureFollows.map((vf) => ({
    venture_id: vf.venture_id,
    user_id: vf.user_id,
  }));
  const copy_competition_awards: ImportRow[] = competitionAwards.map((ca) => ({
    student_id: ca.student_id,
    competition_id: ca.competition_id,
    skill_id: ca.skill_id,
    kind: ca.kind,
    created_at: ca.created_at ?? now,
  }));
  const ranking_venture_completions: ImportRow[] = ventureCompletions.map((vc) => ({
    venture_id: vc.venture_id,
    owner_id: vc.owner_id ?? null,
    completed_at: vc.completed_at ?? vc.created_at ?? now,
    team_size: vc.team_size ?? 1,
    weeks: vc.weeks ?? 1,
    skill_tags: vc.skill_tags ?? 0,
    deliverables: vc.deliverables ?? 0,
    verified_members: vc.verified_members ?? 0,
  }));
  const ranking_venture_completion_members: ImportRow[] = ventureCompletionMembers.map((vcm) => ({
    venture_id: vcm.venture_id,
    user_id: vcm.user_id,
    github_days: vcm.github_days ?? 0,
    verified_entries: vcm.verified_entries ?? 0,
    unconfirmed_entries: vcm.unconfirmed_entries ?? 0,
  }));
  const ranking_contributions: ImportRow[] = contributions.map((c) => ({
    id: c.id,
    venture_id: c.venture_id,
    user_id: c.user_id,
    source: c.source,
    before_venture: Boolean(c.before_venture ?? false),
    corrects_id: c.corrects_id ?? null,
    created_at: c.created_at ?? now,
  }));
  const ranking_confirmations: ImportRow[] = confirmations.map((cf) => ({
    contribution_id: cf.contribution_id,
    confirmer_id: cf.confirmer_id,
    created_at: cf.created_at ?? now,
  }));
  const ranking_endorsements: ImportRow[] = endorsements.map((e) => ({
    id: e.id,
    endorser_id: e.endorser_id,
    endorsee_id: e.endorsee_id,
    venture_id: e.venture_id,
    skill_id: e.skill_id,
    endorser_kind: e.endorser_kind === "teacher" ? "teacher" : "student",
    hidden: Boolean(e.hidden ?? false),
    created_at: e.created_at ?? now,
  }));
  const ranking_survey_responses: ImportRow[] = surveyResponses.map((sr) => ({
    post_id: sr.post_id,
    user_id: sr.user_id,
    dimension: sr.dimension,
    answer: Boolean(sr.answer),
    weight: sr.weight ?? 1,
    created_at: sr.created_at ?? now,
  }));
  const ranking_record_entries: ImportRow[] = recordEntries
    .filter((re) => re.signed_at != null && (re.status === "sealed" || re.status === "revoked" || re.status === "superseded"))
    .map((re) => ({
      id: re.id,
      user_id: re.user_id,
      kind: re.kind,
      issuer_type: re.issuer_type,
      issuer_id: re.issuer_id ?? null,
      occurred_on: re.occurred_on,
      signed_at: re.signed_at,
      status: re.status,
      evidence: re.payload && typeof re.payload === "object" ? re.payload : {},
    }));

  // 10. Market copies
  const market_members: ImportRow[] = profiles.map((p) => ({
    user_id: p.user_id,
    role: p.role ?? "student",
    university_id: p.university_id ?? null,
    department_id: p.department_id ?? null,
    department_hash: departmentHash(p.department),
    graduation_year: p.graduation_year ?? null,
    visibility: p.visibility ?? "global",
    status: p.status ?? "active",
    onboarding_complete: Boolean(p.onboarding_complete ?? false),
    recruiter_visible: Boolean(p.recruiter_visible ?? false),
    looking_for: p.looking_for ?? [],
    availability: p.availability ?? [],
    remote_ok: Boolean(p.remote_ok ?? false),
    updated_at: p.updated_at ?? now,
  }));

  const market_sanctions: ImportRow[] = sanctions
    .filter((s) => s.org_id != null || s.kind === "throttle")
    .map((s) => ({
      sanction_id: s.id,
      user_id: s.user_id ?? null,
      org_id: s.org_id ?? null,
      kind: s.kind,
      until: s.until ?? null,
      per_day: s.per_day ?? null,
      lifted: s.lifted_at != null,
      updated_at: s.lifted_at ?? s.created_at ?? now,
    }));

  const market_skills: ImportRow[] = skills.map((s) => ({
    id: s.id,
    name: s.name,
    category: s.category ?? null,
    retired: Boolean(s.retired ?? false),
    updated_at: now,
  }));

  // 11. Billing copies
  const billing_members: ImportRow[] = profiles.map((p) => ({
    user_id: p.user_id,
    role: p.role ?? "student",
    status: p.status ?? "active",
    university_id: p.university_id ?? null,
    graduation_year: p.graduation_year ?? null,
    onboarding_complete: Boolean(p.onboarding_complete ?? false),
    updated_at: p.updated_at ?? now,
  }));

  return {
    extra: {
      market_recruiter_prefs,
      market_university_owners,
      billing_details,
    },
    copies: {
      identity: {
        allowed_domains: identity_allowed_domains,
        gate_config: identity_gate_config,
        profile_facts: identity_profile_facts,
        recruiter_org_domains: identity_recruiter_org_domains,
      },
      people: {
        group_members: people_group_members,
        skill_levels: people_skill_levels,
        shell_counts: people_shell_counts,
      },
      content: {
        members: content_members,
        friendships: copy_friendships,
        blocks: copy_blocks,
        mutes: copy_mutes,
        ventures: content_ventures,
        group_members: content_group_members,
        venture_follows: copy_venture_follows,
        user_skills: userSkills.map((us) => ({ user_id: us.user_id, skill_id: us.skill_id, level: us.level ?? 0 })),
        societies: content_societies,
        uni_seats: content_uni_seats,
        config: configSubset(latestCfg, ["feed.", "survey.", "posts."], true),
      },
      messaging: {
        profiles: messaging_profiles,
        friendships: copy_friendships,
        blocks: copy_blocks,
        ventures: messaging_ventures,
        dm_allowances: [...dmAllowMap.values()],
      },
      work: {
        members: work_members,
        friendships: copy_friendships,
        blocks: copy_blocks,
        competition_awards: copy_competition_awards,
        ranking_tiers: work_ranking_tiers,
        ranking_flags: work_ranking_flags,
        config: configSubset(latestCfg, ["endorsements.", "credentials.", "code_checks.", "github.", "swaps.", "tasks."], false),
      },
      community: {
        members: community_members,
        friendships: copy_friendships,
        config: configSubset(latestCfg, ["societies.", "events."], false),
      },
      credentials: {
        society_officers: credentials_society_officers,
        config: configSubset(latestCfg, ["record.", "cv."], false),
      },
      ranking: {
        members: ranking_members,
        friendships: copy_friendships,
        blocks: copy_blocks,
        ventures: ranking_ventures,
        venture_completions: ranking_venture_completions,
        venture_completion_members: ranking_venture_completion_members,
        contributions: ranking_contributions,
        confirmations: ranking_confirmations,
        pull_requests: ranking_pull_requests,
        applications: apps.map((a) => ({ id: a.id, owner_id: a.owner_id, status: a.status, created_at: a.created_at, decided_at: a.decided_at ?? null })),
        user_skills: ranking_user_skills,
        endorsements: ranking_endorsements,
        credentials: ranking_credentials,
        posts: ranking_posts,
        survey_responses: ranking_survey_responses,
        societies: ranking_societies,
        record_entries: ranking_record_entries,
        formulas: ranking_formulas,
        config: configSubset(latestCfg, ["ranking."], true),
      },
      notify: {
        blocks: copy_blocks,
      },
      market: {
        members: market_members,
        skills: market_skills,
        sanctions: market_sanctions,
        config: configSubset(latestCfg, ["recruit.", "openings.", "portals.", "uni.", "org."], true),
      },
      billing: {
        members: billing_members,
        config: configSubset(latestCfg, ["billing."], true),
      },
    },
  };
}
