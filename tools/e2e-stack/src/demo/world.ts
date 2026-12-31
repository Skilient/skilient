import { CommunityService } from "@skilient/contracts/community/v1/community_pb";
import { ContentService } from "@skilient/contracts/content/v1/content_pb";
import { MediaService } from "@skilient/contracts/media/v1/media_pb";
import { MessagingService } from "@skilient/contracts/messaging/v1/messaging_pb";
import { NotifyService } from "@skilient/contracts/notify/v1/notify_pb";
import { PeopleService } from "@skilient/contracts/people/v1/people_pb";
import { WorkService } from "@skilient/contracts/work/v1/work_pb";
import type { DescService } from "@bufbuild/protobuf";
import type { Client } from "@connectrpc/connect";
import { client as connect, createStudent, enrolTwoFactor, grantStaff, serviceSql, tokenFor } from "../fixtures";
import { EVENTS, ROUNDS, SOCIETIES, type Event } from "./campus";
import LOGO_FILE from "./logos.json";
import { random, students, type Person } from "./people";
import { fetchPhoto, photos, type Image, type Size } from "./photos";
import { POSTS, REPLIES } from "./posts";
import { DMS, GROUP_CHATS, IDEAS, VENTURES, WORK_LOG } from "./ventures";

/**
 * The demo world (docs/azure/preview-envs.md): 500 invented students with their societies, events, posts, ventures,
 * ideas and chats, for product screenshots. Made through the services' own methods, so every count, notice and chat is
 * what the product itself would show; only dates (a week of life can't be made in an hour), bulk votes and follows, and
 * the published scores are written as the owning service's role. Local stacks and previews only: `buildWorld` is called
 * by preview-seed.ts, which refuses any other database, and by demo-world.ts, which reads the local stack's state file.
 */
const LOGOS: Record<string, string> = LOGO_FILE;
type Member = Person & { id: string; email: string; token: string; at: number };
type Log = (step: string, detail?: Record<string, unknown>) => void;

const HOUR = 3_600_000;
const DAY = 24 * HOUR;
const iso = (t: number) => new Date(t).toISOString();

async function pool<T>(items: readonly T[], size: number, run: (item: T, index: number) => Promise<unknown>): Promise<void> {
  let next = 0;
  await Promise.all(Array.from({ length: Math.min(size, items.length) }, async () => {
    while (next < items.length) {
      const i = next++;
      await run(items[i]!, i);
    }
  }));
}

/** Facts another service holds arrive by event a moment later: tries again until they have. */
async function soon<T>(run: () => Promise<T>, tries = 60): Promise<T> {
  for (let i = 0; ; i++) {
    try {
      return await run();
    } catch (error) {
      // Wrong input stays wrong.
      if (i >= tries || /invalid_input|internal_error/.test(String(error))) throw error;
      await new Promise((r) => setTimeout(r, 300));
    }
  }
}

/** A service's client that waits while the caller's own circuit breaker is open (nothing was sent, so nothing repeats). */
function client<S extends DescService>(service: S, token: string): Client<S> {
  return new Proxy(connect(service, token), {
    get(target, name, self) {
      const method: unknown = Reflect.get(target, name, self);
      if (typeof method !== "function") return method;
      return async (...args: unknown[]) => {
        for (let i = 0; ; i++) {
          try {
            return await (method as (...a: unknown[]) => Promise<unknown>).apply(target, args);
          } catch (error) {
            if (i >= 30 || !String(error).includes("circuit_open")) throw error;
            await new Promise((r) => setTimeout(r, 2_000));
          }
        }
      };
    },
  });
}

export async function buildWorld(opts: { total?: number; concurrency?: number; log?: Log; peopleOnly?: boolean } = {}): Promise<void> {
  const log: Log = opts.log ?? (() => {});
  const width = opts.concurrency ?? 6;
  const next = random(7);
  const now = Date.now();
  const cast = students(opts.total ?? 500);

  // --- People ------------------------------------------------------------------------------------------------
  const identity = serviceSql("identity");
  const known = new Map((await identity<{ id: string; email: string }[]>`select id::text, email from identity.users where email_confirmed_at is not null`).map((r) => [r.email, r.id]));
  const profiles = await serviceSql("people")<{ id: string; bio: boolean; avatar: boolean }[]>`select user_id::text as id, bio is not null as bio, avatar_path is not null as avatar from people.profiles where onboarding_complete`;
  const onboarded = new Set(profiles.map((r) => r.id));
  const finished = new Set(profiles.filter((r) => r.bio && (r.avatar || photos.others.length === 0)).map((r) => r.id));
  const members: Member[] = new Array(cast.length);
  const emailOf = (p: Person) => `${p.username.replace(/_/g, ".")}@${p.domain}`;

  /** A token that still has some minutes left (they last ten). */
  const as = async (m: Member): Promise<string> => {
    if (Date.now() - m.at > 6 * 60_000) {
      m.token = await tokenFor(m.email);
      m.at = Date.now();
    }
    return m.token;
  };
  const upload = async (m: Member, bucket: string, folder: string, image: Image | null): Promise<string> => {
    if (!image) return "";
    const u = await client(MediaService, await as(m)).createUpload({ bucket, mime: "image/webp", bytes: BigInt(image.bytes.byteLength), folder });
    const r = await fetch(u.url, { method: "PUT", headers: u.headers, body: image.bytes as Uint8Array<ArrayBuffer> });
    if (!r.ok) throw new Error(`upload to ${bucket} answered ${r.status}`);
    return u.path;
  };
  const scene = (slot: string, size: Size, i = 0) => {
    const found = photos.scenes[slot] ?? [];
    return fetchPhoto(found[i % Math.max(found.length, 1)], size);
  };
  // Portraits go to the cast first and are never used twice; everyone after that has another kind of picture.
  const used = { f: 0, m: 0, other: 0 };
  const portraits = cast.map((p) => (p.face ? photos.faces[p.gender][used[p.gender]++] : undefined) ?? photos.others[used.other++ % Math.max(photos.others.length, 1)]);
  const COVERS = Object.keys(photos.scenes);

  /**
   * The person's account: theirs from an earlier run, or a new one. Under load the services' copies can fall behind what
   * createStudent waits for; the account is finished by then, so look again before giving up.
   */
  const accountOf = async (p: Person): Promise<{ id: string; email: string; token: string }> => {
    const email = emailOf(p);
    const id = known.get(email);
    if (id && onboarded.has(id)) return { id, email, token: await tokenFor(email) };
    try {
      return await createStudent({ domain: p.domain, email, username: p.username, fullName: p.fullName, department: p.department, graduationYear: p.year });
    } catch (error) {
      await new Promise((r) => setTimeout(r, 15_000));
      const [done] = await serviceSql("people")<{ id: string }[]>`select user_id::text as id from people.profiles where username = ${p.username} and onboarding_complete`;
      if (!done) throw error;
      log("caught up late", { username: p.username });
      return { id: done.id, email, token: await tokenFor(email) };
    }
  };

  let made = 0;
  await pool(cast, width, async (p, i) => {
    const mineBefore = known.get(emailOf(p));
    if (mineBefore && finished.has(mineBefore)) {
      members[i] = { ...p, id: mineBefore, email: emailOf(p), token: "", at: 0 };
      return;
    }
    const account = await accountOf(p);
    const { email } = account;
    const m: Member = { ...p, id: account.id, email, token: account.token, at: Date.now() };
    members[i] = m;
    const people = client(PeopleService, m.token);
    const mine = await people.getMyProfile({});
    if (!mine.bio) await people.updateProfile({ bio: p.bio, visibility: "global", lookingFor: p.lookingFor, lookingForSet: true });
    if (!mine.avatarPath) {
      const path = await upload(m, "avatars", "", await fetchPhoto(portraits[i], "avatar"));
      if (path) await people.setProfileImage({ kind: "avatar", path });
    }
    if (!mine.coverPath && (i < 60 || i % 3 === 0) && COVERS.length) {
      const path = await upload(m, "covers", "", await scene(p.key === "hania" ? "wheat-field" : COVERS[(i * 7) % COVERS.length]!, "cover"));
      if (path) await people.setProfileImage({ kind: "cover", path });
    }
    if (++made % 50 === 0) log("people", { made });
  });
  // Old enough to host, and here since the start of the term.
  await serviceSql("community")`update community.members set joined_at = now() - interval '90 days' where user_id = any(${members.map((m) => m.id)}::uuid[]) and joined_at > now() - interval '30 days'`;

  if (opts.peopleOnly) return;

  const by = new Map(members.map((m) => [m.key, m]));
  const who = (key: string) => by.get(key)!;
  const at = (domain: string) => members.filter((m) => m.domain === domain);
  const hero = who("hania");
  const shuffled = <T>(xs: readonly T[]): T[] => xs.map((x) => [next(), x] as const).sort((a, b) => a[0] - b[0]).map(([, x]) => x);
  const { DOMAINS } = await import("./people");
  /** Someone of that university outside the cast, a different person each time. */
  const turn = new Map<string, number>();
  const someone = (uni: string): Member => {
    const domain = DOMAINS[uni as keyof typeof DOMAINS];
    const xs = members.filter((m, i) => m.domain === domain && i >= 24);
    const n = turn.get(uni) ?? 0;
    turn.set(uni, n + 1);
    return xs[n % xs.length]!;
  };

  // --- Friends -----------------------------------------------------------------------------------------------
  const people = serviceSql("people");
  const [friends] = await people<{ n: number }[]>`select count(*)::int as n from people.friendships`;
  if (friends!.n < 100) {
    const targets = ["hania", "daniyal", "zoya", "ibrahim", "maham", "usman", "laiba", "sana"];
    for (const [k, key] of targets.entries()) {
      const target = who(key);
      const askers = shuffled(members.filter((m) => m.id !== target.id && !targets.slice(0, k).includes(m.key))).filter((m) => m.domain === target.domain || by.has(m.key) && members.indexOf(m) < 24).slice(0, key === "hania" ? 58 : 32);
      for (const c of members.slice(0, 24)) if (key === "hania" && c.id !== hero.id && !askers.includes(c)) askers.push(c);
      const token = await as(target);
      await pool(askers, width, async (m) => {
        try {
          const { requestId } = await client(PeopleService, await as(m)).sendFriendRequest({ username: target.username });
          await client(PeopleService, token).respondFriendRequest({ requestId, accept: true });
        } catch {
          // already friends, or this person has just asked someone else
        }
      });
      await new Promise((r) => setTimeout(r, 5_000));
    }
    const strangers = at(hero.domain).filter((m) => members.indexOf(m) > 200).slice(0, 60);
    let asked = 0;
    for (const m of strangers) {
      if (asked === 3) break;
      try {
        await client(PeopleService, await as(m)).sendFriendRequest({ username: hero.username });
        asked++;
      } catch {
        // a friend already
      }
    }
    log("friends");
  }

  // --- Societies ---------------------------------------------------------------------------------------------
  const community = serviceSql("community");
  const societies = new Map<string, { id: string; president: Member; members: Member[] }>();
  const PRESIDENT: Record<string, string> = { computing: "ibrahim", robotics: "usman", ieee: "maham", debate: "arham", data: "sana", cyber: "taimoor", civil: "areej", media: "zoya", "nust-bio": "laiba", "nust-math": "moiz", "fast-dev": "rayyan", "fast-nlp": "kinza", "lums-social": "eman", "giki-auto": "abdullah", "comsats-access": "minahil", "uet-energy": "saad", "ned-hw": "hooria", "air-aero": "zain", "bahria-mind": "amna" };
  const staffEmail = "demo.reviewer@nutech.edu.pk";
  let staff = "";
  const reviewer = async () => {
    if (staff) return staff;
    const has = known.get(staffEmail);
    const id = has ?? (await createStudent({ domain: "nutech.edu.pk", email: staffEmail, username: "demo_reviewer", fullName: "Demo Reviewer" })).id;
    await grantStaff(id, ["trust_reviewer"]);
    staff = (await enrolTwoFactor(staffEmail)).token;
    return staff;
  };
  for (const s of SOCIETIES) {
    const president = PRESIDENT[s.key] ? who(PRESIDENT[s.key]!) : someone(s.uni);
    const [old] = await community<{ id: string; president: string }[]>`
      select s.id::text, m.user_id::text as president from community.societies s join community.society_members m on m.society_id = s.id and m.role = 'president' where s.name = ${s.name} and s.status = 'verified'`;
    if (old) {
      const rows = await community<{ id: string }[]>`select user_id::text as id from community.society_members where society_id = ${old.id}`;
      const ids = new Set(rows.map((r) => r.id));
      societies.set(s.key, { id: old.id, president: members.find((m) => m.id === old.president) ?? president, members: members.filter((m) => ids.has(m.id)) });
      continue;
    }
    const mine = client(CommunityService, await as(president));
    const { societyId } = await mine.requestSociety({ name: s.name, category: s.category, about: s.about, proofPath: "", proofUrl: "https://example.org/registration-notice", officeBearer: true });
    const ops = client(CommunityService, await reviewer());
    await ops.claimSociety({ societyId, claim: true });
    await ops.decideSociety({ societyId, action: "approve", reason: "" });
    await mine.setMembershipMode({ societyId, mode: "open" });
    const logo = LOGOS[s.mark];
    const [logoPath, coverPath] = await Promise.all([
      upload(president, "society-media", societyId, logo ? { bytes: new Uint8Array(Buffer.from(logo, "base64")), width: 512, height: 512 } : null),
      upload(president, "society-media", societyId, await scene(s.photo, "wide")),
    ]);
    if (logoPath || coverPath) await mine.setSocietyImages({ societyId, logoPath, coverPath });
    const locals = shuffled(at(president.domain).filter((m) => m.id !== president.id));
    const joining = locals.slice(0, s.members - 1);
    if (s.uni === "nutech" && ["computing", "robotics", "women", "data", "green"].includes(s.key) && !joining.includes(hero) && president.id !== hero.id) joining[0] = hero;
    await pool(joining, width, async (m) => client(CommunityService, await as(m)).joinSociety({ societyId }));
    const titles = ["General Secretary", "Treasurer", "Events Lead", "Outreach Lead"];
    const officers = s.key === "computing" ? [hero, who("fizza"), who("shahzaib"), who("taimoor")] : joining.filter((m) => m.id !== hero.id).slice(0, 3);
    for (const [i, o] of officers.entries()) {
      const { inviteId } = await mine.inviteOfficer({ societyId, username: o.username, title: titles[i]!, termStart: iso(now).slice(0, 10), termEnd: iso(now + 240 * DAY).slice(0, 10) });
      await client(CommunityService, await as(o)).answerSocietyInvite({ inviteId, accept: true });
    }
    await community`update community.societies set verified_at = now() - interval '120 days' where id = ${societyId}`;
    const followers = shuffled(members).slice(0, Math.floor(s.members * 1.6) + 6);
    await community`insert into community.society_follows ${community(followers.map((m) => ({ society_id: societyId, user_id: m.id })))} on conflict do nothing`;
    societies.set(s.key, { id: societyId, president, members: [president, ...joining] });
    log("society", { name: s.name });
  }

  // --- Events ------------------------------------------------------------------------------------------------
  const events = new Map<string, string>();
  /** The start in Pakistan's time of day (UTC+5). */
  const startOf = (e: Event) => Math.max(Math.floor((now + 5 * HOUR) / DAY) * DAY - 5 * HOUR + e.day * DAY + e.hour * HOUR, now + 20 * 60_000);
  const published = new Map<string, number>();
  await pool(EVENTS, 6, async (e, index) => {
    const s = societies.get(e.society)!;
    const [old] = await community<{ id: string }[]>`select id::text from community.events where title = ${e.title} and status <> 'draft'`;
    if (old) return void events.set(e.title, old.id);
    const starts = startOf(e);
    // Publishing posts to the feed, and nobody posts twice in half a minute: the society's officers take turns.
    const officers = await community<{ id: string }[]>`select user_id::text as id from community.society_members where society_id = ${s.id} and role in ('president', 'officer') and user_id <> ${hero.id} order by role desc, user_id`;
    const turnOf = published.get(e.society) ?? 0;
    published.set(e.society, turnOf + 1);
    const host = members.find((m) => m.id === officers[turnOf % officers.length]!.id)!;
    const mine = client(CommunityService, await as(host));
    const coverPath = await upload(host, "society-media", s.id, await scene(e.photo, "wide"));
    const { eventId } = await soon(() => mine.saveSocietyEvent({
      societyId: s.id, type: e.type, title: e.title, description: e.text, coverPath, location: e.place, link: "",
      sessions: [{ title: "", startsAt: iso(starts), endsAt: iso(starts + e.hours * HOUR) }],
      ticketTypes: [{ name: e.team ? "Participant" : "Seat", capacity: e.seats, pricePkr: 0 }],
      eligibility: { scope: e.all ? "all" : "university", departments: [], batches: [], universities: [] },
      teamMin: e.team?.[0] ?? 0, teamMax: e.team?.[1] ?? 0, approvalMode: "automatic", recordKinds: e.type === "competition" || e.type === "hackathon" ? ["attended", "result"] : ["attended"], refundPolicy: "none",
    }), 20);
    await soon(() => mine.publishEvent({ eventId }), 600);
    events.set(e.title, eventId);
    const [t] = await community<{ id: string }[]>`select id::text from community.event_ticket_types where event_id = ${eventId} and position = 1`;
    const audience = e.all ? members : at(s.president.domain);
    const going = shuffled(audience.filter((m) => m.id !== hero.id)).slice(0, Math.min(Math.round(e.seats * e.filled), audience.length - 1));
    if (["computing", "robotics", "women", "fast-dev", "lums-social"].includes(e.society) && index % 2 === 0 && (e.all || s.president.domain === hero.domain)) going[0] = hero;
    const size = e.team?.[1] ?? 0;
    let code = "";
    if (!size) await pool(going, width, async (m) => client(CommunityService, await as(m)).registerEvent({ eventId, ticketTypeId: t!.id, answersJson: "[]" }));
    else {
      const NAMES = ["Signal Path", "Kernel Panic", "Blueprint", "Second Draft", "North Star", "Load Bearing", "Open Loop", "Null Hypothesis", "First Light", "Iteration", "Torque", "Ground Truth", "Margin of Error", "Common Ground", "Low Latency", "Field Notes", "Clean Build", "Prime Movers", "Turing Point", "Steady State", "Deep Work", "Proof of Work", "Edge Case", "Work in Progress", "Zero Drift", "Long Range", "Quiet Majority", "Second Wind", "High Tide", "Day One"];
      for (const [i, m] of going.entries()) {
        const captain = i % size === 0;
        await client(CommunityService, await as(m)).registerEvent({ eventId, ticketTypeId: t!.id, answersJson: "[]", ...(captain ? { teamCreate: `${NAMES[(i / size) % NAMES.length]}${i / size >= NAMES.length ? " II" : ""}` } : { teamCode: code }) });
        if (captain) code = (await community<{ code: string }[]>`select t.code from community.event_teams t join community.event_registrations r on r.team_id = t.id where r.event_id = ${eventId} and r.user_id = ${m.id}`)[0]?.code ?? "";
      }
    }
    log("event", { title: e.title, going: going.length });
  });

  // --- Induction rounds --------------------------------------------------------------------------------------
  for (const [i, r] of ROUNDS.entries()) {
    const s = societies.get(r.society)!;
    const [old] = await community<{ id: string; status: string }[]>`select id::text, status from community.induction_rounds where society_id = ${s.id} and title = ${r.title}`;
    if (old && old.status !== "draft") continue;
    const mine = client(CommunityService, await as(s.president));
    const roundId =
      old?.id ??
      (await mine.saveInductionRound({ societyId: s.id, title: r.title, description: r.text, deadline: iso(now + r.days * DAY), roles: r.roles.map(([title, seats]) => ({ title, seats })), questions: [r.question] })).roundId;
    await soon(() => mine.publishInductionRound({ roundId }));
    if (i === ROUNDS.length - 1) log("rounds");
  }

  // --- Ventures and ideas ------------------------------------------------------------------------------------
  const work = serviceSql("work");
  const ventures = new Map<string, { id: string; owner: Member }>();
  const ideas = new Map<string, string>();
  for (const [i, idea] of IDEAS.entries()) {
    const [old] = await work<{ id: string }[]>`select id::text from work.ideas where title = ${idea.title}`;
    if (old) {
      ideas.set(idea.title, old.id);
      continue;
    }
    const { ideaId } = await soon(async () => client(WorkService, await as(who(idea.by))).createIdea({ title: idea.title, problem: idea.text, skillIds: idea.skills, teamSize: 4, link: "", imagePath: "" }));
    ideas.set(idea.title, ideaId);
    const voters = shuffled(members.filter((m) => m.key !== idea.by)).slice(0, idea.votes + 6);
    await work`insert into work.idea_votes ${work(voters.map((m, n) => ({ idea_id: ideaId, user_id: m.id, value: n < idea.votes + 3 ? 1 : -1 })))} on conflict do nothing`;
    for (const [key, body] of idea.comments) await client(WorkService, await as(who(key))).addIdeaComment({ ideaId, parentId: "", body }).catch(() => undefined);
    const made = now - (i % 6) * DAY - (3 + i) * HOUR;
    await work`update work.ideas set created_at = ${iso(made)} where id = ${ideaId}`;
    await work`update work.idea_comments set created_at = ${iso(made)}::timestamptz + (random() * interval '2 hours') + interval '10 minutes' where idea_id = ${ideaId}`;
  }
  log("ideas");
  await pool(VENTURES, 3, async (v, i) => {
    const [old] = await work<{ id: string; owner: string }[]>`select id::text, owner_id::text as owner from work.ventures where title = ${v.title}`;
    if (old) return void ventures.set(v.key, { id: old.id, owner: members.find((m) => m.id === old.owner)! });
    const owner = v.owner ? who(v.owner) : someone(v.uni);
    const idea = IDEAS.find((x) => x.ventures?.includes(v.key));
    const mine = client(WorkService, await as(owner));
    const skillIds = v.skills.filter((x) => x !== "grafana" && x !== "influxdb");
    const { ventureId } = await soon(() => mine.createVenture({
      type: v.type, title: v.title, description: v.text, visibility: "public", stage: v.type === "startup" ? v.stage : "", skillIds,
      teamSize: Math.min(6, Math.max(4, v.team.length + v.extra + 1 + v.roles.length)), roles: v.roles.map(([title, skillIds, slots]) => ({ title, skillIds, slots })), questions: [], ideaId: idea ? ideas.get(idea.title)! : "",
    }));
    const team = [...v.team.map(who), ...Array.from({ length: v.extra }, () => someone(v.uni))].filter((m, n, xs) => m.id !== owner.id && xs.indexOf(m) === n);
    for (const m of team) {
      const { applicationId } = await soon(async () => client(WorkService, await as(m)).applyToVenture({ ventureId, roleId: "", message: "I have read the project notes and can start this week.", answers: [] }));
      await mine.decideApplication({ applicationId, accept: true });
    }
    for (const [n, [body, photo]] of [...v.updates].reverse().entries()) {
      const author = n % 2 === 1 && team[0] ? team[0] : owner;
      const image = photo ? await scene(photo, "post", 1) : null;
      const path = await upload(author, "post-media", "", image);
      await client(WorkService, await as(author)).postVentureUpdate({ ventureId, body, media: path ? [{ path, width: image!.width, height: image!.height }] : [] });
    }
    const crew = [owner, ...team];
    for (const [n, m] of crew.entries()) {
      const own = WORK_LOG[v.key];
      const [kind, description, hours] = own ? own[n % own.length]! : WORK_LOG["other"]![(n + i) % WORK_LOG["other"]!.length]!;
      const { contributionId } = await client(WorkService, await as(m)).logContribution({ ventureId, kind, description, evidenceUrl: "", hours, skillIds: kind === "code" ? skillIds.slice(0, 2) : [] });
      for (const peer of crew.filter((x) => x.id !== m.id).slice(0, 2)) await client(WorkService, await as(peer)).confirmContribution({ contributionId });
    }
    await mine.addVentureDeliverable({ ventureId, label: v.type === "startup" ? "Pilot report" : "Project report and source", url: `https://example.org/${v.key}` });
    if (v.status !== "recruiting") await mine.transitionVenture({ ventureId, to: "in_progress" }).catch((e: unknown) => log("venture stays recruiting", { title: v.title, why: String(e).slice(0, 80) }));
    if (v.status === "completed") await mine.transitionVenture({ ventureId, to: "completed" }).catch((e: unknown) => log("venture not completed", { title: v.title, why: String(e).slice(0, 80) }));
    await work`insert into work.venture_follows ${work(shuffled(members).slice(0, v.followers).map((m) => ({ venture_id: ventureId, user_id: m.id })))} on conflict do nothing`;
    const made = now - (100 - i * 2) * DAY;
    await work`update work.ventures set created_at = ${iso(made)} where id = ${ventureId}`;
    await work`update work.venture_updates u set created_at = now() - (x.n * x.n * 3 + 1) * interval '1 day' + interval '5 hours'
                 from (select id, row_number() over (order by created_at desc, id desc) - 1 as n from work.venture_updates where venture_id = ${ventureId}) x where x.id = u.id`;
    ventures.set(v.key, { id: ventureId, owner });
    log("venture", { title: v.title });
  });

  // --- Posts -------------------------------------------------------------------------------------------------
  const content = serviceSql("content");
  const authored = new Set<string>();
  const invites = VENTURES.filter((v) => v.invite).map((v) => ({ v, body: v.invite! }));
  const plan = [...POSTS.map((p) => ({ p, v: null as (typeof VENTURES)[number] | null, body: p.body })), ...invites.map(({ v, body }) => ({ p: null as (typeof POSTS)[number] | null, v, body }))];
  // A post gets its date and stage last: one still at the first stage was cut off half way, so it is made again.
  await content`delete from content.posts where stage in ('seed', 'limited') and left(body, 60) = any(${plan.map((x) => x.body.slice(0, 60))})`;
  const written = new Set((await content<{ b: string }[]>`select left(body, 60) as b from content.posts`).map((r) => r.b));
  await pool(plan, width, async ({ p, v, body }, i) => {
    if (written.has(body.slice(0, 60))) return;
    let author = v ? ventures.get(v.key)!.owner : p!.by in DOMAINS || p!.by === "" ? someone(p!.by || "nutech") : who(p!.by);
    // Nobody posts twice in the same half minute (the product's own limit).
    if (authored.has(author.id) && !v && (p!.by in DOMAINS || p!.by === "")) author = someone(p!.by || "nutech");
    authored.add(author.id);
    const images = await Promise.all((p?.photos ?? []).map((slot) => scene(slot, "post")));
    const media: { path: string; width: number; height: number }[] = [];
    for (const image of images) if (image) media.push({ path: await upload(author, "post-media", "", image), width: image.width, height: image.height });
    // A campus post is seen on its campus only, so one with a reply from elsewhere is global.
    const wide = v !== null || p!.global === true || (p!.replies ?? []).some(([key]) => who(key).domain !== author.domain);
    const { postId } = await soon(async () => client(ContentService, await as(author)).createPost({
      type: v ? "invite" : p!.poll ? "poll" : "general", audience: wide ? "global" : "university", body, media,
      ventureId: v ? ventures.get(v.key)!.id : "", ...(p?.poll ? { poll: { options: p.poll.options, days: 7 } } : {}),
    }), 600);
    // The ten headline posts fill the last day; the rest go back twelve days.
    const age = p?.poll && p.heat === 3 ? (9 + (i % 7) * 4) * HOUR : i < 10 ? (0.6 + i * 1.7) * HOUR : i < POSTS.length ? 5 * HOUR + next() * 11 * DAY : (8 + (i - POSTS.length) * 9) * HOUR;
    const readers = shuffled(wide ? members : at(author.domain)).filter((m) => m.id !== author.id);
    if (p?.poll) {
      // With the visitor's own vote: results show to those who voted.
      const votes = [...new Set([...(author.key === "sana" ? [] : [who("sana")]), ...readers.slice(0, 60 + Math.floor(next() * 150))])];
      let from = 0;
      const rows = p.poll.split.flatMap((share, n) => {
        const some = votes.slice(from, from + Math.round((votes.length * share) / 100));
        from += some.length;
        return some.map((m) => ({ post_id: postId, user_id: m.id, position: n + 1 }));
      });
      await content`insert into content.poll_votes ${content(rows)} on conflict do nothing`;
    }
    const heat = p?.heat ?? 1;
    const topic = REPLIES[v ? "team" : p!.topic];
    const drawn = shuffled(topic).slice(0, [0, 2, 4, 3][heat]).map((text, n) => [readers[n]!, text] as const);
    const replies = [...(p?.replies ?? []).map(([key, text]) => [who(key), text] as const), ...drawn];
    for (const [m, text] of replies) await soon(async () => client(ContentService, await as(m)).addComment({ postId, parentId: "", body: text }), 600);
    const made = now - age;
    await content`update content.posts set created_at = ${iso(made)}, stage = ${heat >= 3 ? "global_boost" : "full"}, stage_changed_at = now() where id = ${postId}`;
    await content`update content.post_comments c set created_at = ${iso(made)}::timestamptz + (x.n::float8 / (x.total + 1)) * least(${age / 1000}::float8, 20000) * interval '1 second'
                    from (select id, row_number() over (order by created_at, id) as n, count(*) over () as total from content.post_comments where post_id = ${postId}) x where x.id = c.id`;
    if (i % 20 === 0) log("posts", { at: i });
  });
  // The events' own posts, spread over the last ten days instead of one minute.
  await content`update content.posts p set created_at = now() - (6 + (x.n * 4.7)) * interval '1 hour', stage = 'full'
                  from (select id, row_number() over (order by md5(id::text)) as n from content.posts where type = 'event' and created_at > now() - interval '6 hours') x where x.id = p.id`;
  // What finished ventures announced by themselves, over the last week.
  await content`update content.posts p set created_at = now() - (62 + x.n * 31) * interval '1 hour', stage = 'full'
                  from (select id, row_number() over (order by id) as n from content.posts where type = 'shipped' and created_at > now() - interval '6 hours') x where x.id = p.id`;
  log("posts", { done: plan.length });

  // --- Chats -------------------------------------------------------------------------------------------------
  const messaging = serviceSql("messaging");
  {
    /** A chat an earlier run already filled. */
    const spoken = async (threadId: string) => (await messaging<{ n: number }[]>`select count(*)::int as n from messaging.messages where thread_id = ${threadId}`)[0]!.n > 0;
    const settle = async (threadId: string, ago: number, readers: string[], unread: boolean) => {
      const last = now - ago * 60_000;
      await messaging`update messaging.messages m set created_at = ${iso(last)}::timestamptz - (x.back * interval '3 minutes') - (x.back * x.back * interval '20 seconds')
                        from (select id, row_number() over (order by created_at desc, id desc) - 1 as back from messaging.messages where thread_id = ${threadId}) x where x.id = m.id`;
      await messaging`update messaging.threads set last_message_at = ${iso(last)}, created_at = now() - interval '60 days' where id = ${threadId}`;
      await messaging`update messaging.members set joined_at = now() - interval '60 days', last_delivered_at = now(), last_read_at = case when user_id = ${hero.id}::uuid and ${unread} then ${iso(last)}::timestamptz - interval '200 seconds' else now() end
                       where thread_id = ${threadId} and user_id = any(${readers}::uuid[])`;
    };
    for (const d of DMS) {
      const other = who(d.with);
      const { threadId } = await soon(async () => client(MessagingService, await as(hero)).getOrCreateDm({ username: other.username }));
      if (await spoken(threadId)) continue;
      for (const [from, body] of d.lines) await soon(async () => client(MessagingService, await as(from === "me" ? hero : other)).sendMessage({ threadId, body }), 230);
      await settle(threadId, d.ago, [hero.id, other.id], d.unread ?? false);
    }
    for (const g of GROUP_CHATS) {
      // An event's chat is for the people going to it.
      if (g.kind === "event")
        for (const m of new Set(g.lines.map(([key]) => who(key)))) {
          const eventId = events.get(g.of)!;
          const [t] = await community<{ id: string }[]>`select id::text from community.event_ticket_types where event_id = ${eventId} and position = 1`;
          await client(CommunityService, await as(m)).registerEvent({ eventId, ticketTypeId: t!.id, answersJson: "[]" }).catch(() => undefined);
        }
      const messagingAs = client(MessagingService, await as(who(g.lines[0]![0])));
      const { threadId } = await soon(async () => {
        const r = g.kind === "venture" ? await messagingAs.ventureChat({ ventureId: ventures.get(g.of)!.id }) : g.kind === "society" ? await messagingAs.societyChat({ societyId: societies.get(g.of)!.id }) : await messagingAs.eventChat({ eventId: events.get(g.of)! });
        if (!r.threadId) throw new Error(`no chat yet for ${g.of}`);
        return r;
      });
      if (await spoken(threadId)) continue;
      for (const [key, body] of g.lines) {
        try {
          await soon(async () => client(MessagingService, await as(who(key))).sendMessage({ threadId, body }), 12);
        } catch {
          // not on this event's list
        }
      }
      const ids = (await messaging<{ id: string }[]>`select user_id::text as id from messaging.members where thread_id = ${threadId}`).map((r) => r.id);
      await settle(threadId, g.ago, ids, g.of === "computing");
    }
    log("chats");
  }

  // The people the screenshots sign in as are past their first week: no first-visit tips or checklists, no empty chats.
  for (const m of [hero, who("ibrahim"), who("sana")]) {
    const mine = client(PeopleService, await as(m));
    for (const tip of ["opportunities", "venture", "cv", "score", "privacy", "credentials"]) await mine.seeTip({ tip }).catch(() => undefined);
    await mine.setUiState({ key: "checklist_dismissed", valueJson: "true" });
    // Dismissed for the day, by Pakistan's calendar.
    await mine.setUiState({ key: "progress_card_dismissed_on", valueJson: JSON.stringify(iso(Date.now() + 5 * HOUR).slice(0, 10)) });
    // They read most of their notices; the four newest are still waiting.
    const notices = await serviceSql("notify")<{ id: string }[]>`select id::text from notify.notifications where user_id = ${m.id} and read_at is null order by created_at desc offset 4`;
    await pool(notices, width, async (n) => client(NotifyService, await as(m)).markRead({ id: n.id }));
    await messaging`update messaging.members m set archived_at = now() where user_id = ${m.id} and not exists (select 1 from messaging.messages x where x.thread_id = m.thread_id)`;
  }

  await liveEvent(events.get("Reading other people's code")!, societies.get("computing")!.president);
  await scores(members);
  // Last Sunday's snapshot, a little behind today's scores, so the boards show who moved this week.
  // Components are kept as points alone, as the nightly run's own snapshot keeps them.
  await serviceSql("ranking")`
    insert into ranking.ranking_snapshots (user_id, week, formula_version, components, total, ranked, tier, percentile)
    select s.user_id, date_trunc('week', now() at time zone 'Asia/Karachi')::date - 1, s.formula_version,
           (select jsonb_object_agg(c.key, round((c.value ->> 'points')::numeric * k.k)) from jsonb_each(s.components) c where jsonb_typeof(c.value) = 'object' and c.value ? 'points') || jsonb_build_object('record', 0),
           round(s.total * k.k, 1), s.ranked, s.tier, s.percentile
      from ranking.ranking_scores s cross join lateral (select (0.86 + 0.12 * random())::numeric as k where s.user_id is not null) k on conflict do nothing`;
  log("done", { people: members.length, societies: societies.size, events: events.size, ventures: ventures.size, ideas: ideas.size });

  /** One event is happening now, with most of its people through the door. */
  async function liveEvent(eventId: string, host: Member): Promise<void> {
    // Since the last hour a talk would start at (10:00, 14:00 or 16:00 in Pakistan), whenever this runs.
    const midnight = Math.floor((now + 5 * HOUR) / DAY) * DAY - 5 * HOUR;
    const starts = [16, 14, 10, -8].map((h) => midnight + h * HOUR).find((t) => t < now - 40 * 60_000)!;
    await community`update community.event_sessions set starts_at = ${iso(starts)}, ends_at = now() + interval '3 hours' where event_id = ${eventId}`;
    await community`update community.events set starts_at = ${iso(starts)}, ends_at = now() + interval '3 hours', status = 'live' where id = ${eventId}`;
    const [session] = await community<{ id: string }[]>`select id::text from community.event_sessions where event_id = ${eventId} limit 1`;
    const waiting = await community<{ id: string }[]>`select user_id::text as id from community.event_registrations where event_id = ${eventId} and status = 'confirmed' and checked_in_at is null and user_id is not null
       order by registered_at limit greatest(0, 47 - (select count(*) from community.event_registrations where event_id = ${eventId} and checked_in_at is not null))`;
    for (const r of waiting) await client(CommunityService, await as(host)).checkInPerson({ eventId, sessionId: session!.id, userId: r.id }).catch(() => undefined);
    log("live event", { checkedIn: waiting.length });
  }

  /** Published scores and skill levels, as the nightly run and the GitHub harvest leave them. */
  async function scores(all: Member[]): Promise<void> {
    const ranking = serviceSql("ranking");
    const [done] = await ranking<{ n: number }[]>`select count(*)::int as n from ranking.ranking_scores`;
    if (done!.n > 100) return;
    const SETS = [["typescript", "react", "nodejs", "postgresql"], ["python", "pandas", "scikit-learn", "sql"], ["cpp", "c", "arduino", "python"], ["java", "spring-boot", "mysql", "docker"], ["flutter", "dart", "firebase", "kotlin"], ["matlab", "python", "c", "numpy"], ["html", "css", "javascript", "react"]];
    const own: Record<string, string[]> = { hania: ["typescript", "react-native", "nodejs", "postgresql", "python", "opencv", "docker"], daniyal: ["nodejs", "postgresql", "redis", "docker", "typescript"], zoya: ["react", "css", "typescript", "storybook"], hamza: ["python", "pytorch", "opencv", "numpy"], maham: ["c", "cpp", "arduino", "python"] };
    const total = (i: number) => Math.round(i < 24 ? 1180 - i * 27 + next() * 18 : 40 + 560 * Math.pow(next(), 1.7));
    const rows = all.map((m, i) => ({ m, total: m.key === "hania" ? 1142 : total(i), skills: own[m.key] ?? SETS[i % SETS.length]! })).sort((a, b) => b.total - a.total);
    await work`insert into work.user_skills ${work(rows.flatMap(({ m, total: t, skills }) => skills.map((skill_id, n) => ({ user_id: m.id, skill_id, level: Math.max(1, Math.min(4, Math.round(t / 330) + 1 - Math.floor(n / 2))), active_days: 8 + Math.floor(t / 20), lines: 400 + t * 4, hits: 30 + Math.floor(t / 8), repos: 1 + Math.floor(t / 300), last_used_at: iso(now - (n + 1) * DAY), peer_verified: t > 700 && n < 2 }))))} on conflict do nothing`;
    const stamp = iso(now);
    for (const [place, { m, total: t, skills }] of rows.entries()) {
      const percentile = 1 - place / rows.length;
      const tier = percentile > 0.985 ? "luminary" : percentile > 0.93 ? "radiant" : percentile > 0.78 ? "shine" : percentile > 0.5 ? "flare" : percentile > 0.15 ? "spark" : "raw";
      const skillPoints = Math.round(t * 0.3);
      const workPoints = Math.round(t * 0.42);
      const momentum = t - skillPoints - workPoints;
      const components = {
        work: { points: workPoints, ventures: [], prs: { count: 0, points: 0, items: [] } },
        skills: { points: skillPoints, categories: 3, bonus: true, items: skills.map((skill_id, n) => ({ skill_id, level: Math.max(1, 4 - Math.floor(n / 2)), points: Math.round(skillPoints / skills.length) })) },
        endorsements: { points: 0, counting: 0, items: [] },
        credentials: { points: 0, items: [] },
        momentum: { points: momentum, raw: momentum, peak: momentum, content: { points: Math.round(momentum * 0.5), average: 80, posts: [] }, consistency: { points: Math.round(momentum * 0.35), weeks: 11 }, citizenship: { points: Math.round(momentum * 0.15), joins: 2, confirmations: 4 }, decay: { weeks: 0, factor: 1, exam_days: 0, inactive_days: 0, last_active: stamp, exam_today: false } },
        adjustments: { points: 0, items: [] },
        facts: { peer_verified_entries: 4, active_ventures: 2, counting_endorsements: 0, completed_ventures: 1, max_level: 4, teacher_endorsement: false, hire: false },
        proof: skillPoints + workPoints,
        total: t,
      };
      await ranking`insert into ranking.ranking_scores (user_id, formula_version, proof, momentum, adjustments, total, ranked, tier, tier_met, percentile, computed_at, published_at, components)
        values (${m.id}, 3, ${skillPoints + workPoints}, ${momentum}, 0, ${t}, true, ${tier}, ${tier}, ${percentile}, ${stamp}, ${stamp}, ${ranking.json(components)}) on conflict (user_id) do nothing`;
    }
    log("scores");
  }
}
