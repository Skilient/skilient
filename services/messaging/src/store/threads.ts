import { appendEvents, publishRealtime, rateLimit, uuidv7, type NewEvent } from "@skilient/platform";
import { refused } from "../refusals";
import { blockedWith, canViewProfile, dmBlocked, excerptSql, isMember, type Db, type Tx } from "./db";

/**
 * Threads and members (ported from 20260929050000_chat.sql with the later get_or_create_dm,
 * my_threads (_chat_deleted_member), dm_blocked and thread_people (_recruiter_talent) and dm_receipt
 * (_chat_extras_explore)). Reading a thread publishes `thread.read {thread_id, user_id}` for notify (its
 * chat notices for the thread are read, W9).
 */
const pair = (a: string, b: string) => (a < b ? [a, b] : [b, a]) as [string, string];

/**
 * `get_or_create_dm` (part 5: DM requests + "who can message me", default university, Ahmed Q33).
 * Direct accepted DM if friends, dm_allowances, or sharing any venture/event/society chat.
 * Otherwise allowed as a pending request when recipient's dm_policy is 'everyone', or 'university' with the same university.
 */
export async function getOrCreateDm(tx: Tx, me: string | null, other: string | null): Promise<string> {
  if (!me) throw refused("not_signed_in");
  const [x, y] = other ? pair(me, other) : [me, me];
  const [rel] = other
    ? await tx<{
        blocked: boolean;
        direct: boolean;
        same_uni: boolean;
        other_policy: string;
      }[]>`
        select exists (select 1 from messaging.blocks b where (b.blocker_id = ${me} and b.blocked_id = ${other}) or (b.blocker_id = ${other} and b.blocked_id = ${me})) as blocked,
               (exists (select 1 from messaging.friendships f where f.user_id_a = ${x} and f.user_id_b = ${y})
                or exists (select 1 from messaging.dm_allowances a where a.user_id_a = ${x} and a.user_id_b = ${y})
                or exists (
                  select 1 from messaging.members m1
                  join messaging.members m2 on m2.thread_id = m1.thread_id and m2.user_id = ${other}::uuid
                  join messaging.threads t on t.id = m1.thread_id and t.type in ('group', 'event', 'society')
                  where m1.user_id = ${me}::uuid
                )) as direct,
               exists (
                 select 1 from messaging.profiles p1 join messaging.profiles p2 on p2.user_id = ${other}::uuid
                  where p1.user_id = ${me}::uuid and p1.university_id is not null and p1.university_id = p2.university_id
               ) as same_uni,
               coalesce((select p.dm_policy from messaging.profiles p where p.user_id = ${other}::uuid), 'university') as other_policy`
    : [];
  if (!other || rel!.blocked) throw refused("no_such_user");
  if (other === me) throw refused("self_message");
  const key = `${x}:${y}`;
  // Serialise the pair so two parallel first messages make one thread.
  await tx`select pg_advisory_xact_lock(hashtextextended(${"dm:" + key}, 0))`;
  const [found] = await tx<{ id: string }[]>`select id::text from messaging.threads where type = 'dm' and dm_key = ${key}`;
  if (found) return found.id;

  const canRequest =
    rel!.direct || rel!.other_policy === "everyone" || (rel!.other_policy === "university" && rel!.same_uni);
  if (!canRequest) throw refused("dm_not_allowed");
  if (!rel!.direct) {
    // Limit message requests per day per sender to curb harassment (scope 9.2).
    if (!(await rateLimit(tx, `dm_req:${me}`, 10, 86_400))) throw refused("dm_request_limit");
  }
  const id = uuidv7();
  const recipientState = rel!.direct ? "accepted" : "pending";
  await tx`insert into messaging.threads (id, type, dm_key) values (${id}, 'dm', ${key})`;
  await tx`
    insert into messaging.members (thread_id, user_id, request_state)
    values (${id}, ${me}, 'accepted'), (${id}, ${other}, ${recipientState})`;
  return id;
}

export interface ThreadRow {
  id: string;
  type: string;
  venture_id: string | null;
  event_id: string | null;
  society_id: string | null;
  title: string | null;
  read_only_after: Date | null;
  org_id: string | null;
  other_id: string | null;
  other_visible: boolean;
  last_message: string | null;
  last_message_at: Date;
  last_sender_is_me: boolean | null;
  unread: number;
  muted: boolean;
  can_pin: boolean;
  can_moderate: boolean;
  request_state: string;
  request_incoming: boolean;
  pinned_at: Date | null;
  archived_at: Date | null;
  other_delivered_at: Date | null;
  other_read_at: Date | null;
}

/** `my_threads`: every thread the reader is in (a DM only once it has a message), pinned first then newest. */
export async function myThreads(db: Db, me: string | null, only: string | null = null): Promise<ThreadRow[]> {
  if (!me) throw refused("not_signed_in");
  // `only`: one thread by id (GetThread), even before its first message.
  return db<ThreadRow[]>`
    select t.id::text, t.type, t.venture_id::text, t.event_id::text, t.society_id::text, t.title, t.read_only_after, t.org_id::text,
           o.user_id::text as other_id,
           coalesce(o.user_id is not null and ${canViewProfile(db, me, "o.user_id")}, false) as other_visible,
           ${db.unsafe(`case when lm.id is null then null else ${excerptSql("lm")} end`)} as last_message,
           coalesce(lm.created_at, t.created_at) as last_message_at,
           lm.sender_id = ${me}::uuid as last_sender_is_me,
           (select count(*)::int from messaging.messages cm
             where cm.thread_id = t.id and cm.created_at > me.last_read_at and cm.sender_id <> ${me}::uuid
               and cm.deleted_at is null and not ${blockedWith(db, me, "cm.sender_id")}) as unread,
           coalesce(me.muted_until > now(), false) as muted,
           ((t.type = 'group' and exists (
              select 1 from messaging.ventures v where v.venture_id = t.venture_id and v.owner_id = ${me}::uuid
            )) or (t.type in ('event', 'society') and me.role = 'moderator')) as can_pin,
           (t.type in ('event', 'society') and me.role = 'moderator') as can_moderate,
           case when t.type <> 'dm' then ''
                when me.request_state <> 'accepted' then me.request_state
                when o.request_state is not null and o.request_state <> 'accepted' then o.request_state
                else 'accepted' end as request_state,
           (t.type = 'dm' and me.request_state = 'pending') as request_incoming,
           me.pinned_at,
           me.archived_at,
           case when t.type = 'dm' and me.request_state = 'accepted' and o.request_state = 'accepted' then o.last_delivered_at else null end as other_delivered_at,
           case when t.type = 'dm' and me.request_state = 'accepted' and o.request_state = 'accepted'
                 and coalesce(mp.read_receipts, true) and coalesce(op.read_receipts, true)
                then o.last_read_at else null end as other_read_at
      from messaging.members me
      join messaging.threads t on t.id = me.thread_id
      left join messaging.profiles mp on mp.user_id = me.user_id
      left join lateral (
        select om.user_id, om.request_state, om.last_delivered_at, om.last_read_at
          from messaging.members om where om.thread_id = t.id and om.user_id <> me.user_id limit 1
      ) o on t.type = 'dm'
      left join messaging.profiles op on op.user_id = o.user_id
      left join lateral (
        select cm.* from messaging.messages cm
         where cm.thread_id = t.id and (cm.sender_id = me.user_id or not ${blockedWith(db, me, "cm.sender_id")})
         order by cm.created_at desc limit 1) lm on true
     where me.user_id = ${me}::uuid
       and me.request_state <> 'declined'
       and not ${dmBlocked(db, me, "t.id")}
       and ${only ? db`t.id = ${only}::uuid` : db`(t.type in ('group', 'event', 'society') or lm.id is not null)`}
     order by (me.pinned_at is not null) desc, me.pinned_at desc nulls last, coalesce(lm.created_at, t.created_at) desc`;
}

/** Whether the reader may pin in a thread: venture owner (group) or host/officer moderator (event/society). */
export async function canPinIn(db: Db, me: string | null, threadId: string): Promise<boolean> {
  if (!me) throw refused("not_signed_in");
  const [r] = await db<{ ok: boolean }[]>`
    select exists (
      select 1 from messaging.threads t
      join messaging.members m on m.thread_id = t.id and m.user_id = ${me}::uuid
      left join messaging.ventures v on v.venture_id = t.venture_id
       where t.id = ${threadId}
         and ((t.type = 'group' and v.owner_id = ${me}::uuid) or (t.type in ('event', 'society') and m.role = 'moderator'))
    ) as ok`;
  return r!.ok;
}

/**
 * `unread_chat_count`: unread messages in threads that are not muted (the nav badge). One query. Requests the reader
 * declined and chats they archived are out of their list, so they are out of the count too.
 */
export async function unreadChatCount(db: Db, me: string | null): Promise<number> {
  if (!me) throw refused("not_signed_in");
  const [r] = await db<{ n: number }[]>`
    select coalesce(sum((select count(*) from messaging.messages cm
                          where cm.thread_id = t.id and cm.created_at > me.last_read_at and cm.sender_id <> ${me}::uuid
                            and cm.deleted_at is null and not ${blockedWith(db, me, "cm.sender_id")})), 0)::int as n
      from messaging.members me join messaging.threads t on t.id = me.thread_id
     where me.user_id = ${me}::uuid and not coalesce(me.muted_until > now(), false)
       and me.request_state <> 'declined' and me.archived_at is null
       and not ${dmBlocked(db, me, "t.id")}
       and (t.type in ('group', 'event', 'society') or exists (select 1 from messaging.messages x where x.thread_id = t.id
                                          and (x.sender_id = me.user_id or not ${blockedWith(db, me, "x.sender_id")})))`;
  return r!.n;
}

/** Unread totals (not muted) for many readers at once: the chat badge after a message (one query). */
export async function unreadCountsFor(db: Db, users: readonly string[]): Promise<Map<string, number>> {
  if (users.length === 0) return new Map();
  const rows = await db<{ user_id: string; n: number }[]>`
    select me.user_id::text, coalesce(sum((
             select count(*) from messaging.messages cm
              where cm.thread_id = me.thread_id and cm.created_at > me.last_read_at and cm.sender_id <> me.user_id and cm.deleted_at is null
                and not exists (select 1 from messaging.blocks b where (b.blocker_id = me.user_id and b.blocked_id = cm.sender_id)
                                                              or (b.blocker_id = cm.sender_id and b.blocked_id = me.user_id)))), 0)::int as n
      from messaging.members me
     where me.user_id = any(${users as string[]}::uuid[]) and not coalesce(me.muted_until > now(), false)
       and me.request_state <> 'declined' and me.archived_at is null
       and not exists (
         select 1 from messaging.threads bt join messaging.members bm on bm.thread_id = bt.id
          where bt.id = me.thread_id and bt.type = 'dm' and bm.user_id <> me.user_id
            and (bt.closed_at is not null
                 or exists (select 1 from messaging.blocks b where (b.blocker_id = me.user_id and b.blocked_id = bm.user_id)
                                                          or (b.blocker_id = bm.user_id and b.blocked_id = me.user_id))))
     group by me.user_id`;
  return new Map(rows.map((r) => [r.user_id, r.n]));
}

/**
 * Sends each user's chat badge as it is now, to their open tabs and to people's shell copy. Everything that lowers a
 * count calls this (reading, muting, declining, a deleted message, a block), or the nav keeps the old number until
 * the next message.
 */
export async function publishChatBadges(tx: Tx, users: readonly string[]): Promise<Map<string, number>> {
  const ids = [...new Set(users)];
  const counts = await unreadCountsFor(tx, ids);
  const events: NewEvent[] = [];
  for (const id of ids) {
    const count = counts.get(id) ?? 0;
    // No thread_id: that is what makes an open tab announce a new message.
    await publishRealtime(tx, { topic: `user:${id}`, event: "badge", payload: { key: "chat", count } });
    events.push({ type: "badge.count_changed", subjects: [id], payload: { user_id: id, key: "chat", count } });
  }
  if (events.length) await appendEvents(tx, events);
  return counts;
}

/** The badges of members who hadn't read a message that is now gone. */
export async function publishBadgesAfterRemoval(tx: Tx, threadId: string, sentAt: Date): Promise<void> {
  const unread = await tx<{ user_id: string }[]>`
    select user_id::text from messaging.members where thread_id = ${threadId} and last_read_at < ${sentAt}`;
  await publishChatBadges(tx, unread.map((r) => r.user_id));
}

/** `venture_chat(venture)`: the team chat, if the reader is in it. */
export async function ventureChat(db: Db, me: string | null, ventureId: string): Promise<string | null> {
  if (!me) throw refused("not_signed_in");
  const [r] = await db<{ id: string }[]>`
    select t.id::text from messaging.threads t where t.type = 'group' and t.venture_id = ${ventureId} and ${isMember(db, me, "t.id")}`;
  return r?.id ?? null;
}

export async function eventChat(db: Db, me: string | null, eventId: string): Promise<string | null> {
  if (!me) throw refused("not_signed_in");
  const [r] = await db<{ id: string }[]>`
    select t.id::text from messaging.threads t where t.type = 'event' and t.event_id = ${eventId} and ${isMember(db, me, "t.id")}`;
  return r?.id ?? null;
}

export async function societyChat(db: Db, me: string | null, societyId: string): Promise<string | null> {
  if (!me) throw refused("not_signed_in");
  const [r] = await db<{ id: string }[]>`
    select t.id::text from messaging.threads t where t.type = 'society' and t.society_id = ${societyId} and ${isMember(db, me, "t.id")}`;
  return r?.id ?? null;
}

/** Leaves an event chat (Ahmed Q38); hosts/moderators stay until cancelled. */
export async function leaveThread(tx: Tx, me: string | null, threadId: string): Promise<void> {
  if (!me) throw refused("not_signed_in");
  const [t] = await tx<{ type: string }[]>`select type from messaging.threads where id = ${threadId}`;
  if (!t) throw refused("not_in_chat");
  if (t.type !== "event") throw refused("cannot_leave_thread");
  const done = await tx`delete from messaging.members where thread_id = ${threadId} and user_id = ${me}::uuid`;
  if (done.count !== 1) throw refused("not_in_chat");
  await publishChatBadges(tx, [me]);
}

/** Event/society chat moderation: remove a message, or mute/unmute a member in this chat (Ahmed Q38 & Q39). */
export async function moderateThread(
  tx: Tx,
  me: string | null,
  threadId: string,
  action: "remove_message" | "mute_member" | "unmute_member",
  target: { messageId?: string; userId?: string; hours?: number },
): Promise<void> {
  if (!me) throw refused("not_signed_in");
  const [mod] = await tx<{ ok: boolean }[]>`
    select exists (
      select 1 from messaging.threads t join messaging.members m on m.thread_id = t.id and m.user_id = ${me}::uuid
       where t.id = ${threadId} and t.type in ('event', 'society') and m.role = 'moderator'
    ) as ok`;
  if (!mod?.ok) throw refused("mod_only");
  if (action === "remove_message") {
    if (!target.messageId) throw refused("invalid_input");
    const [gone] = await tx<{ created_at: Date }[]>`
      update messaging.messages
         set removed_by = ${me}::uuid, deleted_at = coalesce(deleted_at, now()), body = '',
             media_path = null, media_width = null, media_height = null, link_url = null
       where id = ${target.messageId} and thread_id = ${threadId}
      returning created_at`;
    if (!gone) throw refused("message_unavailable");
    await publishBadgesAfterRemoval(tx, threadId, gone.created_at);
    return;
  }
  if (!target.userId || target.userId === me) throw refused("invalid_input");
  const until =
    action === "unmute_member"
      ? null
      : (target.hours ?? 24) >= 8760
        ? tx`'infinity'::timestamptz`
        : tx`now() + make_interval(hours => ${Math.max(1, target.hours ?? 24)})`;
  const done = await tx`
    update messaging.members set muted_by_mod_until = ${until}
     where thread_id = ${threadId} and user_id = ${target.userId}::uuid and role <> 'moderator'`;
  if (done.count !== 1) throw refused("not_in_chat");
}

export interface PersonRow {
  user_id: string;
  blocked: boolean;
  visible: boolean;
  is_me: boolean;
  org_id: string | null;
}

/** `thread_people(thread)`: the members, for a member of a thread that is not a blocked DM. */
export async function threadPeople(db: Db, me: string | null, threadId: string): Promise<PersonRow[]> {
  if (!me) throw refused("not_signed_in");
  return db<PersonRow[]>`
    select m.user_id::text, ${blockedWith(db, me, "m.user_id")} as blocked,
           not ${blockedWith(db, me, "m.user_id")} and ${canViewProfile(db, me, "m.user_id")} as visible,
           m.user_id = ${me}::uuid as is_me, t.org_id::text
      from messaging.members m join messaging.threads t on t.id = m.thread_id
     where m.thread_id = ${threadId} and ${isMember(db, me, "t.id")} and not ${dmBlocked(db, me, "t.id")}`;
}

/** `mute_thread`: hours ≤ 0 unmutes; a year or more mutes until unmuted. */
export async function muteThread(tx: Tx, me: string | null, threadId: string, hours: number): Promise<void> {
  const until = hours <= 0 ? null : hours >= 8760 ? tx`'infinity'::timestamptz` : tx`now() + make_interval(hours => ${hours})`;
  const done = await tx`update messaging.members set muted_until = ${until} where thread_id = ${threadId} and user_id = ${me}::uuid`;
  if (done.count !== 1) throw refused("not_in_chat");
  await publishChatBadges(tx, [me!]);
}

/**
 * `mark_thread_read`: the reader's read mark to now; notify marks the thread's chat notices read (thread.read), and
 * the chat badge drops. Returns what is still unread in the reader's other chats.
 */
export async function markThreadRead(tx: Tx, me: string | null, threadId: string): Promise<number> {
  const [m] = await tx<{ request_state: string }[]>`
    update messaging.members set last_read_at = now(), last_delivered_at = greatest(coalesce(last_delivered_at, now()), now())
     where thread_id = ${threadId} and user_id = ${me}::uuid
    returning request_state`;
  if (!m) throw refused("not_in_chat");
  await appendEvents(tx, [{ type: "thread.read", subjects: [threadId, me!], payload: { thread_id: threadId, user_id: me } }]);
  const unread = (await publishChatBadges(tx, [me!])).get(me!) ?? 0;
  // Pending DM request: never tell the sender the request was read until accepted (scope 9.1).
  if (m.request_state !== "accepted") return unread;
  // A DM with receipts on at both ends: the other tab re-reads the receipt (the ping carries no time and no name).
  const [dm] = await tx<{ ok: boolean }[]>`
    select exists (select 1 from messaging.threads t
                     join messaging.members o on o.thread_id = t.id and o.user_id <> ${me}::uuid and o.request_state = 'accepted'
                     join messaging.profiles op on op.user_id = o.user_id and op.read_receipts
                     join messaging.profiles mp on mp.user_id = ${me}::uuid and mp.read_receipts
                    where t.id = ${threadId} and t.type = 'dm') as ok`;
  if (dm?.ok) await publishRealtime(tx, { topic: `thread:${threadId}`, event: "read", payload: {} });
  return unread;
}

/** `dm_receipt`: when the other person last read the DM, if both have read receipts on and request is accepted. */
export async function dmReceipt(db: Db, me: string | null, threadId: string): Promise<Date | null> {
  if (!me) throw refused("not_signed_in");
  const [r] = await db<{ at: Date }[]>`
    select o.last_read_at as at
      from messaging.threads t
      join messaging.members me_row on me_row.thread_id = t.id and me_row.user_id = ${me}::uuid and me_row.request_state = 'accepted'
      join messaging.members o on o.thread_id = t.id and o.user_id <> ${me}::uuid and o.request_state = 'accepted'
      join messaging.profiles op on op.user_id = o.user_id and op.read_receipts
      join messaging.profiles mp on mp.user_id = ${me}::uuid and mp.read_receipts
     where t.id = ${threadId} and t.type = 'dm' and not ${dmBlocked(db, me, "t.id")}`;
  return r?.at ?? null;
}

/** Recipient accepts or declines an incoming message request (part 5). */
export async function respondDmRequest(tx: Tx, me: string | null, threadId: string, accept: boolean): Promise<void> {
  if (!me) throw refused("not_signed_in");
  const next = accept ? "accepted" : "declined";
  const done = await tx`
    update messaging.members set request_state = ${next}, last_read_at = case when ${accept}::boolean then now() else last_read_at end
     where thread_id = ${threadId} and user_id = ${me}::uuid and request_state = 'pending'`;
  if (done.count !== 1) throw refused("not_in_chat");
  if (accept) {
    await publishRealtime(tx, { topic: `thread:${threadId}`, event: "request.accepted", payload: { user_id: me } });
  }
  await publishChatBadges(tx, [me]);
}

/** Marks messages delivered to the caller and notifies the thread's live tabs (part 5). */
export async function markThreadDelivered(tx: Tx, me: string | null, threadId: string): Promise<void> {
  if (!me) throw refused("not_signed_in");
  const [m] = await tx<{ request_state: string }[]>`
    update messaging.members set last_delivered_at = now()
     where thread_id = ${threadId} and user_id = ${me}::uuid
    returning request_state`;
  if (!m) throw refused("not_in_chat");
  if (m.request_state === "accepted") {
    await publishRealtime(tx, { topic: `thread:${threadId}`, event: "delivered", payload: { user_id: me, at: new Date().toISOString() } });
  }
}

/** Pins (max 3 per user) or unpins a chat in the caller's inbox (part 5). */
export async function pinThread(tx: Tx, me: string | null, threadId: string, pin: boolean): Promise<void> {
  if (!me) throw refused("not_signed_in");
  if (!pin) {
    const done = await tx`update messaging.members set pinned_at = null where thread_id = ${threadId} and user_id = ${me}::uuid`;
    if (done.count !== 1) throw refused("not_in_chat");
    return;
  }
  const [cnt] = await tx<{ n: number; already: boolean }[]>`
    select count(*) filter (where pinned_at is not null)::int as n,
           bool_or(thread_id = ${threadId} and pinned_at is not null) as already
      from messaging.members where user_id = ${me}::uuid`;
  if (cnt?.already) return;
  if ((cnt?.n ?? 0) >= 3) throw refused("thread_pins_full");
  const done = await tx`update messaging.members set pinned_at = now() where thread_id = ${threadId} and user_id = ${me}::uuid`;
  if (done.count !== 1) throw refused("not_in_chat");
}

/** Archives or unarchives a chat in the caller's inbox (part 5). */
export async function archiveThread(tx: Tx, me: string | null, threadId: string, archive: boolean): Promise<void> {
  if (!me) throw refused("not_signed_in");
  const done = await tx`
    update messaging.members set archived_at = ${archive ? tx`now()` : null}, pinned_at = case when ${archive}::boolean then null else pinned_at end
     where thread_id = ${threadId} and user_id = ${me}::uuid`;
  if (done.count !== 1) throw refused("not_in_chat");
  await publishChatBadges(tx, [me]);
}

/**
 * OpenContactThread (market, W11): the pair's DM, labelled with the organisation; opened again if it was closed. An
 * accepted contact request's message opens the conversation, from the recruiter, at the time it was sent
 * (respond_contact_request on the stack); posted once per thread and time.
 */
export async function openContactThread(tx: Tx, student: string, recruiter: string, orgId: string, opening: { body: string; at: Date } | null = null): Promise<string> {
  const [x, y] = pair(student, recruiter);
  const key = `${x}:${y}`;
  await tx`select pg_advisory_xact_lock(hashtextextended(${"dm:" + key}, 0))`;
  let [found] = await tx<{ id: string }[]>`
    update messaging.threads set org_id = ${orgId}, closed_at = null where type = 'dm' and dm_key = ${key} returning id::text`;
  if (!found) {
    const id = uuidv7();
    await tx`insert into messaging.threads (id, type, dm_key, org_id) values (${id}, 'dm', ${key}, ${orgId})`;
    await tx`insert into messaging.members (thread_id, user_id) values (${id}, ${student}), (${id}, ${recruiter})`;
    found = { id };
  }
  if (opening && opening.body.trim()) {
    const [dup] = await tx`select 1 from messaging.messages where thread_id = ${found.id} and sender_id = ${recruiter} and created_at = ${opening.at}`;
    if (!dup) {
      await tx`insert into messaging.messages (id, thread_id, sender_id, body, created_at) values (${uuidv7()}, ${found.id}, ${recruiter}, ${opening.body}, ${opening.at})`;
      await tx`update messaging.threads set last_message_at = now() where id = ${found.id}`;
    }
  }
  return found.id;
}

/** CloseThread (market, W11): `close_contact_chat`'s thread half. */
export async function closeThread(tx: Tx, threadId: string): Promise<boolean> {
  return (await tx`update messaging.threads set closed_at = coalesce(closed_at, now()) where id = ${threadId} and org_id is not null`).count === 1;
}
