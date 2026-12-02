import { create } from "@bufbuild/protobuf";
import type { HandlerContext, ServiceImpl } from "@connectrpc/connect";
import * as M from "@skilient/contracts/market/v1/market_pb";
import { z } from "zod";
import { member, portals, type Row } from "../store/db";
import { billingSubjects, staleOffers } from "../store/billing";
import * as OP from "../store/openings";
import { doc, json, me, onward, opt, parse, staff, write, type ApiDeps } from "./util";

type Impl = Partial<ServiceImpl<typeof M.MarketService>>;
const WORK = ["venture_roles", "paths", "swaps"];
const iso = (s: string | null | undefined) => (s ? new Date(s).toISOString().replace("Z", "+00:00") : null);

/** Every category's items for the student (one batch read per owner, in parallel). */
async function itemsFor(deps: ApiDeps, ctx: HandlerContext, me: string, cats: string[]): Promise<Map<string, OP.Item[]>> {
  const call = onward(ctx);
  const m = await member(deps.sql, me);
  const uni = m?.university_id ?? null;
  const [events, rounds] = await Promise.all([
    cats.includes("events") ? OP.communityIds(deps.sql, uni, "event") : Promise.resolve([]),
    cats.includes("inductions") ? OP.communityIds(deps.sql, uni, "induction") : Promise.resolve([]),
  ]);
  const [work, titles, ...market] = await Promise.all([
    cats.some((c) => WORK.includes(c)) ? deps.ports.openingItems(me, cats.filter((c) => WORK.includes(c)), call).catch(() => new Map<string, OP.Item[]>()) : Promise.resolve(new Map<string, OP.Item[]>()),
    deps.ports
      .communityTitles({ eventIds: events.map((e) => e.id), roundIds: rounds.map((r) => r.id), societyIds: [...new Set([...events, ...rounds].map((x) => x.society_id).filter((x): x is string => Boolean(x)))] }, call)
      .catch(() => ({ events: new Map(), rounds: new Map(), societies: new Map() })),
    ...cats.map((c) => (["jobs", "contact_requests", "applications", "competitions", "job_fairs"].includes(c) ? OP.marketItems(deps.sql, me, uni, c) : Promise.resolve(null))),
  ]);
  const out = new Map<string, OP.Item[]>();
  cats.forEach((c, i) => {
    if (market[i]) out.set(c, market[i]!);
    else if (WORK.includes(c)) out.set(c, work.get(c) ?? []);
    else if (c === "events")
      out.set(
        c,
        events
          .filter((e) => titles.events.has(e.id))
          .map((e) => {
            const t = titles.events.get(e.id)!;
            return { id: e.id, kind: "event", title: t.title, host: titles.societies.get(e.society_id ?? "")?.name ?? null, detail: null, href: `/events/${e.id}`, deadline: iso(t.startsAt), created_at: iso(e.at?.toISOString()), matched: false };
          }),
      );
    else if (c === "inductions")
      out.set(
        c,
        rounds
          .filter((r) => titles.rounds.has(r.id))
          .map((r) => {
            const s = titles.societies.get(r.society_id ?? "");
            return { id: r.id, kind: "induction", title: titles.rounds.get(r.id)!.title, host: s?.name ?? null, detail: null, href: `/societies/${s?.slug ?? ""}/inductions/${r.id}`, deadline: iso(r.deadline?.toISOString()), created_at: iso(r.at?.toISOString()), matched: false };
          }),
      );
    else out.set(c, []);
  });
  return out;
}

/** Openings, and the batch reads other services make (notify's notice facts, trust's inbox and appeals). */
export function studentsApi(deps: ApiDeps): Impl {
  const { sql } = deps;
  return {
    async portalsState() {
      const p = await portals(sql);
      return create(M.PortalsStateResponseSchema, p);
    },

    // ---- The university page, for a member ----
    async myUniAnnouncements(req, ctx) {
      const user = me(ctx);
      const m = await member(sql, user);
      if (!m?.university_id) return create(M.MyUniAnnouncementsResponseSchema, { json: "[]" });
      const limit = Math.min(Math.max(req.limit || 5, 1), 10);
      const log = await sql<{ post_id: string }[]>`
        select post_id::text from market.announcement_log where university_id = ${m.university_id} order by created_at desc limit 100`;
      if (log.length === 0) return create(M.MyUniAnnouncementsResponseSchema, { json: "[]" });
      const items = await deps.ports.announcements({ universityId: m.university_id, postIds: log.map((l) => l.post_id) }, onward(ctx));
      const now = Date.now();
      // Targets are the poster's choice: empty means everyone, otherwise the member's department and batch must be listed.
      const reaches = (list: unknown, value: string | number | null) => !Array.isArray(list) || list.length === 0 || (value !== null && list.map(String).includes(String(value)));
      const visible = items
        .filter((i) => i["hidden"] !== true && Date.parse(String(i["expires_at"])) > now)
        .filter((i) => reaches(i["department_ids"], m.department_id) && reaches(i["batches"], m.graduation_year))
        .sort((a, b) => String(b["created_at"]).localeCompare(String(a["created_at"])))
        .slice(0, limit)
        .map((i) => ({ id: i["id"], body: i["body"], category: i["category"] ?? null, created_at: i["created_at"] }));
      return create(M.MyUniAnnouncementsResponseSchema, { json: JSON.stringify(visible) });
    },
    async landingStats() {
      // The counts live in people (verified students, live universities) and work (ventures); market keeps no read
      // model of them yet, so every number stays hidden (null), as the page does below `marketing.stats_min`.
      return create(M.LandingStatsResponseSchema, { json: JSON.stringify({ universities: [], verified_students: null, ventures: null, shipped_ventures: null }) });
    },

    // ---- Openings ----
    async openingsOverview(_req, ctx) {
      const user = me(ctx);
      const cats = await OP.categories(sql);
      const items = await itemsFor(deps, ctx, user, cats);
      const m = await member(sql, user);
      const v = await OP.overview(sql, user, items, m?.university_id ?? null);
      return create(M.OpeningsOverviewResponseSchema, { json: await doc(deps, ctx, v) });
    },
    async openings(req, ctx) {
      const user = me(ctx);
      const q = opt(req.query.trim());
      await OP.checkList(sql, req.category, req.sort || "newest", q);
      const items = (await itemsFor(deps, ctx, user, [req.category])).get(req.category) ?? [];
      const l = await OP.limits(sql);
      return create(M.OpeningsResponseSchema, { json: await doc(deps, ctx, { category: req.category, ...OP.page(items, req.sort || "newest", req.matchedOnly, q, req.after, l.page) }) });
    },
    async markOpeningsSeen(req, ctx) {
      const user = me(ctx);
      // The nav badge (people's shell) counts categories still new after this mark.
      const cats = await OP.categories(sql);
      const items = req.category === "overview" ? await itemsFor(deps, ctx, user, cats) : null;
      return write(deps, ctx, M.MarkOpeningsSeenRequestSchema, M.MarkOpeningsSeenResponseSchema, req, async (tx) => {
        await OP.markSeen(tx, user, req.category, req.category === "overview" && items ? 0 : null);
        return {};
      });
    },
    async openingsThisWeek(_req, ctx) {
      const user = me(ctx);
      const m = await member(sql, user);
      const w = await OP.thisWeek(sql, m?.university_id ?? null);
      if (!w.built_at) return create(M.OpeningsThisWeekResponseSchema, { json: JSON.stringify({ built_at: null, posts: [], events: [], inductions: [], ventures: [] }) });
      const call = onward(ctx);
      const live = await sql<{ id: string; society_id: string | null; kind: string }[]>`
        select id::text, society_id::text, kind from market.community_openings
         where (kind = 'event' and id = any(${w.events}::uuid[]) and status in ('published', 'live') and starts_at > now() - interval '1 day')
            or (kind = 'induction' and id = any(${w.inductions}::uuid[]) and status = 'open')`;
      const [titles, ventures] = await Promise.all([
        deps.ports
          .communityTitles({ eventIds: live.filter((x) => x.kind === "event").map((x) => x.id), roundIds: live.filter((x) => x.kind === "induction").map((x) => x.id), societyIds: live.map((x) => x.society_id).filter((x): x is string => Boolean(x)) }, call)
          .catch(() => ({ events: new Map(), rounds: new Map(), societies: new Map() })),
        deps.ports.ventureCards(user, w.ventures, call).catch(() => new Map<string, Row>()),
      ]);
      const soc = (s: string | null) => titles.societies.get(s ?? "");
      return create(M.OpeningsThisWeekResponseSchema, {
        json: JSON.stringify({
          built_at: w.built_at,
          week_start: w.week_start,
          posts: [],
          events: live
            .filter((x) => x.kind === "event" && titles.events.has(x.id))
            .map((x) => ({ id: x.id, title: titles.events.get(x.id)!.title, host: soc(x.society_id)?.name ?? null, starts_at: titles.events.get(x.id)!.startsAt, href: `/events/${x.id}` }))
            .sort((a, b) => Date.parse(a.starts_at) - Date.parse(b.starts_at)),
          inductions: live
            .filter((x) => x.kind === "induction" && titles.rounds.has(x.id))
            .map((x) => ({ id: x.id, title: titles.rounds.get(x.id)!.title, host: soc(x.society_id)?.name ?? null, deadline: titles.rounds.get(x.id)!.deadline, href: `/societies/${soc(x.society_id)?.slug ?? ""}/inductions/${x.id}` })),
          ventures: w.ventures.filter((v) => ventures.has(v)).map((v) => ({ ...ventures.get(v)!, href: `/ventures/${v}` })),
        }),
      });
    },

    // ---- Other services' batch reads ----
    async noticeFacts(req, ctx) {
      const want = parse(z.record(z.string(), z.array(z.uuid()).max(500)), json(req.noticesJson || "{}"));
      const ids = (k: string) => want[k] ?? [];
      const [r] = await sql<{ v: Row }[]>`
        select jsonb_build_object(
          'organizations', (select coalesce(jsonb_object_agg(o.id, jsonb_build_object('org_name', o.name, 'reason', o.status_reason)), '{}') from market.organizations o where o.id = any(${ids("organizations")}::uuid[])),
          'contact_requests', (select coalesce(jsonb_object_agg(c.id, jsonb_build_object('role_title', c.role_title, 'org_name', o.name)), '{}') from market.contact_requests c join market.organizations o on o.id = c.org_id where c.id = any(${ids("contact_requests")}::uuid[])),
          'applications', (select coalesce(jsonb_object_agg(a.id, jsonb_build_object('job_title', j.title, 'org_name', o.name)), '{}') from market.job_applications a join market.job_posts j on j.id = a.job_id join market.organizations o on o.id = j.org_id where a.id = any(${ids("applications")}::uuid[])),
          'jobs', (select coalesce(jsonb_object_agg(j.id, jsonb_build_object('job_title', j.title, 'org_name', o.name)), '{}') from market.job_posts j join market.organizations o on o.id = j.org_id where j.id = any(${ids("jobs")}::uuid[])),
          'competitions', (select coalesce(jsonb_object_agg(c.id, jsonb_build_object('title', c.title, 'reason', c.review_note)), '{}') from market.competitions c where c.id = any(${ids("competitions")}::uuid[])),
          'teams', (select coalesce(jsonb_object_agg(t.id, jsonb_build_object('team', t.name)), '{}') from market.competition_teams t where t.id = any(${ids("teams")}::uuid[])),
          'claims', (select coalesce(jsonb_object_agg(c.id, jsonb_build_object('reason', c.review_reason)), '{}') from market.university_claims c where c.id = any(${ids("claims")}::uuid[])),
          'domain_requests', (select coalesce(jsonb_object_agg(r.id, jsonb_build_object('domain', r.domain, 'reason', r.review_reason)), '{}') from market.university_domain_requests r where r.id = any(${ids("domain_requests")}::uuid[])),
          'batch_requests', (select coalesce(jsonb_object_agg(r.id, jsonb_build_object('year', r.batch_year, 'reason', r.review_reason)), '{}') from market.final_year_batch_requests r where r.id = any(${ids("batch_requests")}::uuid[])),
          'awards', (select coalesce(jsonb_object_agg(w.id, jsonb_build_object('award', b.name, 'university', '$university:' || b.university_id)), '{}') from market.badge_awards w join market.university_badges b on b.id = w.badge_id where w.id = any(${ids("awards")}::uuid[])),
          'events', (select coalesce(jsonb_object_agg(e.id, jsonb_build_object('title', e.title, 'starts_at', e.starts_at)), '{}') from market.uni_events e where e.id = any(${ids("events")}::uuid[])),
          'fairs', (select coalesce(jsonb_object_agg(f.id, jsonb_build_object('fair', f.title)), '{}') from market.job_fairs f where f.id = any(${ids("fairs")}::uuid[])),
          'queue', (select coalesce(jsonb_object_agg(q.id, jsonb_build_object('company', o.name)), '{}') from market.job_fair_queue q join market.job_fair_booths b on b.id = q.booth_id join market.organizations o on o.id = b.org_id where q.id = any(${ids("queue")}::uuid[])),
          'saved_searches', (select coalesce(jsonb_object_agg(s.id, jsonb_build_object('name', s.name)), '{}') from market.saved_searches s where s.id = any(${ids("saved_searches")}::uuid[])),
          'questions', (select coalesce(jsonb_object_agg(q.id, jsonb_build_object('prompt', q.prompt, 'reason', q.removed_reason)), '{}') from market.university_questions q where q.id = any(${ids("questions")}::uuid[])),
          'hides', (select coalesce(jsonb_object_agg(h.id, jsonb_build_object('reason', h.reason, 'university', '$university:' || h.university_id, 'kind', h.target_type)), '{}') from market.university_hides h where h.id = any(${ids("hides")}::uuid[])),
          'universities', (select coalesce(jsonb_object_agg(u, '$university:' || u), '{}') from unnest(${ids("universities")}::uuid[]) u)) as v`;
      return create(M.NoticeFactsResponseSchema, { json: await doc(deps, ctx, r!.v) });
    },
    async opsInboxQueues(_req, ctx) {
      await staff(deps, ctx, "accounts");
      const rows = await sql<{ queue: string; id: string; title: string; detail: string | null; waiting_since: Date; href: string }[]>`
        select 'organizations' as queue, o.id::text, o.name as title, o.domain as detail, o.created_at as waiting_since, '/ops/orgs/' || o.id as href
          from market.organizations o where o.status = 'pending'
        union all
        select 'university_claims', c.id::text, '$university:' || c.university_id, c.title, c.created_at, '/ops/universities?claim=' || c.id
          from market.university_claims c where c.status = 'pending'
        union all
        select 'university_domains', r.id::text, r.domain, '$university:' || r.university_id, r.created_at, '/ops/universities?domain=' || r.id
          from market.university_domain_requests r where r.status = 'pending'
        order by waiting_since`;
      return create(M.OpsInboxQueuesResponseSchema, { json: await doc(deps, ctx, rows.map((r) => ({ ...r, claimed_by: null }))) });
    },
    async appealSubjects(req) {
      const user = parse(z.uuid(), req.userId);
      const orgs = await sql<{ org_id: string; name: string }[]>`
        select o.id::text as org_id, o.name from market.org_members m join market.organizations o on o.id = m.org_id
         where m.user_id = ${user} and m.role = 'admin' and m.status = 'active'`;
      return create(M.AppealSubjectsResponseSchema, { json: JSON.stringify({ admin_of: orgs }) });
    },
    async billingSubjects(req) {
      const ids = (xs: string[]) => xs.map((x) => parse(z.uuid(), x));
      const v = await billingSubjects(sql, { orgIds: ids(req.orgIds), universityIds: ids(req.universityIds), userId: req.userId === "" ? null : parse(z.uuid(), req.userId), query: req.query.slice(0, 100) });
      return create(M.BillingSubjectsResponseSchema, { json: JSON.stringify(v) });
    },
    async staleOffers(req) {
      const days = parse(z.number().int().min(1).max(3650), req.days);
      return create(M.StaleOffersResponseSchema, { json: JSON.stringify(await staleOffers(sql, days)) });
    },
  };
}
