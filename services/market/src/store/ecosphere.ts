import { refused, refusedWith, type RefusalReason } from "../refusals";
import { audit, limit, publish, uniAudit, type Db, type Row, type Tx } from "./db";
import { notice } from "./notices";
import { fileReleased } from "./orgs";
import type { Seat } from "./uni";

/**
 * The university's ecosphere: modules, branding (WCAG contrast checked), the welcome message, batch labels and
 * announcement categories, pages and blocks, badges and awards (never read by ranking; in the CV through
 * credentials), semesters, onboarding questions with the sensitive-topic check, and the signed-in /u pages.
 * Ported from 20261018000000_uni_ecosphere.sql. Exam periods are ranking's (UniAddExamPeriod after the seat check).
 */

const len = (s: string) => Array.from(s).length;
export const DEFAULT_MODULES = { feed: true, events: true, ideas: true, teachers: true, leaderboard: true, job_board: true };

export async function ensure(tx: Tx, universityId: string): Promise<void> {
  await tx`insert into market.ecosphere_config (university_id) values (${universityId}) on conflict do nothing`;
}

/** `uni_module(university, key)`: on unless the university turned it off. */
export async function moduleOn(db: Db, universityId: string, key: string): Promise<boolean> {
  const [r] = await db<{ on: boolean | null }[]>`select (modules ->> ${key})::boolean as on from market.ecosphere_config where university_id = ${universityId}`;
  return r?.on ?? true;
}

// ---------------------------------------------------------------------------
// Colours (hex_luminance, contrast_ratio, brand_colour_error)
// ---------------------------------------------------------------------------
export function luminance(hex: string): number | null {
  const v = hex.replace(/^#+/, "").toLowerCase();
  if (!/^[0-9a-f]{6}$/.test(v)) return null;
  const c = [0, 2, 4].map((i) => {
    const x = parseInt(v.slice(i, i + 2), 16) / 255;
    return x <= 0.03928 ? x / 12.92 : ((x + 0.055) / 1.055) ** 2.4;
  });
  return 0.2126 * c[0]! + 0.7152 * c[1]! + 0.0722 * c[2]!;
}
export function contrast(a: string, b: string): number | null {
  const la = luminance(a);
  const lb = luminance(b);
  if (la === null || lb === null) return null;
  return (Math.max(la, lb) + 0.05) / (Math.min(la, lb) + 0.05);
}
const PAGE = { light: "#f0efed", dark: "#0a0a09" };
/** The stack's numeric round(x, 2), half away from zero, as text without trailing zeros dropped. */
const round2 = (x: number) => (Math.round(x * 100 + Number.EPSILON) / 100).toFixed(2);

export function brandColourError(colours: Record<string, { light?: unknown; dark?: unknown } | undefined>): string | null {
  for (const k of ["primary", "accent"]) {
    const c = colours[k];
    if (c === undefined || c === null) continue;
    const light = typeof c.light === "string" ? c.light : "";
    const dark = typeof c.dark === "string" ? c.dark : "";
    if (!/^#[0-9a-fA-F]{6}$/.test(light) || !/^#[0-9a-fA-F]{6}$/.test(dark)) return "colours are #RRGGBB, one for light and one for dark";
    const l = contrast(light, PAGE.light)!;
    if (l < 4.5) return `the ${k} colour for light mode is only ${round2(l)}:1 against the page; it needs 4.5:1`;
    const d = contrast(dark, PAGE.dark)!;
    if (d < 4.5) return `the ${k} colour for dark mode is only ${round2(d)}:1 against the page; it needs 4.5:1`;
  }
  return null;
}

// ---------------------------------------------------------------------------
// Settings
// ---------------------------------------------------------------------------

/** `uni_ecosphere()`: config, the slug (people's), pages. */
export async function ecosphere(tx: Tx, seat: Seat): Promise<Row> {
  await ensure(tx, seat.university_id);
  const [r] = await tx<{ v: Row }[]>`
    select jsonb_build_object(
      'modules', c.modules, 'branding', c.branding, 'welcome', c.welcome, 'batch_labels', c.batch_labels,
      'announcement_categories', to_jsonb(c.announcement_categories), 'slug', '$university_slug:' || c.university_id, 'slug_changed_at', null,
      'pages', coalesce((select jsonb_agg(jsonb_build_object('id', p.id, 'slug', p.slug, 'title', p.title, 'published', p.published, 'position', p.position,
                                                             'blocks', p.blocks, 'updated_at', p.updated_at) order by p.position, p.title)
                           from market.ecosphere_pages p where p.university_id = c.university_id), '[]'::jsonb)) as v
      from market.ecosphere_config c where c.university_id = ${seat.university_id}`;
  return r!.v;
}

export async function saveModules(tx: Tx, seat: Seat, p: Record<string, unknown>): Promise<void> {
  const v: Record<string, boolean> = {};
  for (const k of ["feed", "events", "ideas", "teachers", "leaderboard", "job_board"]) {
    if (typeof p[k] !== "boolean") throw refused("send_every_module_as_on_or_off");
    v[k] = p[k];
  }
  await ensure(tx, seat.university_id);
  await tx`update market.ecosphere_config set modules = ${JSON.stringify(v)}::text::jsonb, updated_by = ${seat.user_id}, updated_at = now() where university_id = ${seat.university_id}`;
  await uniAudit(tx, { universityId: seat.university_id, actorId: seat.user_id, action: "ecosphere.modules", targetType: "ecosphere", targetId: seat.university_id, detail: v });
}

export async function saveBranding(tx: Tx, seat: Seat, p: { primary?: unknown; accent?: unknown; welcome?: string }): Promise<void> {
  const colours = Object.fromEntries(Object.entries({ primary: p.primary, accent: p.accent }).filter(([, x]) => x !== undefined && x !== null)) as Record<string, { light?: unknown; dark?: unknown }>;
  const err = brandColourError(colours);
  if (err) throw refusedWith("brand_colour", err);
  const welcome = (p.welcome ?? "").trim() || null;
  if (welcome && len(welcome) > 1000) throw refused("keep_the_welcome_message_under_1_000");
  await ensure(tx, seat.university_id);
  await tx`
    update market.ecosphere_config set branding = (branding - 'primary' - 'accent') || ${JSON.stringify(colours)}::text::jsonb, welcome = ${welcome},
           updated_by = ${seat.user_id}, updated_at = now() where university_id = ${seat.university_id}`;
  await uniAudit(tx, { universityId: seat.university_id, actorId: seat.user_id, action: "ecosphere.branding", targetType: "ecosphere", targetId: seat.university_id, detail: colours });
}

/** `set_branding_image(kind, path)`. `stored` is media's answer for the path (university-media). */
export async function setBrandingImage(tx: Tx, seat: Seat, kind: string, path: string | null, stored: boolean): Promise<void> {
  if (kind !== "logo" && kind !== "cover") throw refused("unknown_image");
  if (path !== null && (!new RegExp(`^${seat.university_id}/[0-9a-f-]{36}\\.webp$`).test(path) || !stored)) throw refused("upload_the_image_first");
  await ensure(tx, seat.university_id);
  const key = `${kind}_path`;
  const [c] = await tx<{ old: string | null }[]>`select branding ->> ${key} as old from market.ecosphere_config where university_id = ${seat.university_id} for update`;
  await tx`
    update market.ecosphere_config
       set branding = case when ${path}::text is null then branding - ${key} else branding || jsonb_build_object(${key}::text, ${path}::text) end,
           updated_by = ${seat.user_id}, updated_at = now()
     where university_id = ${seat.university_id}`;
  if (path) await tx`insert into market.university_media (path, university_id, uploaded_by) values (${path}, ${seat.university_id}, ${seat.user_id}) on conflict do nothing`;
  if (c?.old && c.old !== path) await releaseMedia(tx, [c.old]);
}

/** University media no longer used: market forgets it and media deletes it. */
export async function releaseMedia(tx: Tx, paths: string[]): Promise<void> {
  if (paths.length === 0) return;
  await tx`delete from market.university_media where path = any(${paths}::text[])`;
  await publish(tx, paths.map((p) => fileReleased("university-media", p, null)));
}

export async function saveStructure(tx: Tx, seat: Seat, labels: unknown, categories: string[]): Promise<void> {
  const l = (labels ?? {}) as Record<string, unknown>;
  if (typeof l !== "object" || Array.isArray(l) || Object.keys(l).length > 20) throw refused("up_to_20_batch_labels");
  for (const [k, v] of Object.entries(l))
    if (!/^(19|20|21)[0-9]{2}$/.test(k) || typeof v !== "string" || len(v.trim()) < 1 || len(v.trim()) > 30) throw refused("batch_labels_map_a_graduating_year_to_a");
  const cats = [...new Set(categories.map((c) => c.trim()).filter((c) => len(c) >= 2 && len(c) <= 40))].sort();
  if (cats.length > 20) throw refused("up_to_20_announcement_categories");
  await ensure(tx, seat.university_id);
  await tx`
    update market.ecosphere_config set batch_labels = ${JSON.stringify(l)}::text::jsonb, announcement_categories = ${cats}::text[], updated_by = ${seat.user_id}, updated_at = now()
     where university_id = ${seat.university_id}`;
  await uniAudit(tx, { universityId: seat.university_id, actorId: seat.user_id, action: "ecosphere.structure", targetType: "ecosphere", targetId: seat.university_id, detail: { labels: l, categories: cats } });
}

// ---------------------------------------------------------------------------
// Pages
// ---------------------------------------------------------------------------
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/;

/** `page_blocks_error(university, blocks)`. */
export function pageBlocksError(universityId: string, blocks: unknown): string | null {
  if (!Array.isArray(blocks) || blocks.length > 30) return "a page has up to 30 blocks";
  for (const raw of blocks) {
    const b = (raw ?? {}) as Record<string, unknown>;
    const t = b["type"];
    if (t === "text") {
      if (typeof b["text"] !== "string" || len(b["text"]) < 1 || len(b["text"]) > 5000) return "text blocks are 1 to 5,000 characters";
    } else if (t === "image") {
      const path = typeof b["path"] === "string" ? b["path"] : "";
      const cap = typeof b["caption"] === "string" ? b["caption"] : "";
      if (!new RegExp(`^${universityId}/[0-9a-f-]{36}\\.webp$`).test(path) || len(cap) > 200) return "upload the image first (captions up to 200 characters)";
    } else if (t === "links") {
      const items = b["items"];
      if (!Array.isArray(items) || items.length < 1 || items.length > 20) return "a link list has 1 to 20 links";
      for (const x of items as Record<string, unknown>[]) {
        const label = typeof x?.["label"] === "string" ? x["label"].trim() : "";
        const url = typeof x?.["url"] === "string" ? x["url"] : "";
        if (len(label) < 1 || len(label) > 80 || !/^https:\/\/\S+$/.test(url) || len(url) > 500) return "each link needs a label and an https:// address";
      }
    } else if (t === "announcements" || t === "events") {
      const c = b["count"];
      const n = typeof c === "number" ? c : typeof c === "string" && /^-?\d+$/.test(c.trim()) ? Number(c) : c === undefined || c === null ? 0 : NaN;
      if (!Number.isInteger(n) || n < 1 || n > 10) return "show 1 to 10 items";
    } else if (t === "ventures" || t === "faculty") {
      const ids = b["ids"];
      if (!Array.isArray(ids) || ids.length < 1 || ids.length > 12) return "pick 1 to 12 to feature";
      for (const x of ids) if (typeof x !== "string" || !UUID.test(x)) return "pick from the list";
    } else return "unknown block type";
  }
  return null;
}

export async function savePage(tx: Tx, seat: Seat, id: string | null, p: { slug?: string; title?: string; blocks?: unknown; published?: boolean; position?: number | string }): Promise<string> {
  const slug = (p.slug ?? "").trim().toLowerCase();
  const title = (p.title ?? "").trim();
  const blocks = p.blocks ?? [];
  if (!/^[a-z0-9]+(-[a-z0-9]+)*$/.test(slug) || slug.length > 40) throw refused("page_addresses_use_lowercase_letters");
  if (len(title) < 2 || len(title) > 80) throw refused("page_titles_are_2_to_80_characters");
  const err = pageBlocksError(seat.university_id, blocks);
  if (err) throw refusedWith("page_blocks", err);
  const [dup] = await tx`select 1 from market.ecosphere_pages where university_id = ${seat.university_id} and slug = ${slug} and id is distinct from ${id}::uuid`;
  if (dup) throw refused("another_page_uses_that_address");
  const pos = Math.min(Math.max(Number(p.position ?? 1) || 1, 1), 10);
  const published = p.published === true;
  let out: string;
  if (!id) {
    await tx`select pg_advisory_xact_lock(hashtextextended(${`uni-pages:${seat.university_id}`}, 0))`;
    const [n] = await tx<{ n: number }[]>`select count(*)::int as n from market.ecosphere_pages where university_id = ${seat.university_id}`;
    if (n!.n >= 10) throw refused("up_to_10_pages");
    const [r] = await tx<{ id: string }[]>`
      insert into market.ecosphere_pages (university_id, slug, title, blocks, published, position, updated_by)
      values (${seat.university_id}, ${slug}, ${title}, ${JSON.stringify(blocks)}::text::jsonb, ${published}, ${pos}, ${seat.user_id}) returning id::text`;
    out = r!.id;
  } else {
    const [r] = await tx<{ id: string }[]>`
      update market.ecosphere_pages set slug = ${slug}, title = ${title}, blocks = ${JSON.stringify(blocks)}::text::jsonb, published = ${published}, position = ${pos},
             updated_by = ${seat.user_id}, updated_at = now()
       where id = ${id} and university_id = ${seat.university_id} returning id::text`;
    if (!r) throw refused("page_not_found");
    out = r.id;
  }
  await uniAudit(tx, { universityId: seat.university_id, actorId: seat.user_id, action: "ecosphere.page", targetType: "page", targetId: out, detail: { slug } });
  return out;
}

export async function deletePage(tx: Tx, seat: Seat, id: string): Promise<void> {
  const r = await tx`delete from market.ecosphere_pages where id = ${id} and university_id = ${seat.university_id}`;
  if (r.count === 0) throw refused("page_not_found");
  await uniAudit(tx, { universityId: seat.university_id, actorId: seat.user_id, action: "ecosphere.page_delete", targetType: "page", targetId: id });
}

/**
 * `ecosphere_home(slug)` for a signed-in reader. `university` is people's (by slug), `member` whether the reader is a
 * student, faculty or official there (people's copy). Faculty lists wait with the faculty portal (decision 11 of
 * 2026-11-22): `teachers` is [] for members while the module is on.
 */
export async function home(db: Db, u: { id: string; name: string; slug: string; city: string | null }, member: boolean): Promise<Row> {
  const [r] = await db<{ v: Row }[]>`
    with c as (select * from market.ecosphere_config where university_id = ${u.id})
    select jsonb_build_object(
      'university', jsonb_build_object('id', ${u.id}::uuid, 'name', ${u.name}::text, 'slug', ${u.slug}::text, 'city', ${u.city}::text,
                                       'claimed', exists (select 1 from market.university_owners o where o.university_id = ${u.id})),
      'branding', coalesce((select branding from c), '{}'::jsonb), 'welcome', (select welcome from c),
      'modules', coalesce((select modules from c), ${JSON.stringify(DEFAULT_MODULES)}::text::jsonb), 'is_member', ${member}::boolean,
      'pages', coalesce((select jsonb_agg(jsonb_build_object('slug', p.slug, 'title', p.title) order by p.position, p.title)
                           from market.ecosphere_pages p where p.university_id = ${u.id} and p.published), '[]'::jsonb),
      'semesters', case when ${member} then coalesce((select jsonb_agg(jsonb_build_object('name', s.name, 'starts_on', s.starts_on, 'ends_on', s.ends_on) order by s.starts_on)
                                                        from market.semesters s where s.university_id = ${u.id} and s.ends_on >= current_date), '[]'::jsonb) else '[]'::jsonb end,
      'teachers', case when ${member} and coalesce(((select modules from c) ->> 'teachers')::boolean, true) then '[]'::jsonb else null end,
      'jobs', case when coalesce(((select modules from c) ->> 'job_board')::boolean, true) then coalesce((
                select jsonb_agg(jsonb_build_object('id', j.id, 'title', j.title, 'company', o.name, 'type', j.type, 'deadline', j.deadline) order by j.published_at desc)
                  from (select * from market.job_posts where status = 'live' and deadline >= current_date order by published_at desc limit 8) j
                  join market.organizations o on o.id = j.org_id and o.status = 'verified'), '[]'::jsonb) else null end) as v`;
  return r!.v;
}

/**
 * `ecosphere_page(slug, page)`. Featured ventures are work's (`ventures`: the reader's VentureCards, already
 * filtered to what they may see); featured faculty wait with the faculty portal (items []).
 */
export async function page(db: Db, u: { id: string; name: string; slug: string }, pageSlug: string, member: boolean, ventures: Map<string, Row>): Promise<Row> {
  const [pg] = await db<{ title: string; slug: string; blocks: Row[] }[]>`
    select title, slug, blocks from market.ecosphere_pages where university_id = ${u.id} and slug = ${pageSlug.toLowerCase()} and published`;
  if (!pg) throw refused("page_not_found");
  const out: Row[] = [];
  for (const b of pg.blocks) {
    if (b["type"] === "ventures") out.push({ ...b, items: ((b["ids"] as string[]) ?? []).map((i) => ventures.get(i)).filter(Boolean) });
    else if (b["type"] === "faculty") out.push({ ...b, items: [] });
    else if (b["type"] === "announcements" && !member) continue;
    else out.push(b);
  }
  const [c] = await db<{ branding: Row }[]>`select branding from market.ecosphere_config where university_id = ${u.id}`;
  return { university: { id: u.id, name: u.name, slug: u.slug }, title: pg.title, slug: pg.slug, blocks: out, is_member: member, branding: c?.branding ?? {} };
}

/** The venture ids a page features (for work's batch read before `page`). */
export async function featuredVentures(db: Db, universityId: string, pageSlug: string): Promise<string[]> {
  const [pg] = await db<{ blocks: Row[] }[]>`select blocks from market.ecosphere_pages where university_id = ${universityId} and slug = ${pageSlug.toLowerCase()} and published`;
  return (pg?.blocks ?? []).filter((b) => b["type"] === "ventures").flatMap((b) => (b["ids"] as string[]) ?? []);
}

/** `my_ecosphere()`: the reader's university's modules and labels. */
export async function mine(db: Db, universityId: string | null): Promise<Row | null> {
  if (!universityId) return null;
  const [c] = await db<{ modules: Row; batch_labels: Row }[]>`select modules, batch_labels from market.ecosphere_config where university_id = ${universityId}`;
  return { slug: `$university_slug:${universityId}`, name: `$university:${universityId}`, modules: c?.modules ?? DEFAULT_MODULES, batch_labels: c?.batch_labels ?? {} };
}

// ---------------------------------------------------------------------------
// Badges and awards
// ---------------------------------------------------------------------------
const ICONS = ["trophy", "medal", "star", "certificate", "lightbulb", "rocket", "code", "users", "flask", "globe"];

export async function saveBadge(tx: Tx, seat: Seat, id: string | null, p: { name?: string; description?: string; icon?: string }): Promise<string> {
  const name = (p.name ?? "").trim();
  const desc = (p.description ?? "").trim() || null;
  const icon = p.icon || "trophy";
  if (len(name) < 2 || len(name) > 60) throw refused("award_names_are_2_to_60_characters");
  if (desc && len(desc) > 300) throw refused("keep_the_description_under_300");
  if (!ICONS.includes(icon)) throw refused("pick_an_icon_from_the_list");
  const [dup] = await tx`
    select 1 from market.university_badges where university_id = ${seat.university_id} and archived_at is null and lower(name) = lower(${name}) and id is distinct from ${id}::uuid`;
  if (dup) throw refused("you_already_have_an_award_with_that_name");
  let out: string;
  if (!id) {
    const [n] = await tx<{ n: number }[]>`select count(*)::int as n from market.university_badges where university_id = ${seat.university_id} and archived_at is null`;
    if (n!.n >= 50) throw refused("up_to_50_awards");
    const [b] = await tx<{ id: string }[]>`
      insert into market.university_badges (university_id, name, description, icon, created_by) values (${seat.university_id}, ${name}, ${desc}, ${icon}, ${seat.user_id}) returning id::text`;
    out = b!.id;
  } else {
    const [b] = await tx<{ id: string }[]>`
      update market.university_badges set name = ${name}, description = ${desc}, icon = ${icon}
       where id = ${id} and university_id = ${seat.university_id} and archived_at is null returning id::text`;
    if (!b) throw refused("award_not_found");
    out = b.id;
  }
  await uniAudit(tx, { universityId: seat.university_id, actorId: seat.user_id, action: "award.save", targetType: "badge", targetId: out, detail: { name } });
  return out;
}

export async function archiveBadge(tx: Tx, seat: Seat, id: string): Promise<void> {
  const r = await tx`update market.university_badges set archived_at = now() where id = ${id} and university_id = ${seat.university_id} and archived_at is null`;
  if (r.count === 0) throw refused("award_not_found");
  await uniAudit(tx, { universityId: seat.university_id, actorId: seat.user_id, action: "award.archive", targetType: "badge", targetId: id });
}

/**
 * `award_badge(badge, student, note)`. `candidates` are the accounts the username or address names (people and
 * identity, read by the handler); the student is the one at the seat's university, a student, active or graduate.
 */
export async function awardBadge(tx: Tx, seat: Seat, p: { badgeId: string; candidates: string[]; note: string | null }): Promise<string> {
  const [b] = await tx`select 1 from market.university_badges where id = ${p.badgeId} and university_id = ${seat.university_id} and archived_at is null`;
  if (!b) throw refused("award_not_found");
  const [s] = await tx<{ user_id: string; department_id: string | null }[]>`
    select user_id::text, department_id::text from market.members
     where user_id = any(${p.candidates}::uuid[]) and university_id = ${seat.university_id} and role = 'student' and status in ('active', 'graduate') limit 1`;
  if (!s) throw refused("no_student_at_your_university_with_that");
  if (seat.role === "coordinator" && s.department_id !== seat.department_id) throw refused("coordinators_award_students_of_their_own");
  if (p.note !== null && len(p.note) > 300) throw refused("keep_the_note_under_300_characters");
  await limit(tx, `uni_award:${seat.user_id}`, 200, 86_400);
  const [w] = await tx<{ id: string }[]>`
    insert into market.badge_awards (badge_id, student_id, awarded_by, note) values (${p.badgeId}, ${s.user_id}, ${seat.user_id}, ${(p.note ?? "").trim() || null})
    on conflict do nothing returning id::text`;
  if (!w) throw refused("this_student_already_has_that_award");
  await uniAudit(tx, { universityId: seat.university_id, actorId: seat.user_id, action: "award.grant", targetType: "badge_award", targetId: w.id, detail: { badge: p.badgeId, student: s.user_id } });
  await publish(tx, [notice({ user: s.user_id, actor: null, type: "uni_award", entityType: "badge_award", entityId: w.id })]);
  return w.id;
}

export async function revokeAward(tx: Tx, seat: Seat, id: string): Promise<void> {
  const [w] = await tx<{ id: string; student_id: string; department_id: string | null }[]>`
    select bw.id::text, bw.student_id::text, m.department_id::text
      from market.badge_awards bw join market.university_badges b on b.id = bw.badge_id left join market.members m on m.user_id = bw.student_id
     where bw.id = ${id} and b.university_id = ${seat.university_id} and bw.revoked_at is null for update of bw`;
  if (!w) throw refused("award_not_found");
  if (seat.role === "coordinator" && w.department_id !== seat.department_id) throw refused("coordinators_manage_awards_in_their_own");
  await tx`update market.badge_awards set revoked_at = now(), revoked_by = ${seat.user_id} where id = ${id}`;
  await uniAudit(tx, { universityId: seat.university_id, actorId: seat.user_id, action: "award.revoke", targetType: "badge_award", targetId: id });
}

export async function badges(db: Db, seat: Seat): Promise<Row[]> {
  const [r] = await db<{ v: Row[] }[]>`
    select coalesce(jsonb_agg(jsonb_build_object(
             'id', b.id, 'name', b.name, 'description', b.description, 'icon', b.icon, 'archived', b.archived_at is not null,
             'awards', coalesce((select jsonb_agg(jsonb_build_object('id', w.id, 'student', '$name:' || w.student_id, 'username', '$username:' || w.student_id,
                                                                     'department', '$department:' || w.student_id, 'awarded_at', w.awarded_at, 'note', w.note) order by w.awarded_at desc)
                                   from market.badge_awards w left join market.members m on m.user_id = w.student_id
                                  where w.badge_id = b.id and w.revoked_at is null and (${seat.role} <> 'coordinator' or m.department_id = ${seat.department_id}::uuid)), '[]'::jsonb))
             order by b.archived_at nulls first, b.created_at desc), '[]'::jsonb) as v
      from market.university_badges b where b.university_id = ${seat.university_id}`;
  return r!.v;
}

/** `awards_for(user)`: `visible` is whether the reader may see the profile (people's Relations); credentials asks with true. */
export async function awardsFor(db: Db, userIds: readonly string[]): Promise<Map<string, Row[]>> {
  const rows = await db<{ student_id: string; v: Row[] }[]>`
    select w.student_id::text, jsonb_agg(jsonb_build_object('id', w.id, 'name', b.name, 'description', b.description, 'icon', b.icon,
                                                             'university', '$university:' || b.university_id, 'awarded_at', w.awarded_at) order by w.awarded_at desc) as v
      from market.badge_awards w join market.university_badges b on b.id = w.badge_id
     where w.student_id = any(${[...userIds]}::uuid[]) and w.revoked_at is null group by w.student_id`;
  return new Map(rows.map((r) => [r.student_id, r.v]));
}

// ---------------------------------------------------------------------------
// Calendar
// ---------------------------------------------------------------------------
const isDate = (s: string) => /^\d{4}-\d{2}-\d{2}$/.test(s) && !Number.isNaN(Date.parse(s));

export async function saveSemester(tx: Tx, seat: Seat, name: string, starts: string, ends: string): Promise<string> {
  if (len(name.trim()) < 2 || len(name.trim()) > 60) throw refused("name_the_semester_2_to_60_characters");
  if (!isDate(starts) || !isDate(ends) || Date.parse(ends) <= Date.parse(starts) || (Date.parse(ends) - Date.parse(starts)) / 86_400_000 > 366) throw refused("a_semester_ends_after_it_starts_and");
  const [n] = await tx<{ n: number }[]>`select count(*)::int as n from market.semesters where university_id = ${seat.university_id}`;
  if (n!.n >= 40) throw refused("up_to_40_semesters");
  const [s] = await tx<{ id: string }[]>`
    insert into market.semesters (university_id, name, starts_on, ends_on, created_by) values (${seat.university_id}, ${name.trim()}, ${starts}, ${ends}, ${seat.user_id}) returning id::text`;
  await uniAudit(tx, { universityId: seat.university_id, actorId: seat.user_id, action: "calendar.semester", targetType: "semester", targetId: s!.id, detail: { name, starts_on: starts, ends_on: ends } });
  return s!.id;
}

export async function deleteSemester(tx: Tx, seat: Seat, id: string): Promise<void> {
  const r = await tx`delete from market.semesters where id = ${id} and university_id = ${seat.university_id}`;
  if (r.count === 0) throw refused("semester_not_found");
  await uniAudit(tx, { universityId: seat.university_id, actorId: seat.user_id, action: "calendar.semester_delete", targetType: "semester", targetId: id });
}

export async function semesters(db: Db, universityId: string): Promise<Row[]> {
  const [r] = await db<{ v: Row[] }[]>`
    select coalesce(jsonb_agg(jsonb_build_object('id', s.id, 'name', s.name, 'starts_on', s.starts_on, 'ends_on', s.ends_on) order by s.starts_on desc), '[]'::jsonb) as v
      from market.semesters s where s.university_id = ${universityId}`;
  return r!.v;
}

/** The university's audit line for ranking's exam-period change (ranking checked and wrote the period). */
export async function examAudit(tx: Tx, seat: Seat, action: "calendar.exam_add" | "calendar.exam_remove", id: string, detail: Row): Promise<void> {
  await uniAudit(tx, { universityId: seat.university_id, actorId: seat.user_id, action, targetType: "exam_period", targetId: id, detail });
}

// ---------------------------------------------------------------------------
// Onboarding questions
// ---------------------------------------------------------------------------
const SENSITIVE =
  /(^|[^\p{L}\p{N}_])(religio|faith|islam|muslim|christian|hindu|sikh|ahmadi|qadiani|shia|sunni|sect|caste|ethnic|race|racial|tribe|tribal|baloch|pashtun|pathan|punjabi|sindhi|muhajir|health|medical|disab|illness|disease|mental|pregnan|politic|party|parties|vote|voting|election|income|salary|salaries|wealth|earning|poverty|zakat|religion)/iu;
/** `sensitive_topic(text)`: a word starting with one of the stems (Postgres's \m, case-insensitive). */
export const sensitiveTopic = (text: string) => SENSITIVE.test(text);

export async function saveQuestion(tx: Tx, seat: Seat, prompt: string, options: unknown): Promise<string> {
  const q = prompt.trim();
  if (len(q) < 5 || len(q) > 200) throw refused("questions_are_5_to_200_characters");
  if (!Array.isArray(options)) throw refused("give_2_to_6_answer_options");
  const opts = (options as unknown[]).map((o) => (typeof o === "string" ? o : JSON.stringify(o)).trim()).filter((o) => o.length > 0);
  if (opts.length < 2 || opts.length > 6 || opts.some((o) => len(o) > 60)) throw refused("give_2_to_6_answer_options_of_up_to_60");
  if (sensitiveTopic(`${q} ${JSON.stringify(opts)}`)) throw refused("questions_can_t_ask_about_religion");
  await tx`select pg_advisory_xact_lock(hashtextextended(${`uni-questions:${seat.university_id}`}, 0))`;
  const [n] = await tx<{ n: number }[]>`select count(*)::int as n from market.university_questions where university_id = ${seat.university_id} and removed_at is null`;
  if (n!.n >= 3) throw refused("up_to_3_questions_remove_one_first");
  const [r] = await tx<{ id: string }[]>`
    insert into market.university_questions (university_id, prompt, options, created_by) values (${seat.university_id}, ${q}, ${JSON.stringify(opts)}::text::jsonb, ${seat.user_id}) returning id::text`;
  await uniAudit(tx, { universityId: seat.university_id, actorId: seat.user_id, action: "question.add", targetType: "question", targetId: r!.id, detail: { prompt: q } });
  return r!.id;
}

export async function removeQuestion(tx: Tx, seat: Seat, id: string): Promise<void> {
  const r = await tx`update market.university_questions set removed_at = now(), removed_by = ${seat.user_id} where id = ${id} and university_id = ${seat.university_id} and removed_at is null`;
  if (r.count === 0) throw refused("question_not_found");
  await uniAudit(tx, { universityId: seat.university_id, actorId: seat.user_id, action: "question.remove", targetType: "question", targetId: id });
}

/** `ops_remove_uni_question(id, reason)` (accounts staff; audited; owners and admins told). */
export async function opsRemoveQuestion(tx: Tx, me: string, id: string, reason: string): Promise<void> {
  const why = reason.trim();
  if (len(why) < 3) throw refused("give_a_reason_the_university_can_read");
  const [q] = await tx<{ id: string; university_id: string; prompt: string; options: unknown }[]>`
    update market.university_questions set removed_at = now(), removed_by = ${me}, removed_reason = ${why}, removed_by_staff = true
     where id = ${id} and removed_at is null returning id::text, university_id::text, prompt, options`;
  if (!q) throw refused("question_not_found");
  await audit(tx, { staffId: me, action: "uni.question_remove", targetType: "university", targetId: q.university_id, reason: why, before: { question: q.id, prompt: q.prompt, options: q.options }, after: { question: q.id, removed: true } });
  const admins = await tx<{ user_id: string }[]>`select user_id::text from market.university_admins where university_id = ${q.university_id} and role in ('owner', 'admin')`;
  await publish(tx, admins.map((a) => notice({ user: a.user_id, actor: null, type: "uni_question_removed", entityType: "university", entityId: q.university_id, data: { question_id: q.id } })));
}

export async function opsQuestions(db: Db): Promise<Row[]> {
  const [r] = await db<{ v: Row[] }[]>`
    select coalesce(jsonb_agg(jsonb_build_object('id', q.id, 'university', '$university:' || q.university_id, 'prompt', q.prompt, 'options', q.options, 'created_at', q.created_at)
                              order by q.created_at desc), '[]'::jsonb) as v
      from (select * from market.university_questions where removed_at is null order by created_at desc limit 200) q`;
  return r!.v;
}

/** `uni_questions()`: answer counts, each option's count shown only at 5 or more. */
export async function questions(db: Db, universityId: string): Promise<Row[]> {
  const [r] = await db<{ v: Row[] }[]>`
    select coalesce(jsonb_agg(jsonb_build_object(
             'id', q.id, 'prompt', q.prompt, 'options', q.options, 'created_at', q.created_at, 'removed', q.removed_at is not null,
             'removed_by_staff', q.removed_by_staff, 'removed_reason', q.removed_reason,
             'answers', (select count(*) from market.university_question_answers x where x.question_id = q.id),
             'counts', (select jsonb_agg(case when n >= 5 then to_jsonb(n) else 'null'::jsonb end order by i)
                          from (select o.i, (select count(*) from market.university_question_answers x where x.question_id = q.id and x.option_index = o.i - 1)::integer as n
                                  from generate_series(1, jsonb_array_length(q.options)) o(i)) c))
             order by q.removed_at nulls first, q.created_at), '[]'::jsonb) as v
      from market.university_questions q where q.university_id = ${universityId}`;
  return r!.v;
}

export async function myQuestions(db: Db, me: string): Promise<Row[]> {
  const [r] = await db<{ v: Row[] }[]>`
    select coalesce(jsonb_agg(jsonb_build_object('id', q.id, 'prompt', q.prompt, 'options', q.options, 'answer', x.option_index) order by q.created_at), '[]'::jsonb) as v
      from market.members p join market.university_questions q on q.university_id = p.university_id and q.removed_at is null
      left join market.university_question_answers x on x.question_id = q.id and x.user_id = p.user_id
     where p.user_id = ${me} and p.role = 'student'`;
  return r!.v;
}

export async function answerQuestion(tx: Tx, me: string, questionId: string, option: number | null): Promise<void> {
  const [q] = await tx<{ id: string; n: number }[]>`
    select qq.id::text, jsonb_array_length(qq.options) as n from market.university_questions qq
      join market.members p on p.user_id = ${me} and p.role = 'student' and p.university_id = qq.university_id
     where qq.id = ${questionId} and qq.removed_at is null`;
  if (!q) throw refused("question_not_found");
  if (option === null) {
    await tx`delete from market.university_question_answers where question_id = ${q.id} and user_id = ${me}`;
    return;
  }
  if (option < 0 || option >= q.n) throw refused("pick_one_of_the_options");
  await tx`
    insert into market.university_question_answers (question_id, user_id, option_index) values (${q.id}, ${me}, ${option})
    on conflict (question_id, user_id) do update set option_index = excluded.option_index, answered_at = now()`;
}

export type { RefusalReason };
